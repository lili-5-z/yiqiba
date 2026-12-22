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
import java.util.LinkedHashMap;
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
        // 双保险：Filter 之外再做一次服务端角色校验
        User staff = currentUser(req);
        if (staff == null || !staff.isStaff()) {
            resp.sendError(HttpServletResponse.SC_FORBIDDEN);
            return;
        }
        if (staff.isAuditor() && isAdminOnlyAction(action)) {
            resp.sendError(HttpServletResponse.SC_FORBIDDEN);
            return;
        }
        switch (action) {
            case "/dashboard":
                dashboard(req, resp);
                return;
            case "/analytics":
                analytics(req, resp);
                return;
            case "/content":
                content(req, resp);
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

    private void content(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        String type = param(req, "type");
        if (type == null || !("ROOM".equals(type) || "POST".equals(type))) {
            type = "";
        }
        String status = param(req, "status");
        if (status == null) {
            status = "PENDING";
        } else if (!status.isEmpty() && !"PENDING".equals(status) && !"REVIEWED".equals(status)) {
            status = "";
        }

        List<Map<String, Object>> items = new ArrayList<>();
        int pendingCount = 0;
        for (Map<String, Object> room : ServiceFactory.room().listAll()) {
            String roomStatus = String.valueOf(room.get("status"));
            if ("PENDING".equals(roomStatus)) {
                pendingCount++;
            }
            if ((type.isEmpty() || "ROOM".equals(type)) && auditStatusMatches(roomStatus, status)) {
                Map<String, Object> item = new LinkedHashMap<>();
                item.put("content_type", "ROOM");
                item.put("content_id", room.get("room_id"));
                item.put("title", room.get("title"));
                item.put("summary", room.get("description"));
                item.put("author_name", room.get("owner_name"));
                item.put("status", roomStatus);
                item.put("create_time", room.get("create_time"));
                item.put("reject_reason", room.get("reject_reason"));
                item.put("detail_url", "/room/detail?id=" + room.get("room_id"));
                items.add(item);
            }
        }
        for (Map<String, Object> post : ServiceFactory.post().listForAudit()) {
            String postStatus = String.valueOf(post.get("status"));
            if ("PENDING".equals(postStatus)) {
                pendingCount++;
            }
            if ((type.isEmpty() || "POST".equals(type)) && auditStatusMatches(postStatus, status)) {
                Map<String, Object> item = new LinkedHashMap<>();
                item.put("content_type", "POST");
                item.put("content_id", post.get("post_id"));
                item.put("title", post.get("title"));
                item.put("summary", post.get("content_text"));
                item.put("author_name", post.get("author_name"));
                item.put("status", postStatus);
                item.put("create_time", post.get("create_time"));
                item.put("reject_reason", post.get("reject_reason"));
                item.put("detail_url", "/discover?action=detail&id=" + post.get("post_id"));
                items.add(item);
            }
        }
        req.setAttribute("items", items);
        req.setAttribute("pendingCount", pendingCount);
        req.setAttribute("filterType", type);
        req.setAttribute("filterStatus", status);
        forward(req, resp, "admin-content");
    }

    private boolean auditStatusMatches(String actual, String filter) {
        return filter.isEmpty() || "PENDING".equals(filter) && "PENDING".equals(actual)
                || "REVIEWED".equals(filter) && !"PENDING".equals(actual);
    }

    private void reports(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        List<Map<String, Object>> all = ServiceFactory.report().listReports();
        String status = param(req, "status");
        String targetType = param(req, "type");
        List<Map<String, Object>> filtered = new ArrayList<>();
        for (Map<String, Object> report : all) {
            boolean statusMatch = status == null || status.isEmpty()
                    || status.equals(String.valueOf(report.get("status")));
            boolean typeMatch = targetType == null || targetType.isEmpty()
                    || targetType.equals(String.valueOf(report.get("target_type")));
            if (statusMatch && typeMatch) {
                filtered.add(report);
            }
        }
        req.setAttribute("reports", filtered);
        req.setAttribute("reportStats", ServiceFactory.report().stats());
        req.setAttribute("filterStatus", status);
        req.setAttribute("filterType", targetType);
        forward(req, resp, "admin-reports");
    }

    private void sensitive(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        String level = param(req, "level");
        String keyword = param(req, "keyword");
        String edit = param(req, "edit");
        if (edit != null && !edit.isEmpty()) {
            try {
                req.setAttribute("editWord", ServiceFactory.sensitive().find(Long.parseLong(edit)));
            } catch (NumberFormatException ignored) {
                // 非法编辑参数按新增词条处理
            }
        }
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
        String role = param(req, "role");
        String status = param(req, "status");
        int page = Math.max(1, intParam(req, "page", 1));
        long total = ServiceFactory.user().countAdmin(keyword, role, status);
        int pages = (int) Math.max(1, (total + PAGE_SIZE - 1) / PAGE_SIZE);
        page = Math.min(page, pages);
        int offset = (page - 1) * PAGE_SIZE;
        req.setAttribute("users", ServiceFactory.user().listAdmin(keyword, role, status, offset, PAGE_SIZE));
        req.setAttribute("filterKeyword", keyword);
        req.setAttribute("filterRole", role);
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
        if (admin == null || !admin.isStaff()
                || (admin.isAuditor() && isAdminOnlyAction(action))) {
            resp.sendError(HttpServletResponse.SC_FORBIDDEN);
            return;
        }
        try {
            if (action.startsWith("/sensitive")) {
                if ("/sensitive/add".equals(action)) {
                    ServiceFactory.sensitive().add(param(req, "word"), param(req, "level"), param(req, "category"));
                    flash(req, "敏感词已添加，词库已自动更新");
                } else if ("/sensitive/update".equals(action)) {
                    ServiceFactory.sensitive().update(longParam(req, "id"), param(req, "word"), param(req, "level"), param(req, "category"));
                    flash(req, "敏感词已保存，词库已自动更新");
                } else if ("/sensitive/delete".equals(action)) {
                    ServiceFactory.sensitive().delete(longParam(req, "id"));
                    flash(req, "敏感词已删除，词库已自动更新");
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
                ServiceFactory.message().addAnnouncement(param(req, "title"), param(req, "content"), param(req, "level"));
                ServiceFactory.admin().log(admin.getUserId(), "PUBLISH_NOTICE", "NOTICE", null, param(req, "title"));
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
            if ("/user/role".equals(action)) {
                long id = longParam(req, "id");
                ServiceFactory.adminUser().setRole(admin.getUserId(), id, param(req, "role"));
                flash(req, "用户角色已更新");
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
            if ("/room/audit".equals(action)) {
                long id = longParam(req, "id");
                boolean pass = "1".equals(param(req, "pass"));
                ServiceFactory.room().audit(id, pass, param(req, "reason"));
                ServiceFactory.admin().log(admin.getUserId(), pass ? "APPROVE_ROOM" : "REJECT_ROOM",
                        "ROOM", id, pass ? "审核通过房间" : "驳回房间");
                flash(req, pass ? "房间已通过审核" : "房间已驳回");
                if ("content".equals(param(req, "from"))) {
                    redirect(req, resp, "/admin/content");
                } else {
                    redirect(req, resp, "/admin/rooms?status=PENDING");
                }
                return;
            }
            if ("/room/status".equals(action)) {
                long id = longParam(req, "id");
                String status = param(req, "status");
                ServiceFactory.room().adminSetStatus(id, status, param(req, "reason"), param(req, "banUntil"),
                        "1".equals(param(req, "permanent")));
                ServiceFactory.admin().log(admin.getUserId(), "ROOM_STATUS", "ROOM", id, "状态改为 " + status);
                flash(req, "房间状态已更新");
                redirect(req, resp, "/admin/rooms");
                return;
            }
            if ("/room/delete".equals(action)) {
                long id = longParam(req, "id");
                String reason = param(req, "reason");
                ServiceFactory.room().deleteRoom(id);
                ServiceFactory.admin().log(admin.getUserId(), "DELETE_ROOM", "ROOM", id,
                        "删除房间" + (reason == null || reason.isEmpty() ? "" : "：" + reason));
                flash(req, "房间已删除，关联数据已一并清理");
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
            if ("/report/handle".equals(action)) {
                long id = longParam(req, "id");
                String status = param(req, "status");
                String note = param(req, "note");
                ServiceFactory.report().process(admin.getUserId(), id, status, note);
                ServiceFactory.admin().log(admin.getUserId(), "HANDLE_REPORT", "REPORT", id,
                        "举报状态 " + status + (note == null || note.trim().isEmpty() ? "" : "；意见：" + note));
                flash(req, "举报处理结果已提交");
                redirect(req, resp, "/admin/reports");
                return;
            }
            if ("/report/ban".equals(action)) {
                long id = longParam(req, "id");
                long roomId = longParam(req, "roomId");
                ServiceFactory.report().handleReport(id, "RESOLVED");
                ServiceFactory.room().ban(roomId, param(req, "reason"), null, true);
                ServiceFactory.admin().log(admin.getUserId(), "BAN_ROOM", "ROOM", roomId, "举报 " + id + " 封禁房间");
                flash(req, "房间已封禁，举报已处理");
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

    /** 审核员无权访问的系统管理动作。 */
    private boolean isAdminOnlyAction(String action) {
        return action.startsWith("/users") || action.startsWith("/user/")
                || action.startsWith("/logs") || action.startsWith("/sensitive")
                || action.startsWith("/notices") || action.startsWith("/notice")
                || action.startsWith("/feedback") || action.startsWith("/export")
                || "/room/delete".equals(action);
    }
}
