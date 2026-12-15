package cn.yiqiba.service;

import cn.yiqiba.dao.PostDao;
import cn.yiqiba.dao.impl.PostDaoImpl;
import cn.yiqiba.entity.Post;
import cn.yiqiba.entity.User;
import cn.yiqiba.util.BusinessException;
import cn.yiqiba.util.Dfa;
import cn.yiqiba.util.HtmlSanitizer;

import java.util.ArrayList;
import java.util.List;
import java.util.Locale;
import java.util.Map;

/** 发现动态：发布（富文本 + 分级审核）、展示与审核。 */
public class PostService {

    private final PostDao postDao = new PostDaoImpl();

    public long publish(long userId, String title, String category, String tags, String content,
                        String mediaUrl, String mediaType,
                        String attachmentUrl, String attachmentName,
                        long roomId) throws BusinessException {
        String safeTitle = title == null ? "" : title.trim();
        if (safeTitle.length() < 2 || safeTitle.length() > 100) {
            throw new BusinessException("标题需为 2-100 字");
        }

        String rawContent = content == null ? "" : content.trim();
        String plain = HtmlSanitizer.toPlainText(rawContent);
        if (plain.length() < 10) {
            throw new BusinessException("正文至少 10 个字");
        }
        if (plain.length() > 50000) {
            throw new BusinessException("正文不能超过 50000 字");
        }

        String safeCategory = category == null ? "" : category.trim();
        if (safeCategory.length() > 40) {
            safeCategory = safeCategory.substring(0, 40);
        }
        String safeTags = normalizeTags(tags);

        // 敏感词按纯文本判定等级；中危对原文打码后仍然按白名单净化
        Dfa.Result scan = ServiceFactory.sensitive().check(safeTitle + "\n" + plain);
        if (scan.isHigh()) {
            throw new BusinessException("内容含高危敏感词，无法发布");
        }
        if (scan.isMedium()) {
            safeTitle = ServiceFactory.sensitive().check(safeTitle).getMasked();
            rawContent = ServiceFactory.sensitive().check(rawContent).getMasked();
        }
        // 命中任何等级敏感词都进入人工审核；未命中则直接发布
        String status = scan.hasHit() ? "PENDING" : "APPROVED";

        String html = HtmlSanitizer.clean(rawContent);
        Post post = new Post();
        post.setUserId(userId);
        post.setRoomId(resolveRoom(userId, roomId, safeTags));
        post.setTitle(safeTitle);
        post.setCategory(safeCategory.isEmpty() ? null : safeCategory);
        post.setTags(safeTags.isEmpty() ? null : safeTags);
        post.setContent(html);
        post.setMediaUrl(mediaUrl);
        post.setMediaType(mediaType);
        post.setAttachmentUrl(attachmentUrl);
        post.setAttachmentName(attachmentName);
        post.setStatus(status);
        long postId = postDao.insert(post);

        try {
            ServiceFactory.message().createMentionNotices(userId, plain,
                    "/discover#post-" + postId);
        } catch (Exception ignored) {
            // 通知失败不影响发布
        }
        return postId;
    }

