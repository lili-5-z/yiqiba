package cn.yiqiba.dao.impl;

import cn.yiqiba.dao.BaseDao;
import cn.yiqiba.dao.GoalDao;
import cn.yiqiba.entity.Goal;
import org.apache.commons.dbutils.handlers.MapHandler;
import org.apache.commons.dbutils.handlers.MapListHandler;
import org.apache.commons.dbutils.handlers.ScalarHandler;

import java.util.ArrayList;
import java.util.List;
import java.util.Map;

public class GoalDaoImpl extends BaseDao implements GoalDao {

    private static final String SELECT = "SELECT g.*, u.nickname AS creator_name, "
            + "(SELECT COUNT(*) FROM goal_member m WHERE m.goal_id=g.goal_id) AS member_count, "
            + "(SELECT COUNT(*) FROM checkin c WHERE c.goal_id=g.goal_id AND c.check_date=CURDATE()) AS today_checkins, "
            + "EXISTS(SELECT 1 FROM goal_member x WHERE x.goal_id=g.goal_id AND x.user_id=?) AS joined "
            + "FROM goal g JOIN `user` u ON g.creator_id=u.user_id ";

    @Override
    public long insert(Goal goal) {
        String sql = "INSERT INTO goal(creator_id,title,description,max_members,start_date,end_date,status) VALUES(?,?,?,?,?,?,?)";
        try {
            Number key = qr.insert(sql, new ScalarHandler<Number>(), goal.getCreatorId(), goal.getTitle(), goal.getDescription(),
                    goal.getMaxMembers(), goal.getStartDate(), goal.getEndDate(), goal.getStatus());
            return key == null ? 0L : key.longValue();
        } catch (Exception e) {
            throw new RuntimeException("创建目标失败", e);
        }
    }

    @Override
    public Goal findById(long goalId) {
        try {
            return qr.query("SELECT * FROM goal WHERE goal_id=?", bean(Goal.class), goalId);
        } catch (Exception e) {
            throw new RuntimeException("查询目标失败", e);
        }
    }

    @Override
    public Map<String, Object> findDetail(long goalId, long viewerId) {
        try {
            return qr.query(SELECT + "WHERE g.goal_id=?", map(), viewerId, goalId);
        } catch (Exception e) {
            throw new RuntimeException("查询目标详情失败", e);
        }
    }

    @Override
    public List<Map<String, Object>> listPublic(String keyword, long viewerId) {
        StringBuilder sql = new StringBuilder(SELECT);
        List<Object> params = new ArrayList<>();
        params.add(viewerId);
        if (keyword != null && !keyword.isEmpty()) {
            sql.append("WHERE g.title LIKE ? OR g.description LIKE ? ");
            params.add("%" + keyword + "%");
            params.add("%" + keyword + "%");
        }
        sql.append("ORDER BY g.goal_id DESC LIMIT 60");
        try {
            return qr.query(sql.toString(), mapList(), params.toArray());
        } catch (Exception e) {
            throw new RuntimeException("查询目标列表失败", e);
        }
    }

    @Override
    public List<Map<String, Object>> listMy(String keyword, long userId) {
        StringBuilder sql = new StringBuilder(SELECT)
                .append("WHERE (g.creator_id=? OR EXISTS(SELECT 1 FROM goal_member m WHERE m.goal_id=g.goal_id AND m.user_id=?)) ");
        List<Object> params = new ArrayList<>();
        params.add(userId); // SELECT 里的 joined 参数
        params.add(userId); // creator_id
        params.add(userId); // member.user_id
        if (keyword != null && !keyword.isEmpty()) {
            sql.append("AND (g.title LIKE ? OR g.description LIKE ?) ");
            params.add("%" + keyword + "%");
            params.add("%" + keyword + "%");
        }
        sql.append("ORDER BY g.goal_id DESC LIMIT 60");
        try {
            return qr.query(sql.toString(), mapList(), params.toArray());
        } catch (Exception e) {
            throw new RuntimeException("查询我的目标失败", e);
        }
    }

