package cn.yiqiba.dao.impl;

import cn.yiqiba.dao.AdminDao;
import cn.yiqiba.dao.BaseDao;
import org.apache.commons.dbutils.handlers.ScalarHandler;

import java.util.List;
import java.util.Map;

public class AdminDaoImpl extends BaseDao implements AdminDao {

    @Override
    public List<Map<String, Object>> dailyUsers(int days) {
        return daily("SELECT DATE(create_time) day, COUNT(*) count FROM `user` "
                + "WHERE username<>'__deleted_user__' AND create_time>=DATE_SUB(CURDATE(), INTERVAL " + (days - 1) + " DAY) "
                + "GROUP BY DATE(create_time) ORDER BY day");
    }

    @Override
    public List<Map<String, Object>> dailyRooms(int days) {
        return daily("SELECT DATE(create_time) day, COUNT(*) count FROM room "
                + "WHERE create_time>=DATE_SUB(CURDATE(), INTERVAL " + (days - 1) + " DAY) "
                + "GROUP BY DATE(create_time) ORDER BY day");
    }

    @Override
    public List<Map<String, Object>> dailyPosts(int days) {
        return daily("SELECT DATE(create_time) day, COUNT(*) count FROM post "
                + "WHERE create_time>=DATE_SUB(CURDATE(), INTERVAL " + (days - 1) + " DAY) "
                + "GROUP BY DATE(create_time) ORDER BY day");
    }

    @Override
    public List<Map<String, Object>> dailyFocusMinutes(int days) {
        return daily("SELECT DATE(start_time) day, COALESCE(SUM(duration),0) count FROM focus_record "
                + "WHERE duration IS NOT NULL AND start_time>=DATE_SUB(CURDATE(), INTERVAL " + (days - 1) + " DAY) "
                + "GROUP BY DATE(start_time) ORDER BY day");
    }

    private List<Map<String, Object>> daily(String sql) {
        try {
            return qr.query(sql, mapList());
        } catch (Exception e) {
            throw new RuntimeException("查询趋势数据失败", e);
        }
    }

    @Override
    public long focusMinutesTotal() {
        try {
            Number n = qr.query("SELECT COALESCE(SUM(duration),0) FROM focus_record WHERE duration IS NOT NULL", new ScalarHandler<Number>());
            return n == null ? 0L : n.longValue();
        } catch (Exception e) {
            throw new RuntimeException("统计专注时长失败", e);
        }
    }

    @Override
    public long activeUsers(int days) {
        try {
            Long n = qr.query("SELECT COUNT(DISTINCT user_id) FROM `user` WHERE last_login>=DATE_SUB(NOW(), INTERVAL " + (days - 1) + " DAY)",
                    new ScalarHandler<Long>());
            return n == null ? 0L : n;
        } catch (Exception e) {
            throw new RuntimeException("统计活跃用户失败", e);
        }
    }

    @Override
    public List<Map<String, Object>> roomTypeStats() {
        try {
            return qr.query("SELECT room_type, COUNT(*) count FROM room GROUP BY room_type ORDER BY count DESC", mapList());
        } catch (Exception e) {
            throw new RuntimeException("统计房间类型失败", e);
        }
    }

    @Override
    public List<Map<String, Object>> listLogs(int limit) {
        try {
            return qr.query("SELECT l.*, u.nickname AS admin_name FROM admin_operation_log l "
                    + "JOIN `user` u ON l.admin_id=u.user_id ORDER BY l.log_id DESC LIMIT ?", mapList(), limit);
        } catch (Exception e) {
            throw new RuntimeException("查询操作日志失败", e);
        }
    }

    @Override
    public int insertLog(long adminId, String action, String targetType, Long targetId, String detail) {
        try {
            return qr.update("INSERT INTO admin_operation_log(admin_id,action,target_type,target_id,detail) VALUES(?,?,?,?,?)",
                    adminId, action, targetType, targetId, detail);
        } catch (Exception e) {
            throw new RuntimeException("记录操作日志失败", e);
        }
    }
}
