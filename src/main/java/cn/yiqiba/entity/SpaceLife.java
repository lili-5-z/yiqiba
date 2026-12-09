package cn.yiqiba.entity;

import java.util.Date;

/** 空间生活条目，对应 space_life 表；groupName 映射 group_name 列。 */
public class SpaceLife {
    private Long lifeId;
    private Long userId;
    private String groupName;
    private String name;
    private String content;
    private String images;
    private Date createTime;
    private Date updateTime;

    public Long getLifeId() { return lifeId; }
    public void setLifeId(Long lifeId) { this.lifeId = lifeId; }
    public Long getUserId() { return userId; }
    public void setUserId(Long userId) { this.userId = userId; }
    public String getGroupName() { return groupName; }
    public void setGroupName(String groupName) { this.groupName = groupName; }
    public String getName() { return name; }
    public void setName(String name) { this.name = name; }
    public String getContent() { return content; }
    public void setContent(String content) { this.content = content; }
    public String getImages() { return images; }
    public void setImages(String images) { this.images = images; }
    public Date getCreateTime() { return createTime; }
    public void setCreateTime(Date createTime) { this.createTime = createTime; }
    public Date getUpdateTime() { return updateTime; }
    public void setUpdateTime(Date updateTime) { this.updateTime = updateTime; }
}
