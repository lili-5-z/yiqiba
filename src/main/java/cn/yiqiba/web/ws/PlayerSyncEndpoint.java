package cn.yiqiba.web.ws;

import cn.yiqiba.entity.Room;
import cn.yiqiba.entity.User;
import cn.yiqiba.service.RoomService;
import cn.yiqiba.service.ServiceFactory;
import com.alibaba.fastjson2.JSON;
import com.alibaba.fastjson2.JSONObject;

import javax.servlet.http.HttpSession;
import javax.websocket.CloseReason;
import javax.websocket.EndpointConfig;
import javax.websocket.HandshakeResponse;
import javax.websocket.OnClose;
import javax.websocket.OnError;
import javax.websocket.OnMessage;
import javax.websocket.OnOpen;
import javax.websocket.Session;
import javax.websocket.server.HandshakeRequest;
import javax.websocket.server.PathParam;
import javax.websocket.server.ServerEndpoint;
import javax.websocket.server.ServerEndpointConfig;
import java.util.Map;
import java.util.Set;
import java.util.concurrent.ConcurrentHashMap;
import java.util.concurrent.Executors;
import java.util.concurrent.ScheduledExecutorService;
import java.util.concurrent.ScheduledFuture;
import java.util.concurrent.TimeUnit;
import java.util.logging.Level;
import java.util.logging.Logger;

/**
 * 房间共享播放器信令端点。
 *
 * <p>职责：把控场者的播放/暂停/拖动/倍速广播给同房间的其他人；把最新锚点写回数据库；
 * 转发聊天帧（发送走 HTTP 保留持久化与敏感词过滤）；广播麦克风开合与说话状态；
 * 维护四类房间通用的「控场权」模型。真正的进度由「锚点位置 + 服务端时间差」在客户端换算。</p>
 */
@ServerEndpoint(value = "/ws/player/{roomId}", configurator = PlayerSyncEndpoint.AuthConfigurator.class)
public class PlayerSyncEndpoint {

    private static final Logger LOG = Logger.getLogger(PlayerSyncEndpoint.class.getName());

    /** roomId -> (sessionId -> session)，必须按房间隔离，否则会串台到别的房间。 */
    private static final Map<Long, Map<String, Session>> ROOMS = new ConcurrentHashMap<>();

    /** roomId -> 内存时间线；房间无人时丢弃，下次从数据库恢复。 */
    private static final Map<Long, Timeline> TIMELINES = new ConcurrentHashMap<>();

    /** 当前有房主在线的房间，用来区分「刷新重连」和「真的走了」。 */
    private static final Set<Long> HOST_ONLINE = ConcurrentHashMap.newKeySet();

    /** 房主短暂掉线时的暂停宽限任务。 */
    private static final Map<Long, ScheduledFuture<?>> PENDING_FREEZE = new ConcurrentHashMap<>();

    private static final ScheduledExecutorService SCHEDULER = Executors.newSingleThreadScheduledExecutor(runnable -> {
        Thread thread = new Thread(runnable, "player-sync-freeze");
        thread.setDaemon(true);
        return thread;
    });

    private static final long FREEZE_GRACE_MS = 3000L;

    private static final double MAX_POSITION = 12 * 3600D;

    /** 房间 -> 上次控制信令时间，250ms 内重复控制直接丢弃（防抖）。 */
    private static final Map<Long, Long> LAST_CONTROL = new ConcurrentHashMap<>();

    private static final long CONTROL_DEBOUNCE_MS = 250L;

    /** 会话维度：房间、用户、身份。 */
    private Long roomId;
    private long userId;
    private String nickname;
    private boolean host;

