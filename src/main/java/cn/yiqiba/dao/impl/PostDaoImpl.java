package cn.yiqiba.dao.impl;

import cn.yiqiba.dao.BaseDao;
import cn.yiqiba.dao.PostDao;
import cn.yiqiba.entity.Post;
import cn.yiqiba.util.JdbcUtils;
import org.apache.commons.dbutils.handlers.ScalarHandler;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.SQLException;
import java.util.List;
import java.util.Map;

public class PostDaoImpl extends BaseDao implements PostDao {

    private static final String FIELDS = "p.*, u.nickname AS author_name, u.avatar AS author_avatar, "
            + "r.title AS room_title, "
            + "(SELECT COUNT(*) FROM post_comment c WHERE c.post_id=p.post_id) AS comment_count, "
            + "(SELECT COUNT(*) FROM post_like pl WHERE pl.post_id=p.post_id) AS like_count, "
            + "(SELECT COUNT(*) FROM post_favorite pf WHERE pf.post_id=p.post_id) AS favorite_count ";
    private static final String FROM = "FROM post p JOIN `user` u ON p.user_id=u.user_id "
            + "LEFT JOIN room r ON p.room_id=r.room_id ";
    private static final String SELECT = "SELECT " + FIELDS + FROM;

    @Override
    public long insert(Post post) {
        try {
            Number key = qr.insert("INSERT INTO post(user_id,room_id,title,category,tags,content,media_url,media_type,attachment_url,attachment_name,status) "
                            + "VALUES(?,?,?,?,?,?,?,?,?,?,?)",
                    new ScalarHandler<Number>(), post.getUserId(), post.getRoomId(), post.getTitle(), post.getCategory(),
                    post.getTags(), post.getContent(),
                    post.getMediaUrl(), post.getMediaType(),
                    post.getAttachmentUrl(), post.getAttachmentName(), post.getStatus());
            return key == null ? 0L : key.longValue();
        } catch (Exception e) {
            throw new RuntimeException("发布动态失败", e);
        }
    }

    @Override
    public int update(Post post) {
        try {
            return qr.update("UPDATE post SET room_id=?, title=?, category=?, tags=?, content=?, "
                            + "media_url=?, media_type=?, attachment_url=?, attachment_name=?, "
                            + "status=?, reject_reason=?, audit_time=? WHERE post_id=?",
                    post.getRoomId(), post.getTitle(), post.getCategory(), post.getTags(), post.getContent(),
                    post.getMediaUrl(), post.getMediaType(),
                    post.getAttachmentUrl(), post.getAttachmentName(),
                    post.getStatus(), post.getRejectReason(), post.getAuditTime(), post.getPostId());
        } catch (Exception e) {
            throw new RuntimeException("保存动态失败", e);
        }
    }

    @Override
    public int deletePost(long postId) {
        try (Connection conn = JdbcUtils.getConnection()) {
            conn.setAutoCommit(false);
            try {
                // 评论对动态是限制外键，评论点赞对评论是级联，需按顺序手动清理
                execute(conn, "DELETE FROM post_comment_like WHERE comment_id IN "
                        + "(SELECT comment_id FROM post_comment WHERE post_id=?)", postId);
                execute(conn, "DELETE FROM post_comment WHERE post_id=?", postId);
                execute(conn, "DELETE FROM post_like WHERE post_id=?", postId);
                execute(conn, "DELETE FROM post_favorite WHERE post_id=?", postId);
                int rows = execute(conn, "DELETE FROM post WHERE post_id=?", postId);
                conn.commit();
                return rows;
            } catch (Exception e) {
                conn.rollback();
                throw e;
            }
        } catch (Exception e) {
            throw new RuntimeException("删除动态失败", e);
        }
    }

    private int execute(Connection conn, String sql, long postId) throws SQLException {
        try (PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setLong(1, postId);
            return ps.executeUpdate();
        }
    }

    @Override
    public Post findById(long postId) {
        try {
            return qr.query("SELECT * FROM post WHERE post_id=?", bean(Post.class), postId);
        } catch (Exception e) {
            throw new RuntimeException("查询动态失败", e);
        }
    }

