package cn.yiqiba.util;

import com.alibaba.fastjson2.JSONObject;

import javax.servlet.http.HttpServletResponse;
import java.io.IOException;

/** JSON 响应工具，统一 {code,msg,data} 结构。 */
public final class JsonUtil {

    private JsonUtil() {
    }

    public static void ok(HttpServletResponse resp, String msg, Object data) throws IOException {
        write(resp, 0, msg, data);
    }

    public static void ok(HttpServletResponse resp, String msg) throws IOException {
        write(resp, 0, msg, null);
    }

    public static void fail(HttpServletResponse resp, String msg) throws IOException {
        write(resp, 1, msg, null);
    }

    public static void fail(HttpServletResponse resp, int code, String msg) throws IOException {
        write(resp, code, msg, null);
    }

    private static void write(HttpServletResponse resp, int code, String msg, Object data) throws IOException {
        resp.setContentType("application/json;charset=UTF-8");
        resp.setHeader("Cache-Control", "no-store");
        JSONObject json = new JSONObject();
        json.put("code", code);
        json.put("msg", msg);
        json.put("data", data);
        resp.getWriter().write(json.toJSONString());
    }
}
