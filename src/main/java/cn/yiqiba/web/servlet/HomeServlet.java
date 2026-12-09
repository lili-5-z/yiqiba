package cn.yiqiba.web.servlet;

import cn.yiqiba.entity.User;
import cn.yiqiba.service.ServiceFactory;
import cn.yiqiba.web.BaseServlet;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import java.io.IOException;

/** 首页聚合：推荐房间、最新笔记、目标与个人专注概览。 */
@WebServlet("/home")
public class HomeServlet extends BaseServlet {

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        User user = currentUser(req);
        long viewerId = user == null ? 0L : user.getUserId();
        req.setAttribute("rooms", ServiceFactory.room().listPublic(null, null, viewerId));
        req.setAttribute("latestPosts", ServiceFactory.post().previewList(3));
        req.setAttribute("goals", ServiceFactory.goal().listPublic(null, viewerId));
        if (user != null) {
            req.setAttribute("focusStats", ServiceFactory.focus().stats(user.getUserId()));
            req.setAttribute("activeFocus", ServiceFactory.focus().active(user.getUserId()));
            req.setAttribute("freshUser", ServiceFactory.user().findById(user.getUserId()));
            req.setAttribute("myRooms", ServiceFactory.room().listMy(user.getUserId()));
            req.setAttribute("myGoals", ServiceFactory.goal().listMy(user.getUserId()));
        }
        forward(req, resp, "home");
    }
}
