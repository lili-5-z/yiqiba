package cn.yiqiba.dao.impl;

import cn.yiqiba.dao.BaseDao;
import cn.yiqiba.dao.UserLongGoalDao;
import org.apache.commons.dbutils.handlers.MapHandler;

import java.util.Map;

public class UserLongGoalDaoImpl extends BaseDao implements UserLongGoalDao {

    @Override
    public Map<String, Object> findByUser(long userId) {
        try {
            return qr.query("SELECT id, user_id, title, content, image_url FROM user_long_goal WHERE user_id=?",
                    new MapHandler(), userId);
        } catch (Exception e) {
            throw new RuntimeException("查询个人长期目标失败", e);
        }
    }

    @Override
    public int save(long userId, String title, String content, String imageUrl) {
        try {
            return qr.update("INSERT INTO user_long_goal(user_id,title,content,image_url) VALUES(?,?,?,?) "
                            + "ON DUPLICATE KEY UPDATE title=VALUES(title), content=VALUES(content), "
                            + "image_url=COALESCE(VALUES(image_url), image_url)",
                    userId, title, content, imageUrl);
        } catch (Exception e) {
            throw new RuntimeException("保存个人长期目标失败", e);
        }
    }
}
