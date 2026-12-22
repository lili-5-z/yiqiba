package cn.yiqiba.dao.impl;

import cn.yiqiba.dao.BaseDao;
import cn.yiqiba.dao.RoomDao;
import cn.yiqiba.entity.Room;
import cn.yiqiba.util.JdbcUtils;
import org.apache.commons.dbutils.QueryRunner;
import org.apache.commons.dbutils.handlers.MapHandler;
import org.apache.commons.dbutils.handlers.MapListHandler;
import org.apache.commons.dbutils.handlers.ScalarHandler;

import java.sql.Connection;
import java.sql.SQLException;
import java.util.Collections;
import java.util.List;
import java.util.Map;

public class RoomDaoImpl extends BaseDao implements RoomDao {

    /** 公共房间查询片段：计算实时进度、房主昵称、成员数、当前用户是否已加入。 */
    private static final String SELECT = "SELECT r.*, u.nickname AS owner_name, "
            + "(SELECT COUNT(*) FROM room_member m WHERE m.room_id=r.room_id) AS member_count, "
            + "GREATEST(0, r.progress_sec + IF(r.playing=1, TIMESTAMPDIFF(SECOND, r.update_time, NOW()), 0)) AS live_progress, "
            + "EXISTS(SELECT 1 FROM room_member x WHERE x.room_id=r.room_id AND x.user_id=?) AS joined "
            + "FROM room r JOIN `user` u ON r.owner_id=u.user_id ";

    @Override
    public long insert(Room room) {
        String sql = "INSERT INTO room(owner_id,room_type,title,description,content_ref,content_title,max_members,status,start_time,end_time) "
                + "VALUES(?,?,?,?,?,?,?,?,?,?)";
        try {
            Number key = qr.insert(sql, new ScalarHandler<Number>(), room.getOwnerId(), room.getRoomType(), room.getTitle(),
                    room.getDescription(), room.getContentRef(), room.getContentTitle(), room.getMaxMembers(),
                    room.getStatus(), room.getStartTime(), room.getEndTime());
            return key == null ? 0L : key.longValue();
        } catch (Exception e) {
            throw new RuntimeException("创建房间失败", e);
        }
    }

    @Override
    public int update(Room room) {
        String sql = "UPDATE room SET room_type=?, title=?, description=?, content_ref=?, content_title=?, "
                + "max_members=?, status=?, reject_reason=?, start_time=?, end_time=? WHERE room_id=?";
        try {
            return qr.update(sql, room.getRoomType(), room.getTitle(), room.getDescription(),
                    room.getContentRef(), room.getContentTitle(), room.getMaxMembers(), room.getStatus(),
                    room.getRejectReason(), room.getStartTime(), room.getEndTime(), room.getRoomId());
        } catch (Exception e) {
            throw new RuntimeException("更新房间失败", e);
        }
    }

    @Override
    public int deleteRoomCascade(long roomId) {
        Connection conn = null;
        boolean oldAutoCommit = false;
        try {
            conn = JdbcUtils.getConnection();
            oldAutoCommit = conn.getAutoCommit();
            conn.setAutoCommit(false);
            QueryRunner runner = new QueryRunner();
            // 顺序遵循外键依赖：先删投票/阅读进度，再删队列/书籍，最后删房间本体。
            runner.update(conn, "DELETE FROM room_queue_vote WHERE queue_id IN (SELECT id FROM room_queue WHERE room_id=?)", roomId);
            runner.update(conn, "DELETE FROM room_read_progress WHERE room_id=?", roomId);
            runner.update(conn, "DELETE FROM room_queue WHERE room_id=?", roomId);
            runner.update(conn, "DELETE FROM room_book WHERE room_id=?", roomId);
            runner.update(conn, "DELETE FROM room_member WHERE room_id=?", roomId);
            runner.update(conn, "DELETE FROM focus_record WHERE room_id=?", roomId);
            runner.update(conn, "DELETE FROM room_chat WHERE room_id=?", roomId);
            runner.update(conn, "DELETE FROM room_stroke WHERE room_id=?", roomId);
            runner.update(conn, "DELETE FROM room_locker WHERE room_id=?", roomId);
            // 目标与动态只是引用房间，删房后保留内容本身。
            runner.update(conn, "UPDATE goal SET room_id=NULL WHERE room_id=?", roomId);
            runner.update(conn, "UPDATE post SET room_id=NULL WHERE room_id=?", roomId);
            int rows = runner.update(conn, "DELETE FROM room WHERE room_id=?", roomId);
            conn.commit();
            return rows;
        } catch (SQLException e) {
            if (conn != null) {
                try { conn.rollback(); } catch (SQLException ignored) { }
            }
            throw new RuntimeException("删除房间失败", e);
        } finally {
            if (conn != null) {
                try { conn.setAutoCommit(oldAutoCommit); } catch (SQLException ignored) { }
            }
            JdbcUtils.close(conn);
        }
    }

