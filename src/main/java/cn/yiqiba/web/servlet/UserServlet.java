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

/** 实名认证与个人中心。 */
@WebServlet({"/verify", "/profile"})
public class UserServlet extends BaseServlet {

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        User sessionUser = currentUser(req);
        User user = ServiceFactory.user().findById(sessionUser.getUserId());
        if ("/verify".equals(req.getServletPath())) {
            req.setAttribute("latestVerify", ServiceFactory.verify().latest(user.getUserId()));
            forward(req, resp, "verify");
            return;
        }
        // 个人中心已合并进「我的空间」
        redirect(req, resp, "/space");
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        User sessionUser = currentUser(req);
        try {
            ServiceFactory.verify().submit(sessionUser.getUserId(), param(req, "realName"), param(req, "studentNo"));
            User refreshed = ServiceFactory.user().findById(sessionUser.getUserId());
            req.getSession().setAttribute("loginUser", refreshed);
            flash(req, "认证申请已提交，审核通过后即可发布内容");
            redirect(req, resp, "/space");
        } catch (BusinessException e) {
            flashError(req, e.getMessage());
            redirect(req, resp, "/verify");
        }
    }

}
