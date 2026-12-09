package cn.yiqiba.entity;

import java.util.Date;

/** 个人空间设置，对应 space_profile 表。 */
public class SpaceProfile {
    private Long userId;
    private String welcome;
    private String bgUrl;
    private String boxBgUrl;
    private String musicUrl;
    private String musicTitle;
    private Date updateTime;

    public Long getUserId() { return userId; }
    public void setUserId(Long userId) { this.userId = userId; }
    public String getWelcome() { return welcome; }
    public void setWelcome(String welcome) { this.welcome = welcome; }
    public String getBgUrl() { return bgUrl; }
    public void setBgUrl(String bgUrl) { this.bgUrl = bgUrl; }
    public String getBoxBgUrl() { return boxBgUrl; }
    public void setBoxBgUrl(String boxBgUrl) { this.boxBgUrl = boxBgUrl; }
    public String getMusicUrl() { return musicUrl; }
    public void setMusicUrl(String musicUrl) { this.musicUrl = musicUrl; }
    public String getMusicTitle() { return musicTitle; }
    public void setMusicTitle(String musicTitle) { this.musicTitle = musicTitle; }
    public Date getUpdateTime() { return updateTime; }
    public void setUpdateTime(Date updateTime) { this.updateTime = updateTime; }
}