    @Override
    public Room findById(long roomId) {
        try {
            return qr.query("SELECT * FROM room WHERE room_id=?", bean(Room.class), roomId);
        } catch (Exception e) {
            throw new RuntimeException("查询房间失败", e);
        }
    }

    @Override
    public Map<String, Object> findDetail(long roomId, long viewerId) {
        try {
            return qr.query(SELECT + "WHERE r.room_id=?", map(), viewerId, roomId);
        } catch (Exception e) {
            throw new RuntimeException("查询房间详情失败", e);
        }
    }

    /** 追加房间列表筛选条件（不含 status 基础条件）。viewerId 仅在 mine 筛选时使用。 */
    private void appendFilters(StringBuilder where, java.util.List<Object> params,
                               String roomType, String keyword, String filter, long viewerId) {
        if (roomType != null && !roomType.isEmpty()) {
            where.append("AND r.room_type=? ");
            params.add(roomType);
        }
        if (keyword != null && !keyword.isEmpty()) {
            where.append("AND (r.title LIKE ? OR r.description LIKE ?) ");
            params.add("%" + keyword + "%");
            params.add("%" + keyword + "%");
        }
        if ("active".equals(filter)) {
            where.append("AND r.status='IN_PROGRESS' ");
        } else if ("available".equals(filter)) {
            where.append("AND (SELECT COUNT(*) FROM room_member m2 WHERE m2.room_id=r.room_id) < r.max_members ");
        } else if ("mine".equals(filter) && viewerId > 0) {
            where.append("AND (r.owner_id=? OR EXISTS(SELECT 1 FROM room_member mm "
                    + "WHERE mm.room_id=r.room_id AND mm.user_id=?)) ");
            params.add(viewerId);
            params.add(viewerId);
        }
    }

    /** 排序片段：hot=成员数降序，newest=最新创建。 */
    private String roomOrderBy(String sort) {
        if ("newest".equals(sort)) {
            return "ORDER BY r.create_time DESC, r.room_id DESC ";
        }
        return "ORDER BY (SELECT COUNT(*) FROM room_member m WHERE m.room_id=r.room_id) DESC, r.room_id DESC ";
    }

    @Override
    public List<Map<String, Object>> listPublic(String roomType, String keyword, long viewerId) {
        java.util.List<Object> params = new java.util.ArrayList<>();
        params.add(viewerId);
        StringBuilder where = new StringBuilder("WHERE r.status IN ('APPROVED','IN_PROGRESS') ");
        appendFilters(where, params, roomType, keyword, "all", viewerId);
        String sql = SELECT + where + roomOrderBy("hot") + "LIMIT 60";
        try {
            return qr.query(sql, mapList(), params.toArray());
        } catch (Exception e) {
            throw new RuntimeException("查询房间列表失败", e);
        }
    }

