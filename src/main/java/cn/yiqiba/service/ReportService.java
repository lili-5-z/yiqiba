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

    private final ReportDao reportDao = new ReportDaoImpl();

    public void report(long reporterId, String targetType, long targetId, String reason) throws BusinessException {
        String type = BeanValidator.require(targetType, "举报对象类型").toUpperCase();
        if (!TARGET_TYPES.contains(type)) {
            throw new BusinessException("举报对象类型不合法");
        }
        Report report = new Report();
        report.setReporterId(reporterId);
        report.setTargetType(type);
        report.setTargetId(targetId);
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

    public void handleReport(long reportId, String status) throws BusinessException {
        if (!"RESOLVED".equals(status) && !"REJECTED".equals(status)) {
            throw new BusinessException("处理状态不合法");
        }
        reportDao.handle(reportId, status);
    }
}
