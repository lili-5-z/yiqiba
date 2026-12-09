package cn.yiqiba.service;

import cn.yiqiba.dao.CheckinDao;
import cn.yiqiba.dao.FocusDao;
import cn.yiqiba.dao.GoalDao;
import cn.yiqiba.dao.PostDao;
import cn.yiqiba.dao.ReportDao;
import cn.yiqiba.dao.RoomDao;
import cn.yiqiba.dao.UserDao;
import cn.yiqiba.dao.VerifyDao;
import cn.yiqiba.dao.impl.CheckinDaoImpl;
import cn.yiqiba.dao.impl.FocusDaoImpl;
import cn.yiqiba.dao.impl.GoalDaoImpl;
import cn.yiqiba.dao.impl.PostDaoImpl;
import cn.yiqiba.dao.impl.ReportDaoImpl;
import cn.yiqiba.dao.impl.RoomDaoImpl;
import cn.yiqiba.dao.impl.UserDaoImpl;
import cn.yiqiba.dao.impl.VerifyDaoImpl;

import java.text.SimpleDateFormat;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;

/** 后台业务：统计概览、用户列表、CSV 导出与举报处理。 */
public class AdminService {

    private final UserDao userDao = new UserDaoImpl();
    private final RoomDao roomDao = new RoomDaoImpl();
    private final FocusDao focusDao = new FocusDaoImpl();
    private final GoalDao goalDao = new GoalDaoImpl();
    private final CheckinDao checkinDao = new CheckinDaoImpl();
    private final ReportDao reportDao = new ReportDaoImpl();
    private final VerifyDao verifyDao = new VerifyDaoImpl();
    private final PostDao postDao = new PostDaoImpl();

    public Map<String, Object> dashboard() {
        Map<String, Object> map = new LinkedHashMap<>();
        map.put("userCount", userDao.countAll());
        map.put("roomCount", roomDao.countAll());
        map.put("roomRunning", roomDao.countByStatus("IN_PROGRESS"));
        map.put("pendingRooms", roomDao.countByStatus("PENDING"));
        map.put("focusToday", focusDao.countToday());
        map.put("focusCount", focusDao.countAll());
        map.put("goalCount", goalDao.countAll());
        map.put("goalActive", goalDao.countActive());
        map.put("checkinToday", checkinDao.countToday());
        map.put("checkinCount", checkinDao.countAll());
        map.put("postCount", postDao.countAll());
        map.put("pendingPosts", postDao.countByStatus("PENDING"));
        map.put("pendingVerifies", verifyDao.countPending());
        map.put("pendingReports", reportDao.countPending());
        return map;
    }

    public String exportUsersCsv() {
        List<Map<String, Object>> users = userDao.listAll();
        SimpleDateFormat fmt = new SimpleDateFormat("yyyy-MM-dd HH:mm");
        StringBuilder sb = new StringBuilder();
        sb.append("用户ID,账号,昵称,学号,角色,认证状态,注册时间\r\n");
        for (Map<String, Object> user : users) {
            sb.append(cell(user.get("user_id"))).append(',')
                    .append(cell(user.get("username"))).append(',')
                    .append(cell(user.get("nickname"))).append(',')
                    .append(cell(user.get("student_no"))).append(',')
                    .append(cell(user.get("role"))).append(',')
                    .append(cell(user.get("verify_status"))).append(',')
                    .append(cell(user.get("create_time") instanceof java.util.Date
                            ? fmt.format((java.util.Date) user.get("create_time")) : null))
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
