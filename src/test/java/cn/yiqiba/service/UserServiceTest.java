package cn.yiqiba.service;

import cn.yiqiba.dao.UserDao;
import cn.yiqiba.entity.User;
import cn.yiqiba.util.BusinessException;
import cn.yiqiba.util.PasswordUtil;
import org.junit.jupiter.api.Test;

import java.lang.reflect.InvocationHandler;
import java.lang.reflect.Method;
import java.lang.reflect.Proxy;
import java.util.Arrays;
import java.util.Collections;
import java.util.HashMap;
import java.util.Map;
import java.util.concurrent.atomic.AtomicLong;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertFalse;
import static org.junit.jupiter.api.Assertions.assertNotEquals;
import static org.junit.jupiter.api.Assertions.assertNotNull;
import static org.junit.jupiter.api.Assertions.assertNull;
import static org.junit.jupiter.api.Assertions.assertSame;
import static org.junit.jupiter.api.Assertions.assertThrows;
import static org.junit.jupiter.api.Assertions.assertTrue;

class UserServiceTest {

    private static final AtomicLong SEQ = new AtomicLong();

    /** 生成 12 位合法且本进程内唯一的账号名，避免静态登录失败计数串扰。 */
    private static String uniqueUsername() {
        return String.format("u%05d%06d",
                SEQ.incrementAndGet() % 100000,
                System.currentTimeMillis() % 1000000);
    }

    private static User user(long id, String username, String rawPassword, String status) {
        User u = new User();
        u.setUserId(id);
        u.setUsername(username);
        u.setPassword(PasswordUtil.hash(rawPassword));
        u.setStatus(status);
        u.setRole("USER");
        return u;
    }

    /** 内存替身 DAO：记录调用，不连接 MySQL。 */
    private static class StubDao implements InvocationHandler {
        final Map<String, User> users = new HashMap<>();
        final Map<String, User> emails = new HashMap<>();
        final Map<Long, User> ids = new HashMap<>();
        User inserted;
        String updatedNickname;
        String updatedAvatar;
        int updateProfileCalls;
        boolean lastLoginUpdated;
        String updatedPassword;
        int updatePasswordCalls;

        UserDao proxy() {
            return (UserDao) Proxy.newProxyInstance(
                    UserDao.class.getClassLoader(),
                    new Class<?>[]{UserDao.class},
                    this);
        }

        @Override
        public Object invoke(Object proxy, Method method, Object[] args) {
            switch (method.getName()) {
                case "findByUsername":
                    return users.get(args[0]);
                case "findByEmail":
                    return emails.get(args[0]);
                case "findById":
                    return ids.get(args[0]);
                case "insert":
                    inserted = (User) args[0];
                    return 99L;
                case "updateProfile":
                    updateProfileCalls++;
                    updatedNickname = (String) args[1];
                    updatedAvatar = (String) args[2];
                    return 1;
                case "updateLastLogin":
                    lastLoginUpdated = true;
                    return 1;
                case "updatePassword":
                    updatePasswordCalls++;
                    updatedPassword = (String) args[1];
                    return 1;
                case "countAll":
                    return 0;
                case "countAdmin":
                    return 0L;
                case "listAll":
                case "listAdmin":
                    return Collections.emptyList();
                default:
                    if (method.getReturnType() == int.class) return 0;
                    if (method.getReturnType() == long.class) return 0L;
                    if (method.getReturnType() == boolean.class) return false;
                    return null;
            }
        }
    }

    // ---------- 邮箱规范化 ----------

    @Test
    void normalizeEmailTrimsAndLowercases() throws Exception {
        assertNull(UserService.normalizeEmail(null));
        assertNull(UserService.normalizeEmail(""));
        assertNull(UserService.normalizeEmail("   "));
        assertEquals("test.user+1@example.com", UserService.normalizeEmail(" Test.User+1@Example.COM "));
    }

