package cn.yiqiba.dao.impl;

import cn.yiqiba.dao.BaseDao;
import cn.yiqiba.dao.SpaceDao;
import cn.yiqiba.entity.SpaceDiary;
import cn.yiqiba.entity.SpaceLife;
import cn.yiqiba.entity.SpaceMessage;
import cn.yiqiba.entity.SpaceMoment;
import cn.yiqiba.entity.SpacePhoto;
import cn.yiqiba.entity.SpaceProfile;
import cn.yiqiba.entity.SpaceProject;
import org.apache.commons.dbutils.handlers.ColumnListHandler;
import org.apache.commons.dbutils.handlers.MapHandler;
import org.apache.commons.dbutils.handlers.ScalarHandler;

import java.util.HashMap;
import java.util.List;
import java.util.Map;

public class SpaceDaoImpl extends BaseDao implements SpaceDao {

    @Override
    public SpaceProfile profile(long userId) {
        try {
            return qr.query("SELECT * FROM space_profile WHERE user_id=?", bean(SpaceProfile.class), userId);
        } catch (Exception e) {
            throw new RuntimeException("查询空间设置失败", e);
        }
    }

    @Override
    public void saveWelcome(long userId, String welcome) {
        try {
            qr.update("INSERT INTO space_profile(user_id,welcome) VALUES(?,?) "
                    + "ON DUPLICATE KEY UPDATE welcome=VALUES(welcome)", userId, welcome);
        } catch (Exception e) {
            throw new RuntimeException("保存欢迎语失败", e);
        }
    }

    @Override
    public void saveBackground(long userId, boolean box, String url) {
        String column = box ? "box_bg_url" : "bg_url";
        try {
            qr.update("INSERT INTO space_profile(user_id," + column + ") VALUES(?,?) "
                    + "ON DUPLICATE KEY UPDATE " + column + "=VALUES(" + column + ")", userId, url);
        } catch (Exception e) {
            throw new RuntimeException("保存背景失败", e);
        }
    }

    @Override
    public Map<String, String> pageBackground(long userId, String pageKey) {
        try {
            Map<String, Object> row = qr.query(
                    "SELECT bg_url, box_bg_url FROM space_page_bg WHERE user_id=? AND page_key=?",
                    new MapHandler(), userId, pageKey);
            Map<String, String> result = new HashMap<>();
            if (row != null) {
                Object bg = row.get("bg_url");
                Object box = row.get("box_bg_url");
                if (bg != null && !String.valueOf(bg).isEmpty()) {
                    result.put("bgUrl", String.valueOf(bg));
                }
                if (box != null && !String.valueOf(box).isEmpty()) {
                    result.put("boxBgUrl", String.valueOf(box));
                }
            }
            return result;
        } catch (Exception e) {
            throw new RuntimeException("查询页面背景失败", e);
        }
    }

    @Override
    public void savePageBackground(long userId, String pageKey, boolean box, String url) {
        String column = box ? "box_bg_url" : "bg_url";
        try {
            qr.update("INSERT INTO space_page_bg(user_id,page_key," + column + ") VALUES(?,?,?) "
                    + "ON DUPLICATE KEY UPDATE " + column + "=VALUES(" + column + ")", userId, pageKey, url);
        } catch (Exception e) {
            throw new RuntimeException("保存页面背景失败", e);
        }
    }

    @Override
    public void saveMusic(long userId, String url, String title) {
        try {
            qr.update("INSERT INTO space_profile(user_id,music_url,music_title) VALUES(?,?,?) "
                    + "ON DUPLICATE KEY UPDATE music_url=VALUES(music_url),music_title=VALUES(music_title)",
                    userId, url, title);
        } catch (Exception e) {
            throw new RuntimeException("保存背景音乐失败", e);
        }
    }

    @Override
    public void clearMusic(long userId) {
        try {
            qr.update("UPDATE space_profile SET music_url=NULL,music_title=NULL WHERE user_id=?", userId);
        } catch (Exception e) {
            throw new RuntimeException("删除背景音乐失败", e);
        }
    }

