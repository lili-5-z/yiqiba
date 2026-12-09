-- ============================================================
-- 「一起吧」演示数据（在 schema.sql 之后执行）
-- 所有账号初始密码：123456
-- ============================================================
USE yiqiba;

INSERT IGNORE INTO `user` (user_id, username, password, student_no, nickname, role, verify_status, create_time) VALUES
(1, 'admin',    '$2a$10$OCdeEA8OCMYaEHW7gO0naOLOpqVqTfrPLAgYtWrLYuHZl2XxKgr9C', NULL,       '平台管理员', 'ADMIN',   'APPROVED', DATE_SUB(NOW(), INTERVAL 60 DAY)),
(2, 'auditor',  '$2a$10$OCdeEA8OCMYaEHW7gO0naOLOpqVqTfrPLAgYtWrLYuHZl2XxKgr9C', NULL,       '审核员小柯', 'AUDITOR', 'APPROVED', DATE_SUB(NOW(), INTERVAL 60 DAY)),
(3, 'xiaochen', '$2a$10$OCdeEA8OCMYaEHW7gO0naOLOpqVqTfrPLAgYtWrLYuHZl2XxKgr9C', '20240001', '小陈同学',   'USER',    'APPROVED', DATE_SUB(NOW(), INTERVAL 40 DAY)),
(4, 'xiaoyu',   '$2a$10$OCdeEA8OCMYaEHW7gO0naOLOpqVqTfrPLAgYtWrLYuHZl2XxKgr9C', '20240002', '小雨',       'USER',    'APPROVED', DATE_SUB(NOW(), INTERVAL 35 DAY)),
(5, 'xiaolin',  '$2a$10$OCdeEA8OCMYaEHW7gO0naOLOpqVqTfrPLAgYtWrLYuHZl2XxKgr9C', '20240003', '林一',       'USER',    'APPROVED', DATE_SUB(NOW(), INTERVAL 30 DAY)),
(6, 'newbie',   '$2a$10$OCdeEA8OCMYaEHW7gO0naOLOpqVqTfrPLAgYtWrLYuHZl2XxKgr9C', '20240004', '新同学',     'USER',    'PENDING',  DATE_SUB(NOW(), INTERVAL 2 DAY));

INSERT IGNORE INTO verify_record (user_id, real_name, student_no, status, reject_reason, create_time, audit_time) VALUES
(3, '陈知远', '20240001', 'APPROVED', NULL, DATE_SUB(NOW(), INTERVAL 39 DAY), DATE_SUB(NOW(), INTERVAL 38 DAY)),
(4, '余小雨', '20240002', 'APPROVED', NULL, DATE_SUB(NOW(), INTERVAL 34 DAY), DATE_SUB(NOW(), INTERVAL 33 DAY)),
(5, '林一',   '20240003', 'APPROVED', NULL, DATE_SUB(NOW(), INTERVAL 29 DAY), DATE_SUB(NOW(), INTERVAL 28 DAY));

