package cn.yiqiba.dao.impl;

import cn.yiqiba.dao.BaseDao;
import cn.yiqiba.dao.MessageDao;
import org.apache.commons.dbutils.handlers.ScalarHandler;

import java.util.List;
import java.util.Map;

public class MessageDaoImpl extends BaseDao implements MessageDao {

    @Override
    public long send(long fromId, long toId, String content,
                     String mediaUrl, String mediaType,
                     String attachmentUrl, String attachmentName, String audioUrl) {
        try {
            Number key = qr.insert("INSERT INTO private_message(from_id,to_id,content,media_url,media_type,"
                            + "attachment_url,attachment_name,audio_url) VALUES(?,?,?,?,?,?,?,?)",
                    new ScalarHandler<Number>(), fromId, toId, content,
                    mediaUrl, mediaType, attachmentUrl, attachmentName, audioUrl);
            return key == null ? 0L : key.longValue();
        } catch (Exception e) {
            throw new RuntimeException("发送私信失败", e);
        }
    }

    @Override
    public Map<String, Object> findById(long messageId) {
        try {
            return qr.query("SELECT * FROM private_message WHERE message_id=?", map(), messageId);
        } catch (Exception e) {
            throw new RuntimeException("查询私信失败", e);
        }
    }

    @Override
    public List<Map<String, Object>> conversation(long me, long other) {
        String sql = "SELECT m.*, fu.nickname AS from_name, fu.avatar AS from_avatar, "
                + "tu.nickname AS to_name, tu.avatar AS to_avatar "
                + "FROM private_message m "
                + "JOIN `user` fu ON m.from_id=fu.user_id "
                + "JOIN `user` tu ON m.to_id=tu.user_id "
                + "WHERE (m.from_id=? AND m.to_id=?) OR (m.from_id=? AND m.to_id=?) "
                + "ORDER BY m.message_id ASC LIMIT 100";
        try {
            return qr.query(sql, mapList(), me, other, other, me);
        } catch (Exception e) {
            throw new RuntimeException("查询私信失败", e);
        }
    }

    @Override
    public List<Map<String, Object>> conversations(long me) {
        String sql = "SELECT m.*, "
                + "CASE WHEN m.from_id=? THEN m.to_id ELSE m.from_id END AS other_id, "
                + "u.nickname AS other_name, u.avatar AS other_avatar, "
                + "CASE WHEN m.audio_url IS NOT NULL THEN '[语音]' "
                + "WHEN m.media_type='IMAGE' THEN '[图片]' "
                + "WHEN m.attachment_url IS NOT NULL THEN '[文件]' "
                + "ELSE m.content END AS preview "
                + "FROM private_message m "
                + "JOIN `user` u ON u.user_id = CASE WHEN m.from_id=? THEN m.to_id ELSE m.from_id END "
                + "WHERE m.message_id IN ("
                + "  SELECT MAX(message_id) FROM private_message "
                + "  WHERE from_id=? OR to_id=? "
                + "  GROUP BY CASE WHEN from_id=? THEN to_id ELSE from_id END"
                + ") ORDER BY m.message_id DESC";
        try {
            return qr.query(sql, mapList(), me, me, me, me, me);
        } catch (Exception e) {
            throw new RuntimeException("查询会话列表失败", e);
        }
    }

    @Override
    public int markRead(long me, long other) {
        try {
            return qr.update("UPDATE private_message SET is_read=1 WHERE to_id=? AND from_id=? AND is_read=0",
                    me, other);
        } catch (Exception e) {
            throw new RuntimeException("标记已读失败", e);
        }
    }

    @Override
    public int unreadCount(long me) {
        try {
            Long n = qr.query("SELECT COUNT(*) FROM private_message WHERE to_id=? AND is_read=0",
                    new ScalarHandler<Long>(), me);
            return n == null ? 0 : n.intValue();
        } catch (Exception e) {
            throw new RuntimeException("统计未读私信失败", e);
        }
    }

    @Override
    public long addNotice(Long userId, String type, String content, String link) {
        try {
            Number key = qr.insert("INSERT INTO user_notice(user_id,type,content,link) VALUES(?,?,?,?)",
                    new ScalarHandler<Number>(), userId, type, content, link);
            return key == null ? 0L : key.longValue();
        } catch (Exception e) {
            throw new RuntimeException("写入通知失败", e);
        }
    }