    @Test
    void normalizeEmailRejectsInvalidFormatsAndTooLong() {
        String[] invalid = {"abc", "a@b", "@example.com", "user@.com", "user@example.c", "a b@c.com", "a@@b.com"};
        for (String mail : invalid) {
            BusinessException ex = assertThrows(BusinessException.class,
                    () -> UserService.normalizeEmail(mail), "应拒绝: " + mail);
            assertEquals("邮箱格式不正确", ex.getMessage());
        }

        String boundary = repeat('a', 114) + "@b.com"; // 120 位
        try {
            assertEquals(120, UserService.normalizeEmail(boundary).length());
        } catch (BusinessException e) {
            throw new AssertionError("120 位邮箱应允许", e);
        }
        String tooLong = repeat('a', 115) + "@b.com"; // 121 位
        BusinessException ex = assertThrows(BusinessException.class,
                () -> UserService.normalizeEmail(tooLong));
        assertEquals("邮箱格式不正确", ex.getMessage());
    }

    // ---------- 登录 ----------

    @Test
    void loginSucceedsAndRecordsLastLogin() throws Exception {
        String username = uniqueUsername();
        User account = user(7L, username, "secret123", "ENABLED");
        StubDao dao = new StubDao();
        dao.users.put(username, account);
        UserService service = new UserService(dao.proxy());

        User logged = service.login("  " + username + "  ", "secret123");

        assertSame(account, logged);
        assertTrue(dao.lastLoginUpdated);
        assertNotNull(account.getLastLogin());
    }

    @Test
    void loginRejectsWrongPasswordWithRemainingAttempts() throws Exception {
        String username = uniqueUsername();
        StubDao dao = new StubDao();
        dao.users.put(username, user(7L, username, "secret123", "ENABLED"));
        UserService service = new UserService(dao.proxy());

        BusinessException ex = assertThrows(BusinessException.class,
                () -> service.login(username, "wrong-password"));

        assertTrue(ex.getMessage().contains("账号或密码错误，还可尝试 4 次"), ex.getMessage());
        assertFalse(dao.lastLoginUpdated);
    }

    @Test
    void loginLocksAfterFiveFailuresAndBlocksEvenCorrectPassword() throws Exception {
        String username = uniqueUsername();
        StubDao dao = new StubDao();
        dao.users.put(username, user(7L, username, "secret123", "ENABLED"));
        UserService service = new UserService(dao.proxy());

        for (int i = 1; i <= 4; i++) {
            final int attempt = i;
            BusinessException ex = assertThrows(BusinessException.class,
                    () -> service.login(username, "wrong-" + attempt));
            assertTrue(ex.getMessage().contains("还可尝试 " + (5 - i) + " 次"), ex.getMessage());
        }

        BusinessException fifth = assertThrows(BusinessException.class,
                () -> service.login(username, "wrong-5"));
        assertTrue(fifth.getMessage().contains("锁定 10 分钟"), fifth.getMessage());

        BusinessException locked = assertThrows(BusinessException.class,
                () -> service.login(username, "secret123"));
        assertTrue(locked.getMessage().startsWith("登录失败次数过多，请"), locked.getMessage());
        assertTrue(locked.getMessage().endsWith("分钟后再试"), locked.getMessage());
        assertFalse(dao.lastLoginUpdated, "锁定期间即使密码正确也不能登录");
    }

    @Test
    void loginUnknownAccountStillCountsAsFailure() throws Exception {
        String username = uniqueUsername();
        UserService service = new UserService(new StubDao().proxy());

        BusinessException ex = assertThrows(BusinessException.class,
                () -> service.login(username, "whatever"));

        assertTrue(ex.getMessage().contains("还可尝试 4 次"), ex.getMessage());
    }