INSERT IGNORE INTO room (room_id, owner_id, room_type, title, description, content_ref, content_title, max_members, status, progress_sec, playing, start_time, end_time, create_time) VALUES
(1, 3, 'FOCUS', '考研英语 · 安静禁聊自习室', '全程禁聊，25 分钟一轮番茄钟，一起把今天的阅读做完。', NULL, NULL, 30, 'IN_PROGRESS', 0, 0, DATE_SUB(NOW(), INTERVAL 1 DAY), DATE_ADD(NOW(), INTERVAL 30 DAY), DATE_SUB(NOW(), INTERVAL 2 DAY)),
(2, 4, 'FOCUS', '四六级冲刺 · 轻交流自习室', '可以互相问问题，休息时聊两句，正计时自由专注。', NULL, NULL, 20, 'IN_PROGRESS', 0, 0, DATE_SUB(NOW(), INTERVAL 2 DAY), DATE_ADD(NOW(), INTERVAL 20 DAY), DATE_SUB(NOW(), INTERVAL 3 DAY)),
(3, 3, 'MUSIC', '深夜 Lo-Fi 共听房', '睡前一小时，一起听歌、写点东西，不聊天也很好。', 'netease:1824045032', 'Lo-Fi 深夜书房', 15, 'IN_PROGRESS', 185, 1, DATE_SUB(NOW(), INTERVAL 1 DAY), DATE_ADD(NOW(), INTERVAL 15 DAY), DATE_SUB(NOW(), INTERVAL 1 DAY)),
(4, 4, 'VIDEO', '周五电影夜 · 海上钢琴师', '每周五 20:00 一起看一部电影，房主控制进度。', 'https://www.bilibili.com/video/BV1GJ411x7h7', '海上钢琴师', 10, 'IN_PROGRESS', 0, 0, DATE_SUB(NOW(), INTERVAL 1 DAY), DATE_ADD(NOW(), INTERVAL 25 DAY), DATE_SUB(NOW(), INTERVAL 2 DAY)),
(5, 5, 'READ', '《人类简史》共读计划', '每天 20 页，周日晚上一起聊聊这周读到的部分。', 'BOOK-1001', '人类简史', 12, 'IN_PROGRESS', 120, 0, DATE_SUB(NOW(), INTERVAL 3 DAY), DATE_ADD(NOW(), INTERVAL 30 DAY), DATE_SUB(NOW(), INTERVAL 4 DAY)),
(6, 5, 'FOCUS', '晨间英语角（待审核）', '早上 7:00-8:00 一起读英语，审核通过后展示。', NULL, NULL, 10, 'PENDING', 0, 0, DATE_ADD(NOW(), INTERVAL 1 DAY), DATE_ADD(NOW(), INTERVAL 20 DAY), DATE_SUB(NOW(), INTERVAL 1 HOUR));

INSERT IGNORE INTO room_member (room_id, user_id, join_time) VALUES
(1, 3, DATE_SUB(NOW(), INTERVAL 1 DAY)), (1, 4, DATE_SUB(NOW(), INTERVAL 20 HOUR)), (1, 5, DATE_SUB(NOW(), INTERVAL 10 HOUR)),
(2, 4, DATE_SUB(NOW(), INTERVAL 2 DAY)), (2, 5, DATE_SUB(NOW(), INTERVAL 1 DAY)),
(3, 3, DATE_SUB(NOW(), INTERVAL 1 DAY)), (3, 4, DATE_SUB(NOW(), INTERVAL 20 HOUR)),
(4, 4, DATE_SUB(NOW(), INTERVAL 1 DAY)),
(5, 5, DATE_SUB(NOW(), INTERVAL 3 DAY)), (5, 3, DATE_SUB(NOW(), INTERVAL 2 DAY));

INSERT IGNORE INTO focus_record (user_id, room_id, start_time, end_time, duration) VALUES
(3, 1, DATE_SUB(NOW(), INTERVAL 2 DAY), DATE_ADD(DATE_SUB(NOW(), INTERVAL 2 DAY), INTERVAL 25 MINUTE), 25),
(3, 1, DATE_ADD(DATE_SUB(NOW(), INTERVAL 2 DAY), INTERVAL 30 MINUTE), DATE_ADD(DATE_SUB(NOW(), INTERVAL 2 DAY), INTERVAL 55 MINUTE), 25),
(3, 1, DATE_SUB(NOW(), INTERVAL 1 DAY), DATE_ADD(DATE_SUB(NOW(), INTERVAL 1 DAY), INTERVAL 25 MINUTE), 25),
(4, 1, DATE_SUB(NOW(), INTERVAL 1 DAY), DATE_ADD(DATE_SUB(NOW(), INTERVAL 1 DAY), INTERVAL 45 MINUTE), 45),
(4, 2, DATE_SUB(NOW(), INTERVAL 3 HOUR), DATE_SUB(NOW(), INTERVAL 2 HOUR), 60),
(5, 2, DATE_SUB(NOW(), INTERVAL 5 HOUR), DATE_SUB(NOW(), INTERVAL 4 HOUR), 60);