    @Override
    public List<Map<String, Object>> listPublicPaged(String roomType, String keyword, String filter, String sort,
                                                     long viewerId, int offset, int limit) {
        java.util.List<Object> params = new java.util.ArrayList<>();
        params.add(viewerId); // SELECT 中 joined 子查询占位
        StringBuilder where = new StringBuilder("WHERE r.status IN ('APPROVED','IN_PROGRESS') ");
        appendFilters(where, params, roomType, keyword, filter, viewerId);
        String sql = SELECT + where + roomOrderBy(sort) + "LIMIT ?,?";
        params.add(offset);
        params.add(limit);
        try {
            return qr.query(sql, mapList(), params.toArray());
        } catch (Exception e) {
            throw new RuntimeException("查询房间列表失败", e);
        }
    }

    @Override
    public long countPublic(String roomType, String keyword, String filter, String sort, long viewerId) {
        java.util.List<Object> params = new java.util.ArrayList<>();
        StringBuilder where = new StringBuilder("WHERE r.status IN ('APPROVED','IN_PROGRESS') ");
        appendFilters(where, params, roomType, keyword, filter, viewerId);
        String sql = "SELECT COUNT(*) FROM room r " + where;
        try {
            Number n = qr.query(sql, new ScalarHandler<Number>(), params.toArray());
            return n == null ? 0 : n.longValue();
        } catch (Exception e) {
            throw new RuntimeException("统计房间数失败", e);
        }
    }

    @Override
    public List<Map<String, Object>> listFeatured(int limit, long viewerId) {
        java.util.List<Object> params = new java.util.ArrayList<>();
        params.add(viewerId);
        String sql = SELECT + "WHERE r.status IN ('APPROVED','IN_PROGRESS') "
                + "ORDER BY (r.status='IN_PROGRESS') DESC, "
                + "(SELECT COUNT(*) FROM room_member m WHERE m.room_id=r.room_id) DESC, r.room_id DESC LIMIT ?";
        params.add(limit);
        try {
            return qr.query(sql, mapList(), params.toArray());
        } catch (Exception e) {
            throw new RuntimeException("查询热门房间失败", e);
        }
    }

    @Override
    public List<Map<String, Object>> listByOwner(long ownerId) {
        try {
            return qr.query(SELECT + "WHERE r.owner_id=? ORDER BY r.room_id DESC", mapList(), ownerId, ownerId);
        } catch (Exception e) {
            throw new RuntimeException("查询我的房间失败", e);
        }
    }

    @Override
    public List<Map<String, Object>> listMy(long userId) {
        try {
            return qr.query(SELECT + "WHERE (r.owner_id=? OR EXISTS(SELECT 1 FROM room_member m WHERE m.room_id=r.room_id AND m.user_id=?)) "
                    + "ORDER BY r.update_time DESC LIMIT 20",
                    mapList(), userId, userId, userId);
        } catch (Exception e) {
            throw new RuntimeException("查询我的房间失败", e);
        }
    }

    @Override
    public List<Map<String, Object>> listAll() {
        try {
            return qr.query(SELECT + "ORDER BY r.room_id DESC", mapList(), 0L);
        } catch (Exception e) {
            throw new RuntimeException("查询房间列表失败", e);
        }
    }

    @Override
    public List<Map<String, Object>> listPending() {
        try {
            return qr.query(SELECT + "WHERE r.status='PENDING' ORDER BY r.room_id", mapList(), 0L);
        } catch (Exception e) {
            throw new RuntimeException("查询待审核房间失败", e);
        }
    }

    @Override
    public int addMember(long roomId, long userId) {
        try {
            return qr.update("INSERT IGNORE INTO room_member(room_id,user_id) VALUES(?,?)", roomId, userId);
        } catch (Exception e) {
            throw new RuntimeException("加入房间失败", e);
        }
    }

    @Override
    public int removeMember(long roomId, long userId) {
        try {
            return qr.update("DELETE FROM room_member WHERE room_id=? AND user_id=?", roomId, userId);
        } catch (Exception e) {
            throw new RuntimeException("退出房间失败", e);
        }
    }