    @OnOpen
    public void onOpen(Session session, EndpointConfig config, @PathParam("roomId") String roomIdText) {
        long id;
        try {
            id = Long.parseLong(roomIdText == null ? "" : roomIdText.trim());
        } catch (NumberFormatException e) {
            close(session, CloseReason.CloseCodes.CANNOT_ACCEPT, "BAD_ROOM");
            return;
        }

        Object rawUser = config.getUserProperties().get("loginUser");
        if (!(rawUser instanceof User)) {
            close(session, CloseReason.CloseCodes.VIOLATED_POLICY, "LOGIN_REQUIRED");
            return;
        }
        User user = (User) rawUser;

        Room room;
        try {
            room = ServiceFactory.room().roomInfo(id);
        } catch (Exception e) {
            close(session, CloseReason.CloseCodes.CANNOT_ACCEPT, "ROOM_NOT_FOUND");
            return;
        }
        String type = room.getRoomType();
        if ("FOCUS".equals(type) || "VOICE".equals(type)) {
            close(session, CloseReason.CloseCodes.CANNOT_ACCEPT, "NO_SYNC");
            return;
        }

        this.roomId = id;
        this.userId = user.getUserId() == null ? 0L : user.getUserId();
        this.nickname = user.getNickname() == null ? ("用户" + this.userId) : user.getNickname();
        this.host = room.getOwnerId() != null && room.getOwnerId().longValue() == this.userId;

        ROOMS.computeIfAbsent(id, key -> new ConcurrentHashMap<>()).put(session.getId(), session);
        if (host) {
            HOST_ONLINE.add(id);
            // 房主刷新页面会先断后连，把宽限任务取消掉，别让他刷一下就把房间暂停
            ScheduledFuture<?> pending = PENDING_FREEZE.remove(id);
            if (pending != null) {
                pending.cancel(false);
            }
        }

        Timeline line = timelineOf(id);
        JSONObject state = stateFrame(line);
        state.put("type", "STATE");
        state.put("online", online(id));
        send(session, state.toJSONString());
    }

