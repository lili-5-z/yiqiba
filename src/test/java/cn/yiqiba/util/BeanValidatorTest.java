package cn.yiqiba.util;

import org.junit.jupiter.api.Nested;
import org.junit.jupiter.api.Test;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertThrows;
import static org.junit.jupiter.api.Assertions.assertTrue;

class BeanValidatorTest {

    @Nested
    class RequireAndLength {

        @Test
        void requireTrimsAndReturnsValue() throws Exception {
            assertEquals("昵称", BeanValidator.require("  昵称 ", "昵称"));
        }

        @Test
        void requireRejectsBlankAndNull() {
            BusinessException blank = assertThrows(BusinessException.class,
                    () -> BeanValidator.require("   ", "账号"));
            assertEquals("账号不能为空", blank.getMessage());

            BusinessException nul = assertThrows(BusinessException.class,
                    () -> BeanValidator.require(null, "账号"));
            assertEquals("账号不能为空", nul.getMessage());
        }

        @Test
        void lengthAcceptsBoundaryAndRejectsTooLong() throws Exception {
            assertEquals("abcde", BeanValidator.length("abcde", "昵称", 5));

            BusinessException ex = assertThrows(BusinessException.class,
                    () -> BeanValidator.length("abcdef", "昵称", 5));
            assertEquals("昵称不能超过 5 个字符", ex.getMessage());
        }

        @Test
        void lengthRejectsEmptyBeforeLengthCheck() {
            BusinessException ex = assertThrows(BusinessException.class,
                    () -> BeanValidator.length("  ", "昵称", 5));
            assertEquals("昵称不能为空", ex.getMessage());
        }
    }

    @Nested
    class UsernameAndPassword {

        @Test
        void usernameAcceptsLettersDigitsUnderscoreAndBoundaries() throws Exception {
            assertEquals("abc", BeanValidator.username("abc"));
            assertEquals("user_123", BeanValidator.username(" user_123 "));
            assertEquals("a_123456789012345678", BeanValidator.username("a_123456789012345678"));
        }

        @Test
        void usernameRejectsInvalidFormat() {
            String[] invalid = {"ab", "a_1234567890123456789", "中文账号", "user name", "user-name", "user.name"};
            for (String value : invalid) {
                BusinessException ex = assertThrows(BusinessException.class,
                        () -> BeanValidator.username(value), "应拒绝: " + value);
                assertEquals("账号需为 3-20 位字母、数字或下划线", ex.getMessage());
            }
        }

        @Test
        void usernameRejectsNullOrBlank() {
            BusinessException ex = assertThrows(BusinessException.class,
                    () -> BeanValidator.username(null));
            assertEquals("账号不能为空", ex.getMessage());
        }

        @Test
        void passwordAcceptsSixToThirtyTwoChars() throws Exception {
            assertEquals("123456", BeanValidator.password("123456"));
            assertEquals("12345678901234567890123456789012", BeanValidator.password("12345678901234567890123456789012"));
        }

        @Test
        void passwordKeepsOriginalWhitespace() throws Exception {
            // 密码不做 trim，前后空格也是密码的一部分
            assertEquals("  abc  ", BeanValidator.password("  abc  "));
        }

        @Test
        void passwordRejectsOutOfRange() {
            BusinessException shortPwd = assertThrows(BusinessException.class,
                    () -> BeanValidator.password("12345"));
            assertEquals("密码长度需为 6-32 位", shortPwd.getMessage());

            BusinessException longPwd = assertThrows(BusinessException.class,
                    () -> BeanValidator.password("123456789012345678901234567890123"));
            assertEquals("密码长度需为 6-32 位", longPwd.getMessage());

            BusinessException nullPwd = assertThrows(BusinessException.class,
                    () -> BeanValidator.password(null));
            assertEquals("密码长度需为 6-32 位", nullPwd.getMessage());
        }
    }

    @Nested
    class NumberParsing {

        @Test
        void toLongParsesAndRejectsInvalid() throws Exception {
            assertEquals(42L, BeanValidator.toLong(" 42 ", "编号"));

            BusinessException ex = assertThrows(BusinessException.class,
                    () -> BeanValidator.toLong("abc", "编号"));
            assertEquals("参数格式不正确", ex.getMessage());

            BusinessException empty = assertThrows(BusinessException.class,
                    () -> BeanValidator.toLong(" ", "编号"));
            assertEquals("编号不能为空", empty.getMessage());
        }

        @Test
        void toLongWithDefaultUsesDefaultOnlyWhenBlank() throws Exception {
            assertEquals(7L, BeanValidator.toLong(null, "编号", 7L));
            assertEquals(7L, BeanValidator.toLong("  ", "编号", 7L));
            assertEquals(9L, BeanValidator.toLong("9", "编号", 7L));

            assertThrows(BusinessException.class, () -> BeanValidator.toLong("x", "编号", 7L));
        }

        @Test
        void toIntParsesAndRejectsInvalid() throws Exception {
            assertEquals(3, BeanValidator.toInt("3", "页码", 1));
            assertEquals(1, BeanValidator.toInt("", "页码", 1));
            assertEquals(1, BeanValidator.toInt(null, "页码", 1));

            BusinessException ex = assertThrows(BusinessException.class,
                    () -> BeanValidator.toInt("999999999999", "页码", 1));
            assertEquals("参数格式不正确", ex.getMessage());
        }

        @Test
        void rangeEnforcesInclusiveBounds() throws Exception {
            assertEquals(1, BeanValidator.range("1", "每页数量", 10, 1, 50));
            assertEquals(50, BeanValidator.range("50", "每页数量", 10, 1, 50));
            assertEquals(10, BeanValidator.range(null, "每页数量", 10, 1, 50));

            BusinessException low = assertThrows(BusinessException.class,
                    () -> BeanValidator.range("0", "每页数量", 10, 1, 50));
            assertEquals("每页数量需在 1-50 之间", low.getMessage());

            BusinessException high = assertThrows(BusinessException.class,
                    () -> BeanValidator.range("51", "每页数量", 10, 1, 50));
            assertEquals("每页数量需在 1-50 之间", high.getMessage());
        }

        @Test
        void toLongReturnsValueInLongRange() throws Exception {
            long big = 1234567890123L;
            assertTrue(BeanValidator.toLong(String.valueOf(big), "编号") == big);
        }
    }
}
