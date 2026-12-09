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
import java.util.List;
import java.util.Map;

/** 消息中心：私信会话、@提及/审核通知与全体公告。 */
@WebServlet("/message")
public class MessageServlet extends BaseServlet {

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        User me = currentUser(req);
        long myId = me.getUserId();

        long otherId = parseLong(param(req, "to"));
        String box = param(req, "box");
        if (otherId > 0 && otherId != myId) {
            User other = ServiceFactory.user().findById(otherId);
            if (other == null) {
                flashError(req, "对方用户不存在");
                redirect(req, resp, "/message");
                return;
            }
            List<Map<String, Object>> messages = ServiceFactory.message().conversation(myId, otherId);
            ServiceFactory.message().markConversationRead(myId, otherId);
            req.setAttribute("chatUser", other);
            req.setAttribute("messages", messages);
            req.setAttribute("activeTo", otherId);
            box = "chat";
        }
        if (box == null || box.isEmpty()) {
            box = "notice";
        }
        if ("feedback".equals(box)) {
            req.setAttribute("feedbacks", ServiceFactory.message().feedbacks(myId));
        }

        req.setAttribute("box", box);
        req.setAttribute("conversations", ServiceFactory.message().conversations(myId));
        req.setAttribute("notices", ServiceFactory.message().notices(myId));
        req.setAttribute("unreadCount", ServiceFactory.message().unreadCount(myId));
        req.setAttribute("unreadNotice", ServiceFactory.message().unreadNoticeCount(myId));
        req.getSession().setAttribute("unreadNotice", ServiceFactory.message().unreadNoticeCount(myId));
        forward(req, resp, "message");
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        User me = currentUser(req);
        String action = param(req, "action");
        try {
            if ("send".equals(action)) {
                long to = longParam(req, "to");
                ServiceFactory.message().send(me.getUserId(), to, param(req, "content"));
                flash(req, "私信已发送");
                redirect(req, resp, "/message?to=" + to);
                return;
            }
            if ("readNotices".equals(action)) {
                ServiceFactory.message().markNoticesRead(me.getUserId());
                flash(req, "通知已全部标为已读");
                redirect(req, resp, "/message?box=notice");
                return;
            }
            if ("feedback".equals(action)) {
                ServiceFactory.message().feedback(me.getUserId(), param(req, "content"));
                flash(req, "反馈已提交，感谢你的建议");
                redirect(req, resp, "/message?box=feedback");
                return;
            }
            redirect(req, resp, "/message");
        } catch (BusinessException e) {
            flashError(req, e.getMessage());
            String to = param(req, "to");
            if (to != null && !to.isEmpty()) {
                redirect(req, resp, "/message?to=" + to);
            } else if ("feedback".equals(param(req, "action"))) {
                redirect(req, resp, "/message?box=feedback");
            } else {
                redirect(req, resp, "/message");
            }
        }
    }

    private long parseLong(String value) {
        try {
            return Long.parseLong(value);
        } catch (Exception e) {
            return 0L;
        }
    }
}
