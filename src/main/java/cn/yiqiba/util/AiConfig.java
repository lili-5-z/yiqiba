package cn.yiqiba.util;

import java.io.InputStream;
import java.util.Properties;

/**
 * 伴伴 AI 配置：优先系统属性，其次 classpath:ai.properties。
 * 真实 Key 存于本地 ai.properties（已被 .gitignore 忽略），不进仓库。
 */
public final class AiConfig {

    private static final Properties PROPS = new Properties();

    static {
        try (InputStream in = AiConfig.class.getClassLoader().getResourceAsStream("ai.properties")) {
            if (in != null) {
                PROPS.load(in);
            }
        } catch (Exception ignored) {
            // 配置缺失时走降级模式
        }
    }

    private AiConfig() {
    }

    private static String get(String key, String def) {
        String sys = System.getProperty("yiqiba.ai." + key);
        return sys != null && !sys.isEmpty() ? sys : PROPS.getProperty(key, def);
    }

    public static boolean enabled() {
        return Boolean.parseBoolean(get("ai.enabled", "true"));
    }

    public static String apiKey() {
        return get("ai.api.key", "");
    }

    public static String model() {
        return get("ai.api.model", "glm-4.7-flash");
    }

    public static String apiUrl() {
        return get("ai.api.url", "https://open.bigmodel.cn/api/paas/v4/chat/completions");
    }

    /** 主模型限流/不可用时的免费备用模型；留空则关闭自动切换。 */
    public static String fallbackModel() {
        String value = get("ai.api.fallback.model", "glm-4-flash-250414");
        return value == null ? "" : value.trim();
    }

    public static int connectTimeout() {
        return parseInt(get("ai.api.timeout.connect", "5000"), 5000);
    }

    public static int readTimeout() {
        return parseInt(get("ai.api.timeout.read", "40000"), 40000);
    }

    /** 是否已配置可用的 Key（仅返回布尔，绝不外泄 Key 本身）。 */
    public static boolean configured() {
        return enabled() && !apiKey().trim().isEmpty();
    }

    private static int parseInt(String value, int def) {
        try {
            return Integer.parseInt(value.trim());
        } catch (Exception e) {
            return def;
        }
    }
}
