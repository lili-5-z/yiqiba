package cn.yiqiba.web.servlet;

import cn.yiqiba.entity.User;
import cn.yiqiba.service.ServiceFactory;
import cn.yiqiba.util.BusinessException;
import cn.yiqiba.util.JsonUtil;
import cn.yiqiba.web.BaseServlet;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import java.io.IOException;
import java.util.HashMap;
import java.util.Map;

/** 登录、注册、退出、账号查重。 */
@WebServlet({"/login", "/register", "/logout", "/check-username"})
public class AuthServlet extends BaseServlet {

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        String path = req.getServletPath();
        if ("/check-username".equals(path)) {
            checkUsername(req, resp);
            return;
        }
        if ("/logout".equals(path)) {
            HttpSession session = req.getSession(false);
            if (session != null) {
                session.invalidate();
            }
            redirect(req, resp, "/home");
            return;
        }
        if ("/register".equals(path)) {
            req.setAttribute("mode", "register");
        }
        req.setAttribute("redirect", safeRedirect(req.getParameter("redirect")));
        forward(req, resp, "login");
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        String path = req.getServletPath();
        if ("/login".equals(path)) {
            doLogin(req, resp);
        } else if ("/register".equals(path)) {
            doRegister(req, resp);
        } else {
            redirect(req, resp, "/home");
        }
    }

    private void doLogin(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        String username = param(req, "username");
        String password = req.getParameter("password");
        String redirect = safeRedirect(req.getParameter("redirect"));
        try {
            User user = ServiceFactory.user().login(username, password);
            HttpSession old = req.getSession(false);
            if (old != null) {
                old.invalidate();
            }
            req.getSession(true).setAttribute("loginUser", user);
            redirect(req, resp, redirect == null ? "/home" : redirect);
        } catch (BusinessException e) {
            req.setAttribute("loginError", e.getMessage());
            req.setAttribute("username", username);
            req.setAttribute("redirect", redirect);
            forward(req, resp, "login");
        }
    }

    private void doRegister(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        String username = param(req, "username");
        String nickname = param(req, "nickname");
        String email = param(req, "email");
        String password = req.getParameter("password");
        String confirmPassword = req.getParameter("confirmPassword");
        if (password == null || !password.equals(confirmPassword)) {
            req.setAttribute("registerError", "两次输入的密码不一致");
            req.setAttribute("username", username);
            req.setAttribute("nickname", nickname);
            req.setAttribute("email", email);
            req.setAttribute("mode", "register");
            forward(req, resp, "login");
            return;
        }
        try {
            User user = ServiceFactory.user().register(username, password, nickname, email);
            req.getSession(true).setAttribute("loginUser", user);
            flash(req, "注册成功，欢迎来到一起吧");
            redirect(req, resp, "/home");
        } catch (BusinessException e) {
            req.setAttribute("registerError", e.getMessage());
            req.setAttribute("username", username);
            req.setAttribute("nickname", nickname);
            req.setAttribute("email", email);
            req.setAttribute("mode", "register");
            forward(req, resp, "login");
        }
    }

    /** 注册页实时查重：返回该账号是否可用。供首页 Ajax 防抖调用。 */
    private void checkUsername(HttpServletRequest req, HttpServletResponse resp) throws IOException {
        String username = param(req, "username");
        if (username == null || username.isEmpty()) {
            JsonUtil.fail(resp, 1, "请输入账号");
            return;
        }
        try {
            boolean taken = ServiceFactory.user().usernameExists(username);
            Map<String, Object> data = new HashMap<>();
            data.put("username", username);
            data.put("available", !taken);
            JsonUtil.ok(resp, taken ? "该账号已被注册" : "该账号可以使用", data);
        } catch (BusinessException e) {
            JsonUtil.fail(resp, 1, e.getMessage());
        }
    }

    private String safeRedirect(String value) {
        if (value == null || value.trim().isEmpty()) {
            return null;
        }
        String path = value.trim();
        if (!path.startsWith("/") || path.startsWith("//")) {
            return null;
        }
        return path;
    }
}