    @Override
    public List<SpacePhoto> photos(long userId, boolean includePrivate) {
        String sql = "SELECT photo_id,user_id,url,description,is_public AS public_flag,create_time "
                + "FROM space_photo WHERE user_id=?"
                + (includePrivate ? "" : " AND is_public=1")
                + " ORDER BY photo_id DESC";
        try {
            return qr.query(sql, beanList(SpacePhoto.class), userId);
        } catch (Exception e) {
            throw new RuntimeException("查询照片失败", e);
        }
    }

    @Override
    public long addPhoto(long userId, String url, String description, boolean publicFlag) {
        try {
            Number key = qr.insert("INSERT INTO space_photo(user_id,url,description,is_public) VALUES(?,?,?,?)",
                    new ScalarHandler<Number>(), userId, url, description, publicFlag ? 1 : 0);
            return key == null ? 0L : key.longValue();
        } catch (Exception e) {
            throw new RuntimeException("上传照片失败", e);
        }
    }

    @Override
    public boolean setPhotoPublic(long userId, long photoId, boolean publicFlag) {
        try {
            return qr.update("UPDATE space_photo SET is_public=? WHERE photo_id=? AND user_id=?",
                    publicFlag ? 1 : 0, photoId, userId) > 0;
        } catch (Exception e) {
            throw new RuntimeException("更新照片可见性失败", e);
        }
    }

    @Override
    public boolean deletePhoto(long userId, long photoId) {
        try {
            return qr.update("DELETE FROM space_photo WHERE photo_id=? AND user_id=?", photoId, userId) > 0;
        } catch (Exception e) {
            throw new RuntimeException("删除照片失败", e);
        }
    }

    @Override
    public List<SpaceMessage> messages(long ownerId) {
        String sql = "SELECT m.*, u.avatar AS from_avatar FROM space_message m "
                + "LEFT JOIN `user` u ON u.user_id=m.from_user_id "
                + "WHERE m.owner_id=? ORDER BY m.message_id DESC";
        try {
            return qr.query(sql, beanList(SpaceMessage.class), ownerId);
        } catch (Exception e) {
            throw new RuntimeException("查询留言失败", e);
        }
    }

    @Override
    public long addMessage(long ownerId, long fromUserId, String fromName, String content) {
        try {
            Number key = qr.insert("INSERT INTO space_message(owner_id,from_user_id,from_name,content) VALUES(?,?,?,?)",
                    new ScalarHandler<Number>(), ownerId, fromUserId, fromName, content);
            return key == null ? 0L : key.longValue();
        } catch (Exception e) {
            throw new RuntimeException("发布留言失败", e);
        }
    }

    @Override
    public boolean deleteMessage(long ownerId, long messageId) {
        try {
            return qr.update("DELETE FROM space_message WHERE message_id=? AND owner_id=?", messageId, ownerId) > 0;
        } catch (Exception e) {
            throw new RuntimeException("删除留言失败", e);
        }
    }

    @Override
    public List<SpaceMoment> moments(long userId) {
        try {
            return qr.query("SELECT * FROM space_moment WHERE user_id=? ORDER BY moment_id DESC",
                    beanList(SpaceMoment.class), userId);
        } catch (Exception e) {
            throw new RuntimeException("查询说说失败", e);
        }
    }

    @Override
    public long addMoment(SpaceMoment moment) {
        try {
            Number key = qr.insert("INSERT INTO space_moment(user_id,content,images,location,weather,temp,tags) "
                            + "VALUES(?,?,?,?,?,?,?)", new ScalarHandler<Number>(), moment.getUserId(),
                    moment.getContent(), moment.getImages(), moment.getLocation(),
                    moment.getWeather(), moment.getTemp(), moment.getTags());
            return key == null ? 0L : key.longValue();
        } catch (Exception e) {
            throw new RuntimeException("发布说说失败", e);
        }
    }

    @Override
    public boolean deleteMoment(long userId, long momentId) {
        try {
            return qr.update("DELETE FROM space_moment WHERE moment_id=? AND user_id=?", momentId, userId) > 0;
        } catch (Exception e) {
            throw new RuntimeException("删除说说失败", e);
        }
    }