    @Override
    public boolean isMember(long roomId, long userId) {
        try {
            Long n = qr.query("SELECT COUNT(*) FROM room_member WHERE room_id=? AND user_id=?",
                    new ScalarHandler<Long>(), roomId, userId);
            return n != null && n > 0;
        } catch (Exception e) {
            throw new RuntimeException("查询成员失败", e);
        }
    }

    @Override
    public int memberCount(long roomId) {
        try {
            Long n = qr.query("SELECT COUNT(*) FROM room_member WHERE room_id=?", new ScalarHandler<Long>(), roomId);
            return n == null ? 0 : n.intValue();
        } catch (Exception e) {
            throw new RuntimeException("统计成员失败", e);
        }
    }

    @Override
    public List<Map<String, Object>> listMembers(long roomId) {
        try {
            return qr.query("SELECT u.user_id,u.nickname,u.role,m.join_time FROM room_member m "
                    + "JOIN `user` u ON m.user_id=u.user_id WHERE m.room_id=? ORDER BY m.join_time", mapList(), roomId);
        } catch (Exception e) {
            return Collections.emptyList();
        }
    }

    @Override
    public int updateStatus(long roomId, String status) {
        try {
            return qr.update("UPDATE room SET status=? WHERE room_id=?", status, roomId);
        } catch (Exception e) {
            throw new RuntimeException("更新房间状态失败", e);
        }
    }

    @Override
    public int audit(long roomId, String status, String rejectReason) {
        try {
            return qr.update("UPDATE room SET status=?, reject_reason=? WHERE room_id=? AND status='PENDING'",
                    status, rejectReason, roomId);
        } catch (Exception e) {
            throw new RuntimeException("审核房间失败", e);
        }
    }

    @Override
    public int updateProgress(long roomId, int progressSec, int playing) {
        try {
            return qr.update("UPDATE room SET progress_sec=?, playing=? WHERE room_id=?", progressSec, playing, roomId);
        } catch (Exception e) {
            throw new RuntimeException("同步进度失败", e);
        }
    }

    @Override
    public int updateController(long roomId, Long controllerId) {
        try {
            return qr.update("UPDATE room SET controller_id=? WHERE room_id=?", controllerId, roomId);
        } catch (Exception e) {
            throw new RuntimeException("更新控场者失败", e);
        }
    }

    @Override
    public int ban(long roomId, String reason, java.util.Date banUntil) {
        try {
            return qr.update("UPDATE room SET status='BANNED', reject_reason=?, ban_until=? WHERE room_id=?", reason, banUntil, roomId);
        } catch (Exception e) {
            throw new RuntimeException("封禁房间失败", e);
        }
    }

    @Override
    public int restore(long roomId, String status) {
        try {
            return qr.update("UPDATE room SET status=?, reject_reason=NULL, ban_until=NULL WHERE room_id=?", status, roomId);
        } catch (Exception e) {
            throw new RuntimeException("恢复房间失败", e);
        }
    }

    @Override
    public int releaseExpiredBans() {
        try {
            return qr.update("UPDATE room SET status='APPROVED', reject_reason=NULL, ban_until=NULL "
                    + "WHERE status='BANNED' AND ban_until IS NOT NULL AND ban_until<=NOW()");
        } catch (Exception e) {
            throw new RuntimeException("解除到期房间封禁失败", e);
        }
    }

    @Override
    public int updateLrc(long roomId, String lrcUrl) {
        try {
            return qr.update("UPDATE room SET lrc_url=? WHERE room_id=?", lrcUrl, roomId);
        } catch (Exception e) {
            throw new RuntimeException("更新歌词地址失败", e);
        }
    }

    @Override
    public int updateContent(long roomId, String contentRef, String contentTitle, int progressSec, int playing) {
        try {
            return qr.update("UPDATE room SET content_ref=?, content_title=?, progress_sec=?, playing=? WHERE room_id=?",
                    contentRef, contentTitle, progressSec, playing, roomId);
        } catch (Exception e) {
            throw new RuntimeException("更新房间内容失败", e);
        }
    }

    // ---------------- 共读房：书架 + 阅读锚点 + 个人进度 ----------------

