package cn.yiqiba.service;

import cn.yiqiba.dao.CheckinDao;
import cn.yiqiba.dao.GoalDailyDao;
import cn.yiqiba.dao.GoalDao;
import cn.yiqiba.dao.GoalNudgeDao;
import cn.yiqiba.dao.UserLongGoalDao;
import cn.yiqiba.dao.impl.CheckinDaoImpl;
import cn.yiqiba.dao.impl.GoalDailyDaoImpl;
import cn.yiqiba.dao.impl.GoalDaoImpl;
import cn.yiqiba.dao.impl.GoalNudgeDaoImpl;
import cn.yiqiba.dao.impl.UserLongGoalDaoImpl;
import cn.yiqiba.entity.Checkin;
import cn.yiqiba.entity.Goal;
import cn.yiqiba.entity.User;
import cn.yiqiba.util.BeanValidator;
import cn.yiqiba.util.BusinessException;

import java.sql.Date;
import java.text.ParseException;
import java.text.SimpleDateFormat;
import java.time.LocalDate;
import java.util.ArrayList;
import java.util.Arrays;
import java.util.HashMap;
import java.util.HashSet;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Locale;
import java.util.Map;
import java.util.Set;

/** 共享目标业务：创建、加入、每日打卡与连续天数。 */
public class GoalService {

    private final GoalDao goalDao = new GoalDaoImpl();
    private final CheckinDao checkinDao = new CheckinDaoImpl();
    private final GoalDailyDao dailyDao = new GoalDailyDaoImpl();
    private final GoalNudgeDao nudgeDao = new GoalNudgeDaoImpl();

    /** 可发送的鼓励徽章。 */
    private static final Set<String> STICKERS = new HashSet<>(Arrays.asList("CHEER", "STEADY", "SPRINT"));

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
        // 目标自带一个「专注自习」房间，参与者在目标详情页可直接进房一起专注
        long roomId = ServiceFactory.room().create(creatorId, "FOCUS", goalTitle, desc,
                null, null, maxMembers, start + " 09:00", end + " 23:59");
        goalDao.updateRoomId(goalId, roomId);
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

    /** 个人自定义长期目标（未登录返回 null）。 */
    private final UserLongGoalDao longGoalDao = new UserLongGoalDaoImpl();

    public Map<String, Object> myLongGoal(long userId) {
        return userId <= 0 ? null : longGoalDao.findByUser(userId);
    }

    /** 保存个人长期目标：标题必填，内容与图片至少有一项。 */
    public void saveLongGoal(long userId, String title, String content, String imageUrl) throws BusinessException {
        String t = BeanValidator.length(title, "目标名称", 60);
        String c = content == null ? null : content.trim();
        if (c != null && c.length() > 500) {
            throw new BusinessException("目标文字不能超过 500 个字符");
        }
        if ((c == null || c.isEmpty()) && (imageUrl == null || imageUrl.isEmpty())) {
            throw new BusinessException("请填写文字或上传图片");
        }
        longGoalDao.save(userId, t, c, imageUrl);
    }

    /** 目标页轮播：每天按日期从热门目标里轮换一个。 */
    public Map<String, Object> dailyHotGoal(String keyword, long viewerId) {
        List<Map<String, Object>> all = goalDao.listPublic(keyword, viewerId);
        if (all == null || all.isEmpty()) { return null; }
        List<Map<String, Object>> hot = new ArrayList<>(all);
        hot.sort((a, b) -> {
            int ac = ((Number) a.get("member_count")).intValue();
            int bc = ((Number) b.get("member_count")).intValue();
            return Integer.compare(bc, ac);
        });
        int top = Math.min(5, hot.size());
        int index = Math.floorMod((int) LocalDate.now().toEpochDay(), top);
        return hot.get(index);
    }

    /** 目标页轮播：每天按日期轮换一条励志故事。 */
    public Map<String, Object> dailyStory() {
        int index = Math.floorMod((int) LocalDate.now().toEpochDay(), STORIES.length);
        String[] parts = STORIES[index].split("\\|", 2);
        Map<String, Object> story = new LinkedHashMap<>();
        story.put("title", parts[0]);
        story.put("content", parts[1]);
        return story;
    }

