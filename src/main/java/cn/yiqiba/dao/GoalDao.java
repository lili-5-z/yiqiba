package cn.yiqiba.dao;

import cn.yiqiba.entity.Goal;

import java.util.List;
import java.util.Map;

public interface GoalDao {
    long insert(Goal goal);

    Goal findById(long goalId);

    Map<String, Object> findDetail(long goalId, long viewerId);

    List<Map<String, Object>> listPublic(String keyword, long viewerId);

    List<Map<String, Object>> listMy(String keyword, long userId);

    List<Map<String, Object>> listAll();

    int addMember(long goalId, long userId);

    boolean isMember(long goalId, long userId);

    int memberCount(long goalId);

    List<Map<String, Object>> listMembers(long goalId);

    int updateStatus(long goalId, String status);

    int updateRoomId(long goalId, long roomId);

    boolean isNudgeMuted(long goalId, long userId);

    int updateNudgeMuted(long goalId, long userId, boolean muted);

    int countAll();

    int countActive();
}
