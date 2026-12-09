package cn.yiqiba.dao.impl;

import cn.yiqiba.dao.BaseDao;
import cn.yiqiba.dao.VerifyDao;
import cn.yiqiba.entity.VerifyRecord;
import org.apache.commons.dbutils.handlers.MapListHandler;
import org.apache.commons.dbutils.handlers.ScalarHandler;

import java.util.List;
import java.util.Map;

public class VerifyDaoImpl extends BaseDao implements VerifyDao {

    @Override
    public long insert(VerifyRecord record) {
        String sql = "INSERT INTO verify_record(user_id,real_name,student_no,status) VALUES(?,?,?,?)";
        try {
            Number key = qr.insert(sql, new ScalarHandler<Number>(), record.getUserId(), record.getRealName(),
                    record.getStudentNo(), record.getStatus());
            return key == null ? 0L : key.longValue();
        } catch (Exception e) {
            throw new RuntimeException("提交实名认证失败", e);
        }
    }

    @Override
    public VerifyRecord findById(long verifyId) {
        try {
            return qr.query("SELECT * FROM verify_record WHERE verify_id=?", bean(VerifyRecord.class), verifyId);
        } catch (Exception e) {
            throw new RuntimeException("查询认证记录失败", e);
        }
    }

    @Override
    public VerifyRecord findLatestByUser(long userId) {
        try {
            return qr.query("SELECT * FROM verify_record WHERE user_id=? ORDER BY verify_id DESC LIMIT 1",
                    bean(VerifyRecord.class), userId);
        } catch (Exception e) {
            throw new RuntimeException("查询认证记录失败", e);
        }
    }

    @Override
    public List<Map<String, Object>> listByStatus(String status) {
        String sql = "SELECT v.*, u.username, u.nickname, u.student_no AS user_student_no, u.verify_status "
                + "FROM verify_record v JOIN `user` u ON v.user_id=u.user_id ";
        try {
            if (status == null || status.isEmpty()) {
                return qr.query(sql + "ORDER BY v.verify_id DESC", mapList());
            }
            return qr.query(sql + "WHERE v.status=? ORDER BY v.verify_id DESC", mapList(), status);
        } catch (Exception e) {
            throw new RuntimeException("查询认证列表失败", e);
        }
    }

    @Override
    public int audit(long verifyId, String status, String rejectReason) {
        String sql = "UPDATE verify_record SET status=?, reject_reason=?, audit_time=NOW() WHERE verify_id=? AND status='PENDING'";
        try {
            return qr.update(sql, status, rejectReason, verifyId);
        } catch (Exception e) {
            throw new RuntimeException("审核认证失败", e);
        }
    }

    @Override
    public int countPending() {
        try {
            Long n = qr.query("SELECT COUNT(*) FROM verify_record WHERE status='PENDING'", new ScalarHandler<Long>());
            return n == null ? 0 : n.intValue();
        } catch (Exception e) {
            throw new RuntimeException("统计认证失败", e);
        }
    }
}