    /**
     * 编辑动态：仅作者本人可操作。标题与正文重新过敏感词，
     * 只有原本已通过审核且本次未命中低危词的才保持展示，其余回到待审核。
     */
    public void update(long postId, long userId, String title, String category, String tags, String content,
                       String mediaUrl, String mediaType,
                       String attachmentUrl, String attachmentName,
                       long roomId, boolean removeMedia, boolean removeAttachment) throws BusinessException {
        Post post = postDao.findById(postId);
        if (post == null) {
            throw new BusinessException("动态不存在或已被删除");
        }
        if (post.getUserId() == null || post.getUserId().longValue() != userId) {
            throw new BusinessException("只能编辑自己发布的动态");
        }

        String safeTitle = title == null ? "" : title.trim();
        if (safeTitle.length() < 2 || safeTitle.length() > 100) {
            throw new BusinessException("标题需为 2-100 字");
        }
        String rawContent = content == null ? "" : content.trim();
        String plain = HtmlSanitizer.toPlainText(rawContent);
        if (plain.length() < 10) {
            throw new BusinessException("正文至少 10 个字");
        }
        if (plain.length() > 50000) {
            throw new BusinessException("正文不能超过 50000 字");
        }
        String safeCategory = category == null ? "" : category.trim();
        if (safeCategory.length() > 40) {
            safeCategory = safeCategory.substring(0, 40);
        }
        String safeTags = normalizeTags(tags);

        Dfa.Result scan = ServiceFactory.sensitive().check(safeTitle + "\n" + plain);
        if (scan.isHigh()) {
            throw new BusinessException("内容含高危敏感词，无法保存");
        }
        if (scan.isMedium()) {
            safeTitle = ServiceFactory.sensitive().check(safeTitle).getMasked();
            rawContent = ServiceFactory.sensitive().check(rawContent).getMasked();
        }
        String status = "APPROVED".equals(post.getStatus()) && !scan.hasHit() ? "APPROVED" : "PENDING";

        // 房间只由标签自动匹配；匹配不到时保留原有房间，避免编辑后关联被意外清空
        Long resolvedRoom = resolveRoom(userId, roomId, safeTags);
        post.setRoomId(resolvedRoom != null ? resolvedRoom : post.getRoomId());
        post.setTitle(safeTitle);
        post.setCategory(safeCategory.isEmpty() ? null : safeCategory);
        post.setTags(safeTags.isEmpty() ? null : safeTags);
        post.setContent(HtmlSanitizer.clean(rawContent));
        if (removeMedia) {
            post.setMediaUrl(null);
            post.setMediaType(null);
        } else if (mediaUrl != null && !mediaUrl.trim().isEmpty()) {
            post.setMediaUrl(mediaUrl);
            post.setMediaType(mediaType);
        }
        if (removeAttachment) {
            post.setAttachmentUrl(null);
            post.setAttachmentName(null);
        } else if (attachmentUrl != null && !attachmentUrl.trim().isEmpty()) {
            post.setAttachmentUrl(attachmentUrl);
            post.setAttachmentName(attachmentName);
        }
        post.setStatus(status);
        post.setRejectReason(null);
        post.setAuditTime(null);
        postDao.update(post);
    }

    /** 删除动态：作者本人可删除，管理员保留删除权限；评论、点赞、收藏一并清理。 */
    public void delete(long postId, long userId, boolean admin) throws BusinessException {
        Post post = postDao.findById(postId);
        if (post == null) {
            throw new BusinessException("动态不存在或已被删除");
        }
        boolean author = post.getUserId() != null && post.getUserId().longValue() == userId;
        if (!author && !admin) {
            throw new BusinessException("只能删除自己发布的动态");
        }
        postDao.deletePost(postId);
    }

    /** 逗号分隔去重，最多 5 个标签。 */
    private String normalizeTags(String tags) throws BusinessException {
        if (tags == null || tags.trim().isEmpty()) {
            return "";
        }
        List<String> list = new ArrayList<>();
        for (String part : tags.split("[,，、;；]")) {
            String tag = part.trim();
            if (tag.isEmpty()) {
                continue;
            }
            if (tag.length() > 20) {
                tag = tag.substring(0, 20);
            }
            if (!list.contains(tag)) {
                list.add(tag);
            }
        }
        if (list.size() > 5) {
            throw new BusinessException("标签最多 5 个");
        }
        return String.join(", ", list);
    }

    /**
     * 决定动态关联哪个房间：显式选择优先（仍要校验可访问），
     * 否则按标签与房间同名自动匹配——先找自己参与的房间，再找公开房间。
     */
    private Long resolveRoom(long userId, long roomId, String safeTags) {
        List<Map<String, Object>> mine = ServiceFactory.room().listMy(userId);
        if (roomId > 0) {
            for (Map<String, Object> room : mine) {
                Object id = room.get("room_id");
                if (id instanceof Number && ((Number) id).longValue() == roomId) {
                    return roomId;
                }
            }
        }
        Long matched = matchRoom(safeTags, mine);
        if (matched != null) {
            return matched;
        }
        // 兜底：标签写的是别人的公开房间名，也认
        return matchRoom(safeTags, ServiceFactory.room().listPublic(null, null, userId));
    }

    /** 标签里若填写了房间名称（允许带 # 前缀），则关联该房间。 */
    private Long matchRoom(String safeTags, List<Map<String, Object>> rooms) {
        if (safeTags == null || safeTags.isEmpty() || rooms == null || rooms.isEmpty()) {
            return null;
        }
        for (String raw : safeTags.split("[,，、;；]")) {
            String tag = normalizeKey(raw);
            if (tag.isEmpty()) {
                continue;
            }
            for (Map<String, Object> room : rooms) {
                Object title = room.get("title");
                Object id = room.get("room_id");
                if (title != null && id instanceof Number && tag.equals(normalizeKey(title.toString()))) {
                    return ((Number) id).longValue();
                }
            }
        }
        return null;
    }