    private static final String[] STORIES = {
            "把大目标拆小|一位跑者想把\"每天跑10公里\"坚持一年，总是第三天就放弃。后来他改成\"穿上跑鞋出门\"，反而跑完了全程。真正难的不是距离，是开始。",
            "慢一点也没关系|竹子用了四年只长三厘米，第五年开始每天长三十厘米。你今天看不到进展，不代表根没有在土里蔓延。",
            "和别人一起走|一个人容易放弃，一群人容易坚持。找几个同路的人，把孤独的坚持变成热闹的陪伴。",
            "允许偶尔停顿|断了一天不代表全盘皆输。真正毁掉计划的不是中断，而是中断后的自我责备。今天继续就好。",
            "记录本身就是力量|每天写下一件小事，一个月后回头看，你会发现自己已经走了很远。进步常常藏在细节里。",
            "先完成再完美|不必等到准备万全才开始。先交出一个粗糙的版本，再慢慢打磨，远比停在原地等待强。",
            "专注当下这一步|不必一直盯着终点。把注意力放在今天能做完的那一件小事上，日子会自己把路铺开。"
    };

    /** 目标页待办面板：当前用户今天跨目标的待办。 */
    public List<Map<String, Object>> myTodos(long userId) {
        return userId <= 0 ? new ArrayList<>() : dailyDao.listMyTodos(userId, LocalDate.now().toString());
    }

    public List<Map<String, Object>> listMy(String keyword, long userId) {
        return userId <= 0 ? new ArrayList<>() : goalDao.listMy(keyword, userId);
    }

