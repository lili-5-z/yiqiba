package cn.yiqiba.web.servlet;

import cn.yiqiba.web.BaseServlet;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import java.io.IOException;

/** 个人中心入口；实名认证已取消，旧地址兼容跳转。 */
@WebServlet({"/verify", "/profile"})
public class UserServlet extends BaseServlet {

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        redirect(req, resp, "/space");
    }
}
