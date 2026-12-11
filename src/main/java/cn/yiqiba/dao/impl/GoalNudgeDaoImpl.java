package cn.yiqiba.dao.impl;

import cn.yiqiba.dao.BaseDao;
import cn.yiqiba.dao.GoalNudgeDao;
import org.apache.commons.dbutils.handlers.ScalarHandler;

import java.util.List;
import java.util.Map;

public class GoalNudgeDaoImpl extends BaseDao implements GoalNudgeDao {

    @Override
    public long insert(long goalId, long fromId, long toId, String sticker, String content) {
        try {
            Number key = qr.insert("INSERT INTO goal_nudge(goal_id,from_id,to_id,sticker,content) VALUES(?,?,?,?,?)",
                    new ScalarHandler<Number>(), goalId, fromId, toId, sticker, content);
            return key == null ? 0L : key.longValue();
        } catch (Exception e) {
            throw new RuntimeException("发送提醒失败", e);
        }
    }

    @Override
    public int countToday(long goalId, long fromId, long toId) {
        try {
            Long n = qr.query("SELECT COUNT(*) FROM goal_nudge WHERE goal_id=? AND from_id=? AND to_id=? "
                            + "AND DATE(create_time)=CURDATE()",
                    new ScalarHandler<Long>(), goalId, fromId, toId);
            return n == null ? 0 : n.intValue();
        } catch (Exception e) {
            throw new RuntimeException("统计今日提醒失败", e);
        }
    }

    @Override
    public List<Map<String, Object>> recent(long goalId, int limit) {
        try {
            return qr.query("SELECT n.*, fu.nickname AS from_name, tu.nickname AS to_name "
                            + "FROM goal_nudge n "
                            + "JOIN `user` fu ON n.from_id=fu.user_id "
                            + "JOIN `user` tu ON n.to_id=tu.user_id "
                            + "WHERE n.goal_id=? ORDER BY n.nudge_id DESC LIMIT ?",
                    mapList(), goalId, limit);
        } catch (Exception e) {
            throw new RuntimeException("查询应援墙失败", e);
        }
    }
}
