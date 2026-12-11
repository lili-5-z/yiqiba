package cn.yiqiba.service;

import cn.yiqiba.dao.AdminDao;
import cn.yiqiba.dao.CheckinDao;
import cn.yiqiba.dao.FocusDao;
import cn.yiqiba.dao.GoalDao;
import cn.yiqiba.dao.PostDao;
import cn.yiqiba.dao.ReportDao;
import cn.yiqiba.dao.RoomDao;
import cn.yiqiba.dao.UserDao;
import cn.yiqiba.dao.impl.AdminDaoImpl;
import cn.yiqiba.dao.impl.CheckinDaoImpl;
import cn.yiqiba.dao.impl.FocusDaoImpl;
import cn.yiqiba.dao.impl.GoalDaoImpl;
import cn.yiqiba.dao.impl.PostDaoImpl;
import cn.yiqiba.dao.impl.ReportDaoImpl;
import cn.yiqiba.dao.impl.RoomDaoImpl;
import cn.yiqiba.dao.impl.UserDaoImpl;

import java.text.SimpleDateFormat;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;

/** 后台业务：统计概览、数据分析、用户列表与 CSV 导出。 */
public class AdminService {

    private final UserDao userDao = new UserDaoImpl();
    private final RoomDao roomDao = new RoomDaoImpl();
    private final FocusDao focusDao = new FocusDaoImpl();
    private final GoalDao goalDao = new GoalDaoImpl();
    private final CheckinDao checkinDao = new CheckinDaoImpl();
    private final ReportDao reportDao = new ReportDaoImpl();
    private final PostDao postDao = new PostDaoImpl();
    private final AdminDao adminDao = new AdminDaoImpl();

    public Map<String, Object> dashboard() {
        Map<String, Object> map = new LinkedHashMap<>();
        map.put("userCount", userDao.countAll());
        map.put("roomCount", roomDao.countAll());
        map.put("roomRunning", roomDao.countByStatus("IN_PROGRESS"));
        map.put("pendingRooms", roomDao.countByStatus("PENDING"));
        map.put("focusToday", focusDao.countToday());
        map.put("focusCount", focusDao.countAll());
        map.put("focusMinutes", adminDao.focusMinutesTotal());
        map.put("activeUsers7", adminDao.activeUsers(7));
        map.put("goalCount", goalDao.countAll());
        map.put("goalActive", goalDao.countActive());
        map.put("checkinToday", checkinDao.countToday());
        map.put("checkinCount", checkinDao.countAll());
        map.put("postCount", postDao.countAll());
        map.put("pendingPosts", postDao.countByStatus("PENDING"));
        map.put("pendingReports", reportDao.countPending());
        map.put("pendingFeedback", ServiceFactory.message().pendingFeedbackCount());
        return map;
    }

    public Map<String, Object> analytics(int days) {
        int range = days == 30 ? 30 : 7;
        Map<String, Object> map = new LinkedHashMap<>();
        map.put("days", range);
        List<Map<String, Object>> userSeries = adminDao.dailyUsers(range);
        List<Map<String, Object>> roomSeries = adminDao.dailyRooms(range);
        List<Map<String, Object>> postSeries = adminDao.dailyPosts(range);
        List<Map<String, Object>> focusSeries = adminDao.dailyFocusMinutes(range);
        map.put("userSeries", userSeries);
        map.put("roomSeries", roomSeries);
        map.put("postSeries", postSeries);
        map.put("focusSeries", focusSeries);
        map.put("activeUsers", adminDao.activeUsers(range));
        map.put("newUsers", sumSeries(userSeries));
        map.put("newRooms", sumSeries(roomSeries));
        map.put("newPosts", sumSeries(postSeries));
        map.put("focusMinutes", sumSeries(focusSeries));
        map.put("roomTypes", adminDao.roomTypeStats());
        return map;
    }

    private long sumSeries(List<Map<String, Object>> series) {
        long total = 0L;
        for (Map<String, Object> point : series) {
            Object value = point.get("count");
            if (value instanceof Number) {
                total += ((Number) value).longValue();
            }
        }
        return total;
    }

    public List<Map<String, Object>> logs(int limit) {
        return adminDao.listLogs(limit);
    }

    public void log(long adminId, String action, String targetType, Long targetId, String detail) {
        adminDao.insertLog(adminId, action, targetType, targetId, detail);
    }

    public String exportUsersCsv() {
        List<Map<String, Object>> users = userDao.listAll();
        SimpleDateFormat fmt = new SimpleDateFormat("yyyy-MM-dd HH:mm");
        StringBuilder sb = new StringBuilder();
        sb.append("用户ID,账号,昵称,邮箱,角色,状态,注册时间,最后登录\r\n");
        for (Map<String, Object> user : users) {
            sb.append(cell(user.get("user_id"))).append(',')
                    .append(cell(user.get("username"))).append(',')
                    .append(cell(user.get("nickname"))).append(',')
                    .append(cell(user.get("email"))).append(',')
                    .append(cell(user.get("role"))).append(',')
                    .append(cell(user.get("status"))).append(',')
                    .append(cell(user.get("create_time") instanceof java.util.Date
                            ? fmt.format((java.util.Date) user.get("create_time")) : null)).append(',')
                    .append(cell(user.get("last_login") instanceof java.util.Date
                            ? fmt.format((java.util.Date) user.get("last_login")) : null))
                    .append("\r\n");
        }
        return sb.toString();
    }

    private String cell(Object value) {
        if (value == null) {
            return "";
        }
        String text = String.valueOf(value).replace("\"", "\"\"");
        if (text.contains(",") || text.contains("\"") || text.contains("\n") || text.contains("\r")) {
            return "\"" + text + "\"";
        }
        return text;
    }
}
