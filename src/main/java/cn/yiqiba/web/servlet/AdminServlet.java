package cn.yiqiba.web.servlet;

import cn.yiqiba.entity.User;
import cn.yiqiba.service.ServiceFactory;
import cn.yiqiba.util.BusinessException;
import cn.yiqiba.web.BaseServlet;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.util.ArrayList;
import java.util.List;
import java.util.Map;

/** 管理后台：仅管理员可访问，所有菜单均对应真实业务数据。 */
@WebServlet("/admin/*")
public class AdminServlet extends BaseServlet {

    private static final int PAGE_SIZE = 20;

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        String action = req.getPathInfo() == null ? "/dashboard" : req.getPathInfo();
        if ("/".equals(action)) {
            action = "/dashboard";
        }
        switch (action) {
            case "/dashboard":
                dashboard(req, resp);
                return;
            case "/analytics":
                analytics(req, resp);
                return;
            case "/content":
                req.setAttribute("posts", ServiceFactory.post().listPending());
                forward(req, resp, "admin-content");
                return;
            case "/reports":
                reports(req, resp);
                return;
            case "/notices":
                req.setAttribute("notices", ServiceFactory.message().announcements());
                forward(req, resp, "admin-notices");
                return;
            case "/sensitive":
                sensitive(req, resp);
                return;
            case "/rooms":
                rooms(req, resp);
                return;
            case "/users":
                users(req, resp);
                return;
            case "/feedback":
                req.setAttribute("feedbacks", ServiceFactory.message().allFeedbacks());
                forward(req, resp, "admin-feedback");
                return;
            case "/logs":
                req.setAttribute("logs", ServiceFactory.admin().logs(200));
                forward(req, resp, "admin-logs");
                return;
            case "/export":
                exportUsers(resp);
                return;
            case "/audit":
                redirect(req, resp, "/admin/content");
                return;
            default:
                resp.sendError(HttpServletResponse.SC_NOT_FOUND, "后台页面不存在");
        }
    }

    private void dashboard(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        req.setAttribute("stats", ServiceFactory.admin().dashboard());
        req.setAttribute("recentRooms", ServiceFactory.room().listAll());
        req.setAttribute("recentPosts", ServiceFactory.post().previewList(10));
        req.setAttribute("recentLogs", ServiceFactory.admin().logs(8));
        forward(req, resp, "admin-dashboard");
    }

    private void analytics(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        int days = intParam(req, "days", 7);
        req.setAttribute("analytics", ServiceFactory.admin().analytics(days));
        forward(req, resp, "admin-analytics");
    }

    private void reports(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        List<Map<String, Object>> all = ServiceFactory.report().listReports();
        String status = param(req, "status");
        List<Map<String, Object>> filtered = new ArrayList<>();
        for (Map<String, Object> report : all) {
            if (status == null || status.isEmpty() || status.equals(String.valueOf(report.get("status")))) {
                filtered.add(report);
            }
        }
        req.setAttribute("reports", filtered);
        req.setAttribute("filterStatus", status);
        forward(req, resp, "admin-reports");
    }

    private void sensitive(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        String level = param(req, "level");
        String keyword = param(req, "keyword");
        req.setAttribute("words", ServiceFactory.sensitive().list(level, keyword));
        req.setAttribute("stats", ServiceFactory.sensitive().stats());
        req.setAttribute("filterLevel", level);
        req.setAttribute("filterKeyword", keyword);
        forward(req, resp, "admin-sensitive");
    }

    private void rooms(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        String keyword = param(req, "keyword");
        String status = param(req, "status");
        List<Map<String, Object>> all = ServiceFactory.room().listAll();
        List<Map<String, Object>> filtered = new ArrayList<>();
        for (Map<String, Object> room : all) {
            boolean matchKeyword = keyword == null || keyword.isEmpty()
                    || String.valueOf(room.get("title")).contains(keyword)
                    || String.valueOf(room.get("owner_name")).contains(keyword);
            boolean matchStatus = status == null || status.isEmpty() || status.equals(String.valueOf(room.get("status")));
            if (matchKeyword && matchStatus) {
                filtered.add(room);
            }
        }
        req.setAttribute("rooms", filtered);
        req.setAttribute("filterKeyword", keyword);
        req.setAttribute("filterStatus", status);
        forward(req, resp, "admin-rooms");
    }

    private void users(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        String keyword = param(req, "keyword");
        String status = param(req, "status");
        int page = Math.max(1, intParam(req, "page", 1));
        long total = ServiceFactory.user().countAdmin(keyword, status);
        int pages = (int) Math.max(1, (total + PAGE_SIZE - 1) / PAGE_SIZE);
        page = Math.min(page, pages);
        int offset = (page - 1) * PAGE_SIZE;
        req.setAttribute("users", ServiceFactory.user().listAdmin(keyword, status, offset, PAGE_SIZE));
        req.setAttribute("filterKeyword", keyword);
        req.setAttribute("filterStatus", status);
        req.setAttribute("page", page);
        req.setAttribute("pages", pages);
        req.setAttribute("total", total);
        forward(req, resp, "admin-users");
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        String action = req.getPathInfo() == null ? "" : req.getPathInfo();
        User admin = currentUser(req);
        try {
            if (action.startsWith("/sensitive")) {
                if ("/sensitive/add".equals(action)) {
                    ServiceFactory.sensitive().add(param(req, "word"), param(req, "level"), param(req, "category"));
                    flash(req, "敏感词已添加");
                } else if ("/sensitive/delete".equals(action)) {
                    ServiceFactory.sensitive().delete(longParam(req, "id"));
                    flash(req, "敏感词已删除");
                } else if ("/sensitive/reload".equals(action)) {
                    ServiceFactory.sensitive().reload();
                    flash(req, "词库已重新加载");
                } else {
                    resp.sendError(HttpServletResponse.SC_NOT_FOUND);
                    return;
                }
                redirect(req, resp, "/admin/sensitive");
                return;
            }

            if ("/notice".equals(action) || "/notices/publish".equals(action)) {
                ServiceFactory.message().addAnnouncement(param(req, "content"), param(req, "link"));
                ServiceFactory.admin().log(admin.getUserId(), "PUBLISH_NOTICE", "NOTICE", null, param(req, "content"));
                flash(req, "公告已发布");
                redirect(req, resp, "/admin/notices");
                return;
            }
            if ("/notices/delete".equals(action)) {
                long id = longParam(req, "id");
                ServiceFactory.message().deleteAnnouncement(id);
                ServiceFactory.admin().log(admin.getUserId(), "DELETE_NOTICE", "NOTICE", id, "删除公告");
                flash(req, "公告已删除");
                redirect(req, resp, "/admin/notices");
                return;
            }
            if ("/feedback/handle".equals(action)) {
                long id = longParam(req, "id");
                ServiceFactory.message().handleFeedback(id, param(req, "reply"));
                ServiceFactory.admin().log(admin.getUserId(), "HANDLE_FEEDBACK", "FEEDBACK", id, "处理用户反馈");
                flash(req, "反馈已处理");
                redirect(req, resp, "/admin/feedback");
                return;
            }
            if ("/user/status".equals(action)) {
                long id = longParam(req, "id");
                boolean enabled = "ENABLED".equals(param(req, "status"));
                ServiceFactory.adminUser().setStatus(admin.getUserId(), id, enabled);
                flash(req, enabled ? "用户已启用" : "用户已禁用");
                redirect(req, resp, "/admin/users");
                return;
            }
            if ("/user/reset-password".equals(action)) {
                long id = longParam(req, "id");
                ServiceFactory.adminUser().resetPassword(admin.getUserId(), id);
                flash(req, "密码已重置为 123456");
                redirect(req, resp, "/admin/users");
                return;
            }
            if ("/user/delete".equals(action)) {
                long id = longParam(req, "id");
                ServiceFactory.adminUser().deleteAccount(admin.getUserId(), id);
                flash(req, "账号已删除，动态和评论已保留");
                redirect(req, resp, "/admin/users");
                return;
            }
            if ("/room/status".equals(action)) {
                long id = longParam(req, "id");
                String status = param(req, "status");
                ServiceFactory.room().adminSetStatus(id, status, param(req, "reason"));
                ServiceFactory.admin().log(admin.getUserId(), "ROOM_STATUS", "ROOM", id, "状态改为 " + status);
                flash(req, "房间状态已更新");
                redirect(req, resp, "/admin/rooms");
                return;
            }

            if ("/content/pass".equals(action) || "/content/reject".equals(action)
                    || "/audit/pass".equals(action) || "/audit/reject".equals(action)) {
                boolean pass = action.endsWith("/pass");
                long id = longParam(req, "id");
                ServiceFactory.post().audit(id, pass, param(req, "reason"));
                ServiceFactory.admin().log(admin.getUserId(), pass ? "APPROVE_POST" : "REJECT_POST", "POST", id, "审核动态");
                flash(req, pass ? "动态已通过" : "动态已驳回");
                redirect(req, resp, "/admin/content");
                return;
            }
            if ("/report/delete-comment".equals(action)) {
                long reportId = longParam(req, "id");
                long commentId = longParam(req, "commentId");
                long postId = longParam(req, "postId");
                ServiceFactory.post().deleteComment(postId, commentId, admin.getUserId(), true);
                ServiceFactory.report().handleReport(reportId, "RESOLVED");
                ServiceFactory.admin().log(admin.getUserId(), "DELETE_COMMENT", "COMMENT", commentId,
                        "举报 " + reportId + " 删除评论");
                flash(req, "评论已删除，举报已处理");
                redirect(req, resp, "/admin/reports");
                return;
            }
            if ("/report/handle".equals(action) || "/report/ban".equals(action)) {
                long id = longParam(req, "id");
                if ("/report/ban".equals(action)) {
                    long roomId = longParam(req, "roomId");
                    ServiceFactory.report().handleReport(id, "RESOLVED");
                    ServiceFactory.room().ban(roomId, param(req, "reason"));
                    ServiceFactory.admin().log(admin.getUserId(), "BAN_ROOM", "ROOM", roomId, "举报 " + id + " 封禁房间");
                    flash(req, "房间已封禁，举报已处理");
                } else {
                    String status = param(req, "status");
                    ServiceFactory.report().handleReport(id, status);
                    ServiceFactory.admin().log(admin.getUserId(), "HANDLE_REPORT", "REPORT", id, "举报状态 " + status);
                    flash(req, "举报已处理");
                }
                redirect(req, resp, "/admin/reports");
                return;
            }
            resp.sendError(HttpServletResponse.SC_NOT_FOUND, "后台操作不存在");
        } catch (BusinessException e) {
            flashError(req, e.getMessage());
            redirect(req, resp, "/admin/dashboard");
        }
    }

    private void exportUsers(HttpServletResponse resp) throws IOException {
        String csv = ServiceFactory.admin().exportUsersCsv();
        resp.setContentType("text/csv;charset=UTF-8");
        resp.setHeader("Content-Disposition", "attachment; filename=users.csv");
        resp.getWriter().write('\uFEFF');
        resp.getWriter().write(csv);
    }
}