    @OnMessage
    public void onMessage(String message, Session session) {
        if (roomId == null) {
            return;
        }
        if (message == null || message.length() > 2048) {
            return;
        }
        JSONObject data;
        try {
            data = JSON.parseObject(message);
        } catch (Exception e) {
            return;
        }
        if (data == null) {
            return;
        }
        String action = data.getString("action");
        if (action == null || action.length() > 32) {
            return;
        }
        action = action.trim().toUpperCase();

        // 对时探针：客户端拿 PONG 的 serverTime 校准本地时钟偏差
        if ("PING".equals(action)) {
            JSONObject pong = new JSONObject();
            pong.put("type", "PONG");
            pong.put("serverTime", System.currentTimeMillis());
            send(session, pong.toJSONString());
            return;
        }

        // ---- 所有人可发的帧 ----
        if ("SPEAKING".equals(action)) {
            // 语音房音量检测：转发说话状态，不落库
            JSONObject frame = new JSONObject();
            frame.put("type", "SPEAKING");
            frame.put("userId", userId);
            frame.put("speaking", data.getBooleanValue("speaking"));
            broadcastRaw(roomId, frame);
            return;
        }
        if ("MIC_STATE".equals(action)) {
            JSONObject frame = new JSONObject();
            frame.put("type", "MIC_STATE");
            frame.put("userId", userId);
            frame.put("mic", data.getBooleanValue("mic"));
            frame.put("nickname", nickname);
            broadcastRaw(roomId, frame);
            return;
        }
        if ("CONTROLLER_REQUEST".equals(action)) {
            // 申请控场：广播给全房间，等当前控场者/房主在页面里点同意
            JSONObject frame = new JSONObject();
            frame.put("type", "CONTROLLER_REQUEST");
            frame.put("userId", userId);
            frame.put("nickname", nickname);
            broadcastRaw(roomId, frame);
            return;
        }
        if ("READ_LEAVE".equals(action)) {
            // 共读：成员临时离开同步（不硬拽），广播一下让带读者知道
            JSONObject frame = new JSONObject();
            frame.put("type", "READ_LEAVE");
            frame.put("userId", userId);
            frame.put("nickname", nickname);
            frame.put("leaving", data.getBooleanValue("leaving"));
            broadcastRaw(roomId, frame);
            return;
        }

        // ---- 只有控场者/房主可发的帧 ----
        boolean controller = isController();
        if ("CONTROLLER_TRANSFER".equals(action)) {
            if (!controller && !host) {
                denied(session, "只有当前控场者可以移交控场");
                return;
            }
            Long target = data.getLong("targetId");
            try {
                ServiceFactory.room().transferControl(roomId, userId, target);
            } catch (Exception e) {
                denied(session, e.getMessage());
                return;
            }
            broadcastController();
            return;
        }
        if ("CONTROLLER_RECLAIM".equals(action)) {
            if (!host) {
                denied(session, "只有房主可以收回控场");
                return;
            }
            try {
                ServiceFactory.room().transferControl(roomId, userId, userId);
            } catch (Exception e) {
                denied(session, e.getMessage());
                return;
            }
            broadcastController();
            return;
        }
        if ("CONTROLLER_APPROVE".equals(action)) {
            if (!controller && !host) {
                denied(session, "只有当前控场者可以批准控场申请");
                return;
            }
            Long target = data.getLong("targetId");
            if (target == null) {
                return;
            }
            try {
                ServiceFactory.room().transferControl(roomId, userId, target);
            } catch (Exception e) {
                denied(session, e.getMessage());
                return;
            }
            broadcastController();
            return;
        }

        if (!controller) {
            denied(session, "只有控场者可以控制播放，可在页面里申请控场");
            return;
        }

        // 同一房间控制信令防抖：250ms 内的重复 PLAY/PAUSE/SEEK/RATE/ANCHOR 直接丢弃
        if ("RATE_CHANGE".equals(action) || "READ_ANCHOR".equals(action)
                || "PLAY".equals(action) || "PAUSE".equals(action) || "SEEK".equals(action)) {
            long nowMs = System.currentTimeMillis();
            Long last = LAST_CONTROL.get(roomId);
            if (last != null && nowMs - last < CONTROL_DEBOUNCE_MS) {
                return;
            }
            LAST_CONTROL.put(roomId, nowMs);
        }

        if ("RATE_CHANGE".equals(action)) {
            double rate = 1.0D;
            try {
                rate = data.getDoubleValue("rate");
            } catch (Exception ignored) {
            }
            rate = Math.max(0.25D, Math.min(rate, 4.0D));
            Timeline previous = timelineOf(roomId);
            Timeline next = new Timeline(previous.current(System.currentTimeMillis()), previous.playing,
                    System.currentTimeMillis(), previous.version + 1, rate);
            TIMELINES.put(roomId, next);
            persist(next.position, next.playing);
            broadcast(roomId, next);
            return;
        }

        // ---- 共读房：同步阅读开关（仅控场者） ----
        if ("READ_SYNC".equals(action)) {
            boolean on = data.getBooleanValue("on");
            Long bookId = data.getLong("bookId");
            String anchorType = "SCROLL".equalsIgnoreCase(data.getString("anchorType")) ? "SCROLL" : "PAGE";
            double anchor = Math.max(0D, data.getDoubleValue("anchor"));
            try {
                ServiceFactory.room().setReadSync(roomId, userId, on, bookId, anchorType, anchor);
            } catch (Exception e) {
                denied(session, e.getMessage());
                return;
            }
            JSONObject frame = new JSONObject();
            frame.put("type", "READ_SYNC");
            frame.put("on", on);
            frame.put("bookId", on ? bookId : null);
            frame.put("anchorType", anchorType);
            frame.put("anchor", anchor);
            frame.put("userId", userId);
            frame.put("nickname", nickname);
            broadcastRaw(roomId, frame);
            return;
        }

        // ---- 共读房：带读者翻页/滚动锚点（仅控场者） ----
        if ("READ_ANCHOR".equals(action)) {
            String anchorType = "SCROLL".equalsIgnoreCase(data.getString("anchorType")) ? "SCROLL" : "PAGE";
            double anchor = Math.max(0D, data.getDoubleValue("anchor"));
            try {
                ServiceFactory.room().updateReadAnchor(roomId, userId, anchorType, anchor);
            } catch (Exception e) {
                denied(session, e.getMessage());
                return;
            }
            JSONObject frame = new JSONObject();
            frame.put("type", "READ_ANCHOR");
            frame.put("anchorType", anchorType);
            frame.put("anchor", anchor);
            frame.put("userId", userId);
            broadcastRaw(roomId, frame);
            return;
        }

        if (!"PLAY".equals(action) && !"PAUSE".equals(action) && !"SEEK".equals(action)) {
            return;
        }

        Timeline previous = timelineOf(roomId);
        long now = System.currentTimeMillis();
        double position = previous.current(now);
        if (data.get("position") != null) {
            try {
                position = data.getDoubleValue("position");
            } catch (Exception ignored) {
                // 位置不合法时保留推算值
            }
        }
        position = Math.max(0D, Math.min(position, MAX_POSITION));

        boolean playing;
        if ("PLAY".equals(action)) {
            playing = true;
        } else if ("PAUSE".equals(action)) {
            playing = false;
        } else {
            playing = previous.playing;
        }

        Timeline next = new Timeline(position, playing, now, previous.version + 1, previous.rate);
        TIMELINES.put(roomId, next);
        persist(position, playing);
        broadcast(roomId, next);
    }

