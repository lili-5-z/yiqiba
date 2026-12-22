package cn.yiqiba.web.filter;

import cn.yiqiba.entity.User;
import cn.yiqiba.service.ServiceFactory;

import javax.servlet.Filter;
import javax.servlet.FilterChain;
import javax.servlet.FilterConfig;
import javax.servlet.ServletException;
import javax.servlet.ServletRequest;
import javax.servlet.ServletResponse;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import java.io.IOException;
import java.util.Arrays;
import java.util.HashSet;
import java.util.Set;

/** 登录与后台权限拦截。 */
public class AuthFilter implements Filter {

    private static final Set<String> WHITELIST = new HashSet<>(Arrays.asList(
            "/", "/index.jsp", "/home", "/login", "/register", "/logout", "/check-username",
            "/room/list", "/room/detail", "/room/book/list", "/room/queue/list",
            // 在线人数只读接口：未登录访客也能看到房间里有多少人；ping/leave 由 Servlet 自己判断登录态
            "/room/presence", "/room/presence/ping", "/room/presence/leave",
            "/online/count", "/online/heartbeat", "/online/leave",
            "/goal/list", "/goal/detail", "/discover", "/favicon.ico", "/error"
    ));

    @Override
    public void init(FilterConfig filterConfig) {
    }

    @Override
    public void doFilter(ServletRequest request, ServletResponse response, FilterChain chain)
            throws IOException, ServletException {
        HttpServletRequest req = (HttpServletRequest) request;
        HttpServletResponse resp = (HttpServletResponse) response;
        // 统一编码，避免 POST 中文参数（歌名/弹幕/昵称）乱码
        req.setCharacterEncoding("UTF-8");
        resp.setCharacterEncoding("UTF-8");
        String path = req.getRequestURI().substring(req.getContextPath().length());
        if (path.isEmpty()) {
            path = "/";
        }

        // 伴伴助手：访客也可使用；会话按 visitor_key 隔离，登录用户按 user_id 隔离，
        // 越权读取由 Servlet 层的 session 归属校验兜底。
        if (isStatic(path) || path.startsWith("/assistant/") || WHITELIST.contains(path)) {
            chain.doFilter(request, response);
            return;
        }

        // WebSocket 握手是普通 HTTP Upgrade，经过过滤器时若被重定向到登录页会直接连接失败。
        // 这里放行握手，登录态由端点自己在握手阶段（Configurator）校验。
        if (path.startsWith("/ws/")) {
            chain.doFilter(request, response);
            return;
        }

        HttpSession session = req.getSession(false);
        User user = session == null ? null : (User) session.getAttribute("loginUser");
        if (user == null) {
            if (isAjax(req)) {
                resp.setStatus(401);
                resp.setContentType("application/json;charset=UTF-8");
                resp.getWriter().write("{\"code\":401,\"msg\":\"请先登录\"}");
            } else {
                resp.sendRedirect(req.getContextPath() + "/login?redirect=" + encode(path));
            }
            return;
        }

        User fresh = ServiceFactory.user().findById(user.getUserId());
        if (fresh == null || !"ENABLED".equals(fresh.getStatus())) {
            if (session != null) {
                session.invalidate();
            }
            if (isAjax(req)) {
                resp.setStatus(401);
                resp.setContentType("application/json;charset=UTF-8");
                resp.getWriter().write("{\"code\":401,\"msg\":\"账号已停用，请重新登录\"}");
            } else {
                resp.sendRedirect(req.getContextPath() + "/login");
            }
            return;
        }
        user = fresh;
        session.setAttribute("loginUser", fresh);

        if (path.startsWith("/admin")) {
            boolean denied = !user.isStaff() || (user.isAuditor() && isAdminOnly(path));
            if (denied) {
                if (isAjax(req)) {
                    resp.setStatus(403);
                    resp.setContentType("application/json;charset=UTF-8");
                    resp.getWriter().write("{\"code\":403,\"msg\":\"没有权限\"}");
                } else {
                    resp.sendError(HttpServletResponse.SC_FORBIDDEN);
                }
                return;
            }
        }

        chain.doFilter(request, response);
    }

    private boolean isStatic(String path) {
        return path.startsWith("/static/");
    }

    /** 审核员不能访问的系统管理路径（用户、日志、敏感词、公告、反馈、导出）。 */
    private boolean isAdminOnly(String path) {
        String[] prefixes = {
                "/admin/users", "/admin/user/", "/admin/logs", "/admin/sensitive",
                "/admin/notices", "/admin/notice", "/admin/feedback", "/admin/export",
                "/admin/room/delete"
        };
        for (String prefix : prefixes) {
            if (path.startsWith(prefix)) {
                return true;
            }
        }
        return false;
    }

    private boolean isAjax(HttpServletRequest req) {
        String requestedWith = req.getHeader("X-Requested-With");
        String accept = req.getHeader("Accept");
        return "XMLHttpRequest".equals(requestedWith) || (accept != null && accept.contains("application/json"));
    }

    private String encode(String value) {
        try {
            return java.net.URLEncoder.encode(value, "UTF-8");
        } catch (Exception e) {
            return "";
        }
    }

    @Override
    public void destroy() {
    }
}