INSERT IGNORE INTO goal (goal_id, creator_id, title, description, max_members, start_date, end_date, status, create_time) VALUES
(1, 3, '30 天早起挑战', '每天 6:30 前起床，拍照或写一句当天要完成的事。', 20, DATE_SUB(CURDATE(), INTERVAL 6 DAY), DATE_ADD(CURDATE(), INTERVAL 24 DAY), 'IN_PROGRESS', DATE_SUB(NOW(), INTERVAL 7 DAY)),
(2, 4, '每日背单词 100 个', '不追求速度，只求每天都来。断签一次，连续天数清零。', 30, DATE_SUB(CURDATE(), INTERVAL 10 DAY), DATE_ADD(CURDATE(), INTERVAL 20 DAY), 'IN_PROGRESS', DATE_SUB(NOW(), INTERVAL 11 DAY)),
(3, 5, '一起运动 30 分钟', '跳绳、跑步、居家拉伸都算，动起来就赢了。', 15, DATE_SUB(CURDATE(), INTERVAL 3 DAY), DATE_ADD(CURDATE(), INTERVAL 27 DAY), 'IN_PROGRESS', DATE_SUB(NOW(), INTERVAL 4 DAY)),
(4, 3, '百日共读 · 小班', '3 人小班共读，互相监督，每周日复盘。', 3, DATE_SUB(CURDATE(), INTERVAL 20 DAY), DATE_ADD(CURDATE(), INTERVAL 80 DAY), 'FULL', DATE_SUB(NOW(), INTERVAL 21 DAY));

INSERT IGNORE INTO goal_member (goal_id, user_id, join_time) VALUES
(1, 3, DATE_SUB(NOW(), INTERVAL 6 DAY)), (1, 4, DATE_SUB(NOW(), INTERVAL 5 DAY)), (1, 5, DATE_SUB(NOW(), INTERVAL 4 DAY)),
(2, 4, DATE_SUB(NOW(), INTERVAL 10 DAY)), (2, 3, DATE_SUB(NOW(), INTERVAL 8 DAY)),
(3, 5, DATE_SUB(NOW(), INTERVAL 3 DAY)), (3, 3, DATE_SUB(NOW(), INTERVAL 2 DAY)), (3, 4, DATE_SUB(NOW(), INTERVAL 1 DAY)),
(4, 3, DATE_SUB(NOW(), INTERVAL 20 DAY)), (4, 4, DATE_SUB(NOW(), INTERVAL 19 DAY)), (4, 5, DATE_SUB(NOW(), INTERVAL 18 DAY));

INSERT IGNORE INTO checkin (goal_id, user_id, check_date, streak_days, create_time) VALUES
(1, 3, DATE_SUB(CURDATE(), INTERVAL 5 DAY), 1, DATE_SUB(NOW(), INTERVAL 5 DAY)),
(1, 3, DATE_SUB(CURDATE(), INTERVAL 4 DAY), 2, DATE_SUB(NOW(), INTERVAL 4 DAY)),
(1, 3, DATE_SUB(CURDATE(), INTERVAL 3 DAY), 3, DATE_SUB(NOW(), INTERVAL 3 DAY)),
(1, 3, DATE_SUB(CURDATE(), INTERVAL 2 DAY), 4, DATE_SUB(NOW(), INTERVAL 2 DAY)),
(1, 5, DATE_SUB(CURDATE(), INTERVAL 1 DAY), 1, DATE_SUB(NOW(), INTERVAL 1 DAY)),
(1, 4, DATE_SUB(CURDATE(), INTERVAL 2 DAY), 1, DATE_SUB(NOW(), INTERVAL 2 DAY)),
(1, 4, DATE_SUB(CURDATE(), INTERVAL 1 DAY), 2, DATE_SUB(NOW(), INTERVAL 1 DAY)),
(2, 4, DATE_SUB(CURDATE(), INTERVAL 3 DAY), 1, DATE_SUB(NOW(), INTERVAL 3 DAY)),
(2, 4, DATE_SUB(CURDATE(), INTERVAL 2 DAY), 2, DATE_SUB(NOW(), INTERVAL 2 DAY)),
(2, 4, DATE_SUB(CURDATE(), INTERVAL 1 DAY), 3, DATE_SUB(NOW(), INTERVAL 1 DAY)),
(2, 3, DATE_SUB(CURDATE(), INTERVAL 1 DAY), 1, DATE_SUB(NOW(), INTERVAL 1 DAY)),
(3, 5, DATE_SUB(CURDATE(), INTERVAL 1 DAY), 1, DATE_SUB(NOW(), INTERVAL 1 DAY));

