package cn.yiqiba.util;

/** 业务异常：Service 层抛出，由 Servlet 统一转换为友好提示。 */
public class BusinessException extends Exception {

    public BusinessException(String message) {
        super(message);
    }

    public BusinessException(String message, Throwable cause) {
        super(message, cause);
    }
}
