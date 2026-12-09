package cn.yiqiba.web.servlet;

import cn.yiqiba.entity.FocusRecord;
import cn.yiqiba.entity.User;
import cn.yiqiba.service.FocusService;
import cn.yiqiba.service.ServiceFactory;
import cn.yiqiba.util.BusinessException;
import cn.yiqiba.util.JsonUtil;
import cn.yiqiba.web.BaseServlet;

import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.text.SimpleDateFormat;
import java.util.LinkedHashMap;
import java.util.Map;

/** 专注计时：开始、结束与状态查询。 */
@WebServlet("/focus/*")
public class FocusServlet extends BaseServlet {

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws IOException {
        User user = currentUser(req);
        FocusRecord active = ServiceFactory.focus().active(user.getUserId());
        Map<String, Object> data = new LinkedHashMap<>();
        data.put("active", active != null);
        if (active != null) {
            data.put("focusId", active.getFocusId());
            data.put("roomId", active.getRoomId());
            data.put("planMinutes", active.getPlanMinutes() == null ? 25 : active.getPlanMinutes());
            data.put("startTime", new SimpleDateFormat("yyyy-MM-dd HH:mm:ss").format(active.getStartTime()));
            data.put("elapsedMillis", System.currentTimeMillis() - active.getStartTime().getTime());
        }
        JsonUtil.ok(resp, "ok", data);
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws IOException {
        String action = req.getPathInfo() == null ? "" : req.getPathInfo();
        User user = currentUser(req);
        try {
            if ("/start".equals(action)) {
                int planMinutes = intParam(req, "minutes", FocusService.DEFAULT_PLAN_MINUTES);
                FocusRecord record = ServiceFactory.focus().start(user.getUserId(), longParam(req, "roomId"), planMinutes);
                Map<String, Object> data = new LinkedHashMap<>();
                data.put("focusId", record.getFocusId());
                data.put("planMinutes", record.getPlanMinutes());
                data.put("startTime", new SimpleDateFormat("yyyy-MM-dd HH:mm:ss").format(record.getStartTime()));
                JsonUtil.ok(resp, "开始专注，加油", data);
            } else if ("/end".equals(action)) {
                int minutes = ServiceFactory.focus().end(user.getUserId());
                Map<String, Object> data = new LinkedHashMap<>();
                data.put("minutes", minutes);
                JsonUtil.ok(resp, "本次专注 " + minutes + " 分钟，辛苦了", data);
            } else {
                JsonUtil.fail(resp, "未知操作");
            }
        } catch (BusinessException e) {
            JsonUtil.fail(resp, e.getMessage());
        }
    }
}