    public List<Map<String, Object>> listMy(long userId) {
        return listMy(null, userId);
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

    /** 某一天的闭环内容：打卡状态、待办清单与晚间总结（仅本人可见）。 */
    public Map<String, Object> dayDetail(long goalId, long userId, String date) throws BusinessException {
        requireGoal(goalId);
        String day = normalizeDay(date);
        String today = LocalDate.now().toString();
        Map<String, Object> data = new LinkedHashMap<>();
        data.put("date", day);
        data.put("today", today);
        data.put("editable", day.equals(today));
        boolean member = userId > 0 && goalDao.isMember(goalId, userId);
        data.put("checkedIn", member && checkinDao.existsOn(goalId, userId, day));
        data.put("todos", member ? dailyDao.listTodos(goalId, userId, day) : new ArrayList<>());
        String summary = member ? dailyDao.findSummary(goalId, userId, day) : null;
        data.put("summary", summary == null ? "" : summary);
        return data;
    }

    public void addTodo(long goalId, long userId, String date, String content) throws BusinessException {
        requireGoal(goalId);
        requireMember(goalId, userId);
        String day = requireToday(date);
        String text = content == null ? "" : content.trim();
        if (text.isEmpty()) {
            throw new BusinessException("待办内容不能为空");
        }
        if (text.length() > 100) {
            throw new BusinessException("待办最多 100 个字");
        }
        dailyDao.addTodo(goalId, userId, day, text);
    }

    public void toggleTodo(long goalId, long userId, String date, long todoId, boolean done) throws BusinessException {
        requireGoal(goalId);
        requireMember(goalId, userId);
        String day = requireToday(date);
        if (dailyDao.setTodoDone(todoId, userId, day, done) == 0) {
            throw new BusinessException("待办不存在或不属于你");
        }
    }

    public void saveSummary(long goalId, long userId, String date, String summary) throws BusinessException {
        requireGoal(goalId);
        requireMember(goalId, userId);
        String day = requireToday(date);
        String text = summary == null ? "" : summary.trim();
        if (text.length() > 1000) {
            throw new BusinessException("晚间总结最多 1000 个字");
        }
        dailyDao.saveSummary(goalId, userId, day, text.isEmpty() ? null : text);
    }

    /** 目标应援墙：最近的互相提醒与鼓励。 */
    public List<Map<String, Object>> recentNudges(long goalId, int limit) {
        return nudgeDao.recent(goalId, limit);
    }

    public boolean isNudgeMuted(long goalId, long userId) {
        return userId > 0 && goalDao.isNudgeMuted(goalId, userId);
    }

    public void setNudgeMuted(long goalId, long userId, boolean muted) throws BusinessException {
        requireGoal(goalId);
        requireMember(goalId, userId);
        goalDao.updateNudgeMuted(goalId, userId, muted);
    }

    /** 给目标里的队友发一条提醒/鼓励，并写入对方站内通知。 */
    public void sendNudge(long goalId, long fromId, long toId, String sticker, String content)
            throws BusinessException {
        requireGoal(goalId);
        requireMember(goalId, fromId);
        if (fromId == toId) {
            throw new BusinessException("不能给自己发提醒");
        }
        if (!goalDao.isMember(goalId, toId)) {
            throw new BusinessException("对方不在这个目标里");
        }
        String code = sticker == null ? "" : sticker.trim().toUpperCase(Locale.ROOT);
        if (!STICKERS.contains(code)) {
            throw new BusinessException("鼓励徽章不合法");
        }
        String text = content == null ? "" : content.trim();
        if (text.length() > 100) {
            throw new BusinessException("提醒最多 100 个字");
        }
        if (goalDao.isNudgeMuted(goalId, toId)) {
            throw new BusinessException("对方已关闭接收提醒");
        }
        if (nudgeDao.countToday(goalId, fromId, toId) >= 3) {
            throw new BusinessException("今天已经提醒 TA 3 次啦，明天再来");
        }
        nudgeDao.insert(goalId, fromId, toId, code, text.isEmpty() ? null : text);
        User from = ServiceFactory.user().findById(fromId);
        String fromName = from == null || from.getNickname() == null ? "一位同伴" : from.getNickname();
        String label = "CHEER".equals(code) ? "加油" : ("STEADY".equals(code) ? "稳住" : "冲刺");
        String notice = fromName + " 给你送了「" + label + "」" + (text.isEmpty() ? "" : "：" + text);
        if (notice.length() > 500) {
            notice = notice.substring(0, 500);
        }
        ServiceFactory.message().addNotice(toId, "NUDGE", notice, "/goal/detail?id=" + goalId);
    }

    /** 热力图：当月每天的点亮等级（0 未打卡，1-3 已打卡且待办完成数递增）。 */
    public Map<String, Object> heatmap(long goalId, long userId, LocalDate monthStart) {
        LocalDate first = monthStart.withDayOfMonth(1);
        LocalDate last = first.withDayOfMonth(first.lengthOfMonth());
        Set<String> checkedDays = new HashSet<>();
        Map<String, Integer> doneCounts = new HashMap<>();
        if (userId > 0) {
            for (Map<String, Object> row : dailyDao.checkinDates(goalId, userId, first.toString(), last.toString())) {
                checkedDays.add(String.valueOf(row.get("check_date")));
            }
            for (Map<String, Object> row : dailyDao.doneCounts(goalId, userId, first.toString(), last.toString())) {
                Object count = row.get("done_count");
                doneCounts.put(String.valueOf(row.get("todo_date")), count == null ? 0 : ((Number) count).intValue());
            }
        }
        List<Map<String, Object>> cells = new ArrayList<>();
        for (int day = 1; day <= last.getDayOfMonth(); day++) {
            String key = first.withDayOfMonth(day).toString();
            boolean checked = checkedDays.contains(key);
            Integer done = doneCounts.get(key);
            int doneCount = done == null ? 0 : done;
            int level = !checked ? 0 : (doneCount >= 3 ? 3 : (doneCount >= 1 ? 2 : 1));
            Map<String, Object> cell = new LinkedHashMap<>();
            cell.put("day", day);
            cell.put("date", key);
            cell.put("level", level);
            cells.add(cell);
        }
        Map<String, Object> data = new LinkedHashMap<>();
        data.put("label", first.getYear() + "年" + first.getMonthValue() + "月");
        data.put("prev", first.minusMonths(1).toString());
        data.put("next", first.plusMonths(1).toString());
        data.put("firstWeekday", first.getDayOfWeek().getValue());
        data.put("cells", cells);
        return data;
    }

    private void requireMember(long goalId, long userId) throws BusinessException {
        if (userId <= 0 || !goalDao.isMember(goalId, userId)) {
            throw new BusinessException("请先加入目标");
        }
    }

    private String requireToday(String date) throws BusinessException {
        String day = normalizeDay(date);
        if (!day.equals(LocalDate.now().toString())) {
            throw new BusinessException("只能记录今天的内容，过去的记录仅供回看");
        }
        return day;
    }

    private String normalizeDay(String date) throws BusinessException {
        if (date == null || date.trim().isEmpty()) {
            throw new BusinessException("日期不能为空");
        }
        try {
            return LocalDate.parse(date.trim()).toString();
        } catch (Exception e) {
            throw new BusinessException("日期格式不正确");
        }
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
