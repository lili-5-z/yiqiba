package cn.yiqiba.util;

import org.junit.jupiter.api.Test;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertFalse;
import static org.junit.jupiter.api.Assertions.assertTrue;

class JdbcUtilsTest {

    @Test
    void tuneUrlAppendsMissingPerformanceParameters() {
        String tuned = JdbcUtils.tuneUrl(
                "jdbc:mysql://localhost:3306/yiqiba?useUnicode=true&characterEncoding=utf8&serverTimezone=Asia/Shanghai");

        assertTrue(tuned.startsWith("jdbc:mysql://localhost:3306/yiqiba?useUnicode=true&characterEncoding=utf8&serverTimezone=Asia/Shanghai"));
        assertTrue(tuned.contains("&cachePrepStmts=true"));
        assertTrue(tuned.contains("&prepStmtCacheSize=250"));
        assertTrue(tuned.contains("&useServerPrepStmts=true"));
        assertTrue(tuned.contains("&rewriteBatchedStatements=true"));
        assertTrue(tuned.contains("&connectTimeout=3000"));
        assertTrue(tuned.contains("&socketTimeout=30000"));
    }

    @Test
    void tuneUrlAddsQuestionMarkWhenNoQueryString() {
        String tuned = JdbcUtils.tuneUrl("jdbc:mysql://localhost:3306/yiqiba");

        assertTrue(tuned.startsWith("jdbc:mysql://localhost:3306/yiqiba?cachePrepStmts=true"));
    }

    @Test
    void tuneUrlKeepsUserProvidedValuesAndIsIdempotent() {
        String original = "jdbc:mysql://localhost:3306/yiqiba?useSSL=false&cachePrepStmts=false&socketTimeout=10000";
        String tuned = JdbcUtils.tuneUrl(original);

        assertTrue(tuned.contains("cachePrepStmts=false"), "用户显式配置优先");
        assertTrue(tuned.contains("socketTimeout=10000"), "用户显式配置优先");
        assertFalse(tuned.contains("cachePrepStmts=true"));
        assertEquals(tuned, JdbcUtils.tuneUrl(tuned), "重复调用不应无限追加参数");
    }

    @Test
    void tuneUrlIgnoresNullAndNonMysqlUrls() {
        assertEquals(null, JdbcUtils.tuneUrl(null));
        assertEquals("jdbc:h2:mem:test", JdbcUtils.tuneUrl("jdbc:h2:mem:test"));
    }
}
