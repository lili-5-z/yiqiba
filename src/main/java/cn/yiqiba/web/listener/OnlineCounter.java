package cn.yiqiba.web.listener;

import javax.servlet.ServletContext;
import java.util.Map;
import java.util.concurrent.ConcurrentHashMap;

/**
 * 全站在线人数：按「打开的页面标签」心跳统计。
 * 每个浏览器会话下可同时有多个标签页，只要还有一个标签页在线，该会话就计为 1 人。
 * 关闭页面时前端立即上报离开；异常断网/崩溃则由超时窗口自动剔除，不会出现负数。
 */
public final class OnlineCounter {

    /** 心跳间隔 10 秒；后台标签页定时器可能被浏览器节流到约 1 分钟，窗口需大于该值 */
    private static final long ONLINE_WINDOW_MS = 90 * 1000L;

    /** 会话 ID → （标签页 ID → 最后心跳时间） */
    private static final Map<String, Map<String, Long>> SESSIONS = new ConcurrentHashMap<>();

    /** 刷新节流：两次重算至少间隔 1 秒，避免每个心跳都遍历整张表 */
    private static volatile long lastPublish = 0L;

    private OnlineCounter() {
    }

    /** 页面心跳：登记该标签页在线，返回最新在线人数 */
    public static int heartbeat(String sessionId, String tabId, ServletContext context) {
        if (sessionId == null || sessionId.isEmpty()) {
            return refresh(context);
        }
        String tab = normalizeTab(tabId);
        long now = System.currentTimeMillis();
        Map<String, Long> tabs = SESSIONS.get(sessionId);
        boolean isNewSession = false;
        if (tabs == null) {
            Map<String, Long> created = new ConcurrentHashMap<>();
            Map<String, Long> existing = SESSIONS.putIfAbsent(sessionId, created);
            tabs = existing == null ? created : existing;
            isNewSession = existing == null;
        }
        boolean isNewTab = tabs.put(tab, now) == null;
        if (context == null) {
            return 0;
        }
        if (isNewSession || isNewTab) {
            synchronized (OnlineCounter.class) {
                lastPublish = now;
                publish(context, now);
                return currentCount(context);
            }
        }
        if (now - lastPublish < 1000L) {
            return currentCount(context);
        }
        synchronized (OnlineCounter.class) {
            if (now - lastPublish < 1000L) {
                return currentCount(context);
            }
            lastPublish = now;
            publish(context, now);
            return currentCount(context);
        }
    }

    /** 页面关闭时立即移除该标签页；会话下已无标签页则人数立即减少 */
    public static int leave(String sessionId, String tabId, ServletContext context) {
        if (sessionId != null) {
            Map<String, Long> tabs = SESSIONS.get(sessionId);
            if (tabs != null) {
                tabs.remove(normalizeTab(tabId));
                if (tabs.isEmpty()) {
                    SESSIONS.remove(sessionId, tabs);
                }
            }
        }
        if (context == null) {
            return 0;
        }
        synchronized (OnlineCounter.class) {
            lastPublish = System.currentTimeMillis();
            publish(context, lastPublish);
            return currentCount(context);
        }
    }

    /** 会话销毁（退出登录/超时）时清掉该会话下的全部标签页 */
    public static void removeSession(String sessionId, ServletContext context) {
        if (sessionId != null) {
            SESSIONS.remove(sessionId);
        }
        if (context != null) {
            synchronized (OnlineCounter.class) {
                lastPublish = System.currentTimeMillis();
                publish(context, lastPublish);
                currentCount(context);
            }
        }
    }

    /** 只读刷新并返回在线人数，不改变任何会话的在线状态 */
    public static int refresh(ServletContext context) {
        long now = System.currentTimeMillis();
        prune(now);
        int count = SESSIONS.size();
        if (context != null) {
            context.setAttribute("onlineCount", count);
            return count;
        }
        return count;
    }

    private static void publish(ServletContext context, long now) {
        prune(now);
        context.setAttribute("onlineCount", SESSIONS.size());
    }

    private static int currentCount(ServletContext context) {
        Object value = context.getAttribute("onlineCount");
        return value instanceof Number ? ((Number) value).intValue() : SESSIONS.size();
    }

    /** 剔除超时标签页；一个会话下没有任何在线标签页时移除该会话 */
    private static void prune(long now) {
        for (Map.Entry<String, Map<String, Long>> entry : SESSIONS.entrySet()) {
            Map<String, Long> tabs = entry.getValue();
            tabs.entrySet().removeIf(tab -> now - tab.getValue() > ONLINE_WINDOW_MS);
            if (tabs.isEmpty()) {
                SESSIONS.remove(entry.getKey(), tabs);
            }
        }
    }

    private static String normalizeTab(String tabId) {
        if (tabId == null || tabId.isEmpty()) {
            return "default";
        }
        return tabId.length() > 80 ? tabId.substring(0, 80) : tabId;
    }
}