    @Override
    public Map<String, Object> findDetail(long postId) {
        try {
            return qr.query(SELECT + "WHERE p.post_id=?", map(), postId);
        } catch (Exception e) {
            throw new RuntimeException("查询动态详情失败", e);
        }
    }

    @Override
    public List<Map<String, Object>> listByUser(long userId) {
        try {
            return qr.query(SELECT + "WHERE p.user_id=? ORDER BY p.post_id DESC LIMIT 50", mapList(), userId);
        } catch (Exception e) {
            throw new RuntimeException("查询我的发布失败", e);
        }
    }

    @Override
    public List<Map<String, Object>> listApproved(int limit) {
        try {
            return qr.query(SELECT + "WHERE p.status='APPROVED' ORDER BY p.post_id DESC LIMIT ?", mapList(), limit);
        } catch (Exception e) {
            throw new RuntimeException("查询动态列表失败", e);
        }
    }

    @Override
    public int countApproved() {
        try {
            Long n = qr.query("SELECT COUNT(*) FROM post WHERE status='APPROVED'", new ScalarHandler<Long>());
            return n == null ? 0 : n.intValue();
        } catch (Exception e) {
            throw new RuntimeException("统计动态数量失败", e);
        }
    }

    @Override
    public List<Map<String, Object>> listApprovedPaged(int offset, int limit) {
        try {
            return qr.query(SELECT + "WHERE p.status='APPROVED' ORDER BY p.post_id DESC LIMIT ? OFFSET ?",
                    mapList(), limit, offset);
        } catch (Exception e) {
            throw new RuntimeException("查询动态列表失败", e);
        }
    }

    // 关键词搜索：标题、正文、标签、作者昵称任意命中即可。
    private static final String SEARCH_WHERE = "WHERE p.status='APPROVED' AND ("
            + "p.title LIKE ? OR p.content LIKE ? OR p.tags LIKE ? OR u.nickname LIKE ?) ";

    @Override
    public int countSearch(String keyword) {
        String kw = "%" + keyword + "%";
        try {
            String sql = "SELECT COUNT(*) FROM post p JOIN `user` u ON p.user_id=u.user_id "
                    + SEARCH_WHERE;
            Long n = qr.query(sql, new ScalarHandler<Long>(), kw, kw, kw, kw);
            return n == null ? 0 : n.intValue();
        } catch (Exception e) {
            throw new RuntimeException("搜索动态失败", e);
        }
    }

    @Override
    public List<Map<String, Object>> search(String keyword, int offset, int limit) {
        String kw = "%" + keyword + "%";
        try {
            return qr.query(SELECT + SEARCH_WHERE + "ORDER BY p.post_id DESC LIMIT ? OFFSET ?",
                    mapList(), kw, kw, kw, kw, limit, offset);
        } catch (Exception e) {
            throw new RuntimeException("搜索动态失败", e);
        }
    }

    @Override
    public List<Map<String, Object>> listHot(int limit) {
        try {
            // 热度 = 点赞*2 + 收藏*2 + 评论*1，仅已审核动态
            String sql = SELECT + "WHERE p.status='APPROVED' "
                    + "ORDER BY (like_count*2 + favorite_count*2 + comment_count) DESC, p.post_id DESC LIMIT ?";
            return qr.query(sql, mapList(), limit);
        } catch (Exception e) {
            throw new RuntimeException("查询热门动态失败", e);
        }
    }

    // tags 用多种分隔符存储；统一成逗号后判断 ,tag, 是否出现在 ,tags, 中，避免子串误命中。
    private static final String TAG_MATCH = "p.status='APPROVED' AND "
            + "CONCAT(',', REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(p.tags, '，', ','), '、', ','), '；', ','), ';', ','), ' ', ''), ',') "
            + "LIKE ?";

    @Override
    public List<Map<String, Object>> listByTag(String tag, int limit) {
        try {
            return qr.query(SELECT + "WHERE " + TAG_MATCH + " ORDER BY p.post_id DESC LIMIT ?",
                    mapList(), "%," + tag + ",%", limit);
        } catch (Exception e) {
            throw new RuntimeException("按标签查询动态失败", e);
        }
    }

