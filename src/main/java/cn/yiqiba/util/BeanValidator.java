package cn.yiqiba.util;

import java.util.regex.Pattern;

/** 入参校验工具：前端校验只为体验，服务端必须再校验一次。 */
public final class BeanValidator {

    private static final Pattern USERNAME = Pattern.compile("^[A-Za-z0-9_]{3,20}$");

    private BeanValidator() {
    }

    public static String require(String value, String label) throws BusinessException {
        String v = value == null ? "" : value.trim();
        if (v.isEmpty()) {
            throw new BusinessException(label + "不能为空");
        }
        return v;
    }

    public static String length(String value, String label, int max) throws BusinessException {
        String v = require(value, label);
        if (v.length() > max) {
            throw new BusinessException(label + "不能超过 " + max + " 个字符");
        }
        return v;
    }

    public static String username(String value) throws BusinessException {
        String v = require(value, "账号");
        if (!USERNAME.matcher(v).matches()) {
            throw new BusinessException("账号需为 3-20 位字母、数字或下划线");
        }
        return v;
    }

    public static String password(String value) throws BusinessException {
        String v = value == null ? "" : value;
        if (v.length() < 6 || v.length() > 32) {
            throw new BusinessException("密码长度需为 6-32 位");
        }
        return v;
    }

    public static long toLong(String value, String label) throws BusinessException {
        try {
            return Long.parseLong(require(value, label));
        } catch (NumberFormatException e) {
            throw new BusinessException("参数格式不正确");
        }
    }

    public static long toLong(String value, String label, long defaultValue) throws BusinessException {
        String v = value == null ? "" : value.trim();
        if (v.isEmpty()) {
            return defaultValue;
        }
        return toLong(v, label);
    }

    public static int toInt(String value, String label, int defaultValue) throws BusinessException {
        String v = value == null ? "" : value.trim();
        if (v.isEmpty()) {
            return defaultValue;
        }
        try {
            return Integer.parseInt(v);
        } catch (NumberFormatException e) {
            throw new BusinessException("参数格式不正确");
        }
    }

    public static int range(String value, String label, int defaultValue, int min, int max) throws BusinessException {
        int v = toInt(value, label, defaultValue);
        if (v < min || v > max) {
            throw new BusinessException(label + "需在 " + min + "-" + max + " 之间");
        }
        return v;
    }
}
