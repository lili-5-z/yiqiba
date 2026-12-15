package cn.yiqiba.dao;

import cn.yiqiba.entity.Post;

import java.util.List;
import java.util.Map;

public interface PostDao {
    long insert(Post post);

    /** 编辑动态：更新可编辑字段与审核状态。 */
    int update(Post post);

    /** 删除动态：先清理评论点赞与评论，再删除动态本身。 */
    int deletePost(long postId);

    Post findById(long postId);

    /** 详情：附带作者昵称、头像与关联房间标题。 */
    Map<String, Object> findDetail(long postId);

    /** 某人发布的动态（我的发布）。 */
    List<Map<String, Object>> listByUser(long userId);

    List<Map<String, Object>> listApproved(int limit);

    /** 已审核动态总数（分页用）。 */
    int countApproved();

    /** 已审核动态分页：按 post_id 倒序，从 offset 起取 limit 条。 */
    List<Map<String, Object>> listApprovedPaged(int offset, int limit);

    /** 关键词搜索：匹配标题/正文/标签/作者名，已审核，分页。 */
    int countSearch(String keyword);

    List<Map<String, Object>> search(String keyword, int offset, int limit);

    /** 按标签筛选的分页总数。 */
    int countByTag(String tag);

    /** 热门动态：已审核，按 点赞*2 + 收藏*2 + 评论 热度降序取前 N 条。 */
    List<Map<String, Object>> listHot(int limit);

    /** 按标签筛选已审核动态：tags 字段以分隔符存储，做包含匹配。 */
    List<Map<String, Object>> listByTag(String tag, int limit);

    /** 按标签筛选分页。 */
    List<Map<String, Object>> listByTagPaged(String tag, int offset, int limit);

    /** 全站标签云：返回所有已审核动态的 tags 原字符串（在 Service 层聚合计数）。 */
    List<String> listAllTagStrings();

    /** 我收藏的已审核动态总数 / 分页。 */
    int countFavorites(long userId);

    List<Map<String, Object>> listFavoritesPaged(long userId, int offset, int limit);

    List<Map<String, Object>> listPending();

    List<Map<String, Object>> listForAudit();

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

    // ---- 动态点赞 ----
    boolean hasPostLiked(long postId, long userId);

    int addPostLike(long postId, long userId);

    int removePostLike(long postId, long userId);

    int countPostLikes(long postId);

    // ---- 动态收藏 ----
    boolean hasPostFavorited(long postId, long userId);

    int addPostFavorite(long postId, long userId);

    int removePostFavorite(long postId, long userId);

    int countPostFavorites(long postId);

    /** 我收藏的已通过动态，按收藏时间倒序。 */
    List<Map<String, Object>> listFavorites(long userId, int limit);

    /** 某用户点赞过的动态 ID，用于列表批量标记状态。 */
    java.util.Set<Long> likedPostIds(long userId);

    /** 某用户收藏过的动态 ID，用于列表批量标记状态。 */
    java.util.Set<Long> favoritedPostIds(long userId);
}
