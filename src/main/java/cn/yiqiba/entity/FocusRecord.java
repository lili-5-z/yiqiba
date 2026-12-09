package cn.yiqiba.entity;

import java.util.Date;

/** 专注记录，对应 focus_record 表。 */
public class FocusRecord {
    private Long focusId;
    private Long userId;
    private Long roomId;
    private Date startTime;
    private Date endTime;
    private Integer planMinutes;
    private Integer duration;

    public Long getFocusId() { return focusId; }
    public void setFocusId(Long focusId) { this.focusId = focusId; }
    public Long getUserId() { return userId; }
    public void setUserId(Long userId) { this.userId = userId; }
    public Long getRoomId() { return roomId; }
    public void setRoomId(Long roomId) { this.roomId = roomId; }
    public Date getStartTime() { return startTime; }
    public void setStartTime(Date startTime) { this.startTime = startTime; }
    public Date getEndTime() { return endTime; }
    public void setEndTime(Date endTime) { this.endTime = endTime; }
    public Integer getPlanMinutes() { return planMinutes; }
    public void setPlanMinutes(Integer planMinutes) { this.planMinutes = planMinutes; }
    public Integer getDuration() { return duration; }
    public void setDuration(Integer duration) { this.duration = duration; }
}
