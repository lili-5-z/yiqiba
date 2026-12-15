package cn.yiqiba.web.servlet;

import cn.yiqiba.entity.User;
import cn.yiqiba.service.ServiceFactory;
import cn.yiqiba.util.BusinessException;
import cn.yiqiba.util.JsonUtil;
import cn.yiqiba.util.SpaceUploads;
import cn.yiqiba.web.BaseServlet;

import javax.servlet.ServletException;
import javax.servlet.annotation.MultipartConfig;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.Part;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.time.LocalDate;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;

/** 共享目标：列表、详情、创建与加入。 */
@WebServlet("/goal/*")
@MultipartConfig(maxFileSize = 5L * 1024 * 1024, maxRequestSize = 8L * 1024 * 1024)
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
                // 每日闭环：当月热力图（默认今天所在月，?date= 可切换月份）
                Map<String, Object> heat = ServiceFactory.goal()
                        .heatmap(goalId, viewerId, parseDayOrDefault(param(req, "date")));
                req.setAttribute("heatmap", heat.get("cells"));
                req.setAttribute("heatLabel", heat.get("label"));
                req.setAttribute("heatPrev", heat.get("prev"));
                req.setAttribute("heatNext", heat.get("next"));
                req.setAttribute("heatFirstWeekday", heat.get("firstWeekday"));
                req.setAttribute("todayStr", LocalDate.now().toString());
                req.setAttribute("nudges", ServiceFactory.goal().recentNudges(goalId, 12));
                req.setAttribute("nudgeMuted", user != null
                        && ServiceFactory.goal().isNudgeMuted(goalId, viewerId));
                forward(req, resp, "goal");
                return;
            }
            if ("/day".equals(action)) {
                try {
                    long goalId = longParam(req, "id");
                    JsonUtil.ok(resp, "ok", ServiceFactory.goal()
                            .dayDetail(goalId, viewerId, param(req, "date")));
                } catch (BusinessException e) {
                    JsonUtil.fail(resp, e.getMessage());
                }
                return;
            }
            if ("/create".equals(action)) {
                forward(req, resp, "goal-create");
                return;
            }
            String keyword = param(req, "keyword");
            String filter = param(req, "filter");
            if (filter == null || !"mine".equals(filter)) { filter = "all"; }
            req.setAttribute("keyword", keyword);
            req.setAttribute("filter", filter);
            if ("mine".equals(filter) && user != null) {
                req.setAttribute("goals", ServiceFactory.goal().listMy(keyword, viewerId));
            } else {
                req.setAttribute("goals", ServiceFactory.goal().listPublic(keyword, viewerId));
            }
            // 顶部轮播区数据
            req.setAttribute("myLongGoal", ServiceFactory.goal().myLongGoal(viewerId));
            req.setAttribute("hotGoal", ServiceFactory.goal().dailyHotGoal(keyword, viewerId));
            req.setAttribute("dailyStory", ServiceFactory.goal().dailyStory());
            req.setAttribute("myTodos", ServiceFactory.goal().myTodos(viewerId));
            req.setAttribute("todayStr", LocalDate.now().toString());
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
        if ("/long-goal/save".equals(action)) {
            if (user == null) {
                JsonUtil.fail(resp, "请先登录");
                return;
            }
            try {
                String imageUrl = null;
                Part part = req.getPart("image");
                if (part != null && part.getSize() > 0) {
                    imageUrl = SpaceUploads.saveImage(part, req);
                }
                ServiceFactory.goal().saveLongGoal(user.getUserId(), param(req, "title"),
                        param(req, "content"), imageUrl);
                JsonUtil.ok(resp, "长期目标已保存");
            } catch (BusinessException e) {
                JsonUtil.fail(resp, e.getMessage());
            } catch (Exception e) {
                JsonUtil.fail(resp, "图片保存失败");
            }
            return;
        }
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
            if ("/todo/add".equals(action)) {
                ServiceFactory.goal().addTodo(goalId, user.getUserId(),
                        param(req, "date"), param(req, "content"));
                JsonUtil.ok(resp, "待办已添加");
            } else if ("/todo/toggle".equals(action)) {
                ServiceFactory.goal().toggleTodo(goalId, user.getUserId(), param(req, "date"),
                        longParam(req, "todoId"), "1".equals(param(req, "done")));
                JsonUtil.ok(resp, "待办状态已更新");
            } else if ("/summary".equals(action)) {
                ServiceFactory.goal().saveSummary(goalId, user.getUserId(),
                        param(req, "date"), param(req, "summary"));
                JsonUtil.ok(resp, "晚间总结已保存");
            } else if ("/nudge".equals(action)) {
                ServiceFactory.goal().sendNudge(goalId, user.getUserId(), longParam(req, "toId"),
                        param(req, "sticker"), param(req, "content"));
                JsonUtil.ok(resp, "提醒已送达");
            } else if ("/nudge/mute".equals(action)) {
                ServiceFactory.goal().setNudgeMuted(goalId, user.getUserId(), "1".equals(param(req, "muted")));
                JsonUtil.ok(resp, "设置已保存");
            } else if ("/join".equals(action)) {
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

    /** 解析热力图月份参数（yyyy-MM-dd 或任意该月日期），非法则回退到今天。 */
    private LocalDate parseDayOrDefault(String value) {
        if (value == null || value.trim().isEmpty()) {
            return LocalDate.now();
        }
        try {
            return LocalDate.parse(value.trim());
        } catch (Exception e) {
            return LocalDate.now();
        }
    }
}
