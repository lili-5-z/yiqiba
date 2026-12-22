package cn.yiqiba.web.servlet;

import cn.yiqiba.util.JsonUtil;
import cn.yiqiba.web.BaseServlet;
import cn.yiqiba.web.listener.OnlineCounter;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import java.io.IOException;

/**
 * 全站在线人数接口：
 * GET  /online/count      只读查询当前在线人数
 * GET  /online/heartbeat  页面心跳（按标签页登记在线）
 * GET/POST /online/leave  页面关闭时上报离开
 */
@WebServlet({"/online/count", "/online/heartbeat", "/online/leave"})
public class OnlineServlet extends BaseServlet {

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        handle(req, resp);
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        handle(req, resp);
    }

    private void handle(HttpServletRequest req, HttpServletResponse resp) throws IOException {
        String path = req.getServletPath();
        if ("/online/count".equals(path)) {
            JsonUtil.ok(resp, "ok", OnlineCounter.refresh(req.getServletContext()));
            return;
        }
        if ("/online/heartbeat".equals(path)) {
            HttpSession session = req.getSession(true);
            int count = OnlineCounter.heartbeat(session.getId(), req.getParameter("tab"), req.getServletContext());
            JsonUtil.ok(resp, "ok", count);
            return;
        }
        if ("/online/leave".equals(path)) {
            HttpSession session = req.getSession(false);
            String sessionId = session == null ? null : session.getId();
            int count = OnlineCounter.leave(sessionId, req.getParameter("tab"), req.getServletContext());
            JsonUtil.ok(resp, "ok", count);
            return;
        }
        resp.sendError(HttpServletResponse.SC_NOT_FOUND);
    }
}
