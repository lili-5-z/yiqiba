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
import java.io.IOException;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;

/** 共享目标：列表、详情、创建与加入。 */
@WebServlet("/goal/*")
public class GoalServlet extends BaseServlet {

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        String action = req.getPathInfo() == null ? "/list" : req.getPathInfo();
        User user = currentUser(req);
        long viewerId = user == null ? 0L : user.getUserId();
        try {
            if ("/detail".equals(action)) {
                long goalId = longParam(req, "id");
                Map<String, Object> goal = ServiceFactory.goal().detail(goalId, viewerId, user);
                req.setAttribute("goal", goal);
                req.setAttribute("members", ServiceFactory.goal().listMembers(goalId));
                req.setAttribute("board", ServiceFactory.goal().leaderboard(goalId));
                if (user != null) {
                    req.setAttribute("todayDone", ServiceFactory.goal().todayDone(goalId, viewerId));
                    req.setAttribute("myStreak", ServiceFactory.goal().myStreak(goalId, viewerId));
                }
                req.setAttribute("activeFocus", user == null ? null : ServiceFactory.focus().active(viewerId));
                forward(req, resp, "goal");
                return;
            }
            if ("/create".equals(action)) {
                forward(req, resp, "goal-create");
                return;
            }
            req.setAttribute("keyword", param(req, "keyword"));
            req.setAttribute("goals", ServiceFactory.goal().listPublic(param(req, "keyword"), viewerId));
            forward(req, resp, "goals");
        } catch (BusinessException e) {
            req.setAttribute("errorMessage", e.getMessage());
            resp.setStatus(404);
            forward(req, resp, "error");
        }
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        String action = req.getPathInfo() == null ? "" : req.getPathInfo();
        User user = currentUser(req);
        if ("/create".equals(action)) {
            try {
                long goalId = ServiceFactory.goal().create(user.getUserId(), param(req, "title"),
                        param(req, "description"), intParam(req, "maxMembers", 20),
                        param(req, "startDate"), param(req, "endDate"));
                flash(req, "目标创建成功，快去邀请伙伴一起坚持");
                redirect(req, resp, "/goal/detail?id=" + goalId);
            } catch (BusinessException e) {
                flashError(req, e.getMessage());
                redirect(req, resp, "/goal/create");
            }
            return;
        }
        try {
            long goalId = longParam(req, "goalId");
            if ("/join".equals(action)) {
                ServiceFactory.goal().join(goalId, user.getUserId());
                JsonUtil.ok(resp, "已加入目标");
            } else if ("/checkin".equals(action)) {
                int streak = ServiceFactory.goal().checkin(goalId, user.getUserId());
                Map<String, Object> data = new LinkedHashMap<>();
                data.put("streak", streak);
                JsonUtil.ok(resp, "打卡成功，已连续 " + streak + " 天", data);
            } else {
                JsonUtil.fail(resp, "未知操作");
            }
        } catch (BusinessException e) {
            JsonUtil.fail(resp, e.getMessage());
        }
    }
}
