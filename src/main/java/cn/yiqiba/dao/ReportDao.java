package cn.yiqiba.dao;

import cn.yiqiba.entity.Report;

import java.util.List;
import java.util.Map;

public interface ReportDao {
    long insert(Report report);

    List<Map<String, Object>> listAll();

    int handle(long reportId, String status);

    int countPending();
}
