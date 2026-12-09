package cn.yiqiba.service;

import cn.yiqiba.dao.FocusDao;
import cn.yiqiba.dao.RoomDao;
import cn.yiqiba.dao.impl.FocusDaoImpl;
import cn.yiqiba.dao.impl.RoomDaoImpl;
import cn.yiqiba.entity.FocusRecord;
import cn.yiqiba.entity.Room;
import cn.yiqiba.util.BusinessException;

import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;

/** 专注业务：开始/结束计时、今日与累计统计、连续天数。 */
public class FocusService {

    /** 单轮番茄钟允许的分钟范围。 */
    public static final int MIN_PLAN_MINUTES = 1;
    public static final int MAX_PLAN_MINUTES = 180;
    public static final int DEFAULT_PLAN_MINUTES = 25;

    private final FocusDao focusDao = new FocusDaoImpl();
    private final RoomDao roomDao = new RoomDaoImpl();

    public FocusRecord start(long userId, long roomId) throws BusinessException {
        return start(userId, roomId, DEFAULT_PLAN_MINUTES);
    }

    /** 开始一轮专注，planMinutes 为本轮计划时长（1-180 分钟）。 */
    public FocusRecord start(long userId, long roomId, int planMinutes) throws BusinessException {
        Room room = roomDao.findById(roomId);
        if (room == null) {
            throw new BusinessException("房间不存在");
        }
        if (!"APPROVED".equals(room.getStatus()) && !"IN_PROGRESS".equals(room.getStatus())) {
            throw new BusinessException("房间暂不可专注");
        }
        // 上一轮若已超时未结束，先自动结算，避免“已有进行中的专注”卡住
        settle(userId);
        if (focusDao.findActive(userId) != null) {
            throw new BusinessException("已有进行中的专注，请先结束当前专注");
        }
        FocusRecord record = new FocusRecord();
        record.setUserId(userId);
        record.setRoomId(roomId);
        record.setPlanMinutes(clampPlan(planMinutes));
        record.setFocusId(focusDao.insert(record));
        return focusDao.findById(record.getFocusId());
    }

    /** 手动结束：按实际经过时间计，最多不超过本轮计划时长。 */
    public int end(long userId) throws BusinessException {
        FocusRecord record = focusDao.findActive(userId);
        if (record == null) {
            // 已到点被自动结算（关页面、断网）：1 分钟内刚结束的那一轮视为本次操作成功
            List<Map<String, Object>> recent = focusDao.listByUser(userId, 1);
            if (!recent.isEmpty()) {
                Object duration = recent.get(0).get("duration");
                Object endTime = recent.get(0).get("end_time");
                if (duration instanceof Number && endTime instanceof java.util.Date
                        && System.currentTimeMillis() - ((java.util.Date) endTime).getTime() < 90_000L) {
                    return ((Number) duration).intValue();
                }
            }
            throw new BusinessException("当前没有进行中的专注");
        }
        int plan = planOf(record);
        long millis = System.currentTimeMillis() - record.getStartTime().getTime();
        int minutes = (int) Math.max(1, Math.round(millis / 60000.0));
        if (minutes > plan) {
            minutes = plan;
        }
        focusDao.end(record.getFocusId(), minutes);
        return minutes;
    }

    /** 会话是否已到点（客户端关页面、断网时由服务端兜底结算）。 */
    private void settle(long userId) {
        FocusRecord record = focusDao.findActive(userId);
        if (record == null || record.getStartTime() == null) {
            return;
        }
        int plan = planOf(record);
        long elapsed = System.currentTimeMillis() - record.getStartTime().getTime();
        if (elapsed >= plan * 60000L) {
            focusDao.end(record.getFocusId(), plan);
        }
    }

    private int planOf(FocusRecord record) {
        Integer plan = record.getPlanMinutes();
        return plan == null || plan <= 0 ? DEFAULT_PLAN_MINUTES : clampPlan(plan);
    }

    private int clampPlan(int minutes) {
        if (minutes < MIN_PLAN_MINUTES) {
            return MIN_PLAN_MINUTES;
        }
        return Math.min(minutes, MAX_PLAN_MINUTES);
    }

    /** 当前进行中的专注；已超时的会在这里被结算掉。 */
    public FocusRecord active(long userId) {
        settle(userId);
        return focusDao.findActive(userId);
    }

    /** 房间页展示用的今日专注统计。 */
    public Map<String, Object> today(long userId) {
        settle(userId);
        Map<String, Object> map = new LinkedHashMap<>();
        map.put("rounds", focusDao.todayCount(userId));
        map.put("minutes", focusDao.todayMinutes(userId));
        return map;
    }

    public Map<String, Object> stats(long userId) {
        settle(userId);
        Map<String, Object> map = new LinkedHashMap<>();
        map.put("today", focusDao.todayMinutes(userId));
        map.put("total", focusDao.totalMinutes(userId));
        map.put("continuous", focusDao.continuousDays(userId));
        map.put("recent", focusDao.recentDays(userId, 6));
        map.put("records", focusDao.listByUser(userId, 20));
        return map;
    }

    public List<Map<String, Object>> records(long userId, int limit) {
        return focusDao.listByUser(userId, limit);
    }
}