    /** 归一化：去掉 # / ＃ 前缀、空白与大小写差异。 */
    private String normalizeKey(String value) {
        if (value == null) {
            return "";
        }
        String text = value.replaceAll("\\s+", "");
        while (text.startsWith("#") || text.startsWith("＃")) {
            text = text.substring(1);
        }
        return text.toLowerCase(Locale.ROOT);
    }

    /** 动态详情，仅已审核或作者/管理员可见。 */
    public Map<String, Object> detail(long postId, User viewer) throws BusinessException {
        Map<String, Object> post = postDao.findDetail(postId);
        if (post == null) {
            throw new BusinessException("动态不存在或已被删除");
        }
        String status = String.valueOf(post.get("status"));
        boolean author = viewer != null && post.get("user_id") != null
                && ((Number) post.get("user_id")).longValue() == viewer.getUserId();
        boolean admin = viewer != null && viewer.isStaff();
        if (!"APPROVED".equals(status) && !author && !admin) {
            throw new BusinessException("动态不存在或尚未通过审核");
        }
        Object content = post.get("content");
        String raw = content == null ? "" : content.toString();
        boolean rich = HtmlSanitizer.isHtml(raw);
        post.put("contentHtml", rich ? HtmlSanitizer.clean(raw)
                : HtmlSanitizer.escape(raw).replace("\r\n", "<br>").replace("\n", "<br>"));
        post.put("contentIsHtml", rich);
        List<String> tagList = new ArrayList<>();
        Object tags = post.get("tags");
        if (tags != null) {
            for (String part : tags.toString().split("[,，、;；]")) {
                String tag = part.trim();
                if (!tag.isEmpty()) {
                    tagList.add(tag);
                }
            }
        }
        post.put("tagList", tagList);
        if (viewer != null) {
            post.put("my_like", postDao.hasPostLiked(postId, viewer.getUserId()) ? 1 : 0);
            post.put("my_favorite", postDao.hasPostFavorited(postId, viewer.getUserId()) ? 1 : 0);
        } else {
            post.put("my_like", 0);
            post.put("my_favorite", 0);
        }
        return post;
    }

    public List<Map<String, Object>> comments(long postId, long viewerId) {
        return postDao.listComments(postId, viewerId);
    }

    /** 发表评论：仅已审核动态；文字 0-300 字，图片/附件至少有一个或文字非空。 */
    public long addComment(long postId, long userId, String content,
                           String mediaUrl, String attachmentUrl, String attachmentName) throws BusinessException {
        Post post = postDao.findById(postId);
        if (post == null || !"APPROVED".equals(post.getStatus())) {
            throw new BusinessException("动态不存在或尚未通过审核");
        }
        String text = content == null ? "" : content.trim();
        boolean hasImage = mediaUrl != null && !mediaUrl.trim().isEmpty();
        boolean hasFile = attachmentUrl != null && !attachmentUrl.trim().isEmpty();
        if (text.isEmpty() && !hasImage && !hasFile) {
            throw new BusinessException("评论内容不能为空");
        }
        if (text.length() > 300) {
            throw new BusinessException("评论不能超过 300 字");
        }
        if (!text.isEmpty()) {
            Dfa.Result scan = ServiceFactory.sensitive().check(text);
            if (scan.isHigh()) {
                throw new BusinessException("评论含高危敏感词，无法发布");
            }
            if (scan.isMedium()) {
                text = scan.getMasked();
            }
        }
        return postDao.insertComment(postId, userId, text, mediaUrl,
                hasImage ? "IMAGE" : null, attachmentUrl, attachmentName);
    }

    /** 评论置顶：仅动态作者或管理员可操作，同一动态同时只保留一条置顶。 */
    /** 置顶评论：仅动态作者本人可操作，管理员也不具备该权限。 */
    public void pinComment(long postId, long commentId, long userId, boolean pinned)
            throws BusinessException {
        Post post = postDao.findById(postId);
        if (post == null) {
            throw new BusinessException("动态不存在");
        }
        if (post.getUserId() == null || post.getUserId().longValue() != userId) {
            throw new BusinessException("只有动态作者可以置顶评论");
        }
        Map<String, Object> comment = postDao.findComment(commentId);
        if (comment == null || ((Number) comment.get("post_id")).longValue() != postId) {
            throw new BusinessException("评论不存在");
        }
        if (pinned) {
            postDao.clearPinned(postId);
        }
        postDao.setPinned(commentId, postId, pinned);
    }