    @Override
    public long addBook(long roomId, String title, String author, String fileUrl, String fileType, String tags, long addedBy, String status) {
        try {
            Number key = qr.insert(
                    "INSERT INTO room_book(room_id,title,author,file_url,file_type,tags,status,added_by) VALUES(?,?,?,?,?,?,?,?)",
                    new ScalarHandler<Number>(), roomId, title, author, fileUrl, fileType, tags, status, addedBy);
            return key == null ? 0L : key.longValue();
        } catch (Exception e) {
            throw new RuntimeException("上架书籍失败", e);
        }
    }

    @Override
    public int reviewBook(long bookId, String status) {
        try {
            return qr.update("UPDATE room_book SET status=? WHERE book_id=?", status, bookId);
        } catch (Exception e) {
            throw new RuntimeException("审核书籍失败", e);
        }
    }

    @Override
    public List<Map<String, Object>> listBooks(long roomId) {
        try {
            return qr.query("SELECT b.*, u.nickname AS adder_name FROM room_book b "
                    + "JOIN `user` u ON b.added_by=u.user_id WHERE b.room_id=? ORDER BY b.sort, b.book_id DESC",
                    mapList(), roomId);
        } catch (Exception e) {
            throw new RuntimeException("查询书架失败", e);
        }
    }

    @Override
    public Map<String, Object> findBook(long bookId) {
        try {
            return qr.query("SELECT * FROM room_book WHERE book_id=?", map(), bookId);
        } catch (Exception e) {
            throw new RuntimeException("查询书籍失败", e);
        }
    }

    @Override
    public int deleteBook(long bookId, long roomId) {
        try {
            return qr.update("DELETE FROM room_book WHERE book_id=? AND room_id=?", bookId, roomId);
        } catch (Exception e) {
            throw new RuntimeException("下架书籍失败", e);
        }
    }

    @Override
    public int updateReadSync(long roomId, boolean on, Long bookId, String anchorType, double anchor) {
        try {
            return qr.update("UPDATE room SET read_sync=?, read_book_id=?, read_anchor_type=?, read_anchor=? WHERE room_id=?",
                    on ? 1 : 0, bookId, anchorType, anchor, roomId);
        } catch (Exception e) {
            throw new RuntimeException("更新同步阅读状态失败", e);
        }
    }

    @Override
    public int updateReadAnchor(long roomId, String anchorType, double anchor) {
        try {
            return qr.update("UPDATE room SET read_anchor_type=?, read_anchor=? WHERE room_id=?",
                    anchorType, anchor, roomId);
        } catch (Exception e) {
            throw new RuntimeException("更新阅读锚点失败", e);
        }
    }

    @Override
    public int saveReadProgress(long roomId, long userId, long bookId, String anchorType, double anchor, Integer pageTotal) {
        try {
            return qr.update("INSERT INTO room_read_progress(room_id,user_id,book_id,anchor_type,anchor_value,page_total) "
                    + "VALUES(?,?,?,?,?,?) ON DUPLICATE KEY UPDATE anchor_type=VALUES(anchor_type), "
                    + "anchor_value=VALUES(anchor_value), page_total=VALUES(page_total)",
                    roomId, userId, bookId, anchorType, anchor, pageTotal);
        } catch (Exception e) {
            throw new RuntimeException("保存阅读进度失败", e);
        }
    }

    @Override
    public Map<String, Object> findReadProgress(long roomId, long userId, long bookId) {
        try {
            return qr.query("SELECT * FROM room_read_progress WHERE room_id=? AND user_id=? AND book_id=?",
                    map(), roomId, userId, bookId);
        } catch (Exception e) {
            throw new RuntimeException("查询阅读进度失败", e);
        }
    }

    @Override
    public List<Map<String, Object>> listReadProgress(long roomId, long bookId) {
        try {
            return qr.query("SELECT p.*, u.nickname FROM room_read_progress p "
                    + "JOIN `user` u ON p.user_id=u.user_id WHERE p.room_id=? AND p.book_id=?",
                    mapList(), roomId, bookId);
        } catch (Exception e) {
            throw new RuntimeException("查询成员阅读进度失败", e);
        }
    }

