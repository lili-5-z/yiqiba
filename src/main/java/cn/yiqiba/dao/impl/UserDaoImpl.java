package cn.yiqiba.dao.impl;

import cn.yiqiba.dao.BaseDao;
import cn.yiqiba.dao.UserDao;
import cn.yiqiba.entity.User;
import org.apache.commons.dbutils.handlers.MapListHandler;
import org.apache.commons.dbutils.handlers.ScalarHandler;

import java.util.ArrayList;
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
    public User findByEmail(String email) {
        try {
            return qr.query("SELECT * FROM `user` WHERE email=?", bean(User.class), email);
        } catch (Exception e) {
            throw new RuntimeException("查询邮箱失败", e);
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
        String sql = "INSERT INTO `user`(username,password,email,nickname,role,status) VALUES(?,?,?,?,?,?)";
        try {
            Number key = qr.insert(sql, new ScalarHandler<Number>(), user.getUsername(), user.getPassword(),
                    user.getEmail(), user.getNickname(), user.getRole(), user.getStatus());
            return key == null ? 0L : key.longValue();
        } catch (Exception e) {
            throw new RuntimeException("新增用户失败", e);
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
    public int updateStatus(long userId, String status) {
        try {
            return qr.update("UPDATE `user` SET status=? WHERE user_id=?", status, userId);
        } catch (Exception e) {
            throw new RuntimeException("更新用户状态失败", e);
        }
    }

    @Override
    public int updateRole(long userId, String role) {
        try {
            return qr.update("UPDATE `user` SET role=? WHERE user_id=?", role, userId);
        } catch (Exception e) {
            throw new RuntimeException("更新用户角色失败", e);
        }
    }

    @Override
    public int updatePassword(long userId, String passwordHash) {
        try {
            return qr.update("UPDATE `user` SET password=? WHERE user_id=?", passwordHash, userId);
        } catch (Exception e) {
            throw new RuntimeException("重置密码失败", e);
        }
    }

    @Override
    public int updateLastLogin(long userId) {
        try {
            return qr.update("UPDATE `user` SET last_login=NOW() WHERE user_id=?", userId);
        } catch (Exception e) {
            throw new RuntimeException("更新登录时间失败", e);
        }
    }

    @Override
    public int deleteById(long userId) {
        try {
            return qr.update("DELETE FROM `user` WHERE user_id=?", userId);
        } catch (Exception e) {
            throw new RuntimeException("删除用户失败", e);
        }
    }

    @Override
    public User findDeletedUser() {
        try {
            return qr.query("SELECT * FROM `user` WHERE username='__deleted_user__'", bean(User.class));
        } catch (Exception e) {
            throw new RuntimeException("查询已注销用户失败", e);
        }
    }

    @Override
    public List<Map<String, Object>> listAll() {
        try {
            return qr.query("SELECT user_id,username,email,nickname,role,status,last_login,create_time FROM `user` "
                    + "WHERE username<>'__deleted_user__' ORDER BY user_id", mapList());
        } catch (Exception e) {
            throw new RuntimeException("查询用户列表失败", e);
        }
    }

    @Override
    public List<Map<String, Object>> listAdmin(String keyword, String role, String status, int offset, int limit) {
        StringBuilder sql = new StringBuilder("SELECT user_id,username,email,nickname,role,status,last_login,create_time "
                + "FROM `user` WHERE username<>'__deleted_user__'");
        List<Object> params = new ArrayList<>();
        if (keyword != null && !keyword.trim().isEmpty()) {
            sql.append(" AND (username LIKE ? OR nickname LIKE ? OR email LIKE ?)");
            String like = "%" + keyword.trim() + "%";
            params.add(like);
            params.add(like);
            params.add(like);
        }
        if (role != null && !role.trim().isEmpty()) {
            sql.append(" AND role=?");
            params.add(role.trim());
        }
        if (status != null && !status.trim().isEmpty()) {
            sql.append(" AND status=?");
            params.add(status.trim());
        }
        sql.append(" ORDER BY user_id DESC LIMIT ? OFFSET ?");
        params.add(limit);
        params.add(offset);
        try {
            return qr.query(sql.toString(), mapList(), params.toArray());
        } catch (Exception e) {
            throw new RuntimeException("查询后台用户列表失败", e);
        }
    }

    @Override
    public long countAdmin(String keyword, String role, String status) {
        StringBuilder sql = new StringBuilder("SELECT COUNT(*) FROM `user` WHERE username<>'__deleted_user__'");
        List<Object> params = new ArrayList<>();
        if (keyword != null && !keyword.trim().isEmpty()) {
            sql.append(" AND (username LIKE ? OR nickname LIKE ? OR email LIKE ?)");
            String like = "%" + keyword.trim() + "%";
            params.add(like);
            params.add(like);
            params.add(like);
        }
        if (role != null && !role.trim().isEmpty()) {
            sql.append(" AND role=?");
            params.add(role.trim());
        }
        if (status != null && !status.trim().isEmpty()) {
            sql.append(" AND status=?");
            params.add(status.trim());
        }
        try {
            Long n = qr.query(sql.toString(), new ScalarHandler<Long>(), params.toArray());
            return n == null ? 0L : n;
        } catch (Exception e) {
            throw new RuntimeException("统计后台用户失败", e);
        }
    }

    @Override
    public long countAdmins() {
        try {
            Long n = qr.query("SELECT COUNT(*) FROM `user` WHERE role='ADMIN' AND status='ENABLED'", new ScalarHandler<Long>());
            return n == null ? 0L : n;
        } catch (Exception e) {
            throw new RuntimeException("统计管理员失败", e);
        }
    }

    @Override
    public int countAll() {
        try {
            Long n = qr.query("SELECT COUNT(*) FROM `user` WHERE username<>'__deleted_user__'", new ScalarHandler<Long>());
            return n == null ? 0 : n.intValue();
        } catch (Exception e) {
            throw new RuntimeException("统计用户失败", e);
        }
    }
}
