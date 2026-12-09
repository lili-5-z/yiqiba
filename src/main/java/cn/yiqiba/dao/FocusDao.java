package cn.yiqiba.dao;

import cn.yiqiba.entity.FocusRecord;

import java.util.List;
import java.util.Map;

public interface FocusDao {
    long insert(FocusRecord record);

    FocusRecord findById(long focusId);

    /** 当前未结束的专注记录（约束 C-01 使用）。 */
    FocusRecord findActive(long userId);

    int end(long focusId, int duration);

    int todayMinutes(long userId);

    int todayCount(long userId);

    int totalMinutes(long userId);

    List<Map<String, Object>> recentDays(long userId, int days);

    int continuousDays(long userId);

    List<Map<String, Object>> listByUser(long userId, int limit);

    int countAll();

    int countToday();
}