    @Override
    public List<Map<String, Object>> listByTagPaged(String tag, int offset, int limit) {
        try {
            return qr.query(SELECT + "WHERE " + TAG_MATCH + " ORDER BY p.post_id DESC LIMIT ? OFFSET ?",
                    mapList(), "%," + tag + ",%", limit, offset);
        } catch (Exception e) {
            throw new RuntimeException("按标签查询动态失败", e);
        }
    }

    @Override
    public int countByTag(String tag) {
        try {
            Long n = qr.query("SELECT COUNT(*) FROM post p WHERE " + TAG_MATCH,
                    new ScalarHandler<Long>(), "%," + tag + ",%");
            return n == null ? 0 : n.intValue();
        } catch (Exception e) {
            throw new RuntimeException("按标签统计动态失败", e);
        }
    }

    @Override
    public List<String> listAllTagStrings() {
        try {
            return qr.query("SELECT tags FROM post WHERE status='APPROVED' AND tags IS NOT NULL AND tags<>''",
                    new org.apache.commons.dbutils.handlers.ColumnListHandler<String>("tags"));
        } catch (Exception e) {
            throw new RuntimeException("查询标签云失败", e);
        }
    }

    @Override
    public List<Map<String, Object>> listPending() {
        try {
            return qr.query(SELECT + "WHERE p.status='PENDING' ORDER BY p.post_id", mapList());
        } catch (Exception e) {
            throw new RuntimeException("查询待审核动态失败", e);
        }
    }

    @Override
    public List<Map<String, Object>> listForAudit() {
        try {
            return qr.query(SELECT + "ORDER BY p.post_id DESC", mapList());
        } catch (Exception e) {
            throw new RuntimeException("查询动态审核列表失败", e);
        }
    }

    @Override
    public int audit(long postId, String status, String rejectReason) {
        try {
            return qr.update("UPDATE post SET status=?, reject_reason=?, audit_time=NOW() "
                    + "WHERE post_id=? AND status='PENDING'", status, rejectReason, postId);
        } catch (Exception e) {
            throw new RuntimeException("审核动态失败", e);
        }
    }

    @Override
    public int countByStatus(String status) {
        try {
            Long n = qr.query("SELECT COUNT(*) FROM post WHERE status=?", new ScalarHandler<Long>(), status);
            return n == null ? 0 : n.intValue();
        } catch (Exception e) {
            throw new RuntimeException("统计动态失败", e);
        }
    }

    @Override
    public int countAll() {
        try {
            Long n = qr.query("SELECT COUNT(*) FROM post", new ScalarHandler<Long>());
            return n == null ? 0 : n.intValue();
        } catch (Exception e) {
            throw new RuntimeException("统计动态失败", e);
        }
    }

    @Override
    public long insertComment(long postId, long userId, String content,
                              String mediaUrl, String mediaType,
                              String attachmentUrl, String attachmentName) {
        try {
            Number key = qr.insert("INSERT INTO post_comment(post_id,user_id,content,media_url,media_type,"
                            + "attachment_url,attachment_name) VALUES(?,?,?,?,?,?,?)",
                    new ScalarHandler<Number>(), postId, userId, content,
                    mediaUrl, mediaType, attachmentUrl, attachmentName);
            return key == null ? 0L : key.longValue();
        } catch (Exception e) {
            throw new RuntimeException("发表评论失败", e);
        }
    }

    @Override
    public List<Map<String, Object>> listComments(long postId, long viewerId) {
        try {
            return qr.query("SELECT c.*, u.nickname AS author_name, u.avatar AS author_avatar, "
                    + "(SELECT COUNT(*) FROM post_comment_like cl WHERE cl.comment_id=c.comment_id) AS like_count, "
                    + "CASE WHEN l.user_id IS NULL THEN 0 ELSE 1 END AS my_like "
                    + "FROM post_comment c JOIN `user` u ON c.user_id=u.user_id "
                    + "LEFT JOIN post_comment_like l ON l.comment_id=c.comment_id AND l.user_id=? "
                    + "WHERE c.post_id=? ORDER BY c.pinned DESC, c.comment_id DESC",
                    mapList(), viewerId, postId);
        } catch (Exception e) {
            throw new RuntimeException("查询评论失败", e);
        }
    }

    @Override
    public Map<String, Object> findComment(long commentId) {
        try {
            return qr.query("SELECT * FROM post_comment WHERE comment_id=?", map(), commentId);
        } catch (Exception e) {
            throw new RuntimeException("查询评论失败", e);
        }
    }

