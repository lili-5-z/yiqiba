package cn.yiqiba.dao;

import java.util.List;
import java.util.Map;

/** 目标每日闭环：待办与晚间总结（按目标 + 用户 + 日期隔离）。 */
public interface GoalDailyDao {

    List<Map<String, Object>> listTodos(long goalId, long userId, String date);

    /** 跨目标查询某用户某天的待办（附带目标名称），用于目标页待办面板。 */
    List<Map<String, Object>> listMyTodos(long userId, String date);

    long addTodo(long goalId, long userId, String date, String content);

    int setTodoDone(long todoId, long userId, String date, boolean done);

    String findSummary(long goalId, long userId, String date);

    int saveSummary(long goalId, long userId, String date, String summary);

    List<Map<String, Object>> checkinDates(long goalId, long userId, String fromDate, String toDate);

    List<Map<String, Object>> doneCounts(long goalId, long userId, String fromDate, String toDate);
}