    @OnClose
    public void onClose(Session session) {
        drop(session);
    }

    @OnError
    public void onError(Session session, Throwable error) {
        LOG.log(Level.FINE, "播放同步连接异常 room=" + roomId, error);
        drop(session);
    }

    // ---------------------------------------------------------------- 内部实现

    /** 本会话是否为当前控场者：controller_id 为空即房主控场。 */
    private boolean isController() {
        Room room;
        try {
            room = ServiceFactory.room().roomInfo(roomId);
        } catch (Exception e) {
            return host;
        }
        Long cid = room.getControllerId();
        if (cid == null) {
            return host;
        }
        return cid.longValue() == userId;
    }

    /** 组装含控场信息的完整状态帧（STATE / SYNC 共用字段）。 */
    private JSONObject stateFrame(Timeline line) {
        JSONObject msg = new JSONObject();
        msg.put("position", line.position);
        msg.put("playing", line.playing);
        msg.put("serverTime", line.at);
        msg.put("version", line.version);
        msg.put("rate", line.rate);
        msg.put("host", host);
        try {
            Room room = ServiceFactory.room().roomInfo(roomId);
            msg.put("controllerId", room.getControllerId() == null ? room.getOwnerId() : room.getControllerId());
            msg.put("ownerId", room.getOwnerId());
        } catch (Exception e) {
            msg.put("controllerId", userId);
        }
        return msg;
    }

    /** 控场变更后向全房间广播最新 controllerId。 */
    private void broadcastController() {
        Map<String, Session> members = ROOMS.get(roomId);
        if (members == null || members.isEmpty()) {
            return;
        }
        JSONObject frame = new JSONObject();
        frame.put("type", "CONTROLLER");
        try {
            Room room = ServiceFactory.room().roomInfo(roomId);
            frame.put("controllerId", room.getControllerId() == null ? room.getOwnerId() : room.getControllerId());
        } catch (Exception e) {
            frame.put("controllerId", userId);
        }
        broadcastRaw(roomId, frame);
    }

    private void denied(Session session, String text) {
        JSONObject denied = new JSONObject();
        denied.put("type", "DENIED");
        denied.put("message", text);
        send(session, denied.toJSONString());
    }

