package cn.yiqiba.dao.impl;

import cn.yiqiba.dao.BaseDao;
import cn.yiqiba.dao.PostDao;
import cn.yiqiba.entity.Post;
import org.apache.commons.dbutils.handlers.ScalarHandler;

import java.util.List;
import java.util.Map;

public class PostDaoImpl extends BaseDao implements PostDao {

    private static final String SELECT = "SELECT p.*, u.nickname AS author_name, u.avatar AS author_avatar, "
            + "r.title AS room_title, "
            + "(SELECT COUNT(*) FROM post_comment c WHERE c.post_id=p.post_id) AS comment_count "
            + "FROM post p JOIN `user` u ON p.user_id=u.user_id "
            + "LEFT JOIN room r ON p.room_id=r.room_id ";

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
    public List<Map<String, Object>> listPending() {
        try {
            return qr.query(SELECT + "WHERE p.status='PENDING' ORDER BY p.post_id", mapList());
        } catch (Exception e) {
            throw new RuntimeException("查询待审核动态失败", e);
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
}
