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
 */
public final class JdbcUtils {

    private static final BasicDataSource DATA_SOURCE = new BasicDataSource();

    static {
        Properties props = new Properties();
        try (InputStream in = JdbcUtils.class.getClassLoader().getResourceAsStream("db.properties")) {
            if (in != null) {
                props.load(in);
            }
            DATA_SOURCE.setDriverClassName("com.mysql.cj.jdbc.Driver");
            DATA_SOURCE.setUrl(System.getProperty("yiqiba.jdbc.url",
                    props.getProperty("jdbc.url", "jdbc:mysql://localhost:3306/yiqiba?useUnicode=true&characterEncoding=utf8&serverTimezone=Asia/Shanghai&useSSL=false&allowPublicKeyRetrieval=true")));
            DATA_SOURCE.setUsername(System.getProperty("yiqiba.jdbc.username",
                    props.getProperty("jdbc.username", "root")));
            DATA_SOURCE.setPassword(System.getProperty("yiqiba.jdbc.password",
                    props.getProperty("jdbc.password", "")));
            DATA_SOURCE.setInitialSize(5);
            DATA_SOURCE.setMinIdle(5);
            DATA_SOURCE.setMaxIdle(10);
            DATA_SOURCE.setMaxTotal(20);
            DATA_SOURCE.setMaxWaitMillis(5000);
            DATA_SOURCE.setValidationQuery("SELECT 1");
            DATA_SOURCE.setTestOnBorrow(true);
            DATA_SOURCE.setTestWhileIdle(true);
            DATA_SOURCE.setTimeBetweenEvictionRunsMillis(60000);
        } catch (Exception e) {
            throw new ExceptionInInitializerError(e);
        }
    }

    private JdbcUtils() {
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