    private void drop(Session session) {
        if (roomId == null) {
            return;
        }
        Map<String, Session> members = ROOMS.get(roomId);
        if (members == null) {
            return;
        }
        members.remove(session.getId());
        boolean roomEmpty = members.isEmpty();

        // 房主掉线或刷新：把时间线定格，否则观众会对着一段没人播的进度空转。
        // 房间里还有人时给 3 秒宽限，避免一次网络抖动就把整场暂停。
        if (host) {
            HOST_ONLINE.remove(roomId);
            Timeline line = TIMELINES.get(roomId);
            if (line != null && line.playing) {
                if (roomEmpty) {
                    freeze(line, System.currentTimeMillis());
                } else {
                    scheduleFreeze(roomId);
                }
            }
        }

        if (roomEmpty) {
            ROOMS.remove(roomId);
            // 房间空了就丢掉内存时间线，下次有人进来重新按数据库锚点恢复
            TIMELINES.remove(roomId);
            ScheduledFuture<?> pending = PENDING_FREEZE.remove(roomId);
            if (pending != null) {
                pending.cancel(false);
            }
        }
    }

    private void scheduleFreeze(long rid) {
        ScheduledFuture<?> old = PENDING_FREEZE.get(rid);
        if (old != null) {
            old.cancel(false);
        }
        PENDING_FREEZE.put(rid, SCHEDULER.schedule(() -> {
            PENDING_FREEZE.remove(rid);
            if (HOST_ONLINE.contains(rid)) {
                return; // 房主在宽限期内回来了
            }
            Timeline line = TIMELINES.get(rid);
            if (line != null && line.playing) {
                freeze(line, System.currentTimeMillis());
            }
        }, FREEZE_GRACE_MS, TimeUnit.MILLISECONDS));
    }

    /** 把时间线定格在当前位置并落库，让观众看到「房主暂停了」而不是继续空跑。 */
    private void freeze(Timeline line, long now) {
        Timeline paused = new Timeline(line.current(now), false, now, line.version + 1, line.rate);
        TIMELINES.put(roomId, paused);
        persist(paused.position, false);
        broadcast(roomId, paused);
    }

    private void persist(double position, boolean playing) {
        try {
            ServiceFactory.room().control(roomId, userId, position, playing);
        } catch (Exception e) {
            LOG.log(Level.WARNING, "保存播放进度失败 room=" + roomId + " position=" + position, e);
        }
    }

    private static Timeline timelineOf(long rid) {
        Timeline line = TIMELINES.get(rid);
        if (line != null) {
            return line;
        }
        Timeline loaded;
        try {
            Map<String, Object> state = ServiceFactory.room().playback(rid);
            loaded = new Timeline(
                    toDouble(state.get("position")),
                    Boolean.TRUE.equals(state.get("playing")),
                    state.get("serverTime") == null ? System.currentTimeMillis() : toLong(state.get("serverTime")),
                    0L,
                    1.0D);
        } catch (Exception e) {
            LOG.log(Level.WARNING, "读取播放状态失败 room=" + rid, e);
            loaded = new Timeline(0D, false, System.currentTimeMillis(), 0L, 1.0D);
        }
        Timeline existing = TIMELINES.putIfAbsent(rid, loaded);
        return existing == null ? loaded : existing;
    }

    private static void broadcast(long rid, Timeline line) {
        Map<String, Session> members = ROOMS.get(rid);
        if (members == null || members.isEmpty()) {
            return;
        }
        JSONObject msg = new JSONObject();
        msg.put("type", "SYNC");
        msg.put("position", line.position);
        msg.put("playing", line.playing);
        msg.put("serverTime", line.at);
        msg.put("version", line.version);
        msg.put("rate", line.rate);
        msg.put("online", members.size());
        broadcastRaw(rid, msg);
    }

    /** 把一条现成的帧广播给房间所有成员。 */
    private static void broadcastRaw(long rid, JSONObject frame) {
        Map<String, Session> members = ROOMS.get(rid);
        if (members == null || members.isEmpty()) {
            return;
        }
        String text = frame.toJSONString();
        for (Session target : members.values()) {
            send(target, text);
        }
    }

