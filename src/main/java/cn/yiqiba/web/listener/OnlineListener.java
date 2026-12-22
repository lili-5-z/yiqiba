package cn.yiqiba.web.listener;

import javax.servlet.http.HttpSessionEvent;
import javax.servlet.http.HttpSessionListener;

/** 在线人数统计：会话销毁（退出登录/超时）时清掉该会话在线记录；在线状态由页面心跳维护。 */
public class OnlineListener implements HttpSessionListener {

    @Override
    public void sessionCreated(HttpSessionEvent se) {
        // 会话创建本身不计入在线：由打开的页面心跳登记，避免爬虫/接口探测被算成在线用户
    }

    @Override
    public void sessionDestroyed(HttpSessionEvent se) {
        OnlineCounter.removeSession(se.getSession().getId(), se.getSession().getServletContext());
    }
}
