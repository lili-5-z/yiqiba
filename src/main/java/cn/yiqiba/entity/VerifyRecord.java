package cn.yiqiba.entity;

import java.util.Date;

/** 实名认证记录，对应 verify_record 表。 */
public class VerifyRecord {
    private Long verifyId;
    private Long userId;
    private String realName;
    private String studentNo;
    private String status;
    private String rejectReason;
    private Date createTime;
    private Date auditTime;

    public Long getVerifyId() { return verifyId; }
    public void setVerifyId(Long verifyId) { this.verifyId = verifyId; }
    public Long getUserId() { return userId; }
    public void setUserId(Long userId) { this.userId = userId; }
    public String getRealName() { return realName; }
    public void setRealName(String realName) { this.realName = realName; }
    public String getStudentNo() { return studentNo; }
    public void setStudentNo(String studentNo) { this.studentNo = studentNo; }
    public String getStatus() { return status; }
    public void setStatus(String status) { this.status = status; }
    public String getRejectReason() { return rejectReason; }
    public void setRejectReason(String rejectReason) { this.rejectReason = rejectReason; }
    public Date getCreateTime() { return createTime; }
    public void setCreateTime(Date createTime) { this.createTime = createTime; }
    public Date getAuditTime() { return auditTime; }
    public void setAuditTime(Date auditTime) { this.auditTime = auditTime; }
}
