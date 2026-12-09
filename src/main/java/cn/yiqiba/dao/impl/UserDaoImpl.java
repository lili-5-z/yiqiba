package cn.yiqiba.dao.impl;

import cn.yiqiba.dao.BaseDao;
import cn.yiqiba.dao.UserDao;
import cn.yiqiba.entity.User;
import org.apache.commons.dbutils.handlers.MapListHandler;
import org.apache.commons.dbutils.handlers.ScalarHandler;

import java.util.List;
import java.util.Map;

public class UserDaoImpl extends BaseDao implements UserDao {

    @Override
    public User findByUsername(String username) {
        try {
            return qr.query("SELECT * FROM `user` WHERE username=?", bean(User.class), username);
        } catch (Exception e) {
            throw new RuntimeException("查询用户失败", e);
        }
    }

    @Override
    public User findById(long userId) {
        try {
            return qr.query("SELECT * FROM `user` WHERE user_id=?", bean(User.class), userId);
        } catch (Exception e) {
            throw new RuntimeException("查询用户失败", e);
        }
    }

    @Override
    public List<User> findByNickname(String nickname) {
        try {
            return qr.query("SELECT * FROM `user` WHERE nickname=?", beanList(User.class), nickname);
        } catch (Exception e) {
            throw new RuntimeException("查询用户失败", e);
        }
    }

    @Override
    public long insert(User user) {
        String sql = "INSERT INTO `user`(username,password,student_no,nickname,role,verify_status) VALUES(?,?,?,?,?,?)";
        try {
            Number key = qr.insert(sql, new ScalarHandler<Number>(), user.getUsername(), user.getPassword(),
                    user.getStudentNo(), user.getNickname(), user.getRole(), user.getVerifyStatus());
            return key == null ? 0L : key.longValue();
        } catch (Exception e) {
            throw new RuntimeException("新增用户失败", e);
        }
    }

    @Override
    public int updateVerifyStatus(long userId, String status) {
        try {
            return qr.update("UPDATE `user` SET verify_status=? WHERE user_id=?", status, userId);
        } catch (Exception e) {
            throw new RuntimeException("更新认证状态失败", e);
        }
    }

    @Override
    public int updateStudentNo(long userId, String studentNo) {
        try {
            return qr.update("UPDATE `user` SET student_no=? WHERE user_id=?", studentNo, userId);
        } catch (Exception e) {
            throw new RuntimeException("更新学号失败", e);
        }
    }

    @Override
    public int updateProfile(long userId, String nickname, String avatar) {
        try {
            return qr.update("UPDATE `user` SET nickname=?, avatar=? WHERE user_id=?", nickname, avatar, userId);
        } catch (Exception e) {
            throw new RuntimeException("更新个人资料失败", e);
        }
    }

    @Override
    public List<Map<String, Object>> listAll() {
        try {
            return qr.query("SELECT user_id,username,student_no,nickname,role,verify_status,create_time FROM `user` ORDER BY user_id", mapList());
        } catch (Exception e) {
            throw new RuntimeException("查询用户列表失败", e);
        }
    }

    @Override
    public int countAll() {
        try {
            Long n = qr.query("SELECT COUNT(*) FROM `user`", new ScalarHandler<Long>());
            return n == null ? 0 : n.intValue();
        } catch (Exception e) {
            throw new RuntimeException("统计用户失败", e);
        }
    }
}
