package cn.yiqiba.entity;

import java.util.Date;

/** 房间实体，对应 room 表。 */
public class Room {
    private Long roomId;
    private Long ownerId;
    private Long controllerId;
    private String roomType;
    private String title;
    private String description;
    private String contentRef;
    private String contentTitle;
    private String lrcUrl;
    private Integer readSync;
    private Long readBookId;
    private String readAnchorType;
    private Double readAnchor;
    private Integer maxMembers;
    private String status;
    private Integer progressSec;
    private Integer playing;
    private Date startTime;
    private Date endTime;
    private String rejectReason;
    private Date banUntil;
    private Date createTime;
    private Date updateTime;

    public Long getRoomId() { return roomId; }
    public void setRoomId(Long roomId) { this.roomId = roomId; }
    public Long getOwnerId() { return ownerId; }
    public void setOwnerId(Long ownerId) { this.ownerId = ownerId; }
    public Long getControllerId() { return controllerId; }
    public void setControllerId(Long controllerId) { this.controllerId = controllerId; }
    public String getLrcUrl() { return lrcUrl; }
    public void setLrcUrl(String lrcUrl) { this.lrcUrl = lrcUrl; }
    public Integer getReadSync() { return readSync; }
    public void setReadSync(Integer readSync) { this.readSync = readSync; }
    public Long getReadBookId() { return readBookId; }
    public void setReadBookId(Long readBookId) { this.readBookId = readBookId; }
    public String getReadAnchorType() { return readAnchorType; }
    public void setReadAnchorType(String readAnchorType) { this.readAnchorType = readAnchorType; }
    public Double getReadAnchor() { return readAnchor; }
    public void setReadAnchor(Double readAnchor) { this.readAnchor = readAnchor; }
    public String getRoomType() { return roomType; }
    public void setRoomType(String roomType) { this.roomType = roomType; }
    public String getTitle() { return title; }
    public void setTitle(String title) { this.title = title; }
    public String getDescription() { return description; }
    public void setDescription(String description) { this.description = description; }
    public String getContentRef() { return contentRef; }
    public void setContentRef(String contentRef) { this.contentRef = contentRef; }
    public String getContentTitle() { return contentTitle; }
    public void setContentTitle(String contentTitle) { this.contentTitle = contentTitle; }
    public Integer getMaxMembers() { return maxMembers; }
    public void setMaxMembers(Integer maxMembers) { this.maxMembers = maxMembers; }
    public String getStatus() { return status; }
    public void setStatus(String status) { this.status = status; }
    public Integer getProgressSec() { return progressSec; }
    public void setProgressSec(Integer progressSec) { this.progressSec = progressSec; }
    public Integer getPlaying() { return playing; }
    public void setPlaying(Integer playing) { this.playing = playing; }
    public Date getStartTime() { return startTime; }
    public void setStartTime(Date startTime) { this.startTime = startTime; }
    public Date getEndTime() { return endTime; }
    public void setEndTime(Date endTime) { this.endTime = endTime; }
    public String getRejectReason() { return rejectReason; }
    public void setRejectReason(String rejectReason) { this.rejectReason = rejectReason; }
    public Date getBanUntil() { return banUntil; }
    public void setBanUntil(Date banUntil) { this.banUntil = banUntil; }
    public Date getCreateTime() { return createTime; }
    public void setCreateTime(Date createTime) { this.createTime = createTime; }
    public Date getUpdateTime() { return updateTime; }
    public void setUpdateTime(Date updateTime) { this.updateTime = updateTime; }
}
