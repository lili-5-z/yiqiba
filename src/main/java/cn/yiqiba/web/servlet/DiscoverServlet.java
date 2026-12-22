package cn.yiqiba.web.servlet;

import cn.yiqiba.entity.Post;
import cn.yiqiba.entity.User;
import cn.yiqiba.service.ServiceFactory;
import cn.yiqiba.util.BusinessException;
import cn.yiqiba.util.HtmlSanitizer;
import cn.yiqiba.util.JsonUtil;
import cn.yiqiba.util.SpaceUploads;
import cn.yiqiba.util.UploadStore;
import cn.yiqiba.web.BaseServlet;

import javax.servlet.ServletException;
import javax.servlet.annotation.MultipartConfig;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.Part;
import java.io.File;
import java.io.FileInputStream;
import java.io.IOException;
import java.io.InputStream;
import java.io.OutputStream;
import java.net.URLEncoder;
import java.util.ArrayList;
import java.util.Arrays;
import java.util.Comparator;
import java.util.Date;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Locale;
import java.util.Map;

/** 发现：图文/视频动态流（已审动态 + 已审笔记）与发布。 */
@WebServlet("/discover")
@MultipartConfig(maxFileSize = 500L * 1024 * 1024, maxRequestSize = 540L * 1024 * 1024)
public class DiscoverServlet extends BaseServlet {

    private static final List<String> VIDEO_EXT = Arrays.asList("mp4", "webm");
    private static final int PAGE_SIZE = 16;

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        User user = currentUser(req);
        if ("download".equals(param(req, "action"))) {
            downloadAttachment(req, resp, user);
            return;
        }
        if ("downloadComment".equals(param(req, "action"))) {
            downloadCommentAttachment(req, resp, user);
            return;
        }
        if ("detail".equals(param(req, "action"))) {
            long id;
            try {
                id = Long.parseLong(param(req, "id"));
            } catch (Exception e) {
                resp.sendError(HttpServletResponse.SC_NOT_FOUND);
                return;
            }
            try {
                req.setAttribute("post", ServiceFactory.post().detail(id, user));
                req.setAttribute("comments", ServiceFactory.post().comments(id,
                        user == null ? 0L : user.getUserId()));
                req.setAttribute("tagCloud", ServiceFactory.post().tagCloud(48));
                req.setAttribute("hotPosts", ServiceFactory.post().hotFeed(user, 30));
                req.setAttribute("loginUser", user);
                forward(req, resp, "discover-detail");
            } catch (BusinessException e) {
                req.setAttribute("errorMessage", e.getMessage());
                resp.setStatus(404);
                forward(req, resp, "error");
            }
            return;
        }
        if ("create".equals(param(req, "action"))) {
            if (user == null) {
                redirect(req, resp, "/login?redirect=%2Fdiscover%3Faction%3Dcreate");
                return;
            }
            req.setAttribute("categories", ServiceFactory.post().categories());
            forward(req, resp, "discover-create");
            return;
        }
        if ("edit".equals(param(req, "action"))) {
            if (user == null) {
                redirect(req, resp, "/login?redirect=%2Fdiscover");
                return;
            }
            long id;
            try {
                id = Long.parseLong(param(req, "id"));
            } catch (Exception e) {
                resp.sendError(HttpServletResponse.SC_NOT_FOUND);
                return;
            }
            try {
                Map<String, Object> post = ServiceFactory.post().detail(id, user);
                Object authorId = post.get("user_id");
                if (authorId == null || ((Number) authorId).longValue() != user.getUserId()) {
                    throw new BusinessException("只能编辑自己发布的动态");
                }
                req.setAttribute("post", post);
                req.setAttribute("categories", ServiceFactory.post().categories());
                forward(req, resp, "discover-edit");
            } catch (BusinessException e) {
                req.setAttribute("errorMessage", e.getMessage());
                resp.setStatus(HttpServletResponse.SC_FORBIDDEN);
                forward(req, resp, "error");
            }
            return;
        }
        boolean favoritesOnly = "favorite".equals(param(req, "filter"));
        String activeTag = param(req, "tag");
        if (activeTag != null) { activeTag = activeTag.trim(); }
        if (activeTag != null && activeTag.isEmpty()) { activeTag = null; }
        String keyword = param(req, "keyword");
        if (keyword != null) { keyword = keyword.trim(); }
        if (keyword != null && keyword.isEmpty()) { keyword = null; }

