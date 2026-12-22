package cn.yiqiba.util;

import org.mindrot.jbcrypt.BCrypt;

/**
 * 密码工具：BCrypt 加盐哈希，数据库中不保存明文。
 * 工作因子（cost）默认 8，可通过 -Dyiqiba.bcrypt.cost=N 覆盖（合理范围 4-14）；
 * 调低可显著减少登录校验的 CPU 耗时，旧 hash 会在登录成功后自动按当前 cost 重哈希。
 */
public final class PasswordUtil {

    /** 系统属性名：BCrypt 工作因子。 */
    public static final String COST_PROPERTY = "yiqiba.bcrypt.cost";
    /** 默认工作因子：cost=8 的单次校验约为 cost=10 的 1/4 耗时。 */
    public static final int DEFAULT_COST = 8;
    private static final int MIN_COST = 4;
    private static final int MAX_COST = 14;

    private PasswordUtil() {
    }

    /** 当前生效的 BCrypt cost：系统属性优先，非法值回退默认值。 */
    public static int cost() {
        String raw = System.getProperty(COST_PROPERTY);
        if (raw != null && !raw.trim().isEmpty()) {
            try {
                int value = Integer.parseInt(raw.trim());
                if (value >= MIN_COST) {
                    return Math.min(value, MAX_COST);
                }
            } catch (NumberFormatException ignored) {
                // 非法配置回退默认值
            }
        }
        return DEFAULT_COST;
    }

    public static String hash(String raw) {
        return BCrypt.hashpw(raw, BCrypt.gensalt(cost()));
    }

    /** 解析已有 BCrypt hash 的 cost；格式不合法返回 -1。 */
    public static int costOf(String hashed) {
        if (hashed == null) {
            return -1;
        }
        String[] parts = hashed.split("\\$");
        if (parts.length < 4 || parts[1].isEmpty() || parts[2].isEmpty()) {
            return -1;
        }
        try {
            int value = Integer.parseInt(parts[2]);
            return value > 0 ? value : -1;
        } catch (NumberFormatException e) {
            return -1;
        }
    }

    /** 已有 hash 的 cost 与当前配置不一致时，登录成功后应重哈希升级。 */
    public static boolean needsRehash(String hashed) {
        int current = costOf(hashed);
        return current > 0 && current != cost();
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
