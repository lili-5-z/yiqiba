package cn.yiqiba.dao;

import cn.yiqiba.entity.User;

import java.util.List;
import java.util.Map;

public interface UserDao {
    User findByUsername(String username);

    User findById(long userId);

    List<User> findByNickname(String nickname);

    long insert(User user);

    int updateVerifyStatus(long userId, String status);

    int updateStudentNo(long userId, String studentNo);

    int updateProfile(long userId, String nickname, String avatar);

    List<Map<String, Object>> listAll();

    int countAll();
}