    /** 删除评论：评论作者、动态作者或管理员可删除。 */
    public void deleteComment(long postId, long commentId, long userId, boolean admin) throws BusinessException {
        Post post = postDao.findById(postId);
        if (post == null) {
            throw new BusinessException("动态不存在");
        }
        Map<String, Object> comment = postDao.findComment(commentId);
        if (comment == null || ((Number) comment.get("post_id")).longValue() != postId) {
            throw new BusinessException("评论不存在");
        }
        long authorId = ((Number) comment.get("user_id")).longValue();
        boolean postAuthor = post.getUserId() != null && post.getUserId().longValue() == userId;
        if (!admin && authorId != userId && !postAuthor) {
            throw new BusinessException("没有权限删除这条评论");
        }
        postDao.deleteComment(commentId, postId);
    }

    /** 点赞/取消点赞，返回最新点赞数与当前状态。 */
    public Map<String, Object> toggleCommentLike(long postId, long commentId, long userId)
            throws BusinessException {
        Post post = postDao.findById(postId);
        if (post == null || !"APPROVED".equals(post.getStatus())) {
            throw new BusinessException("动态不存在或尚未通过审核");
        }
        Map<String, Object> comment = postDao.findComment(commentId);
        if (comment == null || ((Number) comment.get("post_id")).longValue() != postId) {
            throw new BusinessException("评论不存在");
        }
        boolean liked = postDao.hasLiked(commentId, userId);
        if (liked) {
            postDao.removeLike(commentId, userId);
        } else {
            postDao.addLike(commentId, userId);
        }
        Map<String, Object> data = new java.util.LinkedHashMap<>();
        data.put("liked", !liked);
        data.put("count", postDao.countLikes(commentId));
        return data;
    }

    public Map<String, Object> comment(long commentId) {
        return postDao.findComment(commentId);
    }

    /** 动态点赞/取消点赞，返回最新状态与总数。 */
    public Map<String, Object> togglePostLike(long postId, long userId) throws BusinessException {
        requireApprovedPost(postId);
        boolean liked = postDao.hasPostLiked(postId, userId);
        if (liked) {
            postDao.removePostLike(postId, userId);
        } else {
            postDao.addPostLike(postId, userId);
        }
        Map<String, Object> data = new java.util.LinkedHashMap<>();
        data.put("liked", !liked);
        data.put("count", postDao.countPostLikes(postId));
        return data;
    }

    /** 动态收藏/取消收藏，返回最新状态与总数。 */
    public Map<String, Object> togglePostFavorite(long postId, long userId) throws BusinessException {
        requireApprovedPost(postId);
        boolean favorited = postDao.hasPostFavorited(postId, userId);
        if (favorited) {
            postDao.removePostFavorite(postId, userId);
        } else {
            postDao.addPostFavorite(postId, userId);
        }
        Map<String, Object> data = new java.util.LinkedHashMap<>();
        data.put("favorited", !favorited);
        data.put("count", postDao.countPostFavorites(postId));
        return data;
    }

    /** 我收藏的动态（仅已通过审核）。 */
    public List<Map<String, Object>> myFavorites(long userId) {
        return postDao.listFavorites(userId, 60);
    }

    /** 我点赞过的动态 ID 集合，列表渲染时批量标记。 */
    public java.util.Set<Long> likedPostIds(long userId) {
        return postDao.likedPostIds(userId);
    }

    /** 我收藏过的动态 ID 集合，列表渲染时批量标记。 */
    public java.util.Set<Long> favoritedPostIds(long userId) {
        return postDao.favoritedPostIds(userId);
    }

    private void requireApprovedPost(long postId) throws BusinessException {
        Post post = postDao.findById(postId);
        if (post == null || !"APPROVED".equals(post.getStatus())) {
            throw new BusinessException("动态不存在或尚未通过审核");
        }
    }

    public List<Map<String, Object>> listApproved() {
        return postDao.listApproved(60);
    }

    /** 热门动态（已按热度排序），加工成 feed 供侧栏复用。 */
    public List<Map<String, Object>> hotFeed(User viewer, int limit) {
        return buildFeed(viewer, postDao.listHot(limit));
    }

