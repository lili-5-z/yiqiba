package cn.yiqiba.service;

import cn.yiqiba.dao.UserDao;
import cn.yiqiba.dao.impl.UserDaoImpl;
import cn.yiqiba.entity.User;
import cn.yiqiba.util.BusinessException;
import cn.yiqiba.util.JdbcUtils;
import cn.yiqiba.util.PasswordUtil;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Statement;

/** 后台用户管理：禁用、重置密码、物理删除账号但保留公开内容。 */
public class AdminUserService {

    private final UserDao userDao = new UserDaoImpl();

    public void setStatus(long adminId, long userId, boolean enabled) throws BusinessException {
        User target = requireTarget(adminId, userId);
        if (target.isAdmin() && !enabled && userDao.countAdmins() <= 1) {
            throw new BusinessException("不能禁用最后一个管理员");
        }
        userDao.updateStatus(userId, enabled ? "ENABLED" : "DISABLED");
        ServiceFactory.admin().log(adminId, enabled ? "ENABLE_USER" : "DISABLE_USER", "USER", userId,
                target.getUsername() + (enabled ? " 已启用" : " 已禁用"));
    }

    /** 调整账号角色：普通用户 / 审核员 / 管理员。 */
    public void setRole(long adminId, long userId, String role) throws BusinessException {
        if (adminId == userId) {
            throw new BusinessException("不能修改自己的角色");
        }
        String targetRole = role == null ? "" : role.trim().toUpperCase();
        if (!"USER".equals(targetRole) && !"AUDITOR".equals(targetRole) && !"ADMIN".equals(targetRole)) {
            throw new BusinessException("角色不合法");
        }
        User target = requireTarget(adminId, userId);
        if (target.isAdmin() && !"ADMIN".equals(targetRole) && userDao.countAdmins() <= 1) {
            throw new BusinessException("不能降级最后一个管理员");
        }
        userDao.updateRole(userId, targetRole);
        ServiceFactory.admin().log(adminId, "CHANGE_ROLE", "USER", userId,
                target.getUsername() + " 角色改为 " + targetRole);
    }

    public void resetPassword(long adminId, long userId) throws BusinessException {
        User target = requireTarget(adminId, userId);
        userDao.updatePassword(userId, PasswordUtil.hash("123456"));
        ServiceFactory.admin().log(adminId, "RESET_PASSWORD", "USER", userId, "重置 " + target.getUsername() + " 的密码为 123456");
    }

