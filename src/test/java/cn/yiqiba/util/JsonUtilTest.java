package cn.yiqiba.util;

import com.alibaba.fastjson2.JSON;
import com.alibaba.fastjson2.JSONObject;
import org.junit.jupiter.api.Test;

import javax.servlet.http.HttpServletResponse;
import java.io.PrintWriter;
import java.io.StringWriter;
import java.lang.reflect.InvocationHandler;
import java.lang.reflect.Method;
import java.lang.reflect.Proxy;
import java.util.HashMap;
import java.util.LinkedHashMap;
import java.util.Map;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertNull;

class JsonUtilTest {

    /** 不启动 Servlet 容器，用动态代理捕获响应写出内容。 */
    private static class CapturingResponse implements InvocationHandler {
        final StringWriter body = new StringWriter();
        final PrintWriter writer = new PrintWriter(body);
        final Map<String, String> headers = new HashMap<>();
        String contentType;

        HttpServletResponse proxy() {
            return (HttpServletResponse) Proxy.newProxyInstance(
                    HttpServletResponse.class.getClassLoader(),
                    new Class<?>[]{HttpServletResponse.class},
                    this);
        }

        @Override
        public Object invoke(Object proxy, Method method, Object[] args) {
            String name = method.getName();
            if ("getWriter".equals(name)) {
                return writer;
            }
            if ("setContentType".equals(name)) {
                contentType = (String) args[0];
                return null;
            }
            if ("setHeader".equals(name)) {
                headers.put((String) args[0], (String) args[1]);
                return null;
            }
            if ("toString".equals(name)) {
                return "CapturingResponse";
            }
            if ("hashCode".equals(name)) {
                return System.identityHashCode(proxy);
            }
            if ("equals".equals(name)) {
                return proxy == args[0];
            }
            if (method.getReturnType() == boolean.class) {
                return false;
            }
            if (method.getReturnType() == int.class) {
                return 0;
            }
            if (method.getReturnType() == long.class) {
                return 0L;
            }
            return null;
        }

        JSONObject json() {
            writer.flush();
            return JSON.parseObject(body.toString());
        }
    }

    @Test
    void okWritesUnifiedSuccessEnvelope() throws Exception {
        CapturingResponse resp = new CapturingResponse();

        JsonUtil.ok(resp.proxy(), "操作成功");

        JSONObject json = resp.json();
        assertEquals(0, json.getIntValue("code"));
        assertEquals("操作成功", json.getString("msg"));
        assertNull(json.get("data"));
        assertEquals("application/json;charset=UTF-8", resp.contentType);
        assertEquals("no-store", resp.headers.get("Cache-Control"));    }

    @Test
    void okCarriesDataPayload() throws Exception {
        CapturingResponse resp = new CapturingResponse();
        Map<String, Object> data = new LinkedHashMap<>();
        data.put("username", "alice");
        data.put("available", true);

        JsonUtil.ok(resp.proxy(), "可用", data);

        JSONObject json = resp.json();
        assertEquals(0, json.getIntValue("code"));
        assertEquals("alice", json.getJSONObject("data").getString("username"));
        assertEquals(true, json.getJSONObject("data").getBoolean("available"));
    }

    @Test
    void failWritesBusinessErrorCode() throws Exception {
        CapturingResponse resp = new CapturingResponse();

        JsonUtil.fail(resp.proxy(), "参数格式不正确");

        JSONObject json = resp.json();
        assertEquals(1, json.getIntValue("code"));
        assertEquals("参数格式不正确", json.getString("msg"));
        assertNull(json.get("data"));
    }

    @Test
    void failSupportsCustomCode() throws Exception {
        CapturingResponse resp = new CapturingResponse();

        JsonUtil.fail(resp.proxy(), 4010, "未登录");

        JSONObject json = resp.json();
        assertEquals(4010, json.getIntValue("code"));
        assertEquals("未登录", json.getString("msg"));
    }
}
