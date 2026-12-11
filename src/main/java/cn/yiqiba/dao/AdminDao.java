package cn.yiqiba.dao;

import java.util.List;
import java.util.Map;

public interface AdminDao {
    List<Map<String, Object>> dailyUsers(int days);

    List<Map<String, Object>> dailyRooms(int days);

    List<Map<String, Object>> dailyPosts(int days);

    List<Map<String, Object>> dailyFocusMinutes(int days);

    long focusMinutesTotal();

    long activeUsers(int days);

    List<Map<String, Object>> roomTypeStats();

    List<Map<String, Object>> listLogs(int limit);

    int insertLog(long adminId, String action, String targetType, Long targetId, String detail);
}