    @Test
    void loginUpgradesLegacyCostHashAfterSuccessfulLogin() throws Exception {
        String username = uniqueUsername();
        StubDao dao = new StubDao();
        User account = user(7L, username, "placeholder", "ENABLED");
        account.setPassword(org.mindrot.jbcrypt.BCrypt.hashpw("secret123",
                org.mindrot.jbcrypt.BCrypt.gensalt(10)));
        dao.users.put(username, account);
        UserService service = new UserService(dao.proxy());

        User logged = service.login(username, "secret123");

        assertEquals(1, dao.updatePasswordCalls, "旧 cost=10 的 hash 登录成功后应重哈希");
        assertNotNull(dao.updatedPassword);
        assertEquals(PasswordUtil.cost(), PasswordUtil.costOf(dao.updatedPassword));
        assertTrue(PasswordUtil.check("secret123", dao.updatedPassword));
        assertEquals(dao.updatedPassword, logged.getPassword());

        // 第二次登录已是当前 cost，不再重复写库
        service.login(username, "secret123");
        assertEquals(1, dao.updatePasswordCalls);
    }

    @Test
    void loginRejectsDisabledAccount() throws Exception {
        String username = uniqueUsername();
        StubDao dao = new StubDao();
        dao.users.put(username, user(7L, username, "secret123", "DISABLED"));
        UserService service = new UserService(dao.proxy());

        BusinessException ex = assertThrows(BusinessException.class,
                () -> service.login(username, "secret123"));

        assertEquals("账号已被禁用，请联系管理员", ex.getMessage());
        assertFalse(dao.lastLoginUpdated);
    }

    @Test
    void loginValidatesUsernameAndPasswordPresence() {
        UserService service = new UserService(new StubDao().proxy());

        assertEquals("账号不能为空",
                assertThrows(BusinessException.class, () -> service.login(null, "secret123")).getMessage());
        assertEquals("账号不能为空",
                assertThrows(BusinessException.class, () -> service.login("   ", "secret123")).getMessage());
        assertEquals("密码不能为空",
                assertThrows(BusinessException.class, () -> service.login("someone", "")).getMessage());
        assertEquals("密码不能为空",
                assertThrows(BusinessException.class, () -> service.login("someone", null)).getMessage());
    }

    // ---------- 查重 ----------

    @Test
    void usernameExistsValidatesFormatAndChecksDao() throws Exception {
        String taken = uniqueUsername();
        StubDao dao = new StubDao();
        dao.users.put(taken, user(1L, taken, "secret123", "ENABLED"));
        UserService service = new UserService(dao.proxy());

        assertTrue(service.usernameExists(taken));
        assertFalse(service.usernameExists(uniqueUsername()));
        assertEquals("账号需为 3-20 位字母、数字或下划线",
                assertThrows(BusinessException.class, () -> service.usernameExists("a")).getMessage());
        assertEquals("账号不能为空",
                assertThrows(BusinessException.class, () -> service.usernameExists(" ")).getMessage());
    }

    // ---------- 注册 ----------

    @Test
    void registerCreatesEnabledUserWithHashedPassword() throws Exception {
        StubDao dao = new StubDao();
        UserService service = new UserService(dao.proxy());
        String username = uniqueUsername();

        User created = service.register(" " + username + " ", "secret123", " 小明 ", " A@B.COM ");

        assertSame(dao.inserted, created);
        assertEquals(username, created.getUsername());
        assertEquals("小明", created.getNickname());
        assertEquals("a@b.com", created.getEmail());
        assertEquals("USER", created.getRole());
        assertEquals("ENABLED", created.getStatus());
        assertEquals(Long.valueOf(99L), created.getUserId());
        assertNotEquals("secret123", created.getPassword(), "数据库不能存明文密码");
        assertTrue(PasswordUtil.check("secret123", created.getPassword()));
    }

    @Test
    void registerAllowsBlankEmail() throws Exception {
        StubDao dao = new StubDao();
        UserService service = new UserService(dao.proxy());

        User created = service.register(uniqueUsername(), "secret123", "昵称", "   ");

        assertNull(created.getEmail());
    }

