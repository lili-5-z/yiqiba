package cn.yiqiba.dao;

import cn.yiqiba.entity.Report;

import java.util.List;
import java.util.Map;

public interface ReportDao {
    long insert(Report report);

    List<Map<String, Object>> listAll();

    Map<String, Object> findById(long reportId);

    Map<String, Object> stats();

    int handle(long reportId, String status, String note, Long handlerId);

    int countPending();
}
