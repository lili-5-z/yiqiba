package cn.yiqiba.service;

import cn.yiqiba.dao.ReportDao;
import cn.yiqiba.dao.impl.ReportDaoImpl;
import cn.yiqiba.entity.Report;
import cn.yiqiba.util.BeanValidator;
import cn.yiqiba.util.BusinessException;

import java.util.Arrays;
import java.util.HashSet;
import java.util.List;
import java.util.Map;
import java.util.Set;

/** 举报业务：提交、列表与处理。 */
public class ReportService {

    private static final Set<String> TARGET_TYPES = new HashSet<>(Arrays.asList("ROOM", "POST", "USER", "COMMENT"));
    private static final Set<String> HANDLE_STATUSES = new HashSet<>(Arrays.asList("RESOLVED", "REJECTED", "PROCESSING", "CLOSED"));

    private final ReportDao reportDao = new ReportDaoImpl();

    public void report(long reporterId, String targetType, long targetId, String reason) throws BusinessException {
        report(reporterId, targetType, targetId, reason, "其他");
    }

    public void report(long reporterId, String targetType, long targetId, String reason, String category) throws BusinessException {
        String type = BeanValidator.require(targetType, "举报对象类型").toUpperCase();
        if (!TARGET_TYPES.contains(type)) {
            throw new BusinessException("举报对象类型不合法");
        }
        Report report = new Report();
        report.setReporterId(reporterId);
        report.setTargetType(type);
        report.setTargetId(targetId);
        report.setCategory(category == null || category.trim().isEmpty() ? "其他"
                : BeanValidator.length(category, "举报标签", 30));
        report.setReason(BeanValidator.length(reason, "举报原因", 200));
        report.setStatus("PENDING");
        reportDao.insert(report);
    }

    public List<Map<String, Object>> listReports() {
        return reportDao.listAll();
    }

    public int countReports() {
        return reportDao.countPending();
    }

    public Map<String, Object> stats() {
        return reportDao.stats();
    }

    public void handleReport(long reportId, String status) throws BusinessException {
        if (!"RESOLVED".equals(status) && !"REJECTED".equals(status)) {
            throw new BusinessException("处理状态不合法");
        }
        reportDao.handle(reportId, status, "", null);
    }

    public void process(long adminId, long reportId, String status, String note) throws BusinessException {
        if (!HANDLE_STATUSES.contains(status)) {
            throw new BusinessException("处理状态不合法");
        }
        Map<String, Object> report = reportDao.findById(reportId);
        if (report == null) {
            throw new BusinessException("举报记录不存在");
        }
        String handleNote = note == null || note.trim().isEmpty() ? "" : BeanValidator.length(note, "处理意见", 500);
        if ("RESOLVED".equals(status)) {
            String targetType = String.valueOf(report.get("target_type"));
            long targetId = ((Number) report.get("target_id")).longValue();
            if ("ROOM".equals(targetType)) {
                ServiceFactory.room().ban(targetId, handleNote.trim().isEmpty() ? "举报成立，房间内容违规" : handleNote, null, true);
            } else if ("POST".equals(targetType)) {
                if (ServiceFactory.post().find(targetId) != null) {
                    ServiceFactory.post().delete(targetId, adminId, true);
                }
            } else if ("COMMENT".equals(targetType)) {
                Map<String, Object> comment = ServiceFactory.post().comment(targetId);
                if (comment != null) {
                    long postId = ((Number) comment.get("post_id")).longValue();
                    ServiceFactory.post().deleteComment(postId, targetId, adminId, true);
                }
            } else {
                throw new BusinessException("用户举报请前往用户管理处理");
            }
        }
        reportDao.handle(reportId, status, handleNote, adminId);
    }
}