    /**
     * 供 HTTP 侧广播聊天帧：发送仍走 /room/chat/send（持久化 + 敏感词过滤），
     * 这里只负责把已入库的消息实时推给 WS 在线成员，驱动弹幕层。
     */
    public static void broadcastChat(long rid, JSONObject chatFrame) {
        chatFrame.put("type", "CHAT");
        broadcastRaw(rid, chatFrame);
    }

    /** 换片 / 换歌：让房间内所有人重新加载媒体内容。 */
    public static void broadcastContent(long rid, String contentRef, String contentTitle) {
        JSONObject frame = new JSONObject();
        String type = "VIDEO_CHANGE";
        try {
            Room room = ServiceFactory.room().roomInfo(rid);
            if (room != null && "MUSIC".equals(room.getRoomType())) {
                type = "SONG_CHANGE";
            }
        } catch (Exception ignored) {
        }
        frame.put("type", type);
        frame.put("contentRef", contentRef);
        frame.put("contentTitle", contentTitle);
        broadcastRaw(rid, frame);
    }

    /** 歌单变化：点歌/移除后推送最新队列，前端刷新歌单面板。 */
    public static void broadcastQueue(long rid) {
        try {
            JSONObject frame = new JSONObject();
            frame.put("type", "QUEUE_CHANGE");
            frame.put("queue", ServiceFactory.room().queueList(rid, 0L));
            broadcastRaw(rid, frame);
        } catch (Exception ignored) {
        }
    }

    public static boolean roomHasMembers(long rid) {
        Map<String, Session> members = ROOMS.get(rid);
        return members != null && !members.isEmpty();
    }

    private static int online(long rid) {
        Map<String, Session> members = ROOMS.get(rid);
        return members == null ? 0 : members.size();
    }

    private static void send(Session session, String text) {
        if (session == null || !session.isOpen()) {
            return;
        }
        try {
            // 同一连接不允许并发写，用锁保证顺序
            synchronized (session) {
                if (session.isOpen()) {
                    session.getBasicRemote().sendText(text);
                }
            }
        } catch (Exception e) {
            LOG.log(Level.FINE, "推送播放信令失败", e);
        }
    }

    private static void close(Session session, CloseReason.CloseCodes code, String reason) {
        try {
            session.close(new CloseReason(code, reason));
        } catch (Exception ignored) {
            // 忽略关闭异常
        }
    }

    private static double toDouble(Object value) {
        return value instanceof Number ? ((Number) value).doubleValue() : 0D;
    }

    private static long toLong(Object value) {
        return value instanceof Number ? ((Number) value).longValue() : System.currentTimeMillis();
    }

    /** 不可变时间线：某个时刻的锚点位置 + 是否播放中 + 倍速（内存态，重启后回到 1.0x）。 */
    private static final class Timeline {
        private final double position;
        private final boolean playing;
        private final long at;
        private final long version;
        private final double rate;

        private Timeline(double position, boolean playing, long at, long version, double rate) {
            this.position = position;
            this.playing = playing;
            this.at = at;
            this.version = version;
            this.rate = rate <= 0D ? 1.0D : rate;
        }

        private double current(long now) {
            if (!playing) {
                return position;
            }
            return position + Math.max(0L, now - at) / 1000D;
        }
    }

    /**
     * 握手阶段把 HttpSession 里的登录用户塞进端点属性。
     * 原生 WebSocket 的 Session 拿不到 HttpSession，必须在这一步取。
     */
    public static class AuthConfigurator extends ServerEndpointConfig.Configurator {
        @Override
        public void modifyHandshake(ServerEndpointConfig sec, HandshakeRequest request, HandshakeResponse response) {
            Object httpSession = request.getHttpSession();
            if (httpSession instanceof HttpSession) {
                Object user = ((HttpSession) httpSession).getAttribute("loginUser");
                if (user != null) {
                    sec.getUserProperties().put("loginUser", user);
                }
            }
        }
    }
}
