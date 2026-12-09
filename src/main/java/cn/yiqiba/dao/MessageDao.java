package cn.yiqiba.dao;

import java.util.List;
import java.util.Map;

public interface MessageDao {
    long send(long fromId, long toId, String content);

    List<Map<String, Object>> conversation(long me, long other);

    List<Map<String, Object>> conversations(long me);

    int markRead(long me, long other);

    int unreadCount(long me);

    long addNotice(Long userId, String type, String content, String link);

    List<Map<String, Object>> listNotices(long me);

    int markAllNoticesRead(long me);

    int unreadNoticeCount(long me);

    long addFeedback(long userId, String content);

    List<Map<String, Object>> listFeedback(long userId);

    List<Map<String, Object>> listAllFeedback();

    int handleFeedback(long feedbackId, String reply);

    int pendingFeedbackCount();
}
