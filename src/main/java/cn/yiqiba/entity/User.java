package cn.yiqiba.entity;

import java.util.Date;

/** 用户实体，对应 user 表。 */
public class User {
    private Long userId;
    private String username;
    private String password;
    private String email;
    private String nickname;
    private String avatar;
    private String role;
    private String status;
    private Date lastLogin;
    private Date createTime;

    public Long getUserId() { return userId; }
    public void setUserId(Long userId) { this.userId = userId; }
    public String getUsername() { return username; }
    public void setUsername(String username) { this.username = username; }
    public String getPassword() { return password; }
    public void setPassword(String password) { this.password = password; }
    public String getEmail() { return email; }
    public void setEmail(String email) { this.email = email; }
    public String getNickname() { return nickname; }
    public void setNickname(String nickname) { this.nickname = nickname; }
    public String getAvatar() { return avatar; }
    public void setAvatar(String avatar) { this.avatar = avatar; }
    public String getRole() { return role; }
    public void setRole(String role) { this.role = role; }
    public String getStatus() { return status; }
    public void setStatus(String status) { this.status = status; }
    public Date getLastLogin() { return lastLogin; }
    public void setLastLogin(Date lastLogin) { this.lastLogin = lastLogin; }
    public Date getCreateTime() { return createTime; }
    public void setCreateTime(Date createTime) { this.createTime = createTime; }

    public boolean isAdmin() { return "ADMIN".equals(role); }

    /** 内容审核员：可进入后台处理内容、房间与举报，但不能管理系统用户。 */
    public boolean isAuditor() { return "AUDITOR".equals(role); }

    /** 后台工作人员：管理员或审核员。 */
    public boolean isStaff() { return isAdmin() || isAuditor(); }
}
