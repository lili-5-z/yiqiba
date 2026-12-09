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

    private final FocusDao focusDao = new FocusDaoImpl();
    private final RoomDao roomDao = new RoomDaoImpl();

    public FocusRecord start(long userId, long roomId) throws BusinessException {
        Room room = roomDao.findById(roomId);
        if (room == null) {
            throw new BusinessException("房间不存在");
        }
        if (!"APPROVED".equals(room.getStatus()) && !"IN_PROGRESS".equals(room.getStatus())) {
            throw new BusinessException("房间暂不可专注");
        }
        if (focusDao.findActive(userId) != null) {
            throw new BusinessException("已有进行中的专注，请先结束当前专注");
        }
        FocusRecord record = new FocusRecord();
        record.setUserId(userId);
        record.setRoomId(roomId);
        record.setFocusId(focusDao.insert(record));
        return focusDao.findById(record.getFocusId());
    }

    public int end(long userId) throws BusinessException {
        FocusRecord record = focusDao.findActive(userId);
        if (record == null) {
            throw new BusinessException("当前没有进行中的专注");
        }
        long millis = System.currentTimeMillis() - record.getStartTime().getTime();
        int minutes = (int) Math.max(1, Math.round(millis / 60000.0));
        focusDao.end(record.getFocusId(), minutes);
        return minutes;
    }

    public FocusRecord active(long userId) {
        return focusDao.findActive(userId);
    }

    /** 房间页展示用的今日专注统计。 */
    public Map<String, Object> today(long userId) {
        Map<String, Object> map = new LinkedHashMap<>();
        map.put("rounds", focusDao.todayCount(userId));
        map.put("minutes", focusDao.todayMinutes(userId));
        return map;
    }

    public Map<String, Object> stats(long userId) {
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