    /** 按标签筛选已审核动态，加工成 feed。 */
    public List<Map<String, Object>> feedByTag(User viewer, String tag, int limit) {
        return buildFeed(viewer, postDao.listByTag(tag, limit));
    }

    /**
     * 全站标签云：聚合所有已审核动态的标签计数。
     * 返回 [{name, count, weight}]，weight=1..5 的相对热度（用于球的字号/颜色）。
     */
    public List<Map<String, Object>> tagCloud(int limit) {
        java.util.Map<String, Integer> freq = new java.util.LinkedHashMap<>();
        for (String raw : postDao.listAllTagStrings()) {
            if (raw == null) { continue; }
            for (String part : raw.split("[,，、;；]")) {
                String tag = part.trim();
                if (tag.isEmpty()) { continue; }
                freq.put(tag, freq.getOrDefault(tag, 0) + 1);
            }
        }
        List<Map.Entry<String, Integer>> entries = new ArrayList<>(freq.entrySet());
        entries.sort((a, b) -> {
            int c = Integer.compare(b.getValue(), a.getValue());
            return c != 0 ? c : a.getKey().compareTo(b.getKey());
        });
        if (entries.size() > limit) { entries = entries.subList(0, limit); }
        List<Map<String, Object>> cloud = new ArrayList<>();
        int max = entries.isEmpty() ? 1 : entries.get(0).getValue();
        int min = entries.isEmpty() ? 1 : entries.get(entries.size() - 1).getValue();
        int span = Math.max(1, max - min);
        for (Map.Entry<String, Integer> e : entries) {
            Map<String, Object> item = new java.util.LinkedHashMap<>();
            item.put("name", e.getKey());
            item.put("count", e.getValue());
            int weight = 1 + (int) Math.round(4.0 * (e.getValue() - min) / span);
            item.put("weight", Math.max(1, Math.min(5, weight)));
            cloud.add(item);
        }
        return cloud;
    }

    /** 某用户发布的动态（我的发布）。 */
    public List<Map<String, Object>> listByUser(long userId) {
        return postDao.listByUser(userId);
    }

    // ---- 发现页分页 / 搜索 ----
    public int countApproved() { return postDao.countApproved(); }

    public List<Map<String, Object>> feedPaged(User viewer, int offset, int limit) {
        return buildFeed(viewer, postDao.listApprovedPaged(offset, limit));
    }

    public int countSearch(String keyword) { return postDao.countSearch(keyword); }

    public List<Map<String, Object>> searchFeed(User viewer, String keyword, int offset, int limit) {
        return buildFeed(viewer, postDao.search(keyword, offset, limit));
    }

    public int countByTag(String tag) { return postDao.countByTag(tag); }

    public List<Map<String, Object>> feedByTag(User viewer, String tag, int offset, int limit) {
        return buildFeed(viewer, postDao.listByTagPaged(tag, offset, limit));
    }

    public int countFavorites(long userId) { return postDao.countFavorites(userId); }

    public List<Map<String, Object>> myFavoritesPaged(User viewer, long userId, int offset, int limit) {
        return buildFeed(viewer, postDao.listFavoritesPaged(userId, offset, limit));
    }