        // 分页参数：当前页从 1 起，越界时夹到合法范围
        int page = 1;
        try {
            String p = param(req, "page");
            if (p != null) { page = Integer.parseInt(p); }
        } catch (NumberFormatException e) { page = 1; }
        if (page < 1) { page = 1; }
        int offset = (page - 1) * PAGE_SIZE;

        int total;
        if (favoritesOnly) {
            if (user == null) {
                redirect(req, resp, "/login?redirect=%2Fdiscover%3Ffilter%3Dfavorite");
                return;
            }
            total = ServiceFactory.post().countFavorites(user.getUserId());
        } else if (keyword != null) {
            total = ServiceFactory.post().countSearch(keyword);
        } else if (activeTag != null) {
            total = ServiceFactory.post().countByTag(activeTag);
        } else {
            total = ServiceFactory.post().countApproved();
        }
        int totalPages = (int) Math.ceil(total / (double) PAGE_SIZE);
        if (totalPages < 1) { totalPages = 1; }
        if (page > totalPages) { page = totalPages; offset = (page - 1) * PAGE_SIZE; }

        if (favoritesOnly) {
            req.setAttribute("feed", ServiceFactory.post().myFavoritesPaged(user, user.getUserId(), offset, PAGE_SIZE));
        } else if (keyword != null) {
            req.setAttribute("feed", ServiceFactory.post().searchFeed(user, keyword, offset, PAGE_SIZE));
        } else if (activeTag != null) {
            req.setAttribute("feed", ServiceFactory.post().feedByTag(user, activeTag, offset, PAGE_SIZE));
        } else {
            req.setAttribute("feed", ServiceFactory.post().feedPaged(user, offset, PAGE_SIZE));
        }
        req.setAttribute("favoritesOnly", favoritesOnly);
        req.setAttribute("activeTag", activeTag);
        req.setAttribute("keyword", keyword);
        req.setAttribute("page", page);
        req.setAttribute("totalPages", totalPages);
        req.setAttribute("total", total);
        req.setAttribute("loginUser", user);
        forward(req, resp, "discover");
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        User user = currentUser(req);
        String action = param(req, "action");
        if ("uploadImage".equals(action)) {
            uploadEditorImage(req, resp, user);
            return;
        }
        if ("uploadMedia".equals(action)) {
            uploadPostMedia(req, resp, user);
            return;
        }
        if ("uploadAttachment".equals(action)) {
            uploadPostAttachment(req, resp, user);
            return;
        }
        if (user == null) {
            if ("post/like".equals(action) || "post/favorite".equals(action)) {
                JsonUtil.fail(resp, 401, "请先登录后再操作");
                return;
            }
            redirect(req, resp, "/login");
            return;
        }
        if ("post/like".equals(action)) {
            try {
                JsonUtil.ok(resp, "ok", ServiceFactory.post().togglePostLike(longParam(req, "postId"), user.getUserId()));
            } catch (BusinessException e) {
                JsonUtil.fail(resp, e.getMessage());
            }
            return;
        }
        if ("post/favorite".equals(action)) {
            try {
                JsonUtil.ok(resp, "ok",
                        ServiceFactory.post().togglePostFavorite(longParam(req, "postId"), user.getUserId()));
            } catch (BusinessException e) {
                JsonUtil.fail(resp, e.getMessage());
            }
            return;
        }
        if ("post/delete".equals(action)) {
            try {
                ServiceFactory.post().delete(longParam(req, "postId"), user.getUserId(), user.isAdmin());
                JsonUtil.ok(resp, "动态已删除");
            } catch (BusinessException e) {
                JsonUtil.fail(resp, e.getMessage());
            }
            return;
        }
        if ("comment".equals(action)) {
            long postId;
            try {
                postId = Long.parseLong(param(req, "postId"));
            } catch (NumberFormatException e) {
                redirect(req, resp, "/discover");
                return;
            }
            try {
                String imageUrl = null;
                String attachmentUrl = null;
                String attachmentName = null;
                String contentType = req.getContentType();
                if (contentType != null && contentType.toLowerCase(Locale.ROOT).startsWith("multipart/")) {
                    Part image = req.getPart("image");
                    imageUrl = SpaceUploads.saveCommentImage(image, req);
                    Part attachment = req.getPart("attachment");
                    attachmentUrl = SpaceUploads.saveCommentAttachment(attachment, req);
                    attachmentName = displayName(attachment == null ? null : attachment.getSubmittedFileName());
                }
                ServiceFactory.post().addComment(postId, user.getUserId(), param(req, "content"),
                        imageUrl, attachmentUrl, attachmentName);
                flash(req, "评论已发布");
            } catch (BusinessException e) {
                flashError(req, e.getMessage());
            } catch (IllegalStateException e) {
                flashError(req, "上传文件超过大小限制：图片≤5MB、附件≤20MB");
            } catch (Exception e) {
                flashError(req, "评论发布失败，请确认文件格式或大小");
            }
            redirect(req, resp, "/discover?action=detail&id=" + postId);
            return;
        }
        if ("comment/like".equals(action)) {
            try {
                long postId = longParam(req, "postId");
                long commentId = longParam(req, "commentId");
                JsonUtil.ok(resp, "ok", ServiceFactory.post().toggleCommentLike(postId, commentId, user.getUserId()));
            } catch (BusinessException e) {
                JsonUtil.fail(resp, e.getMessage());
            }
            return;
        }
        if ("comment/pin".equals(action)) {
            try {
                long postId = longParam(req, "postId");
                long commentId = longParam(req, "commentId");
                boolean pinned = "1".equals(param(req, "pinned"));
                ServiceFactory.post().pinComment(postId, commentId, user.getUserId(), pinned);
                JsonUtil.ok(resp, pinned ? "评论已置顶" : "已取消置顶");
            } catch (BusinessException e) {
                JsonUtil.fail(resp, e.getMessage());
            }
            return;
        }
        if ("comment/delete".equals(action)) {
            try {
                long postId = longParam(req, "postId");
                long commentId = longParam(req, "commentId");
                ServiceFactory.post().deleteComment(postId, commentId, user.getUserId(), user.isAdmin());
                JsonUtil.ok(resp, "评论已删除");
            } catch (BusinessException e) {
                JsonUtil.fail(resp, e.getMessage());
            }
            return;
        }
        if ("post/report".equals(action)) {
            try {
                Post target = ServiceFactory.post().find(longParam(req, "postId"));
                if (target == null) {
                    JsonUtil.fail(resp, "动态不存在或已被删除");
                    return;
                }
                String reason = param(req, "reason");
                if (reason == null || reason.trim().isEmpty()) {
                    reason = "动态内容不合适";
                }
                ServiceFactory.report().report(user.getUserId(), "POST", target.getPostId(), reason, param(req, "category"));
                JsonUtil.ok(resp, "举报已提交，管理员会尽快处理");
            } catch (BusinessException e) {
                JsonUtil.fail(resp, e.getMessage());
            }
            return;
        }
        if ("comment/report".equals(action)) {
            try {
                long commentId = longParam(req, "commentId");
                Map<String, Object> comment = ServiceFactory.post().comment(commentId);
                if (comment == null) {
                    JsonUtil.fail(resp, "评论不存在或已被删除");
                    return;
                }
                String reason = param(req, "reason");
                if (reason == null || reason.trim().isEmpty()) {
                    reason = "评论内容不合适";
                }
                ServiceFactory.report().report(user.getUserId(), "COMMENT", commentId, reason, param(req, "category"));
                JsonUtil.ok(resp, "举报已提交，管理员会尽快处理");
            } catch (BusinessException e) {
                JsonUtil.fail(resp, e.getMessage());
            }
            return;
        }
        if ("update".equals(action)) {
            long postId = 0L;
            try {
                postId = longParam(req, "postId");
            } catch (BusinessException ignored) {
                // 参数缺失按无效处理
            }
            if (postId <= 0) {
                redirect(req, resp, "/discover");
                return;
            }
            try {
                String mediaUrl = null;
                String mediaType = null;
                String attachmentUrl = null;
                String attachmentName = null;
                // 提前上传好的文件直接复用，避免提交表单时重复上传大视频
                String[] uploaded = resolveUploadedMedia(param(req, "mediaUrl"));
                if (uploaded != null) {
                    mediaUrl = uploaded[0];
                    mediaType = uploaded[1];
                }
                String preAttachment = resolveUploadedAttachment(param(req, "attachmentUrl"));
                if (preAttachment != null) {
                    attachmentUrl = preAttachment;
                    attachmentName = displayName(param(req, "attachmentName"));
                }
                String contentType = req.getContentType();
                if (contentType != null && contentType.toLowerCase(Locale.ROOT).startsWith("multipart/")) {
                    Part part = req.getPart("media");
                    if (mediaUrl == null && part != null && part.getSize() > 0) {
                        String ext = extension(part.getSubmittedFileName());
                        if (VIDEO_EXT.contains(ext)) {
                            mediaUrl = SpaceUploads.saveVideo(part, req);
                            mediaType = "VIDEO";
                        } else {
                            mediaUrl = SpaceUploads.saveImage(part, req);
                            mediaType = "IMAGE";
                        }
                    }
                    Part attachment = req.getPart("attachment");
                    if (attachmentUrl == null && attachment != null && attachment.getSize() > 0) {
                        attachmentUrl = SpaceUploads.saveAttachment(attachment, req);
                        attachmentName = displayName(attachment.getSubmittedFileName());
                    }
                }
                long roomId = 0L;
                try {
                    roomId = Long.parseLong(param(req, "roomId"));
                } catch (Exception ignored) {
                    // 未选择关联房间
                }
                ServiceFactory.post().update(postId, user.getUserId(),
                        param(req, "title"), param(req, "category"), param(req, "tags"), param(req, "content"),
                        mediaUrl, mediaType, attachmentUrl, attachmentName, roomId,
                        "1".equals(param(req, "removeMedia")), "1".equals(param(req, "removeAttachment")));
                flash(req, "动态已更新");
                redirect(req, resp, "/discover?action=detail&id=" + postId);
            } catch (BusinessException e) {
                flashError(req, e.getMessage());
                redirect(req, resp, "/discover?action=edit&id=" + postId);
            } catch (IllegalStateException e) {
                flashError(req, "上传文件超过大小限制：图片≤5MB、视频≤500MB、附件≤20MB，请调整后重试");
                redirect(req, resp, "/discover?action=edit&id=" + postId);
            } catch (Exception e) {
                flashError(req, "保存失败，请确认文件格式或大小是否超限");
                redirect(req, resp, "/discover?action=edit&id=" + postId);
            }
            return;
        }
        if (!"publish".equals(action)) {
            redirect(req, resp, "/discover");
            return;
        }
        try {
            String title = param(req, "title");
            String category = param(req, "category");
            String tags = param(req, "tags");
            String content = param(req, "content");
            String mediaUrl = null;
            String mediaType = null;
            String attachmentUrl = null;
            String attachmentName = null;
            // 提前上传好的文件直接复用，避免提交表单时重复上传大视频
            String[] uploaded = resolveUploadedMedia(param(req, "mediaUrl"));
            if (uploaded != null) {
                mediaUrl = uploaded[0];
                mediaType = uploaded[1];
            }
            String preAttachment = resolveUploadedAttachment(param(req, "attachmentUrl"));
            if (preAttachment != null) {
                attachmentUrl = preAttachment;
                attachmentName = displayName(param(req, "attachmentName"));
            }
            String contentType = req.getContentType();
            if (contentType != null && contentType.toLowerCase(Locale.ROOT).startsWith("multipart/")) {
                Part part = req.getPart("media");
                if (mediaUrl == null && part != null && part.getSize() > 0) {
                    String ext = extension(part.getSubmittedFileName());
                    if (VIDEO_EXT.contains(ext)) {
                        mediaUrl = SpaceUploads.saveVideo(part, req);
                        mediaType = "VIDEO";
                    } else {
                        mediaUrl = SpaceUploads.saveImage(part, req);
                        mediaType = "IMAGE";
                    }
                }
                Part attachment = req.getPart("attachment");
                if (attachmentUrl == null && attachment != null && attachment.getSize() > 0) {
                    attachmentUrl = SpaceUploads.saveAttachment(attachment, req);
                    attachmentName = displayName(attachment.getSubmittedFileName());
                }
            }
            long roomId = 0L;
            try {
                roomId = Long.parseLong(param(req, "roomId"));
            } catch (Exception ignored) {
                // 未选择关联房间
            }
            ServiceFactory.post().publish(user.getUserId(), title, category, tags, content,
                    mediaUrl, mediaType, attachmentUrl, attachmentName, roomId);
            flash(req, "动态已发布");
            redirect(req, resp, "/discover");
        } catch (BusinessException e) {
            flashError(req, e.getMessage());
            redirect(req, resp, "/discover?action=create");
        } catch (IllegalStateException e) {
            flashError(req, "上传文件超过大小限制：图片≤5MB、视频≤500MB、附件≤20MB，请调整后重试");
            redirect(req, resp, "/discover?action=create");
        } catch (Exception e) {
            flashError(req, "发布失败，请确认文件格式或大小是否超限");
            redirect(req, resp, "/discover?action=create");
        }
    }

    /** 正文编辑器插图：接收本地图片上传，返回可插入的图片地址。 */
    private void uploadEditorImage(HttpServletRequest req, HttpServletResponse resp, User user)
            throws IOException {
        if (user == null) {
            JsonUtil.fail(resp, 401, "请先登录");
            return;
        }
        try {
            String url = SpaceUploads.saveImage(req.getPart("file"), req);
            if (url == null) {
                JsonUtil.fail(resp, "请选择要插入的图片");
                return;
            }
            Map<String, Object> data = new LinkedHashMap<>();
            data.put("url", url);
            JsonUtil.ok(resp, "上传成功", data);
        } catch (BusinessException e) {
            JsonUtil.fail(resp, e.getMessage());
        } catch (Exception e) {
            JsonUtil.fail(resp, "图片上传失败，请确认格式或大小是否超限");
        }
    }

    /** 发布页选中媒体后立即上传，返回站内地址，避免大视频在表单提交时才上传且易丢失。 */
    private void uploadPostMedia(HttpServletRequest req, HttpServletResponse resp, User user)
            throws IOException {
        if (user == null) {
            JsonUtil.fail(resp, 401, "请先登录");
            return;
        }
        try {
            Part part = req.getPart("media");
            if (part == null || part.getSize() == 0) {
                JsonUtil.fail(resp, "请选择要上传的图片或视频");
                return;
            }
            String ext = extension(part.getSubmittedFileName());
            String url;
            String type;
            if (VIDEO_EXT.contains(ext)) {
                url = SpaceUploads.saveVideo(part, req);
                type = "VIDEO";
            } else {
                url = SpaceUploads.saveImage(part, req);
                type = "IMAGE";
            }
            if (url == null) {
                JsonUtil.fail(resp, "上传失败，请重新选择文件");
                return;
            }
            Map<String, Object> data = new LinkedHashMap<>();
            data.put("url", url);
            data.put("type", type);
            data.put("name", displayName(part.getSubmittedFileName()));
            data.put("size", part.getSize());
            JsonUtil.ok(resp, "上传成功", data);
        } catch (BusinessException e) {
            JsonUtil.fail(resp, e.getMessage());
        } catch (IllegalStateException e) {
            JsonUtil.fail(resp, "上传文件超过大小限制：图片≤5MB、视频≤500MB");
        } catch (Exception e) {
            JsonUtil.fail(resp, "上传失败，请确认文件格式或大小是否超限");
        }
    }

    /** 发布页选中附件后立即上传，返回站内地址与展示名称。 */
    private void uploadPostAttachment(HttpServletRequest req, HttpServletResponse resp, User user)
            throws IOException {
        if (user == null) {
            JsonUtil.fail(resp, 401, "请先登录");
            return;
        }
        try {
            Part part = req.getPart("attachment");
            if (part == null || part.getSize() == 0) {
                JsonUtil.fail(resp, "请选择要上传的附件");
                return;
            }
            String url = SpaceUploads.saveAttachment(part, req);
            if (url == null) {
                JsonUtil.fail(resp, "上传失败，请重新选择文件");
                return;
            }
            Map<String, Object> data = new LinkedHashMap<>();
            data.put("url", url);
            data.put("name", displayName(part.getSubmittedFileName()));
            data.put("size", part.getSize());
            JsonUtil.ok(resp, "上传成功", data);
        } catch (BusinessException e) {
            JsonUtil.fail(resp, e.getMessage());
        } catch (IllegalStateException e) {
            JsonUtil.fail(resp, "附件不能超过 20MB");
        } catch (Exception e) {
            JsonUtil.fail(resp, "附件上传失败，请确认文件格式或大小是否超限");
        }
    }

    /** 校验前端回传的预上传媒体地址，只接受本站上传目录中的图片/视频。 */
    private String[] resolveUploadedMedia(String url) {
        if (url == null) {
            return null;
        }
        String ref = url.trim();
        if (!ref.startsWith("/static/uploads/")) {
            return null;
        }
        File file = UploadStore.resolveUrl(ref);
        if (file == null || !file.isFile()) {
            return null;
        }
        String ext = extension(ref);
        if (VIDEO_EXT.contains(ext)) {
            return new String[]{ref, "VIDEO"};
        }
        if (Arrays.asList("jpg", "jpeg", "png", "gif", "webp").contains(ext)) {
            return new String[]{ref, "IMAGE"};
        }
        return null;
    }

    /** 校验前端回传的预上传附件地址，只接受本站上传目录中的附件文件。 */
    private String resolveUploadedAttachment(String url) {
        if (url == null) {
            return null;
        }
        String ref = url.trim();
        if (!ref.startsWith("/static/uploads/")) {
            return null;
        }
        File file = UploadStore.resolveUrl(ref);
        if (file == null || !file.isFile()) {
            return null;
        }
        return ref;
    }

    private List<Map<String, Object>> buildFeed(User viewer, List<Map<String, Object>> posts) {
        long viewerId = viewer == null ? 0L : viewer.getUserId();
        java.util.Set<Long> likedIds = viewerId > 0
                ? ServiceFactory.post().likedPostIds(viewerId) : java.util.Collections.emptySet();
        java.util.Set<Long> favoriteIds = viewerId > 0
                ? ServiceFactory.post().favoritedPostIds(viewerId) : java.util.Collections.emptySet();
        List<Map<String, Object>> feed = new ArrayList<>();
        for (Map<String, Object> post : posts) {
            Map<String, Object> item = new LinkedHashMap<>();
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
            item.put("link", "/discover?action=detail&id=" + postId);
            feed.add(item);
        }
        return feed.size() > 60 ? new ArrayList<>(feed.subList(0, 60)) : feed;
    }

    /** 下载动态附件，使用原始文件名。 */
    private void downloadAttachment(HttpServletRequest req, HttpServletResponse resp, User user) throws IOException {
        long id;
        try {
            id = Long.parseLong(param(req, "id"));
        } catch (Exception e) {
            resp.sendError(HttpServletResponse.SC_NOT_FOUND);
            return;
        }
        Post post = ServiceFactory.post().find(id);
        boolean owner = user != null && post != null && post.getUserId() != null
                && post.getUserId().longValue() == user.getUserId();
        if (post == null || post.getAttachmentUrl() == null || post.getAttachmentUrl().isEmpty()
                || (!"APPROVED".equals(post.getStatus()) && !owner
                    && (user == null || !user.isStaff()))) {
            resp.sendError(HttpServletResponse.SC_NOT_FOUND);
            return;
        }
        File file = UploadStore.resolveUrl(post.getAttachmentUrl());
        if (file == null) {
            resp.sendError(HttpServletResponse.SC_NOT_FOUND);
            return;
        }
        String name = post.getAttachmentName() == null || post.getAttachmentName().isEmpty()
                ? file.getName() : post.getAttachmentName();
        sendFile(resp, file, name);
    }

    /** 下载评论附件：评论所在动态需已通过审核，作者与管理员可预览未审动态。 */
    private void downloadCommentAttachment(HttpServletRequest req, HttpServletResponse resp, User user)
            throws IOException {
        long commentId;
        try {
            commentId = Long.parseLong(param(req, "id"));
        } catch (Exception e) {
            resp.sendError(HttpServletResponse.SC_NOT_FOUND);
            return;
        }
        Map<String, Object> comment = ServiceFactory.post().comment(commentId);
        if (comment == null || comment.get("attachment_url") == null) {
            resp.sendError(HttpServletResponse.SC_NOT_FOUND);
            return;
        }
        long postId = ((Number) comment.get("post_id")).longValue();
        Post post = ServiceFactory.post().find(postId);
        boolean owner = user != null && post != null && post.getUserId() != null
                && post.getUserId().longValue() == user.getUserId();
        boolean admin = user != null && user.isStaff();
        if (post == null || (!"APPROVED".equals(post.getStatus()) && !owner && !admin)) {
            resp.sendError(HttpServletResponse.SC_NOT_FOUND);
            return;
        }
        File file = UploadStore.resolveUrl(String.valueOf(comment.get("attachment_url")));
        if (file == null) {
            resp.sendError(HttpServletResponse.SC_NOT_FOUND);
            return;
        }
        Object rawName = comment.get("attachment_name");
        sendFile(resp, file, rawName == null || String.valueOf(rawName).isEmpty()
                ? file.getName() : String.valueOf(rawName));
    }

    private void sendFile(HttpServletResponse resp, File file, String name) throws IOException {
        String ascii = name.replaceAll("[^\\x20-\\x7E]", "_");
        String encoded = URLEncoder.encode(name, "UTF-8").replace("+", "%20");
        resp.setContentType("application/octet-stream");
        resp.setContentLengthLong(file.length());
        resp.setHeader("Content-Disposition",
                "attachment; filename=\"" + ascii + "\"; filename*=UTF-8''" + encoded);
        try (InputStream in = new FileInputStream(file); OutputStream out = resp.getOutputStream()) {
            byte[] buffer = new byte[8192];
            int read;
            while ((read = in.read(buffer)) != -1) {
                out.write(buffer, 0, read);
            }
        }
    }

    /** 只保留文件名本身并限制长度，避免路径和超长名称入库。 */
    private String displayName(String submitted) {
        if (submitted == null) {
            return null;
        }
        String name = submitted.replace('\\', '/');
        int slash = name.lastIndexOf('/');
        if (slash >= 0) {
            name = name.substring(slash + 1);
        }
        name = name.replaceAll("[\\r\\n\\t]", "").trim();
        if (name.isEmpty()) {
            return "附件";
        }
        return name.length() > 120 ? name.substring(0, 120) : name;
    }

    private String truncate(Object value) {
        if (value == null) {
            return "";
        }
        String text = String.valueOf(value).trim();
        return text.length() > 200 ? text.substring(0, 200) + "…" : text;
    }

    /** 摘要截断：按纯文本长度限制。 */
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

    private String extension(String filename) {
        if (filename == null || !filename.contains(".")) {
            return "";
        }
        return filename.substring(filename.lastIndexOf('.') + 1).toLowerCase(Locale.ROOT);
    }
}
