package cn.yiqiba.util;

import org.junit.jupiter.api.AfterEach;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertFalse;
import static org.junit.jupiter.api.Assertions.assertNotEquals;
import static org.junit.jupiter.api.Assertions.assertTrue;

class PasswordUtilTest {

    private String previousCost;

    @BeforeEach
    void rememberCostProperty() {
        previousCost = System.getProperty(PasswordUtil.COST_PROPERTY);
        System.clearProperty(PasswordUtil.COST_PROPERTY);
    }

    @AfterEach
    void restoreCostProperty() {
        if (previousCost == null) {
            System.clearProperty(PasswordUtil.COST_PROPERTY);
        } else {
            System.setProperty(PasswordUtil.COST_PROPERTY, previousCost);
        }
    }

    @Test
    void hashUsesRandomSalt() {
        String first = PasswordUtil.hash("secret123");
        String second = PasswordUtil.hash("secret123");

        assertNotEquals(first, second, "同一明文两次哈希应因随机盐而不同");
        assertTrue(first.startsWith("$2a$08$"), "默认应使用 cost=8 的 BCrypt");
        assertFalse(first.contains("secret123"), "哈希结果不能包含明文");
    }

    @Test
    void costDefaultsToEightAndCanBeOverridden() {
        assertEquals(8, PasswordUtil.cost());
        assertEquals(8, PasswordUtil.costOf(PasswordUtil.hash("secret123")));

        System.setProperty(PasswordUtil.COST_PROPERTY, " 10 ");
        assertEquals(10, PasswordUtil.cost());
        assertTrue(PasswordUtil.hash("secret123").startsWith("$2a$10$"));

        System.setProperty(PasswordUtil.COST_PROPERTY, "9");
        assertEquals(9, PasswordUtil.cost());
    }

    @Test
    void invalidCostFallsBackToDefaultAndClampsTooHigh() {
        System.setProperty(PasswordUtil.COST_PROPERTY, "abc");
        assertEquals(8, PasswordUtil.cost());

        System.setProperty(PasswordUtil.COST_PROPERTY, "2");
        assertEquals(8, PasswordUtil.cost(), "低于最小值的配置应回退默认值");

        System.setProperty(PasswordUtil.COST_PROPERTY, "99");
        assertEquals(14, PasswordUtil.cost(), "过高配置应夹到上限，避免登录被拖死");
    }

    @Test
    void costOfHandlesInvalidHashes() {
        assertEquals(-1, PasswordUtil.costOf(null));
        assertEquals(-1, PasswordUtil.costOf(""));
        assertEquals(-1, PasswordUtil.costOf("plain-text"));
        assertEquals(-1, PasswordUtil.costOf("$2a$xx$abc"));
        assertEquals(10, PasswordUtil.costOf("$2a$10$abcdefghijklmnopqrstuv"));
    }

    @Test
    void needsRehashComparesHashCostWithCurrentConfiguration() {
        String legacy = org.mindrot.jbcrypt.BCrypt.hashpw("secret123", org.mindrot.jbcrypt.BCrypt.gensalt(10));
        String current = PasswordUtil.hash("secret123");

        assertTrue(PasswordUtil.needsRehash(legacy), "cost=10 的旧 hash 在默认 cost=8 下应触发重哈希");
        assertFalse(PasswordUtil.needsRehash(current));
        assertFalse(PasswordUtil.needsRehash("broken-hash"));
        assertFalse(PasswordUtil.needsRehash(null));

        System.setProperty(PasswordUtil.COST_PROPERTY, "10");
        assertTrue(PasswordUtil.needsRehash(current), "提高到 cost=10 时 cost=8 的 hash 也应升级");
        assertFalse(PasswordUtil.needsRehash(legacy));
    }

    @Test
    void checkAcceptsMatchingPassword() {
        String hashed = PasswordUtil.hash("secret123");

        assertTrue(PasswordUtil.check("secret123", hashed));
    }

    @Test
    void checkRejectsWrongPassword() {
        String hashed = PasswordUtil.hash("secret123");

        assertFalse(PasswordUtil.check("secret124", hashed));
        assertFalse(PasswordUtil.check("", hashed));
    }

    @Test
    void checkReturnsFalseOnNullOrBrokenHashInsteadOfThrowing() {
        String hashed = PasswordUtil.hash("secret123");

        assertFalse(PasswordUtil.check(null, hashed));
        assertFalse(PasswordUtil.check("secret123", null));
        assertFalse(PasswordUtil.check("secret123", "not-a-bcrypt-hash"));
        assertFalse(PasswordUtil.check("secret123", "$2a$10$broken"));
    }
}