    public void deleteAccount(long adminId, long userId) throws BusinessException {
        User target = requireTarget(adminId, userId);
        if (target.isAdmin() && userDao.countAdmins() <= 1) {
            throw new BusinessException("不能删除最后一个管理员");
        }
        User deletedUser = userDao.findDeletedUser();
        if (deletedUser == null) {
            throw new BusinessException("系统缺少已注销用户，请先执行数据库迁移");
        }

        try (Connection conn = JdbcUtils.getConnection()) {
            conn.setAutoCommit(false);
            try {
                long deletedId = deletedUser.getUserId();

                // 公开内容保留，作者转为不可登录的“已注销用户”。
                update(conn, "UPDATE post SET user_id=? WHERE user_id=?", deletedId, userId);
                update(conn, "UPDATE post_comment SET user_id=? WHERE user_id=?", deletedId, userId);
                update(conn, "UPDATE room_chat SET user_id=? WHERE user_id=?", deletedId, userId);
                update(conn, "UPDATE room_stroke SET user_id=? WHERE user_id=?", deletedId, userId);
                update(conn, "UPDATE room_book SET added_by=? WHERE added_by=?", deletedId, userId);
                update(conn, "UPDATE room_queue SET added_by=? WHERE added_by=?", deletedId, userId);
                update(conn, "UPDATE report SET reporter_id=? WHERE reporter_id=?", deletedId, userId);
                update(conn, "UPDATE room SET owner_id=?, controller_id=?, status='ARCHIVED' WHERE owner_id=? OR controller_id=?",
                        deletedId, deletedId, userId, userId);
                update(conn, "UPDATE goal SET creator_id=?, status='ARCHIVED' WHERE creator_id=?", deletedId, userId);

                // 私人数据与成员关系清理，避免外键阻塞和隐私残留。
                delete(conn, "DELETE FROM private_message WHERE from_id=? OR to_id=?", userId, userId);
                delete(conn, "DELETE FROM user_notice WHERE user_id=?", userId);
                delete(conn, "DELETE FROM feedback WHERE user_id=?", userId);
                delete(conn, "DELETE FROM space_profile WHERE user_id=?", userId);
                delete(conn, "DELETE FROM space_photo WHERE user_id=?", userId);
                delete(conn, "DELETE FROM space_message WHERE owner_id=? OR from_user_id=?", userId, userId);
                delete(conn, "DELETE FROM space_moment WHERE user_id=?", userId);
                delete(conn, "DELETE FROM space_project WHERE user_id=?", userId);
                delete(conn, "DELETE FROM space_life WHERE user_id=?", userId);
                delete(conn, "DELETE FROM space_diary WHERE user_id=?", userId);
                delete(conn, "DELETE FROM room_read_progress WHERE user_id=?", userId);
                delete(conn, "DELETE FROM room_locker WHERE user_id=?", userId);
                delete(conn, "DELETE FROM room_queue_vote WHERE user_id=?", userId);
                delete(conn, "DELETE FROM room_member WHERE user_id=?", userId);
                delete(conn, "DELETE FROM focus_record WHERE user_id=?", userId);
                delete(conn, "DELETE FROM checkin WHERE user_id=?", userId);
                delete(conn, "DELETE FROM goal_member WHERE user_id=?", userId);
                delete(conn, "DELETE FROM verify_record WHERE user_id=?", userId);
                // 互动痕迹：评论点赞、动态点赞、动态收藏均带 user 外键，必须先清理
                delete(conn, "DELETE FROM post_comment_like WHERE user_id=?", userId);
                delete(conn, "DELETE FROM post_like WHERE user_id=?", userId);
                delete(conn, "DELETE FROM post_favorite WHERE user_id=?", userId);

                try (PreparedStatement ps = conn.prepareStatement(
                        "INSERT INTO admin_operation_log(admin_id,action,target_type,target_id,detail) VALUES(?,?,?,?,?)")) {
                    ps.setLong(1, adminId);
                    ps.setString(2, "DELETE_USER");
                    ps.setString(3, "USER");
                    ps.setLong(4, userId);
                    ps.setString(5, "物理删除账号 " + target.getUsername() + "，动态与评论已转为已注销用户");
                    ps.executeUpdate();
                }

                delete(conn, "DELETE FROM `user` WHERE user_id=?", userId);
                conn.commit();
            } catch (SQLException e) {
                conn.rollback();
                throw new BusinessException("删除账号失败，事务已回滚：" + e.getMessage());
            }
        } catch (SQLException e) {
            throw new BusinessException("删除账号失败：" + e.getMessage());
        }
    }

    private User requireTarget(long adminId, long userId) throws BusinessException {
        if (adminId == userId) {
            throw new BusinessException("不能对自己的账号执行该操作");
        }
        User target = userDao.findById(userId);
        if (target == null || "__deleted_user__".equals(target.getUsername())) {
            throw new BusinessException("用户不存在");
        }
        return target;
    }

    private void update(Connection conn, String sql, Object... params) throws SQLException {
        try (PreparedStatement ps = conn.prepareStatement(sql)) {
            bind(ps, params);
            ps.executeUpdate();
        } catch (SQLException e) {
            throw new SQLException("SQL: " + sql + " | " + e.getMessage(), e);
        }
    }

    private void delete(Connection conn, String sql, Object... params) throws SQLException {
        update(conn, sql, params);
    }

    private void bind(PreparedStatement ps, Object... params) throws SQLException {
        for (int i = 0; i < params.length; i++) {
            ps.setObject(i + 1, params[i]);
        }
    }
}