    @Override
    public long addAnnouncement(String title, String content, String level) {
        try {
            Number key = qr.insert("INSERT INTO user_notice(user_id,type,title,level,content,link) "
                            + "VALUES(NULL,'SYSTEM',?,?,?,NULL)",
                    new ScalarHandler<Number>(), title, level, content);
            return key == null ? 0L : key.longValue();
        } catch (Exception e) {
            throw new RuntimeException("发布公告失败", e);
        }
    }

    @Override
    public List<Map<String, Object>> listNotices(long me) {
        try {
            return qr.query("SELECT * FROM user_notice WHERE user_id=? OR user_id IS NULL "
                    + "ORDER BY notice_id DESC LIMIT 50", mapList(), me);
        } catch (Exception e) {
            throw new RuntimeException("查询通知失败", e);
        }
    }

    @Override
    public List<Map<String, Object>> listAnnouncements() {
        try {
            return qr.query("SELECT * FROM user_notice WHERE user_id IS NULL AND type='SYSTEM' "
                    + "ORDER BY notice_id DESC LIMIT 100", mapList());
        } catch (Exception e) {
            throw new RuntimeException("查询公告失败", e);
        }
    }

    @Override
    public int deleteAnnouncement(long noticeId) {
        try {
            return qr.update("DELETE FROM user_notice WHERE notice_id=? AND user_id IS NULL AND type='SYSTEM'", noticeId);
        } catch (Exception e) {
            throw new RuntimeException("删除公告失败", e);
        }
    }

    @Override
    public int markAllNoticesRead(long me) {
        try {
            return qr.update("UPDATE user_notice SET is_read=1 WHERE (user_id=? OR user_id IS NULL) AND is_read=0", me);
        } catch (Exception e) {
            throw new RuntimeException("标记通知已读失败", e);
        }
    }

    @Override
    public int unreadNoticeCount(long me) {
        try {
            Long n = qr.query("SELECT COUNT(*) FROM user_notice WHERE (user_id=? OR user_id IS NULL) AND is_read=0",
                    new ScalarHandler<Long>(), me);
            return n == null ? 0 : n.intValue();
        } catch (Exception e) {
            throw new RuntimeException("统计未读通知失败", e);
        }
    }

    @Override
    public long addFeedback(long userId, String content) {
        try {
            Number key = qr.insert("INSERT INTO feedback(user_id,content) VALUES(?,?)",
                    new ScalarHandler<Number>(), userId, content);
            return key == null ? 0L : key.longValue();
        } catch (Exception e) {
            throw new RuntimeException("提交反馈失败", e);
        }
    }

    @Override
    public List<Map<String, Object>> listFeedback(long userId) {
        try {
            return qr.query("SELECT * FROM feedback WHERE user_id=? ORDER BY feedback_id DESC LIMIT 50",
                    mapList(), userId);
        } catch (Exception e) {
            throw new RuntimeException("查询反馈失败", e);
        }
    }

    @Override
    public List<Map<String, Object>> listAllFeedback() {
        try {
            return qr.query("SELECT f.*, u.nickname FROM feedback f JOIN `user` u ON f.user_id=u.user_id "
                    + "ORDER BY (f.status='PENDING') DESC, f.feedback_id DESC LIMIT 100", mapList());
        } catch (Exception e) {
            throw new RuntimeException("查询反馈列表失败", e);
        }
    }

    @Override
    public int handleFeedback(long feedbackId, String reply) {
        try {
            String text = reply == null || reply.trim().isEmpty() ? null : reply.trim();
            return qr.update("UPDATE feedback SET status='HANDLED', reply=?, handle_time=NOW() WHERE feedback_id=?",
                    text, feedbackId);
        } catch (Exception e) {
            throw new RuntimeException("处理反馈失败", e);
        }
    }

    @Override
    public int pendingFeedbackCount() {
        try {
            Long n = qr.query("SELECT COUNT(*) FROM feedback WHERE status='PENDING'", new ScalarHandler<Long>());
            return n == null ? 0 : n.intValue();
        } catch (Exception e) {
            throw new RuntimeException("统计待处理反馈失败", e);
        }
    }
}
