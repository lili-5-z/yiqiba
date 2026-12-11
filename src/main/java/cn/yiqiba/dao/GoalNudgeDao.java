package cn.yiqiba.dao;

import java.util.List;
import java.util.Map;

/** 目标内互相提醒与鼓励徽章。 */
public interface GoalNudgeDao {

    long insert(long goalId, long fromId, long toId, String sticker, String content);

    int countToday(long goalId, long fromId, long toId);

    List<Map<String, Object>> recent(long goalId, int limit);
}
