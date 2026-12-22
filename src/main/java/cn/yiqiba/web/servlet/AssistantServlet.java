package cn.yiqiba.web.servlet;

import cn.yiqiba.entity.User;
import cn.yiqiba.service.ServiceFactory;
import cn.yiqiba.util.JsonUtil;
import cn.yiqiba.web.BaseServlet;
import com.alibaba.fastjson2.JSON;
import com.alibaba.fastjson2.JSONObject;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.Cookie;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import java.io.BufferedReader;
import java.io.IOException;
import java.sql.SQLException;
import java.util.UUID;

/**
 * 伴伴 AI 助手接口。
 * 所有接口对访客开放，会话隔离由 user_id 或 visitor_key 保证。
 */
@WebServlet("/assistant/*")
public class AssistantServlet extends BaseServlet {

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        String action = req.getPathInfo() == null ? "" : req.getPathInfo();
        String visitorKey = visitorKey(req, resp);
        long userId = userId(req);
        try {
            if ("/sessions".equals(action)) {
                JsonUtil.ok(resp, "ok", ServiceFactory.assistant().sessions(userId, visitorKey));
                return;
            }
            if ("/messages".equals(action)) {
                long sessionId = parseLong(req.getParameter("id"));
                Object detail = ServiceFactory.assistant().sessionDetail(sessionId, userId, visitorKey);
                if (detail == null) {
                    JsonUtil.fail(resp, 403, "无权查看该对话");
                } else {
                    JsonUtil.ok(resp, "ok", detail);
                }
                return;
            }
            JsonUtil.fail(resp, 404, "未知接口");
        } catch (SQLException e) {
            e.printStackTrace();
            JsonUtil.fail(resp, "服务暂不可用，请稍后再试");
        }
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        String action = req.getPathInfo() == null ? "" : req.getPathInfo();
        String visitorKey = visitorKey(req, resp);
        long userId = userId(req);
        JSONObject body = body(req);
        try {
            if ("/chat".equals(action)) {
                String message = body == null ? null : body.getString("message");
                long sessionId = body == null ? 0L : parseLong(String.valueOf(body.get("sessionId")));
                JsonUtil.ok(resp, "ok", ServiceFactory.assistant().chat(userId, visitorKey, sessionId, message));
                return;
            }
            if ("/new".equals(action)) {
                JsonUtil.ok(resp, "ok", ServiceFactory.assistant().createSession(userId, visitorKey));
                return;
            }
            if ("/delete".equals(action)) {
                long sessionId = body == null ? 0L : parseLong(String.valueOf(body.get("sessionId")));
                boolean removed = ServiceFactory.assistant().deleteSession(sessionId, userId, visitorKey);
                if (removed) {
                    JsonUtil.ok(resp, "已删除");
                } else {
                    JsonUtil.fail(resp, 403, "无权删除该对话");
                }
                return;
            }
            JsonUtil.fail(resp, 404, "未知接口");
        } catch (IllegalArgumentException e) {
            JsonUtil.fail(resp, e.getMessage());
        } catch (SQLException e) {
            e.printStackTrace();
            JsonUtil.fail(resp, "服务暂不可用，请稍后再试");
        }
    }

    private long userId(HttpServletRequest req) {
        User user = currentUser(req);
        return user == null ? 0L : user.getUserId();
    }

    /** 访客用 cookie 标识隔离会话；仅接受 32-64 位字母数字，避免注入。 */
    private String visitorKey(HttpServletRequest req, HttpServletResponse resp) {
        Cookie[] cookies = req.getCookies();
        if (cookies != null) {
            for (Cookie cookie : cookies) {
                if ("bb_vk".equals(cookie.getName())) {
                    String value = cookie.getValue();
                    if (value != null && value.matches("[A-Za-z0-9]{16,64}")) {
                        return value;
                    }
                }
            }
        }
        String key = UUID.randomUUID().toString().replace("-", "");
        Cookie cookie = new Cookie("bb_vk", key);
        cookie.setPath("/");
        cookie.setMaxAge(60 * 60 * 24 * 365);
        cookie.setHttpOnly(true);
        resp.addCookie(cookie);
        return key;
    }

    private JSONObject body(HttpServletRequest req) throws IOException {
        StringBuilder sb = new StringBuilder();
        try (BufferedReader reader = req.getReader()) {
            String line;
            while ((line = reader.readLine()) != null) {
                sb.append(line);
            }
        }
        if (sb.length() == 0) {
            return null;
        }
        try {
            return JSON.parseObject(sb.toString());
        } catch (Exception e) {
            return null;
        }
    }

    private long parseLong(String value) {
        if (value == null) return 0L;
        try {
            return Long.parseLong(value.trim());
        } catch (Exception e) {
            return 0L;
        }
    }
}
