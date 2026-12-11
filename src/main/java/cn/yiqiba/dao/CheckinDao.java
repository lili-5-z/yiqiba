package cn.yiqiba.dao;

import cn.yiqiba.entity.Checkin;

import java.util.List;
import java.util.Map;

public interface CheckinDao {
    long insert(Checkin checkin);

    /** 某用户在目标下最近一次打卡。 */
    Checkin findLatest(long goalId, long userId);

    boolean existsToday(long goalId, long userId);

    boolean existsOn(long goalId, long userId, String date);

    int maxStreak(long goalId, long userId);

    int totalDays(long goalId, long userId);

    List<Map<String, Object>> leaderboard(long goalId);

    int todayCheckins(long goalId);

    int countAll();

    int countToday();
}