    @Override
    public int countByStatus(String status) {
        try {
            Long n = qr.query("SELECT COUNT(*) FROM room WHERE status=?", new ScalarHandler<Long>(), status);
            return n == null ? 0 : n.intValue();
        } catch (Exception e) {
            throw new RuntimeException("统计房间失败", e);
        }
    }

    @Override
    public int countAll() {
        try {
            Long n = qr.query("SELECT COUNT(*) FROM room", new ScalarHandler<Long>());
            return n == null ? 0 : n.intValue();
        } catch (Exception e) {
            throw new RuntimeException("统计房间失败", e);
        }
    }

    @Override
    public long addChat(long roomId, long userId, String type, String content, String audioUrl,
                        String mediaUrl, String mediaType, String attachmentUrl, String attachmentName) {
        try {
            Number key = qr.insert("INSERT INTO room_chat(room_id,user_id,type,content,audio_url,"
                            + "media_url,media_type,attachment_url,attachment_name) VALUES(?,?,?,?,?,?,?,?,?)",
                    new ScalarHandler<Number>(), roomId, userId, type, content, audioUrl,
                    mediaUrl, mediaType, attachmentUrl, attachmentName);
            return key == null ? 0L : key.longValue();
        } catch (Exception e) {
            throw new RuntimeException("发送房间消息失败", e);
        }
    }

    @Override
    public Map<String, Object> findChat(long chatId) {
        try {
            return qr.query("SELECT * FROM room_chat WHERE chat_id=?", map(), chatId);
        } catch (Exception e) {
            throw new RuntimeException("查询房间消息失败", e);
        }
    }

    @Override
    public List<Map<String, Object>> listChat(long roomId, long afterId) {
        try {
            return qr.query("SELECT c.*, u.nickname, u.avatar FROM room_chat c "
                    + "JOIN `user` u ON c.user_id=u.user_id WHERE c.room_id=? AND c.chat_id>? "
                    + "ORDER BY c.chat_id ASC LIMIT 200", mapList(), roomId, afterId);
        } catch (Exception e) {
            throw new RuntimeException("查询房间消息失败", e);
        }
    }

    @Override
    public long addStroke(long roomId, long userId, String color, int width, String points) {
        try {
            Number key = qr.insert("INSERT INTO room_stroke(room_id,user_id,color,width,points) VALUES(?,?,?,?,?)",
                    new ScalarHandler<Number>(), roomId, userId, color, width, points);
            return key == null ? 0L : key.longValue();
        } catch (Exception e) {
            throw new RuntimeException("保存白板笔迹失败", e);
        }
    }

    @Override
    public List<Map<String, Object>> listStrokes(long roomId, long afterId) {
        try {
            return qr.query("SELECT stroke_id,user_id,color,width,points FROM room_stroke "
                    + "WHERE room_id=? AND stroke_id>? ORDER BY stroke_id ASC LIMIT 500",
                    mapList(), roomId, afterId);
        } catch (Exception e) {
            throw new RuntimeException("查询白板笔迹失败", e);
        }
    }

    @Override
    public int clearStrokes(long roomId) {
        try {
            return qr.update("DELETE FROM room_stroke WHERE room_id=?", roomId);
        } catch (Exception e) {
            throw new RuntimeException("清空白板失败", e);
        }
    }

    @Override
    public long addLocker(long roomId, long userId, String originalName, String filePath, long fileSize) {
        try {
            Number key = qr.insert("INSERT INTO room_locker(room_id,user_id,original_name,file_path,file_size) VALUES(?,?,?,?,?)",
                    new ScalarHandler<Number>(), roomId, userId, originalName, filePath, fileSize);
            return key == null ? 0L : key.longValue();
        } catch (Exception e) {
            throw new RuntimeException("保存储物柜文件失败", e);
        }
    }

