package cn.yiqiba.dao.impl;

import cn.yiqiba.dao.BaseDao;
import cn.yiqiba.dao.ReportDao;
import cn.yiqiba.entity.Report;
import org.apache.commons.dbutils.handlers.MapListHandler;
import org.apache.commons.dbutils.handlers.ScalarHandler;

import java.util.List;
import java.util.Map;

public class ReportDaoImpl extends BaseDao implements ReportDao {

    @Override
    public long insert(Report report) {
        String sql = "INSERT INTO report(reporter_id,target_type,target_id,reason,status) VALUES(?,?,?,?,?)";
        try {
            Number key = qr.insert(sql, new ScalarHandler<Number>(), report.getReporterId(), report.getTargetType(),
                    report.getTargetId(), report.getReason(), report.getStatus());
            return key == null ? 0L : key.longValue();
        } catch (Exception e) {
            throw new RuntimeException("提交举报失败", e);
        }
    }

    @Override
    public List<Map<String, Object>> listAll() {
        try {
            return qr.query("SELECT rp.*, u.nickname AS reporter_name, "
                    + "pc.content AS comment_content, pc.post_id AS comment_post_id, "
                    + "p.title AS post_title "
                    + "FROM report rp "
                    + "JOIN `user` u ON rp.reporter_id=u.user_id "
                    + "LEFT JOIN post_comment pc ON rp.target_type='COMMENT' AND rp.target_id=pc.comment_id "
                    + "LEFT JOIN post p ON pc.post_id=p.post_id "
                    + "ORDER BY rp.report_id DESC LIMIT 100",
                    mapList());
        } catch (Exception e) {
            throw new RuntimeException("查询举报列表失败", e);
        }
    }

    @Override
    public int handle(long reportId, String status) {
        try {
            return qr.update("UPDATE report SET status=?, handle_time=NOW() WHERE report_id=?", status, reportId);
        } catch (Exception e) {
            throw new RuntimeException("处理举报失败", e);
        }
    }

    @Override
    public int countPending() {
        try {
            Long n = qr.query("SELECT COUNT(*) FROM report WHERE status='PENDING'", new ScalarHandler<Long>());
            return n == null ? 0 : n.intValue();
        } catch (Exception e) {
            throw new RuntimeException("统计举报失败", e);
        }
    }
}
