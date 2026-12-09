package cn.yiqiba.dao;

import cn.yiqiba.entity.Post;

import java.util.List;
import java.util.Map;

public interface PostDao {
    long insert(Post post);

    Post findById(long postId);

    /** 详情：附带作者昵称、头像与关联房间标题。 */
    Map<String, Object> findDetail(long postId);

    /** 某人发布的动态（我的发布）。 */
    List<Map<String, Object>> listByUser(long userId);

    List<Map<String, Object>> listApproved(int limit);

    List<Map<String, Object>> listPending();

    int audit(long postId, String status, String rejectReason);

    int countByStatus(String status);

    int countAll();

    /** 已发布动态里出现过的分类，用于发布页下拉建议。 */
    List<String> listCategories();

    // ---- 评论 ----
    long insertComment(long postId, long userId, String content,
                       String mediaUrl, String mediaType,
                       String attachmentUrl, String attachmentName);

    /** 置顶优先，其余按新发布在前排序；my_like 标记当前用户是否已点赞。 */
    List<Map<String, Object>> listComments(long postId, long viewerId);

    Map<String, Object> findComment(long commentId);

    int clearPinned(long postId);

    int setPinned(long commentId, long postId, boolean pinned);

    int deleteComment(long commentId, long postId);

    boolean hasLiked(long commentId, long userId);

    int addLike(long commentId, long userId);

    int removeLike(long commentId, long userId);

    int countLikes(long commentId);

    int countComments(long postId);
}