    @Test
    void registerRejectsDuplicateUsernameAndEmail() throws Exception {
        String username = uniqueUsername();
        StubDao dao = new StubDao();
        dao.users.put(username, user(1L, username, "secret123", "ENABLED"));
        dao.emails.put("taken@example.com", user(2L, uniqueUsername(), "secret123", "ENABLED"));
        UserService service = new UserService(dao.proxy());

        BusinessException dupName = assertThrows(BusinessException.class,
                () -> service.register(username, "secret123", "昵称", null));
        assertEquals("该账号已被注册", dupName.getMessage());

        BusinessException dupMail = assertThrows(BusinessException.class,
                () -> service.register(uniqueUsername(), "secret123", "昵称", "taken@example.com"));
        assertEquals("该邮箱已被使用", dupMail.getMessage());

        assertNull(dao.inserted, "校验失败不应写入新用户");
    }

    @Test
    void registerValidatesInputFields() {
        UserService service = new UserService(new StubDao().proxy());

        assertEquals("账号需为 3-20 位字母、数字或下划线",
                assertThrows(BusinessException.class,
                        () -> service.register("ab", "secret123", "昵称", null)).getMessage());
        assertEquals("昵称不能为空",
                assertThrows(BusinessException.class,
                        () -> service.register(uniqueUsername(), "secret123", "  ", null)).getMessage());
        assertEquals("昵称不能超过 50 个字符",
                assertThrows(BusinessException.class,
                        () -> service.register(uniqueUsername(), "secret123", repeat('a', 51), null)).getMessage());
        assertEquals("密码长度需为 6-32 位",
                assertThrows(BusinessException.class,
                        () -> service.register(uniqueUsername(), "12345", "昵称", null)).getMessage());
        assertEquals("邮箱格式不正确",
                assertThrows(BusinessException.class,
                        () -> service.register(uniqueUsername(), "secret123", "昵称", "not-a-mail")).getMessage());
    }

    // ---------- 资料修改 ----------

    @Test
    void updateProfileKeepsOriginalAvatarWhenNull() throws Exception {
        long userId = 10L;
        User account = user(userId, uniqueUsername(), "secret123", "ENABLED");
        account.setAvatar("/static/uploads/space/avatar/old.png");
        StubDao dao = new StubDao();
        dao.ids.put(userId, account);
        UserService service = new UserService(dao.proxy());

        service.updateProfile(userId, " 新昵称 ", null);

        assertEquals(1, dao.updateProfileCalls);
        assertEquals("新昵称", dao.updatedNickname);
        assertEquals("/static/uploads/space/avatar/old.png", dao.updatedAvatar);

        service.updateProfile(userId, "再改", "/static/uploads/space/avatar/new.png");
        assertEquals("再改", dao.updatedNickname);
        assertEquals("/static/uploads/space/avatar/new.png", dao.updatedAvatar);
    }

    @Test
    void updateProfileRejectsMissingUserAndLongNickname() {
        StubDao dao = new StubDao();
        UserService service = new UserService(dao.proxy());

        assertEquals("昵称不能超过 20 个字符",
                assertThrows(BusinessException.class,
                        () -> service.updateProfile(1L, repeat('a', 21), null)).getMessage());
        assertEquals("昵称不能为空",
                assertThrows(BusinessException.class,
                        () -> service.updateProfile(1L, "  ", null)).getMessage());
        assertEquals("用户不存在",
                assertThrows(BusinessException.class,
                        () -> service.updateProfile(1L, "昵称", null)).getMessage());
        assertEquals(0, dao.updateProfileCalls, "校验失败不应调用更新");
    }

    private static String repeat(char c, int n) {
        char[] arr = new char[n];
        Arrays.fill(arr, c);
        return new String(arr);
    }
}
