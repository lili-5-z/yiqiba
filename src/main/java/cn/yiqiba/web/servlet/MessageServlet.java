package cn.yiqiba.web.servlet;

import cn.yiqiba.entity.User;
import cn.yiqiba.service.ServiceFactory;
import cn.yiqiba.util.BusinessException;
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
import java.util.List;
import java.util.Locale;
import java.util.Map;

/** 消息中心：私信会话、@提及/审核通知与全体公告。 */
@WebServlet("/message")
@MultipartConfig(maxFileSize = 20L * 1024 * 1024, maxRequestSize = 25L * 1024 * 1024)
public class MessageServlet extends BaseServlet {

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        User me = currentUser(req);
        long myId = me.getUserId();

        if ("download".equals(param(req, "action"))) {
            downloadAttachment(req, resp, me);
            return;
        }

        long otherId = parseLong(param(req, "to"));
        String box = param(req, "box");
        if (otherId > 0 && otherId != myId) {
            User other = ServiceFactory.user().findById(otherId);
            if (other == null) {
                flashError(req, "对方用户不存在");
                redirect(req, resp, "/message");
                return;
            }
            List<Map<String, Object>> messages = ServiceFactory.message().conversation(myId, otherId);
            ServiceFactory.message().markConversationRead(myId, otherId);
            req.setAttribute("chatUser", other);
            req.setAttribute("messages", messages);
            req.setAttribute("activeTo", otherId);
            box = "chat";
        }
        if (box == null || box.isEmpty()) {
            box = "notice";
        }
        if ("feedback".equals(box)) {
            req.setAttribute("feedbacks", ServiceFactory.message().feedbacks(myId));
        }

        req.setAttribute("box", box);
        req.setAttribute("conversations", ServiceFactory.message().conversations(myId));
        req.setAttribute("notices", ServiceFactory.message().notices(myId));
        req.setAttribute("unreadCount", ServiceFactory.message().unreadCount(myId));
        req.setAttribute("unreadNotice", ServiceFactory.message().unreadNoticeCount(myId));
        req.getSession().setAttribute("unreadNotice", ServiceFactory.message().unreadNoticeCount(myId));
        forward(req, resp, "message");
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        User me = currentUser(req);
        String action = param(req, "action");
        try {
            if ("send".equals(action)) {
                long to = longParam(req, "to");
                String imageUrl = null;
                String attachmentUrl = null;
                String attachmentName = null;
                String audioUrl = null;
                String contentType = req.getContentType();
                if (contentType != null && contentType.toLowerCase(Locale.ROOT).startsWith("multipart/")) {
                    Part image = req.getPart("image");
                    imageUrl = SpaceUploads.saveMessageImage(image, req);
                    Part attachment = req.getPart("attachment");
                    attachmentUrl = SpaceUploads.saveMessageAttachment(attachment, req);
                    attachmentName = displayName(attachment == null ? null : attachment.getSubmittedFileName());
                    Part audio = req.getPart("audio");
                    audioUrl = SpaceUploads.saveMessageAudio(audio, req);
                }
                ServiceFactory.message().send(me.getUserId(), to, param(req, "content"),
                        imageUrl, attachmentUrl, attachmentName, audioUrl);
                flash(req, "私信已发送");
                redirect(req, resp, "/message?to=" + to);
                return;
            }
            if ("readNotices".equals(action)) {
                ServiceFactory.message().markNoticesRead(me.getUserId());
                flash(req, "通知已全部标为已读");
                redirect(req, resp, "/message?box=notice");
                return;
            }
            if ("feedback".equals(action)) {
                ServiceFactory.message().feedback(me.getUserId(), param(req, "content"));
                flash(req, "反馈已提交，感谢你的建议");
                redirect(req, resp, "/message?box=feedback");
                return;
            }
            redirect(req, resp, "/message");
        } catch (BusinessException e) {
            flashError(req, e.getMessage());
            back(req, resp);
        } catch (IllegalStateException e) {
            flashError(req, "上传文件超过大小限制：图片≤5MB、附件/语音≤20MB");
            back(req, resp);
        } catch (Exception e) {
            flashError(req, "发送失败，请确认文件格式或大小");
            back(req, resp);
        }
    }

    private void back(HttpServletRequest req, HttpServletResponse resp) throws IOException {
        String to = param(req, "to");
        if (to != null && !to.isEmpty()) {
            redirect(req, resp, "/message?to=" + to);
        } else if ("feedback".equals(param(req, "action"))) {
            redirect(req, resp, "/message?box=feedback");
        } else {
            redirect(req, resp, "/message");
        }
    }

    /** 下载私信附件，仅会话双方可访问。 */
    private void downloadAttachment(HttpServletRequest req, HttpServletResponse resp, User me) throws IOException {
        long messageId;
        try {
            messageId = Long.parseLong(param(req, "id"));
        } catch (Exception e) {
            resp.sendError(HttpServletResponse.SC_NOT_FOUND);
            return;
        }
        Map<String, Object> message = ServiceFactory.message().find(messageId);
        if (message == null || message.get("attachment_url") == null) {
            resp.sendError(HttpServletResponse.SC_NOT_FOUND);
            return;
        }
        long fromId = ((Number) message.get("from_id")).longValue();
        long toId = ((Number) message.get("to_id")).longValue();
        if (me.getUserId() != fromId && me.getUserId() != toId) {
            resp.sendError(HttpServletResponse.SC_FORBIDDEN);
            return;
        }
        File file = UploadStore.resolveUrl(String.valueOf(message.get("attachment_url")));
        if (file == null) {
            resp.sendError(HttpServletResponse.SC_NOT_FOUND);
            return;
        }
        Object rawName = message.get("attachment_name");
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

    private long parseLong(String value) {
        try {
            return Long.parseLong(value);
        } catch (Exception e) {
            return 0L;
        }
    }
}
