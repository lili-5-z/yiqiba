package cn.yiqiba.service;

import cn.yiqiba.dao.SpaceDao;
import cn.yiqiba.dao.impl.SpaceDaoImpl;
import cn.yiqiba.entity.SpaceDiary;
import cn.yiqiba.entity.SpaceLife;
import cn.yiqiba.entity.SpaceMessage;
import cn.yiqiba.entity.SpaceMoment;
import cn.yiqiba.entity.SpacePhoto;
import cn.yiqiba.entity.SpaceProfile;
import cn.yiqiba.entity.SpaceProject;
import cn.yiqiba.entity.User;
import cn.yiqiba.util.BusinessException;

import java.util.Arrays;
import java.util.List;
import java.util.Map;
import java.util.stream.Collectors;

/** 我的空间业务层：字段校验与数据组装。 */
public class SpaceService {

    private static final List<String> LIFE_GROUPS = Arrays.asList("游戏", "电视", "音乐");
    private static final List<String> WEATHERS = Arrays.asList(
            "晴", "多云", "阴", "小雨", "雨", "雷阵雨", "雪", "雾", "大风");

    private final SpaceDao dao = new SpaceDaoImpl();

    public SpaceProfile profile(long userId) {
        return dao.profile(userId);
    }

    public void saveWelcome(long userId, String text) throws BusinessException {
        String value = text == null ? "" : text.trim();
        if (value.length() > 100) {
            throw new BusinessException("欢迎语不能超过 100 字");
        }
        dao.saveWelcome(userId, value);
    }

    public void saveBackground(long userId, boolean box, String url) {
        dao.saveBackground(userId, box, url);
    }

    public Map<String, String> pageBackground(long userId, String pageKey) {
        return dao.pageBackground(userId, pageKey);
    }

    public void savePageBackground(long userId, String pageKey, boolean box, String url) {
        dao.savePageBackground(userId, pageKey, box, url);
    }

    public void saveMusic(long userId, String url, String title) {
        dao.saveMusic(userId, url, title);
    }

    public void deleteMusic(long userId) {
        dao.clearMusic(userId);
    }

    public List<SpacePhoto> photos(long userId, boolean includePrivate) {
        return dao.photos(userId, includePrivate);
    }

    public void addPhoto(long userId, String url, String description, boolean publicFlag) throws BusinessException {
        if (url == null || url.isEmpty()) {
            throw new BusinessException("请选择要上传的照片");
        }
        String desc = description == null ? "" : description.trim();
        if (desc.length() > 60) {
            throw new BusinessException("照片描述不能超过 60 字");
        }
        dao.addPhoto(userId, url, desc, publicFlag);
    }

    public void setPhotoPublic(long userId, long photoId, boolean publicFlag) {
        dao.setPhotoPublic(userId, photoId, publicFlag);
    }

    public void deletePhoto(long userId, long photoId) {
        dao.deletePhoto(userId, photoId);
    }

    public List<SpaceMessage> messages(long ownerId) {
        return dao.messages(ownerId);
    }

    public void addMessage(long ownerId, User from, String content) throws BusinessException {
        String text = content == null ? "" : content.trim();
        if (text.isEmpty() || text.length() > 300) {
            throw new BusinessException("留言需为 1-300 字");
        }
        cn.yiqiba.util.Dfa.Result scan = ServiceFactory.sensitive().check(text);
        if (scan.isHigh()) {
            throw new BusinessException("留言含高危敏感词，无法发布");
        }
        if (scan.isMedium()) {
            text = scan.getMasked();
        }
        dao.addMessage(ownerId, from.getUserId(), from.getNickname(), text);
    }

    public void deleteMessage(long ownerId, long messageId) {
        dao.deleteMessage(ownerId, messageId);
    }

    public List<SpaceMoment> moments(long userId) {
        return dao.moments(userId);
    }

    public void addMoment(long userId, String content, List<String> images, String location,
                          String weather, String temp, String tags) throws BusinessException {
        String text = content == null ? "" : content.trim();
        if (text.isEmpty() || text.length() > 500) {
            throw new BusinessException("说说需为 1-500 字");
        }
        cn.yiqiba.util.Dfa.Result scan = ServiceFactory.sensitive().check(text);
        if (scan.isHigh()) {
            throw new BusinessException("说说含高危敏感词，无法发布");
        }
        if (scan.isMedium()) {
            text = scan.getMasked();
        }
        SpaceMoment moment = new SpaceMoment();
        moment.setUserId(userId);
        moment.setContent(text);
        moment.setImages(join(images));
        moment.setLocation(limit(location, 20));
        moment.setWeather(WEATHERS.contains(weather) ? weather : null);
        moment.setTemp(limit(temp, 8));
        moment.setTags(joinTags(tags));
        dao.addMoment(moment);
    }

