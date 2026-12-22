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
    private static final String EMAIL_PATTERN = "^[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\\.[A-Za-z]{2,}$";

    private static final ConcurrentMap<String, Attempt> ATTEMPTS = new ConcurrentHashMap<>();

    private final UserDao userDao;

    public UserService() {
        this(new UserDaoImpl());
    }

    /** 供单元测试注入替身 DAO，避免依赖数据库。 */
    UserService(UserDao userDao) {
        this.userDao = userDao;
    }

    private static class Attempt {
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
            if (attempt.lockUntil > System.currentTimeMillis()) {
                throw lockedMessage(attempt);
            }
        }
        // BCrypt 校验是 CPU 密集操作，放到锁外并行执行，避免同一账号并发登录被串行排队；
        // 只把失败计数与锁定状态放在 synchronized 中维护。
        User user = userDao.findByUsername(uname);
        boolean passwordOk = user != null && PasswordUtil.check(password, user.getPassword());
        if (!passwordOk) {
            synchronized (attempt) {
                long now = System.currentTimeMillis();
                if (attempt.lockUntil > now) {
                    throw lockedMessage(attempt);
                }
                attempt.count++;
                if (attempt.count >= MAX_FAIL) {
                    attempt.count = 0;
                    attempt.lockUntil = now + LOCK_MILLIS;
                    throw new BusinessException("登录失败次数过多，账号已临时锁定 10 分钟");
                }
                throw new BusinessException("账号或密码错误，还可尝试 " + (MAX_FAIL - attempt.count) + " 次");
            }
        }
        if (!"ENABLED".equals(user.getStatus())) {
            throw new BusinessException("账号已被禁用，请联系管理员");
        }
        synchronized (attempt) {
            attempt.count = 0;
            attempt.lockUntil = 0;
        }
        // 旧 hash 的 cost 与当前配置不一致时自动重哈希（如 cost=10 -> cost=8），
        // 只影响首次登录，后续校验按新 cost 执行；失败不影响本次登录结果。
        if (user.getUserId() != null && PasswordUtil.needsRehash(user.getPassword())) {
            try {
                String upgraded = PasswordUtil.hash(password);
                userDao.updatePassword(user.getUserId(), upgraded);
                user.setPassword(upgraded);
            } catch (RuntimeException ignored) {
                // 重哈希属于性能优化，写库失败不阻断登录
            }
        }
        userDao.updateLastLogin(user.getUserId());
        user.setLastLogin(new java.util.Date());
        return user;
    }

    private BusinessException lockedMessage(Attempt attempt) {
        long minutes = (attempt.lockUntil - System.currentTimeMillis()) / 60000 + 1;
        return new BusinessException("登录失败次数过多，请 " + minutes + " 分钟后再试");
    }

    public User register(String username, String password, String nickname, String email) throws BusinessException {
        String uname = BeanValidator.username(username);
        String nick = BeanValidator.length(nickname, "昵称", 50);
        String pwd = BeanValidator.password(password);
        String mail = normalizeEmail(email);
        if (userDao.findByUsername(uname) != null) {
            throw new BusinessException("该账号已被注册");
        }
        if (mail != null && userDao.findByEmail(mail) != null) {
            throw new BusinessException("该邮箱已被使用");
        }
        User user = new User();
        user.setUsername(uname);
        user.setPassword(PasswordUtil.hash(pwd));
        user.setEmail(mail);
        user.setNickname(nick);
        user.setRole("USER");
        user.setStatus("ENABLED");
        user.setUserId(userDao.insert(user));
        return user;
    }

    public User findById(long userId) {
        return userDao.findById(userId);
    }

    /**
     * 判断账号是否已被占用，供注册页实时查重使用。
     * 格式不合法时抛 BusinessException，调用方据此提示用户先修正输入。
     */
    public boolean usernameExists(String username) throws BusinessException {
        String uname = BeanValidator.username(username);
        return userDao.findByUsername(uname) != null;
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

    public List<Map<String, Object>> listAdmin(String keyword, String role, String status, int offset, int limit) {
        return userDao.listAdmin(keyword, role, status, offset, limit);
    }

    public long countAdmin(String keyword, String role, String status) {
        return userDao.countAdmin(keyword, role, status);
    }

    public int countAll() {
        return userDao.countAll();
    }

    public static String normalizeEmail(String email) throws BusinessException {
        if (email == null || email.trim().isEmpty()) {
            return null;
        }
        String mail = email.trim();
        if (mail.length() > 120 || !mail.matches(EMAIL_PATTERN)) {
            throw new BusinessException("邮箱格式不正确");
        }
        return mail.toLowerCase(java.util.Locale.ROOT);
    }
}