    @Override
    public List<SpaceProject> projects(long userId) {
        try {
            return qr.query("SELECT * FROM space_project WHERE user_id=? ORDER BY project_id DESC",
                    beanList(SpaceProject.class), userId);
        } catch (Exception e) {
            throw new RuntimeException("查询项目失败", e);
        }
    }

    @Override
    public long addProject(long userId, String name, String url, String description) {
        try {
            Number key = qr.insert("INSERT INTO space_project(user_id,name,url,description) VALUES(?,?,?,?)",
                    new ScalarHandler<Number>(), userId, name, url, description);
            return key == null ? 0L : key.longValue();
        } catch (Exception e) {
            throw new RuntimeException("添加项目失败", e);
        }
    }

    @Override
    public boolean deleteProject(long userId, long projectId) {
        try {
            return qr.update("DELETE FROM space_project WHERE project_id=? AND user_id=?", projectId, userId) > 0;
        } catch (Exception e) {
            throw new RuntimeException("删除项目失败", e);
        }
    }

    @Override
    public List<SpaceLife> lifeItems(long userId) {
        try {
            return qr.query("SELECT * FROM space_life WHERE user_id=? ORDER BY update_time DESC",
                    beanList(SpaceLife.class), userId);
        } catch (Exception e) {
            throw new RuntimeException("查询生活条目失败", e);
        }
    }

    @Override
    public SpaceLife lifeItem(long userId, long lifeId) {
        try {
            return qr.query("SELECT * FROM space_life WHERE life_id=? AND user_id=?",
                    bean(SpaceLife.class), lifeId, userId);
        } catch (Exception e) {
            throw new RuntimeException("查询生活条目失败", e);
        }
    }

    @Override
    public long addLife(long userId, String groupName, String name, String content, String images) {
        try {
            Number key = qr.insert("INSERT INTO space_life(user_id,group_name,name,content,images) VALUES(?,?,?,?,?)",
                    new ScalarHandler<Number>(), userId, groupName, name, content, images);
            return key == null ? 0L : key.longValue();
        } catch (Exception e) {
            throw new RuntimeException("创建生活条目失败", e);
        }
    }

    @Override
    public boolean saveLife(long userId, long lifeId, String content, String images) {
        try {
            return qr.update("UPDATE space_life SET content=?,images=? WHERE life_id=? AND user_id=?",
                    content, images, lifeId, userId) > 0;
        } catch (Exception e) {
            throw new RuntimeException("保存生活条目失败", e);
        }
    }

    @Override
    public boolean deleteLife(long userId, long lifeId) {
        try {
            return qr.update("DELETE FROM space_life WHERE life_id=? AND user_id=?", lifeId, userId) > 0;
        } catch (Exception e) {
            throw new RuntimeException("删除生活条目失败", e);
        }
    }

    @Override
    public SpaceDiary diary(long userId, String date) {
        try {
            return qr.query("SELECT * FROM space_diary WHERE user_id=? AND diary_date=?",
                    bean(SpaceDiary.class), userId, date);
        } catch (Exception e) {
            throw new RuntimeException("查询日记失败", e);
        }
    }

    @Override
    public List<String> diaryDates(long userId, String yearMonth) {
        try {
            return qr.query("SELECT DATE_FORMAT(diary_date,'%Y-%m-%d') AS d FROM space_diary "
                            + "WHERE user_id=? AND DATE_FORMAT(diary_date,'%Y-%m')=?",
                    new ColumnListHandler<String>("d"), userId, yearMonth);
        } catch (Exception e) {
            throw new RuntimeException("查询日记日历失败", e);
        }
    }

    @Override
    public void saveDiary(long userId, String date, String meals, String timeline,
                          String murmurs, String gratitude) {
        try {
            qr.update("INSERT INTO space_diary(user_id,diary_date,meals,timeline,murmurs,gratitude) "
                            + "VALUES(?,?,?,?,?,?) ON DUPLICATE KEY UPDATE meals=VALUES(meals),"
                            + "timeline=VALUES(timeline),murmurs=VALUES(murmurs),gratitude=VALUES(gratitude)",
                    userId, date, meals, timeline, murmurs, gratitude);
        } catch (Exception e) {
            throw new RuntimeException("保存日记失败", e);
        }
    }
}
