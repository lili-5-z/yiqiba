package cn.yiqiba.entity;

import java.util.Date;

/** 空间说说，对应 space_moment 表；images/tags 为逗号分隔字符串。 */
public class SpaceMoment {
    private Long momentId;
    private Long userId;
    private String content;
    private String images;
    private String location;
    private String weather;
    private String temp;
    private String tags;
    private Date createTime;

    public Long getMomentId() { return momentId; }
    public void setMomentId(Long momentId) { this.momentId = momentId; }
    public Long getUserId() { return userId; }
    public void setUserId(Long userId) { this.userId = userId; }
    public String getContent() { return content; }
    public void setContent(String content) { this.content = content; }
    public String getImages() { return images; }
    public void setImages(String images) { this.images = images; }
    public String getLocation() { return location; }
    public void setLocation(String location) { this.location = location; }
    public String getWeather() { return weather; }
    public void setWeather(String weather) { this.weather = weather; }
    public String getTemp() { return temp; }
    public void setTemp(String temp) { this.temp = temp; }
    public String getTags() { return tags; }
    public void setTags(String tags) { this.tags = tags; }
    public Date getCreateTime() { return createTime; }
    public void setCreateTime(Date createTime) { this.createTime = createTime; }
}
