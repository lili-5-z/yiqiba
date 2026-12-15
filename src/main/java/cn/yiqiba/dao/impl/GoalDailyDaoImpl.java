package cn.yiqiba.dao.impl;

import cn.yiqiba.dao.BaseDao;
import cn.yiqiba.dao.GoalDailyDao;
import org.apache.commons.dbutils.handlers.ScalarHandler;

import java.util.List;
import java.util.Map;

public class GoalDailyDaoImpl extends BaseDao implements GoalDailyDao {

    @Override
    public List<Map<String, Object>> listTodos(long goalId, long userId, String date) {
        try {
            return qr.query("SELECT todo_id, content, done FROM goal_todo "
                            + "WHERE goal_id=? AND user_id=? AND todo_date=? ORDER BY todo_id",
                    mapList(), goalId, userId, date);
        } catch (Exception e) {
            throw new RuntimeException("查询每日待办失败", e);
        }
    }

    @Override
    public List<Map<String, Object>> listMyTodos(long userId, String date) {
        try {
            return qr.query("SELECT t.todo_id, t.goal_id, t.content, "
                            + "CASE WHEN t.done=1 THEN '1' ELSE '0' END AS done, "
                            + "g.title AS goal_title "
                            + "FROM goal_todo t JOIN goal g ON g.goal_id=t.goal_id "
                            + "WHERE t.user_id=? AND t.todo_date=? "
                            + "ORDER BY t.done, t.todo_id",
                    mapList(), userId, date);
        } catch (Exception e) {
            throw new RuntimeException("查询我的待办失败", e);
        }
    }

    @Override
    public long addTodo(long goalId, long userId, String date, String content) {
        try {
            Number key = qr.insert("INSERT INTO goal_todo(goal_id,user_id,todo_date,content) VALUES(?,?,?,?)",
                    new ScalarHandler<Number>(), goalId, userId, date, content);
            return key == null ? 0L : key.longValue();
        } catch (Exception e) {
            throw new RuntimeException("添加待办失败", e);
        }
    }

    @Override
    public int setTodoDone(long todoId, long userId, String date, boolean done) {
        try {
            return qr.update("UPDATE goal_todo SET done=? WHERE todo_id=? AND user_id=? AND todo_date=?",
                    done ? 1 : 0, todoId, userId, date);
        } catch (Exception e) {
            throw new RuntimeException("更新待办失败", e);
        }
    }

    @Override
    public String findSummary(long goalId, long userId, String date) {
        try {
            return qr.query("SELECT summary FROM goal_daily WHERE goal_id=? AND user_id=? AND daily_date=?",
                    new ScalarHandler<String>(), goalId, userId, date);
        } catch (Exception e) {
            throw new RuntimeException("查询晚间总结失败", e);
        }
    }

    @Override
    public int saveSummary(long goalId, long userId, String date, String summary) {
        try {
            return qr.update("INSERT INTO goal_daily(goal_id,user_id,daily_date,summary) VALUES(?,?,?,?) "
                            + "ON DUPLICATE KEY UPDATE summary=VALUES(summary)",
                    goalId, userId, date, summary);
        } catch (Exception e) {
            throw new RuntimeException("保存晚间总结失败", e);
        }
    }

    @Override
    public List<Map<String, Object>> checkinDates(long goalId, long userId, String fromDate, String toDate) {
        try {
            return qr.query("SELECT check_date FROM checkin "
                            + "WHERE goal_id=? AND user_id=? AND check_date BETWEEN ? AND ?",
                    mapList(), goalId, userId, fromDate, toDate);
        } catch (Exception e) {
            throw new RuntimeException("查询打卡日期失败", e);
        }
    }

    @Override
    public List<Map<String, Object>> doneCounts(long goalId, long userId, String fromDate, String toDate) {
        try {
            return qr.query("SELECT todo_date, COUNT(*) AS done_count FROM goal_todo "
                            + "WHERE goal_id=? AND user_id=? AND done=1 AND todo_date BETWEEN ? AND ? "
                            + "GROUP BY todo_date",
                    mapList(), goalId, userId, fromDate, toDate);
        } catch (Exception e) {
            throw new RuntimeException("统计待办完成数失败", e);
        }
    }
}