    /**
     * 把动态原始 Map 加工成展示用 feed（驼峰字段 + 正文摘要 + 标签拆分 + 点赞/收藏状态）。
     * 发现页与"我的发布"共用，保证卡片结构一致。
     */
    public List<Map<String, Object>> buildFeed(User viewer, List<Map<String, Object>> posts) {
        long viewerId = viewer == null ? 0L : viewer.getUserId();
        java.util.Set<Long> likedIds = viewerId > 0 ? likedPostIds(viewerId) : java.util.Collections.emptySet();
        java.util.Set<Long> favoriteIds = viewerId > 0 ? favoritedPostIds(viewerId) : java.util.Collections.emptySet();
        List<Map<String, Object>> feed = new ArrayList<>();
        if (posts == null) {
            return feed;
        }
        for (Map<String, Object> post : posts) {
            Map<String, Object> item = new java.util.LinkedHashMap<>();
            long postId = ((Number) post.get("post_id")).longValue();
            String rawContent = post.get("content") == null ? "" : String.valueOf(post.get("content"));
            boolean richText = HtmlSanitizer.isHtml(rawContent);
            String plain = HtmlSanitizer.toPlainText(rawContent);
            item.put("kind", "POST");
            item.put("id", postId);
            item.put("title", post.get("title"));
            item.put("excerpt", truncateText(plain, 140));
            item.put("contentHtml", richText ? HtmlSanitizer.clean(rawContent)
                    : HtmlSanitizer.escape(rawContent).replace("\r\n", "<br>").replace("\n", "<br>"));
            item.put("contentIsHtml", richText);
            item.put("category", post.get("category"));
            item.put("tags", splitTags(post.get("tags")));
            item.put("roomId", post.get("room_id"));
            item.put("roomTitle", post.get("room_title"));
            item.put("mediaUrl", post.get("media_url"));
            item.put("mediaType", post.get("media_type"));
            item.put("attachmentUrl", post.get("attachment_url"));
            item.put("attachmentName", post.get("attachment_name"));
            item.put("authorName", post.get("author_name"));
            item.put("authorAvatar", post.get("author_avatar"));
            item.put("authorId", post.get("user_id"));
            item.put("createTime", post.get("create_time"));
            item.put("commentCount", post.get("comment_count"));
            item.put("likeCount", post.get("like_count"));
            item.put("favoriteCount", post.get("favorite_count"));
            item.put("liked", likedIds.contains(postId));
            item.put("favorited", favoriteIds.contains(postId));
            item.put("status", post.get("status"));
            item.put("link", "/discover?action=detail&id=" + postId);
            feed.add(item);
        }
        return feed;
    }

    private String truncateText(String text, int limit) {
        if (text == null) {
            return "";
        }
        String trimmed = text.trim();
        return trimmed.length() > limit ? trimmed.substring(0, limit) + "…" : trimmed;
    }

    /** 逗号分隔的标签转列表。 */
    private List<String> splitTags(Object value) {
        List<String> list = new ArrayList<>();
        if (value == null) {
            return list;
        }
        for (String part : String.valueOf(value).split(",")) {
            String tag = part.trim();
            if (!tag.isEmpty()) {
                list.add(tag);
            }
        }
        return list;
    }

    /** 首页/侧栏预览：附带纯文本摘要。 */
    public List<Map<String, Object>> previewList(int limit) {
        List<Map<String, Object>> raw = postDao.listApproved(limit);
        List<Map<String, Object>> out = new ArrayList<>();
        for (Map<String, Object> p : raw) {
            Map<String, Object> item = new java.util.HashMap<>(p);
            Object content = p.get("content");
            String plain = HtmlSanitizer.toPlainText(content == null ? "" : content.toString()).trim();
            if (plain.length() > 120) {
                plain = plain.substring(0, 120) + "…";
            }
            item.put("excerpt", plain);
            out.add(item);
        }
        return out;
    }

    /** 待审核列表，附带纯文本节选供后台展示。 */
    public List<Map<String, Object>> listPending() {
        List<Map<String, Object>> list = postDao.listPending();
        for (Map<String, Object> item : list) {
            Object content = item.get("content");
            item.put("content_text", HtmlSanitizer.toPlainText(content == null ? "" : content.toString()));
        }
        return list;
    }

    /** 后台审核列表：包含全部审核状态，并附带纯文本节选。 */
    public List<Map<String, Object>> listForAudit() {
        List<Map<String, Object>> list = postDao.listForAudit();
        for (Map<String, Object> item : list) {
            Object content = item.get("content");
            item.put("content_text", HtmlSanitizer.toPlainText(content == null ? "" : content.toString()));
        }
        return list;
    }

    public List<String> categories() {
        return postDao.listCategories();
    }

    public Post find(long postId) {
        return postDao.findById(postId);
    }

    public void audit(long postId, boolean pass, String reason) throws BusinessException {
        Post post = postDao.findById(postId);
        if (post == null) {
            throw new BusinessException("动态不存在");
        }
        if (!"PENDING".equals(post.getStatus())) {
            throw new BusinessException("该动态已审核");
        }
        String rejectReason = pass ? null : (reason == null || reason.trim().isEmpty() ? "内容不符合社区规范" : reason.trim());
        if (rejectReason != null && rejectReason.length() > 200) {
            rejectReason = rejectReason.substring(0, 200);
        }
        postDao.audit(postId, pass ? "APPROVED" : "REJECTED", rejectReason);
        try {
            ServiceFactory.message().createAuditNotice(post.getUserId(), "动态", pass, rejectReason,
                    "/discover#post-" + postId);
        } catch (Exception ignored) {
            // 通知失败不影响审核
        }
    }
}
