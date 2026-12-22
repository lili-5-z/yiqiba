package cn.yiqiba.web.servlet;

import cn.yiqiba.entity.User;
import cn.yiqiba.service.ServiceFactory;
import cn.yiqiba.util.BusinessException;
import cn.yiqiba.util.JsonUtil;
import cn.yiqiba.util.RoomPresence;
import cn.yiqiba.util.SpaceUploads;
import cn.yiqiba.web.BaseServlet;
import com.alibaba.fastjson2.JSONObject;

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
import java.util.List;
import java.util.Locale;
import java.util.Map;

/** 房间相关：列表、详情、创建、加入、退出与房主控制。 */
@WebServlet("/room/*")
@MultipartConfig(maxFileSize = 500L * 1024 * 1024, maxRequestSize = 540L * 1024 * 1024)
public class RoomServlet extends BaseServlet {

    /** 房间列表每页条数。 */
    private static final int PAGE_SIZE = 20;

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        String action = req.getPathInfo() == null ? "/list" : req.getPathInfo();
        User user = currentUser(req);
        long viewerId = user == null ? 0L : user.getUserId();
        try {
            if ("/detail".equals(action)) {
                long roomId = longParam(req, "id");
                // 封禁期间所有访客均只显示封禁说明；到期后 bannedInfo 会自动解除封禁。
                cn.yiqiba.entity.Room bannedRoom = ServiceFactory.room().bannedInfo(roomId);
                boolean bannedOwner = bannedRoom != null && user != null && bannedRoom.getOwnerId() != null
                        && bannedRoom.getOwnerId().longValue() == user.getUserId();
                if (bannedRoom != null && !bannedOwner) {
                    req.setAttribute("bannedRoom", bannedRoom);
                    forward(req, resp, "room-banned");
                    return;
                }
                Map<String, Object> room = ServiceFactory.room().detail(roomId, viewerId, user);
                req.setAttribute("room", room);
                req.setAttribute("members", ServiceFactory.room().listMembers(roomId));
                req.setAttribute("activeFocus", ServiceFactory.focus().active(viewerId));
                req.setAttribute("focusToday", ServiceFactory.focus().today(viewerId));
                req.setAttribute("lockerFiles", ServiceFactory.room().lockerFiles(roomId));
                forward(req, resp, "room");
                return;
            }
            if ("/locker/download".equals(action)) {
                Map<String, Object> file = ServiceFactory.room().downloadLocker(longParam(req, "id"));
                resp.sendRedirect(req.getContextPath() + file.get("file_path"));
                return;
            }
            if ("/edit".equals(action)) {
                long editRoomId = longParam(req, "id");
                Map<String, Object> editRoom = ServiceFactory.room().detail(editRoomId, viewerId, user);
                boolean owner = user != null && editRoom.get("owner_id") != null
                        && ((Number) editRoom.get("owner_id")).longValue() == user.getUserId();
                if (!owner) {
                    flashError(req, "只有房主可以修改房间");
                    redirect(req, resp, "/room/detail?id=" + editRoomId);
                    return;
                }
                req.setAttribute("editRoom", editRoom);
                forward(req, resp, "room-create");
                return;
            }
            if ("/create".equals(action)) {
                forward(req, resp, "room-create");
                return;
            }
            if ("/presence".equals(action)) {
                // 批量返回房间实时在线人数，供列表卡片轮询刷新
                String ids = param(req, "ids");
                List<Long> roomIds = new ArrayList<>();
                if (ids != null && !ids.isEmpty()) {
                    for (String part : ids.split(",")) {
                        try {
                            long id = Long.parseLong(part.trim());
                            if (id > 0) {
                                roomIds.add(id);
                            }
                        } catch (NumberFormatException ignored) {
                            // 忽略非法 id
                        }
                    }
                }
                JsonUtil.ok(resp, "ok", RoomPresence.counts(roomIds));
                return;
            }
            if ("/chat/list".equals(action)) {
                JsonUtil.ok(resp, "ok", ServiceFactory.room().chatList(longParam(req, "roomId"),
                        longParam(req, "after")));
                return;
            }
            if ("/chat/download".equals(action)) {
                downloadChatAttachment(req, resp, user);
                return;
            }
            if ("/stroke/list".equals(action)) {
                JsonUtil.ok(resp, "ok", ServiceFactory.room().strokes(longParam(req, "roomId"),
                        longParam(req, "after")));
                return;
            }
            if ("/book/list".equals(action)) {
                try {
                    long roomId = longParam(req, "roomId");
                    java.util.Map<String, Object> data = new java.util.LinkedHashMap<>();
                    data.put("books", ServiceFactory.room().listBooks(roomId));
                    data.put("readState", ServiceFactory.room().readState(roomId));
                    JsonUtil.ok(resp, "ok", data);
                } catch (Exception e) {
                    // 多半是书架表还没建：提示先执行迁移脚本，别让前端只看到 500
                    JsonUtil.fail(resp, "书架加载失败：请确认已执行 sql/migrate_read.sql（含 room_book 表）");
                }
                return;
            }
            if ("/read/progress".equals(action)) {
                if (user == null) {
                    JsonUtil.fail(resp, "登录后才能查看成员阅读进度");
                    return;
                }
                JsonUtil.ok(resp, "ok", ServiceFactory.room().progressList(
                        longParam(req, "roomId"), user.getUserId(), longParam(req, "bookId")));
                return;
            }
            if ("/queue/list".equals(action)) {
                JsonUtil.ok(resp, "ok", ServiceFactory.room().queueList(longParam(req, "roomId"), viewerId));
                return;
            }
            if ("/netease/status".equals(action)) {
                // 仅管理员可见授权状态（布尔开关，不含密钥）
                if (user == null || !user.isAdmin()) {
                    JsonUtil.fail(resp, 403, "仅管理员可查看授权状态");
                    return;
                }
                JsonUtil.ok(resp, "ok", ServiceFactory.room().neteaseStatus());
                return;
            }
            if ("/netease/qrcode".equals(action)) {
                if (user == null || !user.isAdmin()) {
                    JsonUtil.fail(resp, 403, "仅管理员可授权");
                    return;
                }
                try {
                    JsonUtil.ok(resp, "ok", ServiceFactory.room().neteaseQrcode());
                } catch (BusinessException e) {
                    JsonUtil.fail(resp, e.getMessage());
                }
                return;
            }
            if ("/netease/qrpoll".equals(action)) {
                if (user == null || !user.isAdmin()) {
                    JsonUtil.fail(resp, 403, "仅管理员可授权");
                    return;
                }
                try {
                    JsonUtil.ok(resp, "ok", ServiceFactory.room().neteaseQrPoll(param(req, "key")));
                } catch (BusinessException e) {
                    JsonUtil.fail(resp, e.getMessage());
                }
                return;
            }
            if ("/music/resolve".equals(action)) {
                // 把网易云链接解析为音频直链；未配置凭证/接口拒绝时返回 code=1，前端回退官方播放器
                if (user == null) {
                    JsonUtil.fail(resp, "登录后才能解析歌曲");
                    return;
                }
                try {
                    Map<String, Object> resolved = ServiceFactory.room().resolveMusic(
                            longParam(req, "roomId"), user.getUserId(), param(req, "ref"));
                    JsonUtil.ok(resp, "ok", resolved);
                } catch (BusinessException e) {
                    JsonUtil.fail(resp, e.getMessage());
                }
                return;
            }
            String roomType = param(req, "type");
            String keyword = param(req, "keyword");
            String filter = param(req, "filter");
            if (filter == null || filter.isEmpty()) { filter = "all"; }
            if (!"active".equals(filter) && !"available".equals(filter)
                    && !"mine".equals(filter)) { filter = "all"; }
            String sort = param(req, "sort");
            if (sort == null || sort.isEmpty()) { sort = "hot"; }
            if (!"newest".equals(sort)) { sort = "hot"; }
            int page = 1;
            try {
                String p = param(req, "page");
                if (p != null && !p.isEmpty()) { page = Integer.parseInt(p); }
            } catch (NumberFormatException ignore) { page = 1; }
            if (page < 1) { page = 1; }
            long total = ServiceFactory.room().countPublic(roomType, keyword, filter, sort, viewerId);
            int totalPages = (int) Math.max(1, (total + PAGE_SIZE - 1) / PAGE_SIZE);
            if (page > totalPages) { page = totalPages; }
            int offset = (page - 1) * PAGE_SIZE;
            req.setAttribute("roomType", roomType);
            req.setAttribute("keyword", keyword);
            req.setAttribute("filter", filter);
            req.setAttribute("sort", sort);
            req.setAttribute("featuredRooms", ServiceFactory.room().listFeatured(5, viewerId));
            req.setAttribute("rooms", ServiceFactory.room().listPublicPaged(
                    roomType, keyword, filter, sort, viewerId, offset, PAGE_SIZE));
            req.setAttribute("page", page);
            req.setAttribute("totalPages", totalPages);
            req.setAttribute("total", total);
            forward(req, resp, "rooms");
        } catch (BusinessException e) {
            req.setAttribute("errorMessage", e.getMessage());
            resp.setStatus(404);
            forward(req, resp, "error");
        }
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        String action = req.getPathInfo() == null ? "" : req.getPathInfo();
        User user = currentUser(req);
        try {
            if ("/presence/ping".equals(action) || "/presence/leave".equals(action)) {
                // 未登录访客只浏览，不计入房间在线人数
                if (user == null) {
                    JsonUtil.ok(resp, "ok", 0);
                    return;
                }
                long presenceRoomId = longParam(req, "roomId");
                int online = "/presence/leave".equals(action)
                        ? RoomPresence.leave(presenceRoomId, user.getUserId())
                        : RoomPresence.ping(presenceRoomId, user.getUserId());
                JsonUtil.ok(resp, "ok", online);
                return;
            }
            if ("/update".equals(action)) {
                update(req, resp, user);
                return;
            }
            if ("/delete".equals(action)) {
                delete(req, resp, user);
                return;
            }
            if ("/create".equals(action)) {
                create(req, resp, user);
                return;
            }
            if ("/report".equals(action)) {
                ServiceFactory.report().report(user.getUserId(), "ROOM", longParam(req, "targetId"), param(req, "reason"), param(req, "category"));
                JsonUtil.ok(resp, "举报已提交，我们会尽快处理");
                return;
            }
            if ("/chat/send".equals(action)) {
                long chatRoomId = longParam(req, "roomId");
                String content = param(req, "content");
                String imageUrl = null;
                String attachmentUrl = null;
                String attachmentName = null;
                String audioUrl = null;
                String contentType = req.getContentType();
                if (contentType != null && contentType.toLowerCase(Locale.ROOT).startsWith("multipart/")) {
                    Part image = req.getPart("image");
                    imageUrl = SpaceUploads.saveChatImage(image, chatRoomId);
                    Part attachment = req.getPart("attachment");
                    attachmentUrl = SpaceUploads.saveChatAttachment(attachment, chatRoomId);
                    attachmentName = displayName(attachment == null ? null : attachment.getSubmittedFileName());
                    Part audio = req.getPart("audio");
                    audioUrl = SpaceUploads.saveAudio(audio, req);
                }
                long chatId = ServiceFactory.room().chatRich(chatRoomId, user.getUserId(), content,
                        imageUrl, attachmentUrl, attachmentName, audioUrl);
                // 持久化 + 敏感词过滤完成后，实时推给 WS 在线成员驱动弹幕层
                String safe = content == null ? "" : ServiceFactory.room().safeText(content);
                if (!safe.isEmpty()) {
                    cn.yiqiba.web.ws.PlayerSyncEndpoint.broadcastChat(chatRoomId,
                            chatFrame(chatId, user, safe));
                }
                JsonUtil.ok(resp, "消息已发送", chatId);
                return;
            }
            if ("/netease/configure".equals(action)) {
                // 管理员运行时配置网易云凭证（仅内存，不落盘、不回显）
                if (user == null || !user.isAdmin()) {
                    JsonUtil.fail(resp, 403, "仅管理员可配置");
                    return;
                }
                try {
                    ServiceFactory.room().configureNetease(param(req, "appId"), param(req, "privateKey"));
                    JsonUtil.ok(resp, "凭证已配置，请扫码授权");
                } catch (BusinessException e) {
                    JsonUtil.fail(resp, e.getMessage());
                }
                return;
            }
            if ("/music/upload".equals(action)) {
                // 上传本地音频到歌单：存站内直链，走共享时间轴同步
                long uploadRoomId = longParam(req, "roomId");
                String path = SpaceUploads.saveRoomMusic(req.getPart("file"), req, uploadRoomId);
                long songId = ServiceFactory.room().queueAdd(uploadRoomId, user.getUserId(),
                        path, param(req, "title"));
                cn.yiqiba.web.ws.PlayerSyncEndpoint.broadcastQueue(uploadRoomId);
                JsonUtil.ok(resp, "已上传到歌单", songId);
                return;
            }
            if ("/queue/add".equals(action)) {
                long queueRoomId = longParam(req, "roomId");
                long songId = ServiceFactory.room().queueAdd(queueRoomId, user.getUserId(),
                        param(req, "mediaUrl"), param(req, "title"));
                cn.yiqiba.web.ws.PlayerSyncEndpoint.broadcastQueue(queueRoomId);
                JsonUtil.ok(resp, "已加入歌单", songId);
                return;
            }
            if ("/queue/remove".equals(action)) {
                long queueRoomId = longParam(req, "roomId");
                ServiceFactory.room().queueRemove(queueRoomId, user.getUserId(), longParam(req, "queueId"));
                cn.yiqiba.web.ws.PlayerSyncEndpoint.broadcastQueue(queueRoomId);
                JsonUtil.ok(resp, "已从歌单移除");
                return;
            }
            if ("/queue/vote".equals(action)) {
                long queueRoomId = longParam(req, "roomId");
                ServiceFactory.room().queueVote(queueRoomId, user.getUserId(), longParam(req, "queueId"),
                        "1".equals(param(req, "cancel")));
                JsonUtil.ok(resp, "投票已更新");
                return;
            }
            if ("/chat/audio".equals(action)) {
                Part part = req.getPart("audio");
                String url = SpaceUploads.saveAudio(part, req);
                ServiceFactory.room().voice(longParam(req, "roomId"), user.getUserId(), url);
                JsonUtil.ok(resp, "语音已发送");
                return;
            }
            if ("/video/upload".equals(action)) {
                // 观影房直接上传本地视频换片：保存到站内持久化目录，返回可同步直链
                long videoRoomId = longParam(req, "roomId");
                ServiceFactory.room().checkVideoUpload(videoRoomId, user.getUserId());
                Part videoPart = req.getPart("file");
                String videoPath = SpaceUploads.saveRoomVideo(videoPart, videoRoomId);
                String videoTitle = param(req, "contentTitle");
                if (videoTitle == null || videoTitle.isEmpty()) {
                    videoTitle = displayName(videoPart.getSubmittedFileName());
                    int dot = videoTitle.lastIndexOf('.');
                    if (dot > 0) {
                        videoTitle = videoTitle.substring(0, dot);
                    }
                }
                if (videoTitle.length() > 100) {
                    videoTitle = videoTitle.substring(0, 100);
                }
                ServiceFactory.room().changeContent(videoRoomId, user.getUserId(), videoPath, videoTitle);
                cn.yiqiba.web.ws.PlayerSyncEndpoint.broadcastContent(videoRoomId, videoPath, videoTitle);
                JsonUtil.ok(resp, "本地视频已上传并换片", videoPath);
                return;
            }
            if ("/content".equals(action)) {
                long contentRoomId = longParam(req, "roomId");
                String ref = param(req, "contentRef");
                String title = param(req, "contentTitle");
                ServiceFactory.room().changeContent(contentRoomId, user.getUserId(), ref, title);
                cn.yiqiba.web.ws.PlayerSyncEndpoint.broadcastContent(contentRoomId, ref, title);
                JsonUtil.ok(resp, "已换片，房间内正在同步新内容");
                return;
            }
            if ("/book/add".equals(action)) {
                long roomId = longParam(req, "roomId");
                String fileUrl = param(req, "fileUrl");
                Part part = req.getPart("file");
                if (part != null && part.getSize() > 0) {
                    fileUrl = SpaceUploads.saveBook(part, req, roomId);
                }
                long bookId = ServiceFactory.room().addBook(roomId, user.getUserId(),
                        param(req, "title"), param(req, "author"), fileUrl, param(req, "tags"));
                JsonUtil.ok(resp, "已上架", bookId);
                return;
            }
            if ("/book/delete".equals(action)) {
                ServiceFactory.room().deleteBook(longParam(req, "roomId"), user.getUserId(), longParam(req, "bookId"));
                JsonUtil.ok(resp, "已下架");
                return;
            }
            if ("/book/review".equals(action)) {
                ServiceFactory.room().reviewBook(longParam(req, "roomId"), user.getUserId(),
                        longParam(req, "bookId"), "true".equalsIgnoreCase(param(req, "approve")));
                JsonUtil.ok(resp, "审核完成");
                return;
            }
            if ("/read/progress".equals(action)) {
                String pageTotalText = param(req, "pageTotal");
                Integer pageTotal = pageTotalText == null || pageTotalText.isEmpty() ? null : intParam(req, "pageTotal", 0);
                ServiceFactory.room().saveProgress(longParam(req, "roomId"), user.getUserId(),
                        longParam(req, "bookId"), param(req, "anchorType"),
                        doubleParam(req, "anchor", 0), pageTotal);
                JsonUtil.ok(resp, "ok");
                return;
            }
            if ("/stroke/add".equals(action)) {
                ServiceFactory.room().stroke(longParam(req, "roomId"), user.getUserId(),
                        param(req, "color"), intParam(req, "width", 3), param(req, "points"));
                JsonUtil.ok(resp, "ok");
                return;
            }
            if ("/stroke/clear".equals(action)) {
                ServiceFactory.room().clearWhiteboard(longParam(req, "roomId"), user.getUserId());
                JsonUtil.ok(resp, "白板已清空");
                return;
            }
            if ("/locker/upload".equals(action)) {
                long roomId = longParam(req, "roomId");
                try {
                    Part part = req.getPart("file");
                    String path = SpaceUploads.saveLocker(part, req, roomId);
                    ServiceFactory.room().uploadLocker(roomId, user.getUserId(),
                            part.getSubmittedFileName(), path, part.getSize());
                    flash(req, "文件已上传到储物柜");
                } catch (BusinessException e) {
                    flashError(req, e.getMessage());
                } catch (IllegalStateException e) {
                    flashError(req, "文件超过 20MB，无法上传");
                }
                redirect(req, resp, "/room/detail?id=" + roomId);
                return;
            }
            if ("/locker/delete".equals(action)) {
                long roomId = longParam(req, "roomId");
                try {
                    ServiceFactory.room().deleteLocker(longParam(req, "id"), user.getUserId());
                    flash(req, "文件已从储物柜删除");
                } catch (BusinessException e) {
                    flashError(req, e.getMessage());
                }
                redirect(req, resp, "/room/detail?id=" + roomId);
                return;
            }
            long roomId = longParam(req, "roomId");
            if ("/join".equals(action)) {
                ServiceFactory.room().join(roomId, user.getUserId());
                JsonUtil.ok(resp, "已加入房间");
            } else if ("/leave".equals(action)) {
                ServiceFactory.room().leave(roomId, user.getUserId());
                JsonUtil.ok(resp, "已退出房间");
            } else if ("/start".equals(action)) {
                ServiceFactory.room().start(roomId, user.getUserId());
                JsonUtil.ok(resp, "房间已开始");
            } else if ("/end".equals(action)) {
                ServiceFactory.room().end(roomId, user.getUserId());
                JsonUtil.ok(resp, "房间已结束");
            } else if ("/control".equals(action)) {
                ServiceFactory.room().control(roomId, user.getUserId(),
                        intParam(req, "progress", 0), intParam(req, "playing", 0));
                JsonUtil.ok(resp, "已同步");
            } else if ("/sync".equals(action)) {
                Map<String, Object> state = new java.util.LinkedHashMap<>(ServiceFactory.room().sync(roomId));
                state.put("server_time", System.currentTimeMillis());
                JsonUtil.ok(resp, "ok", state);
            } else {
                JsonUtil.fail(resp, "未知操作");
            }
        } catch (BusinessException e) {
            JsonUtil.fail(resp, e.getMessage());
        } catch (IllegalStateException e) {
            JsonUtil.fail(resp, "上传文件超过大小限制：图片≤5MB、附件/语音≤20MB、本地视频≤500MB");
        } catch (Exception e) {
            JsonUtil.fail(resp, "操作失败，请确认文件格式或大小");
        }
    }

    private void create(HttpServletRequest req, HttpServletResponse resp, User user)
            throws IOException, ServletException {
        try {
            long roomId = ServiceFactory.room().create(user.getUserId(), param(req, "roomType"),
                    param(req, "title"), param(req, "description"), param(req, "contentRef"),
                    param(req, "contentTitle"), intParam(req, "maxMembers", 30),
                    param(req, "startTime"), param(req, "endTime"));
            String status = "APPROVED";
            try {
                Map<String, Object> created = ServiceFactory.room().detail(roomId, user.getUserId(), user);
                status = String.valueOf(created.get("status"));
            } catch (Exception ignored) {
                // 查询失败不影响创建结果
            }
            flash(req, "APPROVED".equals(status)
                    ? "房间已发布，现在就可以进房一起玩了"
                    : "房间已提交审核，通过后其他用户才能加入");
            redirect(req, resp, "/room/detail?id=" + roomId);
        } catch (BusinessException e) {
            // 失败回到创建页并回显已填字段，不让用户重打一遍
            req.setAttribute("errorMessage", e.getMessage());
            forward(req, resp, "room-create");
        }
    }

    private void update(HttpServletRequest req, HttpServletResponse resp, User user)
            throws IOException, ServletException {
        long roomId = 0L;
        try {
            roomId = longParam(req, "roomId");
            ServiceFactory.room().update(roomId, user.getUserId(), param(req, "roomType"),
                    param(req, "title"), param(req, "description"), param(req, "contentRef"),
                    param(req, "contentTitle"), intParam(req, "maxMembers", 30),
                    param(req, "startTime"), param(req, "endTime"));
            String status = String.valueOf(ServiceFactory.room().findById(roomId).getStatus());
            flash(req, "PENDING".equals(status)
                    ? "房间已修改并重新提交审核，通过后其他用户才能加入"
                    : "房间信息已更新");
            redirect(req, resp, "/room/detail?id=" + roomId);
        } catch (BusinessException e) {
            if (roomId > 0) {
                try {
                    req.setAttribute("editRoom", ServiceFactory.room().detail(roomId, user.getUserId(), user));
                } catch (Exception ignored) {
                    // 房间已被删除时保持普通创建页
                }
            }
            req.setAttribute("errorMessage", e.getMessage());
            forward(req, resp, "room-create");
        }
    }

    /** 房主删除自己创建的房间；关联数据由服务层级联清理。 */
    private void delete(HttpServletRequest req, HttpServletResponse resp, User user)
            throws IOException {
        long roomId = 0L;
        try {
            roomId = longParam(req, "roomId");
            ServiceFactory.room().deleteOwnRoom(roomId, user.getUserId());
            flash(req, "房间已删除");
            redirect(req, resp, "/room/list");
        } catch (BusinessException e) {
            flashError(req, e.getMessage());
            redirect(req, resp, roomId > 0 ? "/room/detail?id=" + roomId : "/room/list");
        }
    }

    private double doubleParam(HttpServletRequest req, String name, double defaultValue) {
        try {
            return Double.parseDouble(req.getParameter(name));
        } catch (Exception e) {
            return defaultValue;
        }
    }

    /** 下载房间聊天附件，仅能访问可进入房间的用户可下载。 */
    private void downloadChatAttachment(HttpServletRequest req, HttpServletResponse resp, User user)
            throws IOException {
        long chatId;
        try {
            chatId = Long.parseLong(param(req, "id"));
        } catch (Exception e) {
            resp.sendError(HttpServletResponse.SC_NOT_FOUND);
            return;
        }
        Map<String, Object> chat = ServiceFactory.room().chatMessage(chatId);
        if (chat == null || chat.get("attachment_url") == null) {
            resp.sendError(HttpServletResponse.SC_NOT_FOUND);
            return;
        }
        long roomId = ((Number) chat.get("room_id")).longValue();
        try {
            ServiceFactory.room().detail(roomId, user == null ? 0L : user.getUserId(), user);
        } catch (BusinessException e) {
            resp.sendError(HttpServletResponse.SC_FORBIDDEN);
            return;
        }
        File file = cn.yiqiba.util.UploadStore.resolveUrl(String.valueOf(chat.get("attachment_url")));
        if (file == null) {
            resp.sendError(HttpServletResponse.SC_NOT_FOUND);
            return;
        }
        Object rawName = chat.get("attachment_name");
        String name = rawName == null || String.valueOf(rawName).isEmpty()
                ? file.getName() : String.valueOf(rawName);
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

    /** 组装聊天广播帧；内容可能被敏感词过滤改写，以入库后的安全文本为准。 */
    private JSONObject chatFrame(long chatId, User user, String content) {
        JSONObject frame = new JSONObject();
        frame.put("chatId", chatId);
        frame.put("userId", user.getUserId());
        frame.put("nickname", user.getNickname());
        frame.put("avatar", user.getAvatar());
        frame.put("content", content == null ? "" : content.trim());
        frame.put("chatType", "TEXT");
        return frame;
    }
}
