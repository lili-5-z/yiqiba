package cn.yiqiba.util;

import org.mindrot.jbcrypt.BCrypt;

/** 密码工具：BCrypt 加盐哈希，数据库中不保存明文。 */
public final class PasswordUtil {

    private PasswordUtil() {
    }

    public static String hash(String raw) {
        return BCrypt.hashpw(raw, BCrypt.gensalt(10));
    }

    public static boolean check(String raw, String hashed) {
        if (raw == null || hashed == null) {
            return false;
        }
        try {
            return BCrypt.checkpw(raw, hashed);
        } catch (Exception e) {
            return false;
        }
    }
}
