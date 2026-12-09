package cn.yiqiba.service;

import cn.yiqiba.dao.UserDao;
import cn.yiqiba.dao.VerifyDao;
import cn.yiqiba.dao.impl.UserDaoImpl;
import cn.yiqiba.dao.impl.VerifyDaoImpl;
import cn.yiqiba.entity.User;
import cn.yiqiba.entity.VerifyRecord;
import cn.yiqiba.util.BeanValidator;
import cn.yiqiba.util.BusinessException;

import java.util.List;
import java.util.Map;

/** 实名认证业务：提交与审核。 */
public class VerifyService {

    private final VerifyDao verifyDao = new VerifyDaoImpl();
    private final UserDao userDao = new UserDaoImpl();

    public void submit(long userId, String realName, String studentNo) throws BusinessException {
        String name = BeanValidator.length(realName, "真实姓名", 50);
        String number = BeanValidator.length(studentNo, "学号", 20);
        User user = userDao.findById(userId);
        if (user == null) {
            throw new BusinessException("用户不存在");
        }
        if ("APPROVED".equals(user.getVerifyStatus())) {
            throw new BusinessException("账号已完成实名认证");
        }
        VerifyRecord latest = verifyDao.findLatestByUser(userId);
        if (latest != null && "PENDING".equals(latest.getStatus())) {
            throw new BusinessException("认证申请已提交，请等待审核");
        }
        VerifyRecord record = new VerifyRecord();
        record.setUserId(userId);
        record.setRealName(name);
        record.setStudentNo(number);
        record.setStatus("PENDING");
        verifyDao.insert(record);
        userDao.updateStudentNo(userId, number);
        userDao.updateVerifyStatus(userId, "PENDING");
    }

    public List<Map<String, Object>> listByStatus(String status) {
        return verifyDao.listByStatus(status);
    }

    public VerifyRecord latest(long userId) {
        return verifyDao.findLatestByUser(userId);
    }

    public int countPending() {
        return verifyDao.countPending();
    }

    public void audit(long verifyId, boolean pass, String reason) throws BusinessException {
        VerifyRecord record = verifyDao.findById(verifyId);
        if (record == null) {
            throw new BusinessException("认证记录不存在");
        }
        if (!"PENDING".equals(record.getStatus())) {
            throw new BusinessException("该认证记录已处理");
        }
        String status = pass ? "APPROVED" : "REJECTED";
        String rejectReason = null;
        if (!pass) {
            rejectReason = BeanValidator.length(reason, "驳回理由", 200);
        }
        verifyDao.audit(verifyId, status, rejectReason);
        userDao.updateVerifyStatus(record.getUserId(), status);
    }
}
