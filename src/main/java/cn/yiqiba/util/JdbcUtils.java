package cn.yiqiba.util;

import org.apache.commons.dbcp2.BasicDataSource;

import javax.sql.DataSource;
import java.io.InputStream;
import java.sql.Connection;
import java.sql.SQLException;
import java.util.Properties;

/**
 * DBCP2 连接池工具类。
 * 数据库连接参数优先读取系统属性，其次读取 classpath:db.properties。
 * 连接池参数同样支持系统属性（yiqiba.pool.*）或 db.properties 中的 jdbc.pool.* 覆盖。
 */
public final class JdbcUtils {

    /**
     * MySQL Connector/J 性能参数：URL 中缺失时自动追加（已有同名参数则以配置为准）。
     * 客户端预编译语句缓存 + 批量重写 + 连接/读取超时，减少重复解析 SQL 与无限等待。
     */
    private static final String[] PERF_PARAMS = {
            "cachePrepStmts=true",
            "prepStmtCacheSize=250",
            "prepStmtCacheSqlLimit=2048",
            "useServerPrepStmts=true",
            "rewriteBatchedStatements=true",
            "connectTimeout=3000",
            "socketTimeout=30000"
    };

    private static final BasicDataSource DATA_SOURCE = new BasicDataSource();

    static {
        Properties props = new Properties();
        try (InputStream in = JdbcUtils.class.getClassLoader().getResourceAsStream("db.properties")) {
            if (in != null) {
                props.load(in);
            }
            DATA_SOURCE.setDriverClassName("com.mysql.cj.jdbc.Driver");
            DATA_SOURCE.setUrl(tuneUrl(System.getProperty("yiqiba.jdbc.url",
                    props.getProperty("jdbc.url", "jdbc:mysql://localhost:3306/yiqiba?useUnicode=true&characterEncoding=utf8&serverTimezone=Asia/Shanghai&useSSL=false&allowPublicKeyRetrieval=true"))));
            DATA_SOURCE.setUsername(System.getProperty("yiqiba.jdbc.username",
                    props.getProperty("jdbc.username", "root")));
            DATA_SOURCE.setPassword(System.getProperty("yiqiba.jdbc.password",
                    props.getProperty("jdbc.password", "")));
            // 连接池调优：
            // 1) 池容量从 20 提到 60（maxIdle 25），覆盖 50~100 并发页面的瞬时多查询借还；
            // 2) testOnBorrow=false + testWhileIdle=true，避免每次借连接都执行 SELECT 1；
            // 3) maxWait 从 5s 降到 2s，池耗尽时快速失败；
            // 4) 单条查询 5 秒超时，防止异常慢 SQL 拖垮线程池。
            DATA_SOURCE.setInitialSize(intSetting(props, "jdbc.pool.initialSize", "yiqiba.pool.initialSize", 5));
            DATA_SOURCE.setMinIdle(intSetting(props, "jdbc.pool.minIdle", "yiqiba.pool.minIdle", 8));
            DATA_SOURCE.setMaxIdle(intSetting(props, "jdbc.pool.maxIdle", "yiqiba.pool.maxIdle", 25));
            DATA_SOURCE.setMaxTotal(intSetting(props, "jdbc.pool.maxTotal", "yiqiba.pool.maxTotal", 60));
            DATA_SOURCE.setMaxWaitMillis(longSetting(props, "jdbc.pool.maxWaitMillis", "yiqiba.pool.maxWaitMillis", 2000L));
            DATA_SOURCE.setValidationQuery("SELECT 1");
            DATA_SOURCE.setValidationQueryTimeout(1);
            DATA_SOURCE.setTestOnBorrow(false);
            DATA_SOURCE.setTestWhileIdle(true);
            DATA_SOURCE.setTimeBetweenEvictionRunsMillis(
                    longSetting(props, "jdbc.pool.evictionIntervalMillis", "yiqiba.pool.evictionIntervalMillis", 30000L));
            DATA_SOURCE.setMinEvictableIdleTimeMillis(
                    longSetting(props, "jdbc.pool.minEvictableIdleMillis", "yiqiba.pool.minEvictableIdleMillis", 300000L));
            DATA_SOURCE.setNumTestsPerEvictionRun(3);
            DATA_SOURCE.setDefaultQueryTimeout(
                    intSetting(props, "jdbc.pool.queryTimeoutSeconds", "yiqiba.pool.queryTimeoutSeconds", 5));
            DATA_SOURCE.setMaxConnLifetimeMillis(
                    longSetting(props, "jdbc.pool.maxConnLifetimeMillis", "yiqiba.pool.maxConnLifetimeMillis", 1800000L));
        } catch (Exception e) {
            throw new ExceptionInInitializerError(e);
        }
    }

    private JdbcUtils() {
    }

    /** 为已配置的 JDBC URL 补齐缺失的性能参数，兼容旧版本 db.properties。 */
    static String tuneUrl(String url) {
        if (url == null || !url.startsWith("jdbc:mysql://")) {
            return url;
        }
        StringBuilder sb = new StringBuilder(url);
        char separator = url.indexOf('?') >= 0 ? '&' : '?';
        for (String pair : PERF_PARAMS) {
            String key = pair.substring(0, pair.indexOf('='));
            if (!url.contains(key + "=")) {
                sb.append(separator).append(pair);
                separator = '&';
            }
        }
        return sb.toString();
    }

    private static int intSetting(Properties props, String propKey, String sysKey, int defaultValue) {
        return (int) longSetting(props, propKey, sysKey, defaultValue);
    }

    private static long longSetting(Properties props, String propKey, String sysKey, long defaultValue) {
        String raw = System.getProperty(sysKey);
        if (raw == null || raw.trim().isEmpty()) {
            raw = props.getProperty(propKey);
        }
        if (raw != null && !raw.trim().isEmpty()) {
            try {
                long value = Long.parseLong(raw.trim());
                if (value > 0) {
                    return value;
                }
            } catch (NumberFormatException ignored) {
                // 非法配置回退默认值
            }
        }
        return defaultValue;
    }

    public static DataSource getDataSource() {
        return DATA_SOURCE;
    }

    public static Connection getConnection() throws SQLException {
        return DATA_SOURCE.getConnection();
    }

    /** 安静关闭资源，避免连接泄漏。 */
    public static void close(AutoCloseable... resources) {
        for (AutoCloseable r : resources) {
            if (r != null) {
                try {
                    r.close();
                } catch (Exception ignored) {
                    // ignore
                }
            }
        }
    }
}
