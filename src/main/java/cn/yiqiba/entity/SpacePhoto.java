package cn.yiqiba.entity;

import java.util.Date;

/** 空间照片，对应 space_photo 表。publicFlag 映射 is_public 列。 */
public class SpacePhoto {
    private Long photoId;
    private Long userId;
    private String url;
    private String description;
    private Boolean publicFlag;
    private Date createTime;

    public Long getPhotoId() { return photoId; }
    public void setPhotoId(Long photoId) { this.photoId = photoId; }
    public Long getUserId() { return userId; }
    public void setUserId(Long userId) { this.userId = userId; }
    public String getUrl() { return url; }
    public void setUrl(String url) { this.url = url; }
    public String getDescription() { return description; }
    public void setDescription(String description) { this.description = description; }
    public Boolean getPublicFlag() { return publicFlag; }
    public void setPublicFlag(Boolean publicFlag) { this.publicFlag = publicFlag; }
    public Date getCreateTime() { return createTime; }
    public void setCreateTime(Date createTime) { this.createTime = createTime; }
}
