package cn.yiqiba.util;

import java.util.Collection;
import java.util.Iterator;
import java.util.LinkedHashMap;
import java.util.Map;
import java.util.concurrent.ConcurrentHashMap;

/**
 * 房间实时在线人数：以「房间 + 用户」为粒度的内存心跳表。
 * 只用于展示，不落库、不依赖 WebSocket 连接（所有房间类型都适用）；
 * 进程重启后自动清零。前端在房间页每 15 秒 ping 一次，45 秒未续期视为离线。
 */
public final class RoomPresence {

    /** 心跳有效期 45 秒，允许连续丢两次心跳。 */
    private static final long TTL = 45_000L;

    /** roomId -> (userId -> 最近心跳时间) */
    private static final Map<Long, ConcurrentHashMap<Long, Long>> ROOMS = new ConcurrentHashMap<>();

    private RoomPresence() {
    }

    /** 记录一次心跳，返回该房间当前在线人数。未登录用户（userId <= 0）不计数。 */
    public static int ping(long roomId, long userId) {
        if (roomId <= 0 || userId <= 0) {
            return count(roomId);
        }
        ConcurrentHashMap<Long, Long> users = ROOMS.computeIfAbsent(roomId, k -> new ConcurrentHashMap<>());
        users.put(userId, System.currentTimeMillis());
        return purge(users);
    }

    /** 主动离开房间（关闭页面时调用，失败也没关系，TTL 会自动清理）。 */
    public static int leave(long roomId, long userId) {
        if (roomId > 0 && userId > 0) {
            ConcurrentHashMap<Long, Long> users = ROOMS.get(roomId);
            if (users != null) {
                users.remove(userId);
            }
        }
        return count(roomId);
    }

    /** 房间被删除时清空内存心跳，避免残留在线人数。 */
    public static void removeRoom(long roomId) {
        if (roomId > 0) {
            ROOMS.remove(roomId);
        }
    }

    public static int count(long roomId) {
        ConcurrentHashMap<Long, Long> users = ROOMS.get(roomId);
        return users == null ? 0 : purge(users);
    }

    /** 批量查询指定房间，顺带清理所有房间的过期条目。 */
    public static Map<String, Integer> counts(Collection<Long> roomIds) {
        long now = System.currentTimeMillis();
        ROOMS.forEach((roomId, users) -> purge(users, now));
        Map<String, Integer> result = new LinkedHashMap<>();
        if (roomIds == null) {
            return result;
        }
        for (Long roomId : roomIds) {
            if (roomId == null || roomId <= 0) {
                continue;
            }
            ConcurrentHashMap<Long, Long> users = ROOMS.get(roomId);
            result.put(String.valueOf(roomId), users == null ? 0 : purge(users, now));
        }
        return result;
    }

    private static int purge(ConcurrentHashMap<Long, Long> users) {
        return purge(users, System.currentTimeMillis());
    }

    private static int purge(ConcurrentHashMap<Long, Long> users, long now) {
        Iterator<Map.Entry<Long, Long>> it = users.entrySet().iterator();
        while (it.hasNext()) {
            if (now - it.next().getValue() > TTL) {
                it.remove();
            }
        }
        return users.size();
    }
}
