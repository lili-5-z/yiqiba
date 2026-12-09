package cn.yiqiba.web.servlet;

import cn.yiqiba.entity.User;
import cn.yiqiba.service.ServiceFactory;
import cn.yiqiba.util.BusinessException;
import cn.yiqiba.util.JsonUtil;
import cn.yiqiba.web.BaseServlet;

import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.util.LinkedHashMap;
import java.util.Map;

/** 目标打卡入口，遵守「每日一次」约束。 */
@WebServlet("/checkin/*")
public class CheckinServlet extends BaseServlet {

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws IOException {
        User user = currentUser(req);
        try {
            long goalId = longParam(req, "goalId");
            int streak = ServiceFactory.goal().checkin(goalId, user.getUserId());
            Map<String, Object> data = new LinkedHashMap<>();
            data.put("streak", streak);
            JsonUtil.ok(resp, "打卡成功，已连续 " + streak + " 天", data);
        } catch (BusinessException e) {
            JsonUtil.fail(resp, e.getMessage());
        }
    }
}
