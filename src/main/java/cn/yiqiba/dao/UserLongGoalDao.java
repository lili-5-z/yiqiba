package cn.yiqiba.dao;

import java.util.Map;

/** 个人自定义长期目标：每个用户一条，存文字与上传图片。 */
public interface UserLongGoalDao {

    /** 查询用户长期目标，无记录返回 null。 */
    Map<String, Object> findByUser(long userId);

    /** 新增或更新用户长期目标。 */
    int save(long userId, String title, String content, String imageUrl);
}
