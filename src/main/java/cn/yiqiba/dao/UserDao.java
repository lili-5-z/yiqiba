package cn.yiqiba.dao;

import cn.yiqiba.entity.User;

import java.util.List;
import java.util.Map;

public interface UserDao {
    User findByUsername(String username);

    User findByEmail(String email);

    User findById(long userId);

    List<User> findByNickname(String nickname);

    long insert(User user);

    int updateProfile(long userId, String nickname, String avatar);

    int updateStatus(long userId, String status);

    int updateRole(long userId, String role);

    int updatePassword(long userId, String passwordHash);

    int updateLastLogin(long userId);

    int deleteById(long userId);

    User findDeletedUser();

    List<Map<String, Object>> listAll();

    List<Map<String, Object>> listAdmin(String keyword, String role, String status, int offset, int limit);

    long countAdmin(String keyword, String role, String status);

    long countAdmins();

    int countAll();
}
