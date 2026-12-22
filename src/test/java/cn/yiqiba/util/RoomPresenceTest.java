package cn.yiqiba.util;

import org.junit.jupiter.api.Test;

import java.util.Arrays;
import java.util.Collections;
import java.util.Map;
import java.util.concurrent.atomic.AtomicLong;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertFalse;
import static org.junit.jupiter.api.Assertions.assertTrue;

class RoomPresenceTest {

    /** 每次测试用独立房间号，避免与静态内存表中的其他用例相互干扰。 */
    private static final AtomicLong NEXT_ROOM = new AtomicLong(9_000_000L);

    private static long newRoom() {
        return NEXT_ROOM.incrementAndGet();
    }

    @Test
    void unknownRoomHasZeroOnline() {
        long room = newRoom();

        assertEquals(0, RoomPresence.count(room));
        assertEquals(0, RoomPresence.leave(room, 1));
    }

    @Test
    void pingCountsDistinctUsersAndIsIdempotent() {
        long room = newRoom();

        assertEquals(1, RoomPresence.ping(room, 101));
        assertEquals(2, RoomPresence.ping(room, 102));
        // 同一用户重复心跳不应重复计数
        assertEquals(2, RoomPresence.ping(room, 101));
        assertEquals(2, RoomPresence.count(room));
    }

    @Test
    void pingIgnoresAnonymousAndInvalidIds() {
        long room = newRoom();

        assertEquals(0, RoomPresence.ping(room, 0));
        assertEquals(0, RoomPresence.ping(room, -5));
        assertEquals(0, RoomPresence.ping(0, 101));
        assertEquals(0, RoomPresence.ping(-1, 101));
        assertEquals(0, RoomPresence.count(room));
    }

    @Test
    void leaveDecrementsOnlyThatUser() {
        long room = newRoom();
        RoomPresence.ping(room, 1);
        RoomPresence.ping(room, 2);
        RoomPresence.ping(room, 3);

        assertEquals(2, RoomPresence.leave(room, 2));
        assertEquals(2, RoomPresence.leave(room, 2), "重复离开不应报错或减成负数");
        assertEquals(1, RoomPresence.leave(room, 1));
        assertEquals(1, RoomPresence.count(room));
    }

    @Test
    void removeRoomClearsPresence() {
        long room = newRoom();
        RoomPresence.ping(room, 1);
        RoomPresence.ping(room, 2);
        assertEquals(2, RoomPresence.count(room));

        RoomPresence.removeRoom(room);

        assertEquals(0, RoomPresence.count(room));
        // 清理后重新心跳从 1 开始
        assertEquals(1, RoomPresence.ping(room, 1));
    }

    @Test
    void removeUnknownOrInvalidRoomIsNoOp() {
        RoomPresence.removeRoom(0);
        RoomPresence.removeRoom(-3);
        RoomPresence.removeRoom(newRoom());
        assertTrue(true, "不应抛异常");
    }

    @Test
    void countsReturnsMapOfRequestedRooms() {
        long roomA = newRoom();
        long roomB = newRoom();
        long empty = newRoom();
        RoomPresence.ping(roomA, 1);
        RoomPresence.ping(roomA, 2);
        RoomPresence.ping(roomB, 7);

        Map<String, Integer> counts = RoomPresence.counts(Arrays.asList(roomA, roomB, empty, null, 0L));

        assertEquals(2, counts.get(String.valueOf(roomA)));
        assertEquals(1, counts.get(String.valueOf(roomB)));
        assertEquals(0, counts.get(String.valueOf(empty)));
        assertEquals(3, counts.size(), "null 和非正数房间号应被跳过");
        assertFalse(counts.containsKey("null"));
        assertFalse(counts.containsKey("0"));
    }

    @Test
    void countsHandlesNullCollection() {
        Map<String, Integer> counts = RoomPresence.counts(null);

        assertTrue(counts.isEmpty());
        assertEquals(Collections.emptyMap(), RoomPresence.counts(null));
    }
}
