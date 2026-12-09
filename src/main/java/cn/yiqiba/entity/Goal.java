package cn.yiqiba.entity;

import java.sql.Date;
import java.util.concurrent.TimeUnit;

/** 共享目标，对应 goal 表。 */
public class Goal {
    private Long goalId;
    private Long creatorId;
    private String title;
    private String description;
    private Integer maxMembers;
    private Date startDate;
    private Date endDate;
    private String status;
    private java.util.Date createTime;

    public Long getGoalId() { return goalId; }
    public void setGoalId(Long goalId) { this.goalId = goalId; }
    public Long getCreatorId() { return creatorId; }
    public void setCreatorId(Long creatorId) { this.creatorId = creatorId; }
    public String getTitle() { return title; }
    public void setTitle(String title) { this.title = title; }
    public String getDescription() { return description; }
    public void setDescription(String description) { this.description = description; }
    public Integer getMaxMembers() { return maxMembers; }
    public void setMaxMembers(Integer maxMembers) { this.maxMembers = maxMembers; }
    public Date getStartDate() { return startDate; }
    public void setStartDate(Date startDate) { this.startDate = startDate; }
    public Date getEndDate() { return endDate; }
    public void setEndDate(Date endDate) { this.endDate = endDate; }
    public String getStatus() { return status; }
    public void setStatus(String status) { this.status = status; }
    public java.util.Date getCreateTime() { return createTime; }
    public void setCreateTime(java.util.Date createTime) { this.createTime = createTime; }

    /** 剩余天数，供 JSP 展示。 */
    public long getRemainDays() {
        if (endDate == null) {
            return 0;
        }
        long diff = endDate.getTime() - System.currentTimeMillis();
        return Math.max(0, TimeUnit.MILLISECONDS.toDays(diff));
    }
}
