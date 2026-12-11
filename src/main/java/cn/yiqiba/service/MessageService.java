package cn.yiqiba.service;

import cn.yiqiba.dao.MessageDao;
import cn.yiqiba.dao.UserDao;
import cn.yiqiba.dao.impl.MessageDaoImpl;
import cn.yiqiba.dao.impl.UserDaoImpl;
import cn.yiqiba.entity.User;
import cn.yiqiba.util.BusinessException;
import cn.yiqiba.util.Dfa;

import java.util.LinkedHashSet;
import java.util.List;
import java.util.Map;
import java.util.Set;
import java.util.regex.Matcher;
import java.util.regex.Pattern;

/** 消息中心：私信、@提及通知、审核通知与全体公告。 */
public class MessageService {

    private static final Pattern MENTION = Pattern.compile("@([\\u4e00-\\u9fa5A-Za-z0-9_]{1,20})");

    private final MessageDao messageDao = new MessageDaoImpl();
    private final UserDao userDao = new UserDaoImpl();

    public void send(long fromId, long toId, String content,
                     String mediaUrl, String attachmentUrl, String attachmentName, String audioUrl)
            throws BusinessException {
        if (fromId == toId) {
            throw new BusinessException("不能给自己发私信");
        }
        if (userDao.findById(toId) == null) {
            throw new BusinessException("对方用户不存在");
        }
        String text = content == null ? "" : content.trim();
        boolean hasImage = mediaUrl != null && !mediaUrl.trim().isEmpty();
        boolean hasFile = attachmentUrl != null && !attachmentUrl.trim().isEmpty();
        boolean hasAudio = audioUrl != null && !audioUrl.trim().isEmpty();
        if (text.isEmpty() && !hasImage && !hasFile && !hasAudio) {
            throw new BusinessException("私信内容不能为空");
        }
        if (text.length() > 500) {
            throw new BusinessException("私信不能超过 500 字");
        }
        if (!text.isEmpty()) {
            Dfa.Result scan = ServiceFactory.sensitive().check(text);
            if (scan.isHigh()) {
                throw new BusinessException("私信含高危敏感词，无法发送");
            }
            if (scan.isMedium()) {
                text = scan.getMasked();
            }
        }
        messageDao.send(fromId, toId, text, mediaUrl, hasImage ? "IMAGE" : null,
                attachmentUrl, attachmentName, audioUrl);
    }

    public Map<String, Object> find(long messageId) {
        return messageDao.findById(messageId);
    }

    public List<Map<String, Object>> conversation(long me, long other) {
        return messageDao.conversation(me, other);
    }

    public List<Map<String, Object>> conversations(long me) {
        return messageDao.conversations(me);
    }

    public int markConversationRead(long me, long other) {
        return messageDao.markRead(me, other);
    }

    public int unreadCount(long me) {
        return messageDao.unreadCount(me);
    }

    public List<Map<String, Object>> notices(long me) {
        return messageDao.listNotices(me);
    }

    /** 写入一条站内通知（如目标内队友的提醒/鼓励）。 */
    public void addNotice(long userId, String type, String content, String link) {
        messageDao.addNotice(userId, type, content, link);
    }

    public List<Map<String, Object>> announcements() {
        return messageDao.listAnnouncements();
    }

    public void deleteAnnouncement(long noticeId) {
        messageDao.deleteAnnouncement(noticeId);
    }

    public int markNoticesRead(long me) {
        return messageDao.markAllNoticesRead(me);
    }

    public int unreadNoticeCount(long me) {
        return messageDao.unreadNoticeCount(me);
    }

    public void addAnnouncement(String title, String content, String level) throws BusinessException {
        String heading = title == null ? "" : title.trim();
        if (heading.isEmpty() || heading.length() > 100) {
            throw new BusinessException("公告标题需为 1-100 字");
        }
        String text = content == null ? "" : content.trim();
        if (text.isEmpty() || text.length() > 500) {
            throw new BusinessException("公告内容需为 1-500 字");
        }
        String lv = level == null ? "INFO" : level.trim().toUpperCase();
        if (!"INFO".equals(lv) && !"WARNING".equals(lv) && !"URGENT".equals(lv)) {
            throw new BusinessException("公告级别不正确");
        }
        messageDao.addAnnouncement(heading, text, lv);
    }

    /** 解析正文中的 @昵称，给被提及者写入通知。 */
    public void createMentionNotices(long authorId, String text, String link) {
        if (text == null || text.isEmpty()) {
            return;
        }
        Set<String> names = new LinkedHashSet<>();
        Matcher matcher = MENTION.matcher(text);
        while (matcher.find()) {
            names.add(matcher.group(1));
        }
        if (names.isEmpty()) {
            return;
        }
        User author = userDao.findById(authorId);
        String authorName = author == null || author.getNickname() == null ? "有人" : author.getNickname();
        for (String name : names) {
            for (User target : userDao.findByNickname(name)) {
                if (target.getUserId() == null || target.getUserId().equals(authorId)) {
                    continue;
                }
                messageDao.addNotice(target.getUserId(), "MENTION", authorName + " 在内容中提到了你", link);
            }
        }
    }

    public void createAuditNotice(long userId, String kind, boolean pass, String reason, String link) {
        String content = pass
                ? "你的" + kind + "已通过审核"
                : "你的" + kind + "未通过审核" + (reason == null || reason.isEmpty() ? "" : "：" + reason);
        if (content.length() > 500) {
            content = content.substring(0, 500);
        }
        messageDao.addNotice(userId, "AUDIT", content, link);
    }

    public void feedback(long userId, String content) throws BusinessException {
        String text = content == null ? "" : content.trim();
        if (text.length() < 5 || text.length() > 1000) {
            throw new BusinessException("反馈内容需为 5-1000 字");
        }
        Dfa.Result scan = ServiceFactory.sensitive().check(text);
        if (scan.isHigh()) {
            throw new BusinessException("反馈含高危敏感词，无法提交");
        }
        if (scan.isMedium()) {
            text = scan.getMasked();
        }
        messageDao.addFeedback(userId, text);
    }

    public List<Map<String, Object>> feedbacks(long userId) {
        return messageDao.listFeedback(userId);
    }

    public List<Map<String, Object>> allFeedbacks() {
        return messageDao.listAllFeedback();
    }

    public void handleFeedback(long feedbackId, String reply) throws BusinessException {
        if (reply != null && reply.trim().length() > 500) {
            throw new BusinessException("回复不能超过 500 字");
        }
        messageDao.handleFeedback(feedbackId, reply);
    }

    public int pendingFeedbackCount() {
        return messageDao.pendingFeedbackCount();
    }
}
