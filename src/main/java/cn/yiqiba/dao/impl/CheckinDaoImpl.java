package cn.yiqiba.dao.impl;

import cn.yiqiba.dao.BaseDao;
import cn.yiqiba.dao.CheckinDao;
import cn.yiqiba.entity.Checkin;
import org.apache.commons.dbutils.handlers.MapListHandler;
import org.apache.commons.dbutils.handlers.ScalarHandler;

import java.util.List;
import java.util.Map;

public class CheckinDaoImpl extends BaseDao implements CheckinDao {

    @Override
    public long insert(Checkin checkin) {
        String sql = "INSERT INTO checkin(goal_id,user_id,check_date,streak_days) VALUES(?,?,?,?)";
        try {
            Number key = qr.insert(sql, new ScalarHandler<Number>(), checkin.getGoalId(), checkin.getUserId(),
                    checkin.getCheckDate(), checkin.getStreakDays());
            return key == null ? 0L : key.longValue();
        } catch (Exception e) {
            throw new RuntimeException("打卡失败", e);
        }
    }

    @Override
    public Checkin findLatest(long goalId, long userId) {
        try {
            return qr.query("SELECT * FROM checkin WHERE goal_id=? AND user_id=? ORDER BY check_date DESC LIMIT 1",
                    bean(Checkin.class), goalId, userId);
        } catch (Exception e) {
            throw new RuntimeException("查询打卡记录失败", e);
        }
    }

    @Override
    public boolean existsToday(long goalId, long userId) {
        try {
            Long n = qr.query("SELECT COUNT(*) FROM checkin WHERE goal_id=? AND user_id=? AND check_date=CURDATE()",
                    new ScalarHandler<Long>(), goalId, userId);
            return n != null && n > 0;
        } catch (Exception e) {
            throw new RuntimeException("查询今日打卡失败", e);
        }
    }

    @Override
    public boolean existsOn(long goalId, long userId, String date) {
        try {
            Long n = qr.query("SELECT COUNT(*) FROM checkin WHERE goal_id=? AND user_id=? AND check_date=?",
                    new ScalarHandler<Long>(), goalId, userId, date);
            return n != null && n > 0;
        } catch (Exception e) {
            throw new RuntimeException("查询当日打卡失败", e);
        }
    }

    @Override
    public int maxStreak(long goalId, long userId) {
        try {
            Long n = qr.query("SELECT CAST(COALESCE(MAX(streak_days),0) AS SIGNED) FROM checkin WHERE goal_id=? AND user_id=?",
                    new ScalarHandler<Long>(), goalId, userId);
            return n == null ? 0 : n.intValue();
        } catch (Exception e) {
            throw new RuntimeException("统计最长连续打卡失败", e);
        }
    }

    @Override
    public int totalDays(long goalId, long userId) {
        try {
            Long n = qr.query("SELECT COUNT(*) FROM checkin WHERE goal_id=? AND user_id=?",
                    new ScalarHandler<Long>(), goalId, userId);
            return n == null ? 0 : n.intValue();
        } catch (Exception e) {
            throw new RuntimeException("统计打卡天数失败", e);
        }
    }

    @Override
    public List<Map<String, Object>> leaderboard(long goalId) {
        try {
            return qr.query("SELECT u.user_id, u.nickname, COALESCE(MAX(c.streak_days),0) AS max_streak, "
                            + "COUNT(c.checkin_id) AS total_days, MAX(c.check_date)=CURDATE() AS today_done "
                            + "FROM goal_member m JOIN `user` u ON m.user_id=u.user_id "
                            + "LEFT JOIN checkin c ON c.goal_id=m.goal_id AND c.user_id=m.user_id "
                            + "WHERE m.goal_id=? GROUP BY u.user_id, u.nickname "
                            + "ORDER BY max_streak DESC, total_days DESC, m.join_time",
                    mapList(), goalId);
        } catch (Exception e) {
            throw new RuntimeException("查询打卡排行失败", e);
        }
    }

    @Override
    public int todayCheckins(long goalId) {
        try {
            Long n = qr.query("SELECT COUNT(*) FROM checkin WHERE goal_id=? AND check_date=CURDATE()",
                    new ScalarHandler<Long>(), goalId);
            return n == null ? 0 : n.intValue();
        } catch (Exception e) {
            throw new RuntimeException("统计今日打卡失败", e);
        }
    }

    @Override
    public int countAll() {
        try {
            Long n = qr.query("SELECT COUNT(*) FROM checkin", new ScalarHandler<Long>());
            return n == null ? 0 : n.intValue();
        } catch (Exception e) {
            throw new RuntimeException("统计打卡失败", e);
        }
    }

    @Override
    public int countToday() {
        try {
            Long n = qr.query("SELECT COUNT(*) FROM checkin WHERE check_date=CURDATE()", new ScalarHandler<Long>());
            return n == null ? 0 : n.intValue();
        } catch (Exception e) {
            throw new RuntimeException("统计今日打卡失败", e);
        }
    }
}