    @Override
    public List<Map<String, Object>> listLocker(long roomId) {
        try {
            return qr.query("SELECT f.*, u.nickname FROM room_locker f JOIN `user` u ON f.user_id=u.user_id "
                    + "WHERE f.room_id=? ORDER BY f.file_id DESC LIMIT 100", mapList(), roomId);
        } catch (Exception e) {
            throw new RuntimeException("查询储物柜失败", e);
        }
    }

    @Override
    public Map<String, Object> findLocker(long fileId) {
        try {
            return qr.query("SELECT * FROM room_locker WHERE file_id=?", map(), fileId);
        } catch (Exception e) {
            throw new RuntimeException("查询储物柜文件失败", e);
        }
    }

    @Override
    public int addLockerDownload(long fileId) {
        try {
            return qr.update("UPDATE room_locker SET download_count=download_count+1 WHERE file_id=?", fileId);
        } catch (Exception e) {
            throw new RuntimeException("统计下载次数失败", e);
        }
    }

    @Override
    public int deleteLocker(long fileId) {
        try {
            return qr.update("DELETE FROM room_locker WHERE file_id=?", fileId);
        } catch (Exception e) {
            throw new RuntimeException("删除储物柜文件失败", e);
        }
    }

    // ---- 听歌房：歌单队列与投票 ----

    @Override
    public List<Map<String, Object>> listQueue(long roomId, long viewerId) {
        try {
            return qr.query("SELECT q.*, u.nickname AS added_name, "
                    + "(SELECT COUNT(*) FROM room_queue_vote v WHERE v.queue_id=q.id) AS votes, "
                    + "EXISTS(SELECT 1 FROM room_queue_vote v WHERE v.queue_id=q.id AND v.user_id=?) AS voted "
                    + "FROM room_queue q JOIN `user` u ON q.added_by=u.user_id "
                    + "WHERE q.room_id=? ORDER BY q.sort ASC, q.id ASC", mapList(), viewerId, roomId);
        } catch (Exception e) {
            throw new RuntimeException("查询歌单失败", e);
        }
    }

    @Override
    public long addQueueItem(long roomId, String mediaUrl, String title, long addedBy) {
        try {
            // 唯一约束 (room_id, media_url) + INSERT IGNORE 实现重复点歌去重
            Number key = qr.insert("INSERT IGNORE INTO room_queue(room_id,media_url,title,added_by) VALUES(?,?,?,?)",
                    new ScalarHandler<Number>(), roomId, mediaUrl, title, addedBy);
            return key == null ? 0L : key.longValue();
        } catch (Exception e) {
            throw new RuntimeException("点歌失败", e);
        }
    }

    @Override
    public int deleteQueueItem(long roomId, long queueId, long userId) {
        try {
            return qr.update("DELETE FROM room_queue WHERE id=? AND room_id=? AND added_by=?", queueId, roomId, userId);
        } catch (Exception e) {
            throw new RuntimeException("移除歌曲失败", e);
        }
    }

    @Override
    public Map<String, Object> findQueueItem(long queueId) {
        try {
            return qr.query("SELECT q.*, (SELECT COUNT(*) FROM room_queue_vote v WHERE v.queue_id=q.id) AS votes "
                    + "FROM room_queue q WHERE q.id=?", map(), queueId);
        } catch (Exception e) {
            throw new RuntimeException("查询歌曲失败", e);
        }
    }

    @Override
    public int voteQueueItem(long queueId, long userId) {
        try {
            return qr.update("INSERT IGNORE INTO room_queue_vote(queue_id,user_id) VALUES(?,?)", queueId, userId);
        } catch (Exception e) {
            throw new RuntimeException("投票失败", e);
        }
    }

    @Override
    public int unvoteQueueItem(long queueId, long userId) {
        try {
            return qr.update("DELETE FROM room_queue_vote WHERE queue_id=? AND user_id=?", queueId, userId);
        } catch (Exception e) {
            throw new RuntimeException("取消投票失败", e);
        }
    }
}
