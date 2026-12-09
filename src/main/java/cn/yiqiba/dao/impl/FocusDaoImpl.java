package cn.yiqiba.dao.impl;

import cn.yiqiba.dao.BaseDao;
import cn.yiqiba.dao.FocusDao;
import cn.yiqiba.entity.FocusRecord;
import org.apache.commons.dbutils.handlers.MapListHandler;
import org.apache.commons.dbutils.handlers.ScalarHandler;

import java.sql.Date;
import java.time.LocalDate;
import java.util.List;
import java.util.Map;

public class FocusDaoImpl extends BaseDao implements FocusDao {

    @Override
    public long insert(FocusRecord record) {
        String sql = "INSERT INTO focus_record(user_id,room_id,plan_minutes,start_time) VALUES(?,?,?,NOW())";
        try {
            Number key = qr.insert(sql, new ScalarHandler<Number>(), record.getUserId(), record.getRoomId(),
                    record.getPlanMinutes() == null ? 25 : record.getPlanMinutes());
            return key == null ? 0L : key.longValue();
        } catch (Exception e) {
            throw new RuntimeException("开始专注失败", e);
        }
    }

    @Override
    public FocusRecord findById(long focusId) {
        try {
            return qr.query("SELECT * FROM focus_record WHERE focus_id=?", bean(FocusRecord.class), focusId);
        } catch (Exception e) {
            throw new RuntimeException("查询专注记录失败", e);
        }
    }

    @Override
    public FocusRecord findActive(long userId) {
        try {
            return qr.query("SELECT * FROM focus_record WHERE user_id=? AND end_time IS NULL ORDER BY focus_id DESC LIMIT 1",
                    bean(FocusRecord.class), userId);
        } catch (Exception e) {
            throw new RuntimeException("查询进行中的专注失败", e);
        }
    }

    @Override
    public int end(long focusId, int duration) {
        try {
            return qr.update("UPDATE focus_record SET end_time=NOW(), duration=? WHERE focus_id=? AND end_time IS NULL",
                    duration, focusId);
        } catch (Exception e) {
            throw new RuntimeException("结束专注失败", e);
        }
    }

    @Override
    public int todayMinutes(long userId) {
        try {
            Long n = qr.query("SELECT CAST(COALESCE(SUM(duration),0) AS SIGNED) FROM focus_record WHERE user_id=? AND DATE(start_time)=CURDATE()",
                    new ScalarHandler<Long>(), userId);
            return n == null ? 0 : n.intValue();
        } catch (Exception e) {
            throw new RuntimeException("统计今日专注失败", e);
        }
    }

    @Override
    public int todayCount(long userId) {
        try {
            // 只统计已完成（有实际时长）的轮次，避免刚开始的会话被当成一轮
            Long n = qr.query("SELECT COUNT(*) FROM focus_record WHERE user_id=? AND duration IS NOT NULL "
                    + "AND DATE(start_time)=CURDATE()", new ScalarHandler<Long>(), userId);
            return n == null ? 0 : n.intValue();
        } catch (Exception e) {
            throw new RuntimeException("统计今日专注次数失败", e);
        }
    }

    @Override
    public int totalMinutes(long userId) {
        try {
            Long n = qr.query("SELECT CAST(COALESCE(SUM(duration),0) AS SIGNED) FROM focus_record WHERE user_id=?",
                    new ScalarHandler<Long>(), userId);
            return n == null ? 0 : n.intValue();
        } catch (Exception e) {
            throw new RuntimeException("统计累计专注失败", e);
        }
    }

    @Override
    public List<Map<String, Object>> recentDays(long userId, int days) {
        try {
            return qr.query("SELECT DATE(start_time) d, COALESCE(SUM(duration),0) mins FROM focus_record "
                            + "WHERE user_id=? AND duration IS NOT NULL AND start_time>=DATE_SUB(CURDATE(), INTERVAL ? DAY) "
                            + "GROUP BY DATE(start_time) ORDER BY d",
                    mapList(), userId, days);
        } catch (Exception e) {
            throw new RuntimeException("统计近七日专注失败", e);
        }
    }

    @Override
    public int continuousDays(long userId) {
        List<Map<String, Object>> rows;
        try {
            rows = qr.query("SELECT DISTINCT DATE(start_time) d FROM focus_record "
                    + "WHERE user_id=? AND duration IS NOT NULL ORDER BY d DESC", mapList(), userId);
        } catch (Exception e) {
            throw new RuntimeException("统计连续专注失败", e);
        }
        LocalDate expected = LocalDate.now();
        int count = 0;
        for (Map<String, Object> row : rows) {
            Object value = row.get("d");
            if (!(value instanceof Date)) {
                continue;
            }
            LocalDate date = ((Date) value).toLocalDate();
            if (count == 0 && date.equals(expected.minusDays(1))) {
                expected = date;
                count++;
            } else if (date.equals(expected)) {
                expected = date.minusDays(1);
                count++;
            } else {
                break;
            }
        }
        return count;
    }

    @Override
    public List<Map<String, Object>> listByUser(long userId, int limit) {
        try {
            return qr.query("SELECT f.*, r.title AS room_title FROM focus_record f LEFT JOIN room r ON f.room_id=r.room_id "
                    + "WHERE f.user_id=? ORDER BY f.focus_id DESC LIMIT ?", mapList(), userId, limit);
        } catch (Exception e) {
            throw new RuntimeException("查询专注记录失败", e);
        }
    }

    @Override
    public int countAll() {
        try {
            Long n = qr.query("SELECT COUNT(*) FROM focus_record", new ScalarHandler<Long>());
            return n == null ? 0 : n.intValue();
        } catch (Exception e) {
            throw new RuntimeException("统计专注记录失败", e);
        }
    }

    @Override
    public int countToday() {
        try {
            Long n = qr.query("SELECT COUNT(*) FROM focus_record WHERE DATE(start_time)=CURDATE()", new ScalarHandler<Long>());
            return n == null ? 0 : n.intValue();
        } catch (Exception e) {
            throw new RuntimeException("统计今日专注失败", e);
        }
    }
}