INSERT IGNORE INTO post (post_id, user_id, room_id, title, category, tags, content, media_url, media_type, status, reject_reason, create_time, audit_time) VALUES
(1, 3, 1, '上岸第 21 天：把焦虑拆成 25 分钟', '成长记录', '考研英语自习室',
 '今天在自习室坐了 6 个番茄钟。以前总觉得“今天必须学完一章”才有资格休息，结果一想到这个量就先刷半小时手机。\n\n后来改成：只看 25 分钟，时间到了就站起来接杯水。一天下来反而看了两章。\n\n把大目标拆小，真的比逼自己有用。明天继续。',
 NULL, NULL, 'APPROVED', NULL, DATE_SUB(NOW(), INTERVAL 3 DAY), DATE_SUB(NOW(), INTERVAL 2 DAY)),
(2, 4, 3, '异地一起听歌，是我们的小小仪式', '生活随想', '深夜 Lo-Fi 共听房',
 '和男朋友异地第 8 个月。我们约好每晚 22:30 进同一个音乐房，谁先到谁选歌。\n\n其实歌单来来回回就那几十首，但看到进度条同步往前走，就像坐在同一张沙发上。\n\n谢谢「一起吧」，让我们有一件可以一起做的小事。',
 NULL, NULL, 'APPROVED', NULL, DATE_SUB(NOW(), INTERVAL 2 DAY), DATE_SUB(NOW(), INTERVAL 1 DAY)),
(3, 5, 5, '30 天早起后，我的一天变长了', '成长记录', '《人类简史》共读计划',
 '连续早起 30 天，最大的变化不是多做了多少事，而是不再一睁眼就慌。\n\n7 点前读完 20 页书，出门时天刚亮，感觉自己已经赢了一小局。\n\n下一个目标：把运动也变成习惯。',
 NULL, NULL, 'APPROVED', NULL, DATE_SUB(NOW(), INTERVAL 1 DAY), DATE_SUB(NOW(), INTERVAL 12 HOUR)),
(4, 4, 2, '复盘｜第一次连续专注 4 小时', '成长记录', NULL,
 '今天在轻交流自习室待了一整个下午，中间只休息了两次。\n\n我发现真正让我分心的不是手机，而是“不知道该先做什么”。把任务写下来之后，专注变得容易多了。\n\n（这条动态等待审核中）',
 NULL, NULL, 'PENDING', NULL, DATE_SUB(NOW(), INTERVAL 2 HOUR), NULL),
(5, 3, 1, '被驳回的示例动态', '成长记录', NULL,
 '这条内容用于演示审核驳回与理由展示。',
 NULL, NULL, 'REJECTED', '内容过于简单，请补充真实的成长记录后再提交。', DATE_SUB(NOW(), INTERVAL 4 DAY), DATE_SUB(NOW(), INTERVAL 3 DAY));

INSERT IGNORE INTO report (reporter_id, target_type, target_id, reason, status, create_time) VALUES
(4, 'POST', 4, '内容里含有疑似广告的表述，建议核实。', 'PENDING', DATE_SUB(NOW(), INTERVAL 1 HOUR));

-- 敏感词库（分级）
INSERT IGNORE INTO sensitive_word (word, level, category) VALUES
('赌博',     'HIGH',   '违法违规'),
('毒品交易', 'HIGH',   '违法违规'),
('色情直播', 'HIGH',   '违法违规'),
('枪支出售', 'HIGH',   '违法违规'),
('傻逼',     'MEDIUM', '人身攻击'),
('滚出去',   'MEDIUM', '人身攻击'),
('死全家',   'MEDIUM', '人身攻击'),
('废物',     'MEDIUM', '人身攻击'),
('垃圾东西', 'MEDIUM', '人身攻击'),
('加微信',   'MEDIUM', '引流广告'),
('私聊我',   'MEDIUM', '引流广告'),
('扫码进群', 'MEDIUM', '引流广告'),
('代购',     'LOW',    '广告营销'),
('兼职',     'LOW',    '广告营销'),
('刷单',     'LOW',    '广告营销'),
('返利',     'LOW',    '广告营销'),
('微商',     'LOW',    '广告营销'),
('引流',     'LOW',    '广告营销'),
('广告位',   'LOW',    '广告营销'),
('互粉',     'LOW',    '广告营销');
