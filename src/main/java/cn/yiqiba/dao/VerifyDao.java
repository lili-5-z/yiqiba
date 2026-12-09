package cn.yiqiba.dao;

import cn.yiqiba.entity.VerifyRecord;

import java.util.List;
import java.util.Map;

public interface VerifyDao {
    long insert(VerifyRecord record);

    VerifyRecord findById(long verifyId);

    VerifyRecord findLatestByUser(long userId);

    List<Map<String, Object>> listByStatus(String status);

    int audit(long verifyId, String status, String rejectReason);

    int countPending();
}