    @Override
    public int clearPinned(long postId) {
        try {
            return qr.update("UPDATE post_comment SET pinned=0 WHERE post_id=? AND pinned=1", postId);
        } catch (Exception e) {
            throw new RuntimeException("取消评论置顶失败", e);
        }
    }

    @Override
    public int setPinned(long commentId, long postId, boolean pinned) {
        try {
            return qr.update("UPDATE post_comment SET pinned=? WHERE comment_id=? AND post_id=?",
                    pinned, commentId, postId);
        } catch (Exception e) {
            throw new RuntimeException("设置评论置顶失败", e);
        }
    }

    @Override
    public int deleteComment(long commentId, long postId) {
        try {
            return qr.update("DELETE FROM post_comment WHERE comment_id=? AND post_id=?", commentId, postId);
        } catch (Exception e) {
            throw new RuntimeException("删除评论失败", e);
        }
    }

    @Override
    public boolean hasLiked(long commentId, long userId) {
        try {
            Long n = qr.query("SELECT COUNT(*) FROM post_comment_like WHERE comment_id=? AND user_id=?",
                    new ScalarHandler<Long>(), commentId, userId);
            return n != null && n > 0;
        } catch (Exception e) {
            throw new RuntimeException("查询评论点赞失败", e);
        }
    }

    @Override
    public int addLike(long commentId, long userId) {
        try {
            return qr.update("INSERT IGNORE INTO post_comment_like(comment_id,user_id) VALUES(?,?)",
                    commentId, userId);
        } catch (Exception e) {
            throw new RuntimeException("点赞评论失败", e);
        }
    }

    @Override
    public int removeLike(long commentId, long userId) {
        try {
            return qr.update("DELETE FROM post_comment_like WHERE comment_id=? AND user_id=?",
                    commentId, userId);
        } catch (Exception e) {
            throw new RuntimeException("取消点赞失败", e);
        }
    }

    @Override
    public int countLikes(long commentId) {
        try {
            Long n = qr.query("SELECT COUNT(*) FROM post_comment_like WHERE comment_id=?",
                    new ScalarHandler<Long>(), commentId);
            return n == null ? 0 : n.intValue();
        } catch (Exception e) {
            throw new RuntimeException("统计评论点赞失败", e);
        }
    }

    @Override
    public int countComments(long postId) {
        try {
            Long n = qr.query("SELECT COUNT(*) FROM post_comment WHERE post_id=?", new ScalarHandler<Long>(), postId);
            return n == null ? 0 : n.intValue();
        } catch (Exception e) {
            throw new RuntimeException("统计评论失败", e);
        }
    }

    @Override
    public List<String> listCategories() {
        try {
            return qr.query("SELECT DISTINCT category FROM post WHERE category IS NOT NULL AND category<>'' "
                            + "ORDER BY category LIMIT 40",
                    new org.apache.commons.dbutils.handlers.ColumnListHandler<String>());
        } catch (Exception e) {
            throw new RuntimeException("查询动态分类失败", e);
        }
    }

    // ---- 动态点赞 ----

    @Override
    public boolean hasPostLiked(long postId, long userId) {
        try {
            Long n = qr.query("SELECT COUNT(*) FROM post_like WHERE post_id=? AND user_id=?",
                    new ScalarHandler<Long>(), postId, userId);
            return n != null && n > 0;
        } catch (Exception e) {
            throw new RuntimeException("查询动态点赞失败", e);
        }
    }

    @Override
    public int addPostLike(long postId, long userId) {
        try {
            return qr.update("INSERT IGNORE INTO post_like(post_id,user_id) VALUES(?,?)", postId, userId);
        } catch (Exception e) {
            throw new RuntimeException("点赞动态失败", e);
        }
    }

    @Override
    public int removePostLike(long postId, long userId) {
        try {
            return qr.update("DELETE FROM post_like WHERE post_id=? AND user_id=?", postId, userId);
        } catch (Exception e) {
            throw new RuntimeException("取消点赞失败", e);
        }
    }

