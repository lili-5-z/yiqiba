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
                        String attachmentUrl, String attachmentName) throws BusinessException {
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
        String status = scan.getLevel() == Dfa.LEVEL_LOW ? "PENDING" : "APPROVED";

        String html = HtmlSanitizer.clean(rawContent);
        Post post = new Post();
        post.setUserId(userId);
        post.setRoomId(matchRoom(userId, safeTags));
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

    /** 标签里若填写了本人某个房间的名称，则自动关联该房间。 */
    private Long matchRoom(long userId, String safeTags) {
        if (safeTags == null || safeTags.isEmpty()) {
            return null;
        }
        List<Map<String, Object>> rooms = ServiceFactory.room().listMy(userId);
        for (String raw : safeTags.split(",\\s*")) {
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

    private String normalizeKey(String value) {
        return value == null ? "" : value.replaceAll("\\s+", "").toLowerCase(Locale.ROOT);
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
        boolean admin = viewer != null && viewer.isAdmin();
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
        return post;
    }

    public List<Map<String, Object>> comments(long postId) {
        return postDao.listComments(postId);
    }

    /** 发表评论：仅已审核动态，1-300 字，敏感词分级处理。 */
    public long addComment(long postId, long userId, String content) throws BusinessException {
        Post post = postDao.findById(postId);
        if (post == null || !"APPROVED".equals(post.getStatus())) {
            throw new BusinessException("动态不存在或尚未通过审核");
        }
        String text = content == null ? "" : content.trim();
        if (text.isEmpty()) {
            throw new BusinessException("评论内容不能为空");
        }
        if (text.length() > 300) {
            throw new BusinessException("评论不能超过 300 字");
        }
        Dfa.Result scan = ServiceFactory.sensitive().check(text);
        if (scan.isHigh()) {
            throw new BusinessException("评论含高危敏感词，无法发布");
        }
        if (scan.isMedium()) {
            text = scan.getMasked();
        }
        return postDao.insertComment(postId, userId, text);
    }

    public List<Map<String, Object>> listApproved() {
        return postDao.listApproved(60);
    }

    /** 某用户发布的动态（我的发布）。 */
    public List<Map<String, Object>> listByUser(long userId) {
        return postDao.listByUser(userId);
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