    @Override
    public List<Map<String, Object>> listAll() {
        try {
            return qr.query(SELECT + "ORDER BY g.goal_id DESC LIMIT 100", mapList(), 0L);
        } catch (Exception e) {
            throw new RuntimeException("查询目标列表失败", e);
        }
    }

    @Override
    public int addMember(long goalId, long userId) {
        try {
            return qr.update("INSERT IGNORE INTO goal_member(goal_id,user_id) VALUES(?,?)", goalId, userId);
        } catch (Exception e) {
            throw new RuntimeException("加入目标失败", e);
        }
    }

    @Override
    public boolean isMember(long goalId, long userId) {
        try {
            Long n = qr.query("SELECT COUNT(*) FROM goal_member WHERE goal_id=? AND user_id=?",
                    new ScalarHandler<Long>(), goalId, userId);
            return n != null && n > 0;
        } catch (Exception e) {
            throw new RuntimeException("查询目标成员失败", e);
        }
    }

    @Override
    public int memberCount(long goalId) {
        try {
            Long n = qr.query("SELECT COUNT(*) FROM goal_member WHERE goal_id=?", new ScalarHandler<Long>(), goalId);
            return n == null ? 0 : n.intValue();
        } catch (Exception e) {
            throw new RuntimeException("统计目标成员失败", e);
        }
    }

    @Override
    public List<Map<String, Object>> listMembers(long goalId) {
        try {
            return qr.query("SELECT u.user_id,u.nickname,m.join_time, "
                            + "COALESCE((SELECT MAX(c.streak_days) FROM checkin c WHERE c.goal_id=m.goal_id AND c.user_id=m.user_id),0) AS max_streak, "
                            + "COALESCE((SELECT SUM(c.streak_days) FROM checkin c WHERE c.goal_id=m.goal_id AND c.user_id=m.user_id),0) AS total_days "
                            + "FROM goal_member m JOIN `user` u ON m.user_id=u.user_id WHERE m.goal_id=? "
                            + "ORDER BY max_streak DESC, m.join_time",
                    mapList(), goalId);
        } catch (Exception e) {
            throw new RuntimeException("查询目标成员失败", e);
        }
    }

    @Override
    public int updateStatus(long goalId, String status) {
        try {
            return qr.update("UPDATE goal SET status=? WHERE goal_id=?", status, goalId);
        } catch (Exception e) {
            throw new RuntimeException("更新目标状态失败", e);
        }
    }

    @Override
    public int updateRoomId(long goalId, long roomId) {
        try {
            return qr.update("UPDATE goal SET room_id=? WHERE goal_id=?", roomId, goalId);
        } catch (Exception e) {
            throw new RuntimeException("关联目标房间失败", e);
        }
    }

    @Override
    public boolean isNudgeMuted(long goalId, long userId) {
        try {
            Long n = qr.query("SELECT COUNT(*) FROM goal_member WHERE goal_id=? AND user_id=? AND nudge_muted=1",
                    new ScalarHandler<Long>(), goalId, userId);
            return n != null && n > 0;
        } catch (Exception e) {
            throw new RuntimeException("查询提醒设置失败", e);
        }
    }

    @Override
    public int updateNudgeMuted(long goalId, long userId, boolean muted) {
        try {
            return qr.update("UPDATE goal_member SET nudge_muted=? WHERE goal_id=? AND user_id=?",
                    muted ? 1 : 0, goalId, userId);
        } catch (Exception e) {
            throw new RuntimeException("更新提醒设置失败", e);
        }
    }

    @Override
    public int countAll() {
        try {
            Long n = qr.query("SELECT COUNT(*) FROM goal", new ScalarHandler<Long>());
            return n == null ? 0 : n.intValue();
        } catch (Exception e) {
            throw new RuntimeException("统计目标失败", e);
        }
    }

    @Override
    public int countActive() {
        try {
            Long n = qr.query("SELECT COUNT(*) FROM goal WHERE status='IN_PROGRESS'", new ScalarHandler<Long>());
            return n == null ? 0 : n.intValue();
        } catch (Exception e) {
            throw new RuntimeException("统计进行中目标失败", e);
        }
    }
}
