package cn.yiqiba.service;

import cn.yiqiba.dao.CheckinDao;
import cn.yiqiba.dao.GoalDao;
import cn.yiqiba.dao.impl.CheckinDaoImpl;
import cn.yiqiba.dao.impl.GoalDaoImpl;
import cn.yiqiba.entity.Checkin;
import cn.yiqiba.entity.Goal;
import cn.yiqiba.entity.User;
import cn.yiqiba.util.BeanValidator;
import cn.yiqiba.util.BusinessException;

import java.sql.Date;
import java.text.ParseException;
import java.text.SimpleDateFormat;
import java.time.LocalDate;
import java.util.List;
import java.util.Map;

/** 共享目标业务：创建、加入、每日打卡与连续天数。 */
public class GoalService {

    private final GoalDao goalDao = new GoalDaoImpl();
    private final CheckinDao checkinDao = new CheckinDaoImpl();

    public long create(long creatorId, String title, String description, int maxMembers,
                       String startDate, String endDate) throws BusinessException {
        String goalTitle = BeanValidator.length(title, "目标名称", 100);
        String desc = description == null ? null : description.trim();
        if (desc != null && desc.length() > 300) {
            throw new BusinessException("目标说明不能超过 300 个字符");
        }
        if (maxMembers < 2 || maxMembers > 200) {
            throw new BusinessException("人数上限需在 2-200 之间");
        }
        Date start = parseDate(startDate, "开始日期");
        Date end = parseDate(endDate, "截止日期");
        if (end.before(start)) {
            throw new BusinessException("截止日期不能早于开始日期");
        }
        Goal goal = new Goal();
        goal.setCreatorId(creatorId);
        goal.setTitle(goalTitle);
        goal.setDescription(desc);
        goal.setMaxMembers(maxMembers);
        goal.setStartDate(start);
        goal.setEndDate(end);
        goal.setStatus("IN_PROGRESS");
        long goalId = goalDao.insert(goal);
        goalDao.addMember(goalId, creatorId);
        return goalId;
    }

    public Map<String, Object> detail(long goalId, long viewerId, User viewer) throws BusinessException {
        Map<String, Object> goal = goalDao.findDetail(goalId, viewerId);
        if (goal == null) {
            throw new BusinessException("目标不存在");
        }
        return goal;
    }

    public List<Map<String, Object>> listPublic(String keyword, long viewerId) {
        return goalDao.listPublic(keyword, viewerId);
    }

    public List<Map<String, Object>> listMy(long userId) {
        return goalDao.listMy(userId);
    }

    public List<Map<String, Object>> listAll() {
        return goalDao.listAll();
    }

    public List<Map<String, Object>> listMembers(long goalId) {
        return goalDao.listMembers(goalId);
    }

    public List<Map<String, Object>> leaderboard(long goalId) {
        return checkinDao.leaderboard(goalId);
    }

    public boolean todayDone(long goalId, long userId) {
        return checkinDao.existsToday(goalId, userId);
    }

    public int myStreak(long goalId, long userId) {
        return checkinDao.maxStreak(goalId, userId);
    }

    public void join(long goalId, long userId) throws BusinessException {
        Goal goal = requireGoal(goalId);
        if ("FINISHED".equals(goal.getStatus())) {
            throw new BusinessException("目标已结束");
        }
        if (goalDao.isMember(goalId, userId)) {
            throw new BusinessException("你已加入该目标");
        }
        int count = goalDao.memberCount(goalId);
        int limit = goal.getMaxMembers() == null ? 0 : goal.getMaxMembers();
        if (count >= limit) {
            throw new BusinessException("目标人数已满");
        }
        goalDao.addMember(goalId, userId);
        if (count + 1 >= limit) {
            goalDao.updateStatus(goalId, "FULL");
        }
    }

    public int checkin(long goalId, long userId) throws BusinessException {
        Goal goal = requireGoal(goalId);
        if ("FINISHED".equals(goal.getStatus())) {
            throw new BusinessException("目标已结束，无法打卡");
        }
        if (!goalDao.isMember(goalId, userId)) {
            throw new BusinessException("请先加入该目标");
        }
        if (checkinDao.existsToday(goalId, userId)) {
            throw new BusinessException("今天已经打过卡啦，明天再来");
        }
        int streak = 1;
        Checkin last = checkinDao.findLatest(goalId, userId);
        if (last != null && last.getCheckDate() != null) {
            LocalDate lastDate = last.getCheckDate().toLocalDate();
            if (lastDate.equals(LocalDate.now().minusDays(1))) {
                streak = (last.getStreakDays() == null ? 0 : last.getStreakDays()) + 1;
            }
        }
        Checkin checkin = new Checkin();
        checkin.setGoalId(goalId);
        checkin.setUserId(userId);
        checkin.setCheckDate(Date.valueOf(LocalDate.now()));
        checkin.setStreakDays(streak);
        checkinDao.insert(checkin);
        return streak;
    }

    private Goal requireGoal(long goalId) throws BusinessException {
        Goal goal = goalDao.findById(goalId);
        if (goal == null) {
            throw new BusinessException("目标不存在");
        }
        return goal;
    }

    private Date parseDate(String value, String label) throws BusinessException {
        String text = BeanValidator.require(value, label);
        try {
            return Date.valueOf(new SimpleDateFormat("yyyy-MM-dd").format(new SimpleDateFormat("yyyy-MM-dd").parse(text)));
        } catch (ParseException e) {
            throw new BusinessException(label + "格式不正确");
        }
    }
}
