package cn.yiqiba.dao;

import cn.yiqiba.util.JdbcUtils;
import org.apache.commons.dbutils.QueryRunner;
import org.apache.commons.dbutils.handlers.MapListHandler;
import org.apache.commons.dbutils.handlers.ScalarHandler;

import java.sql.SQLException;
import java.util.ArrayList;
import java.util.List;
import java.util.Map;

/**
 * 伴伴对话持久化：会话按「登录用户 或 访客标识」隔离，绝不跨用户读取。
 */
public class AssistantDao {

    private final QueryRunner qr = new QueryRunner(JdbcUtils.getDataSource());

    public long createSession(long userId, String visitorKey, String title) throws SQLException {
        Number key = qr.insert(
                "INSERT INTO ai_chat_session(user_id,visitor_key,title) VALUES(?,?,?)",
                new ScalarHandler<Number>(),
                userId, visitorKey == null ? "" : visitorKey, title);
        return key == null ? 0L : key.longValue();
    }

    public List<Map<String, Object>> listSessions(long userId, String visitorKey) throws SQLException {
        return qr.query(
                "SELECT session_id,title,created_at,updated_at FROM ai_chat_session "
                        + "WHERE user_id=? AND visitor_key=? ORDER BY updated_at DESC, session_id DESC LIMIT 50",
                new MapListHandler(), userId, visitorKey == null ? "" : visitorKey);
    }

    /** 校验会话归属，防止通过猜 session_id 读到别人的聊天记录。 */
    public Map<String, Object> findSession(long sessionId, long userId, String visitorKey) throws SQLException {
        List<Map<String, Object>> rows = qr.query(
                "SELECT session_id,title,user_id,visitor_key FROM ai_chat_session "
                        + "WHERE session_id=? AND user_id=? AND visitor_key=?",
                new MapListHandler(), sessionId, userId, visitorKey == null ? "" : visitorKey);
        return rows.isEmpty() ? null : rows.get(0);
    }

    public void renameSession(long sessionId, String title) throws SQLException {
        qr.update("UPDATE ai_chat_session SET title=? WHERE session_id=?", title, sessionId);
    }

    public void deleteSession(long sessionId, long userId, String visitorKey) throws SQLException {
        Map<String, Object> session = findSession(sessionId, userId, visitorKey);
        if (session == null) {
            return;
        }
        qr.update("DELETE FROM ai_chat_message WHERE session_id=?", sessionId);
        qr.update("DELETE FROM ai_chat_session WHERE session_id=?", sessionId);
    }

    public long addMessage(long sessionId, String role, String content,
                           String recommendations, String mode) throws SQLException {
        Number key = qr.insert(
                "INSERT INTO ai_chat_message(session_id,role,content,recommendations,mode) VALUES(?,?,?,?,?)",
                new ScalarHandler<Number>(), sessionId, role, content, recommendations, mode);
        return key == null ? 0L : key.longValue();
    }

    /** 最近 limit 条，按时间正序返回（供前端直接渲染 + 作为 AI 上下文）。 */
    public List<Map<String, Object>> listMessages(long sessionId, int limit) throws SQLException {
        List<Map<String, Object>> rows = qr.query(
                "SELECT message_id,role,content,recommendations,mode,created_at FROM ai_chat_message "
                        + "WHERE session_id=? ORDER BY message_id DESC LIMIT ?",
                new MapListHandler(), sessionId, limit);
        List<Map<String, Object>> result = new ArrayList<>(rows.size());
        for (int i = rows.size() - 1; i >= 0; i--) {
            result.add(rows.get(i));
        }
        return result;
    }

    public void touchSession(long sessionId) throws SQLException {
        qr.update("UPDATE ai_chat_session SET updated_at=NOW() WHERE session_id=?", sessionId);
    }
}
