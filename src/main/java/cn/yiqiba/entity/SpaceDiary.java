package cn.yiqiba.entity;

import java.util.Date;

/** 四象限日记，对应 space_diary 表；每人每天一篇。 */
public class SpaceDiary {
    private Long diaryId;
    private Long userId;
    private Date diaryDate;
    private String meals;
    private String timeline;
    private String murmurs;
    private String gratitude;
    private Date createTime;
    private Date updateTime;

    public Long getDiaryId() { return diaryId; }
    public void setDiaryId(Long diaryId) { this.diaryId = diaryId; }
    public Long getUserId() { return userId; }
    public void setUserId(Long userId) { this.userId = userId; }
    public Date getDiaryDate() { return diaryDate; }
    public void setDiaryDate(Date diaryDate) { this.diaryDate = diaryDate; }
    public String getMeals() { return meals; }
    public void setMeals(String meals) { this.meals = meals; }
    public String getTimeline() { return timeline; }
    public void setTimeline(String timeline) { this.timeline = timeline; }
    public String getMurmurs() { return murmurs; }
    public void setMurmurs(String murmurs) { this.murmurs = murmurs; }
    public String getGratitude() { return gratitude; }
    public void setGratitude(String gratitude) { this.gratitude = gratitude; }
    public Date getCreateTime() { return createTime; }
    public void setCreateTime(Date createTime) { this.createTime = createTime; }
    public Date getUpdateTime() { return updateTime; }
    public void setUpdateTime(Date updateTime) { this.updateTime = updateTime; }
}
