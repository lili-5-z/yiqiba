package cn.yiqiba.service;

import cn.yiqiba.dao.UserDao;
import cn.yiqiba.dao.impl.UserDaoImpl;
import cn.yiqiba.entity.User;
import cn.yiqiba.util.BeanValidator;
import cn.yiqiba.util.BusinessException;
import cn.yiqiba.util.PasswordUtil;

import java.util.List;
import java.util.Map;
import java.util.concurrent.ConcurrentHashMap;
import java.util.concurrent.ConcurrentMap;

/** 用户业务：注册、登录（失败 5 次锁定 10 分钟）。 */
public class UserService {

    private static final int MAX_FAIL = 5;
    private static final long LOCK_MILLIS = 10 * 60 * 1000L;

    private static final ConcurrentMap<String, Attempt> ATTEMPTS = new ConcurrentHashMap<>();

    private final UserDao userDao = new UserDaoImpl();

    private static final class Attempt {
        private int count;
        private long lockUntil;
    }

    public User login(String username, String password) throws BusinessException {
        String uname = BeanValidator.require(username, "账号");
        if (password == null || password.isEmpty()) {
            throw new BusinessException("密码不能为空");
        }
        Attempt attempt = ATTEMPTS.computeIfAbsent(uname, k -> new Attempt());
        synchronized (attempt) {
            long now = System.currentTimeMillis();
            if (attempt.lockUntil > now) {
                long minutes = (attempt.lockUntil - now) / 60000 + 1;
                throw new BusinessException("登录失败次数过多，请 " + minutes + " 分钟后再试");
            }
            User user = userDao.findByUsername(uname);
            if (user == null || !PasswordUtil.check(password, user.getPassword())) {
                attempt.count++;
                if (attempt.count >= MAX_FAIL) {
                    attempt.count = 0;
                    attempt.lockUntil = now + LOCK_MILLIS;
                    throw new BusinessException("登录失败次数过多，账号已临时锁定 10 分钟");
                }
                throw new BusinessException("账号或密码错误，还可尝试 " + (MAX_FAIL - attempt.count) + " 次");
            }
            attempt.count = 0;
            attempt.lockUntil = 0;
            return user;
        }
    }

    public User register(String username, String password, String nickname, String studentNo) throws BusinessException {
        String uname = BeanValidator.username(username);
        String nick = BeanValidator.length(nickname, "昵称", 50);
        String pwd = BeanValidator.password(password);
        if (userDao.findByUsername(uname) != null) {
            throw new BusinessException("该账号已被注册");
        }
        User user = new User();
        user.setUsername(uname);
        user.setPassword(PasswordUtil.hash(pwd));
        user.setNickname(nick);
        user.setStudentNo(studentNo == null || studentNo.trim().isEmpty() ? null : studentNo.trim());
        user.setRole("USER");
        user.setVerifyStatus("PENDING");
        user.setUserId(userDao.insert(user));
        return user;
    }

    public User findById(long userId) {
        return userDao.findById(userId);
    }

    /** 更新昵称与头像；avatar 传 null 表示保留原头像。 */
    public User updateProfile(long userId, String nickname, String avatar) throws BusinessException {
        String nick = BeanValidator.length(nickname, "昵称", 20);
        User current = userDao.findById(userId);
        if (current == null) {
            throw new BusinessException("用户不存在");
        }
        userDao.updateProfile(userId, nick, avatar == null ? current.getAvatar() : avatar);
        return userDao.findById(userId);
    }

    public List<Map<String, Object>> listAll() {
        return userDao.listAll();
    }

    public int countAll() {
        return userDao.countAll();
    }
}
