package cn.yiqiba.entity;

import java.util.Date;

/** 用户实体，对应 user 表。 */
public class User {
    private Long userId;
    private String username;
    private String password;
    private String studentNo;
    private String nickname;
    private String avatar;
    private String role;
    private String verifyStatus;
    private Date createTime;

    public Long getUserId() { return userId; }
    public void setUserId(Long userId) { this.userId = userId; }
    public String getUsername() { return username; }
    public void setUsername(String username) { this.username = username; }
    public String getPassword() { return password; }
    public void setPassword(String password) { this.password = password; }
    public String getStudentNo() { return studentNo; }
    public void setStudentNo(String studentNo) { this.studentNo = studentNo; }
    public String getNickname() { return nickname; }
    public void setNickname(String nickname) { this.nickname = nickname; }
    public String getAvatar() { return avatar; }
    public void setAvatar(String avatar) { this.avatar = avatar; }
    public String getRole() { return role; }
    public void setRole(String role) { this.role = role; }
    public String getVerifyStatus() { return verifyStatus; }
    public void setVerifyStatus(String verifyStatus) { this.verifyStatus = verifyStatus; }
    public Date getCreateTime() { return createTime; }
    public void setCreateTime(Date createTime) { this.createTime = createTime; }

    public boolean isVerified() { return "APPROVED".equals(verifyStatus); }
    public boolean isAdmin() { return "ADMIN".equals(role) || "AUDITOR".equals(role); }
}