    @Override
    public int countPostLikes(long postId) {
        try {
            Long n = qr.query("SELECT COUNT(*) FROM post_like WHERE post_id=?", new ScalarHandler<Long>(), postId);
            return n == null ? 0 : n.intValue();
        } catch (Exception e) {
            throw new RuntimeException("统计动态点赞失败", e);
        }
    }

    // ---- 动态收藏 ----

    @Override
    public boolean hasPostFavorited(long postId, long userId) {
        try {
            Long n = qr.query("SELECT COUNT(*) FROM post_favorite WHERE post_id=? AND user_id=?",
                    new ScalarHandler<Long>(), postId, userId);
            return n != null && n > 0;
        } catch (Exception e) {
            throw new RuntimeException("查询动态收藏失败", e);
        }
    }

    @Override
    public int addPostFavorite(long postId, long userId) {
        try {
            return qr.update("INSERT IGNORE INTO post_favorite(post_id,user_id) VALUES(?,?)", postId, userId);
        } catch (Exception e) {
            throw new RuntimeException("收藏动态失败", e);
        }
    }

    @Override
    public int removePostFavorite(long postId, long userId) {
        try {
            return qr.update("DELETE FROM post_favorite WHERE post_id=? AND user_id=?", postId, userId);
        } catch (Exception e) {
            throw new RuntimeException("取消收藏失败", e);
        }
    }

    @Override
    public int countPostFavorites(long postId) {
        try {
            Long n = qr.query("SELECT COUNT(*) FROM post_favorite WHERE post_id=?", new ScalarHandler<Long>(), postId);
            return n == null ? 0 : n.intValue();
        } catch (Exception e) {
            throw new RuntimeException("统计动态收藏失败", e);
        }
    }

    @Override
    public List<Map<String, Object>> listFavorites(long userId, int limit) {
        try {
            return qr.query("SELECT " + FIELDS + "FROM post_favorite f JOIN post p ON p.post_id=f.post_id "
                            + "JOIN `user` u ON p.user_id=u.user_id "
                            + "LEFT JOIN room r ON p.room_id=r.room_id "
                            + "WHERE f.user_id=? AND p.status='APPROVED' "
                            + "ORDER BY f.create_time DESC LIMIT ?",
                    mapList(), userId, limit);
        } catch (Exception e) {
            throw new RuntimeException("查询收藏动态失败", e);
        }
    }

    @Override
    public int countFavorites(long userId) {
        try {
            Long n = qr.query("SELECT COUNT(*) FROM post_favorite f JOIN post p ON p.post_id=f.post_id "
                            + "WHERE f.user_id=? AND p.status='APPROVED'",
                    new ScalarHandler<Long>(), userId);
            return n == null ? 0 : n.intValue();
        } catch (Exception e) {
            throw new RuntimeException("统计收藏动态失败", e);
        }
    }

    @Override
    public List<Map<String, Object>> listFavoritesPaged(long userId, int offset, int limit) {
        try {
            return qr.query("SELECT " + FIELDS + "FROM post_favorite f JOIN post p ON p.post_id=f.post_id "
                            + "JOIN `user` u ON p.user_id=u.user_id "
                            + "LEFT JOIN room r ON p.room_id=r.room_id "
                            + "WHERE f.user_id=? AND p.status='APPROVED' "
                            + "ORDER BY f.create_time DESC LIMIT ? OFFSET ?",
                    mapList(), userId, limit, offset);
        } catch (Exception e) {
            throw new RuntimeException("查询收藏动态失败", e);
        }
    }

    @Override
    public java.util.Set<Long> likedPostIds(long userId) {
        try {
            return new java.util.HashSet<>(qr.query("SELECT post_id FROM post_like WHERE user_id=?",
                    new org.apache.commons.dbutils.handlers.ColumnListHandler<Long>(), userId));
        } catch (Exception e) {
            throw new RuntimeException("查询我的点赞失败", e);
        }
    }

    @Override
    public java.util.Set<Long> favoritedPostIds(long userId) {
        try {
            return new java.util.HashSet<>(qr.query("SELECT post_id FROM post_favorite WHERE user_id=?",
                    new org.apache.commons.dbutils.handlers.ColumnListHandler<Long>(), userId));
        } catch (Exception e) {
            throw new RuntimeException("查询我的收藏失败", e);
        }
    }
}
