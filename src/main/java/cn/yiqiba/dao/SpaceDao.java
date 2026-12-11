package cn.yiqiba.dao;

import cn.yiqiba.entity.SpaceDiary;
import cn.yiqiba.entity.SpaceLife;
import cn.yiqiba.entity.SpaceMessage;
import cn.yiqiba.entity.SpaceMoment;
import cn.yiqiba.entity.SpacePhoto;
import cn.yiqiba.entity.SpaceProfile;
import cn.yiqiba.entity.SpaceProject;

import java.util.List;
import java.util.Map;

/** 我的空间数据访问。 */
public interface SpaceDao {

    SpaceProfile profile(long userId);

    void saveWelcome(long userId, String welcome);

    void saveBackground(long userId, boolean box, String url);

    Map<String, String> pageBackground(long userId, String pageKey);

    void savePageBackground(long userId, String pageKey, boolean box, String url);

    void saveMusic(long userId, String url, String title);

    void clearMusic(long userId);

    List<SpacePhoto> photos(long userId, boolean includePrivate);

    long addPhoto(long userId, String url, String description, boolean publicFlag);

    boolean setPhotoPublic(long userId, long photoId, boolean publicFlag);

    boolean deletePhoto(long userId, long photoId);

    List<SpaceMessage> messages(long ownerId);

    long addMessage(long ownerId, long fromUserId, String fromName, String content);

    boolean deleteMessage(long ownerId, long messageId);

    List<SpaceMoment> moments(long userId);

    long addMoment(SpaceMoment moment);

    boolean deleteMoment(long userId, long momentId);

    List<SpaceProject> projects(long userId);

    long addProject(long userId, String name, String url, String description);

    boolean deleteProject(long userId, long projectId);

    List<SpaceLife> lifeItems(long userId);

    SpaceLife lifeItem(long userId, long lifeId);

    long addLife(long userId, String groupName, String name, String content, String images);

    boolean saveLife(long userId, long lifeId, String content, String images);

    boolean deleteLife(long userId, long lifeId);

    SpaceDiary diary(long userId, String date);

    List<String> diaryDates(long userId, String yearMonth);

    void saveDiary(long userId, String date, String meals, String timeline, String murmurs, String gratitude);
}