    public void deleteMoment(long userId, long momentId) {
        dao.deleteMoment(userId, momentId);
    }

    public List<SpaceProject> projects(long userId) {
        return dao.projects(userId);
    }

    public void addProject(long userId, String name, String url, String description) throws BusinessException {
        String projectName = name == null ? "" : name.trim();
        String link = url == null ? "" : url.trim();
        if (projectName.isEmpty() || projectName.length() > 50) {
            throw new BusinessException("项目名需为 1-50 字");
        }
        if (!link.startsWith("http://") && !link.startsWith("https://")) {
            throw new BusinessException("链接需以 http:// 或 https:// 开头");
        }
        String desc = description == null ? "" : description.trim();
        if (desc.length() > 120) {
            throw new BusinessException("项目介绍不能超过 120 字");
        }
        dao.addProject(userId, projectName, link, desc);
    }

    public void deleteProject(long userId, long projectId) {
        dao.deleteProject(userId, projectId);
    }

    public List<SpaceLife> lifeItems(long userId) {
        return dao.lifeItems(userId);
    }

    public SpaceLife lifeItem(long userId, long lifeId) {
        return dao.lifeItem(userId, lifeId);
    }

    public long addLife(long userId, String groupName, String name, String content, String images)
            throws BusinessException {
        if (!LIFE_GROUPS.contains(groupName)) {
            throw new BusinessException("分组不正确");
        }
        String itemName = name == null ? "" : name.trim();
        if (itemName.isEmpty() || itemName.length() > 30) {
            throw new BusinessException("名称需为 1-30 字");
        }
        String body = content == null ? "" : content.trim();
        if (body.length() > 2000) {
            throw new BusinessException("介绍不能超过 2000 字");
        }
        return dao.addLife(userId, groupName, itemName, body, images);
    }

    public void saveLife(long userId, long lifeId, String content, String images) throws BusinessException {
        if (dao.lifeItem(userId, lifeId) == null) {
            throw new BusinessException("条目不存在");
        }
        String body = content == null ? "" : content.trim();
        if (body.length() > 5000) {
            throw new BusinessException("正文不能超过 5000 字");
        }
        dao.saveLife(userId, lifeId, body, images);
    }

    public void deleteLife(long userId, long lifeId) {
        dao.deleteLife(userId, lifeId);
    }

    public SpaceDiary diary(long userId, String date) {
        return dao.diary(userId, date);
    }

    public List<String> diaryDates(long userId, String yearMonth) {
        return dao.diaryDates(userId, yearMonth);
    }

    public void saveDiary(long userId, String date, String meals, String timeline,
                          String murmurs, String gratitude) throws BusinessException {
        if (date == null || !date.matches("\\d{4}-\\d{2}-\\d{2}")) {
            throw new BusinessException("日期格式不正确");
        }
        try {
            java.time.LocalDate.parse(date);
        } catch (Exception e) {
            throw new BusinessException("日期格式不正确");
        }
        String[] values = {
                meals == null ? "" : meals.trim(),
                timeline == null ? "" : timeline.trim(),
                murmurs == null ? "" : murmurs.trim(),
                gratitude == null ? "" : gratitude.trim()
        };
        for (String value : values) {
            if (value.length() > 2000) {
                throw new BusinessException("每个象限最多 2000 字");
            }
        }
        dao.saveDiary(userId, date, values[0], values[1], values[2], values[3]);
    }

    private String limit(String value, int max) {
        String text = value == null ? "" : value.trim();
        return text.length() > max ? text.substring(0, max) : text;
    }

    private String join(List<String> values) {
        if (values == null) {
            return null;
        }
        String text = values.stream().filter(v -> v != null && !v.isEmpty())
                .collect(Collectors.joining(","));
        return text.isEmpty() ? null : text;
    }

    private String joinTags(String raw) {
        if (raw == null) {
            return null;
        }
        String text = Arrays.stream(raw.split("[,，]"))
                .map(String::trim)
                .filter(t -> !t.isEmpty() && t.length() <= 12)
                .limit(6)
                .collect(Collectors.joining(","));
        return text.isEmpty() ? null : text;
    }
}
