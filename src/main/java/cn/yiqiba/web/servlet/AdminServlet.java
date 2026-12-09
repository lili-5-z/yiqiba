package cn.yiqiba.web.servlet;

import cn.yiqiba.service.ServiceFactory;
import cn.yiqiba.util.BusinessException;
import cn.yiqiba.web.BaseServlet;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import java.io.IOException;

/** 后台：统计、审核、用户与导出。 */
@WebServlet("/admin/*")
public class AdminServlet extends BaseServlet {

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        String action = req.getPathInfo() == null ? "/dashboard" : req.getPathInfo();
        if ("/users".equals(action)) {
            req.setAttribute("users", ServiceFactory.user().listAll());
            forward(req, resp, "admin-users");
            return;
        }
        if ("/audit".equals(action)) {
            req.setAttribute("verifies", ServiceFactory.verify().listByStatus("PENDING"));
            req.setAttribute("pendingRooms", ServiceFactory.room().listPending());
            req.setAttribute("pendingPosts", ServiceFactory.post().listPending());
            req.setAttribute("reports", ServiceFactory.report().listReports());
            forward(req, resp, "admin-audit");
            return;
        }
        if ("/sensitive".equals(action)) {
            String level = param(req, "level");
            String keyword = param(req, "keyword");
            req.setAttribute("words", ServiceFactory.sensitive().list(level, keyword));
            req.setAttribute("stats", ServiceFactory.sensitive().stats());
            req.setAttribute("filterLevel", level);
            req.setAttribute("filterKeyword", keyword);
            forward(req, resp, "admin-sensitive");
            return;
        }
        if ("/export".equals(action)) {
            exportUsers(resp);
            return;
        }
        req.setAttribute("stats", ServiceFactory.admin().dashboard());
        req.setAttribute("recentRooms", ServiceFactory.room().listAll());
        req.setAttribute("recentPosts", ServiceFactory.post().previewList(10));
        req.setAttribute("feedbacks", ServiceFactory.message().allFeedbacks());
        forward(req, resp, "admin-dashboard");
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        String action = req.getPathInfo() == null ? "" : req.getPathInfo();

        if (action.startsWith("/sensitive")) {
            try {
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
                    throw new BusinessException("未知操作");
                }
            } catch (BusinessException e) {
                flashError(req, e.getMessage());
            }
            redirect(req, resp, "/admin/sensitive");
            return;
        }

        if ("/notice".equals(action)) {
            try {
                ServiceFactory.message().addAnnouncement(param(req, "content"), param(req, "link"));
                flash(req, "公告已发布");
            } catch (BusinessException e) {
                flashError(req, e.getMessage());
            }
            redirect(req, resp, "/admin/dashboard");
            return;
        }

        if ("/feedback/handle".equals(action)) {
            try {
                ServiceFactory.message().handleFeedback(longParam(req, "id"), param(req, "reply"));
                flash(req, "反馈已标记为已处理");
            } catch (BusinessException e) {
                flashError(req, e.getMessage());
            }
            redirect(req, resp, "/admin/dashboard");
            return;
        }

        try {
            if ("/audit/pass".equals(action) || "/audit/reject".equals(action)) {
                boolean pass = "/audit/pass".equals(action);
                String kind = param(req, "kind");
                long id = longParam(req, "id");
                String reason = param(req, "reason");
                if ("verify".equals(kind)) {
                    ServiceFactory.verify().audit(id, pass, reason);
                } else if ("room".equals(kind)) {
                    ServiceFactory.room().audit(id, pass, reason);
                } else if ("post".equals(kind)) {
                    ServiceFactory.post().audit(id, pass, reason);
                } else {
                    throw new BusinessException("审核类型不正确");
                }
                flash(req, pass ? "已通过审核" : "已驳回");
            } else if ("/report/ban".equals(action)) {
                ServiceFactory.report().handleReport(longParam(req, "id"), "RESOLVED");
                ServiceFactory.room().ban(longParam(req, "roomId"), param(req, "reason"));
                flash(req, "房间已封禁，举报已处理");
            } else if ("/report/handle".equals(action)) {
                ServiceFactory.report().handleReport(longParam(req, "id"), param(req, "status"));
                flash(req, "举报已处理");
            } else {
                throw new BusinessException("未知操作");
            }
        } catch (BusinessException e) {
            flashError(req, e.getMessage());
        }
        redirect(req, resp, "/admin/audit");
    }

    private void exportUsers(HttpServletResponse resp) throws IOException {
        String csv = ServiceFactory.admin().exportUsersCsv();
        resp.setContentType("text/csv;charset=UTF-8");
        resp.setHeader("Content-Disposition", "attachment; filename=users.csv");
        resp.getWriter().write('\uFEFF');
        resp.getWriter().write(csv);
    }
}
