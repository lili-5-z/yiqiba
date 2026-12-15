-- ============================================================
-- 「一起吧」真实感演示数据补充脚本
-- 说明：
--   1. 新增 5 个演示账号（初始密码均为 123456）；
--   2. 由这 5 个账号产出房间、动态、目标、空间等内容，
--      主要数据表每类约 10 条；
--   3. 请在 schema.sql 与各 migrate_*.sql 执行完成后再执行本脚本；
--   4. 本脚本只执行一次，重复执行会产生重复内容。
-- ============================================================
USE yiqiba;

START TRANSACTION;

-- ------------------------------------------------------------
-- 1. 五个演示账号
-- ------------------------------------------------------------
INSERT INTO `user` (username, password, email, nickname, avatar, role, status, last_login, create_time)
VALUES ('suwanqing', '$2a$10$OCdeEA8OCMYaEHW7gO0naOLOpqVqTfrPLAgYtWrLYuHZl2XxKgr9C', 'suwanqing@yiqiba.local', '苏晚晴',
        '/static/uploads/space/0098066c42264510a399b1a4ddfff9af.jpg', 'USER', 'ENABLED', DATE_SUB(NOW(), INTERVAL 40 MINUTE), DATE_SUB(NOW(), INTERVAL 45 DAY))
ON DUPLICATE KEY UPDATE user_id = LAST_INSERT_ID(user_id);
SET @u1 = LAST_INSERT_ID();

INSERT INTO `user` (username, password, email, nickname, avatar, role, status, last_login, create_time)
VALUES ('gubei', '$2a$10$OCdeEA8OCMYaEHW7gO0naOLOpqVqTfrPLAgYtWrLYuHZl2XxKgr9C', 'gubei@yiqiba.local', '顾北',
        '/static/uploads/space/01f994d3897b4b2d9442bd88dace052e.jpg', 'USER', 'ENABLED', DATE_SUB(NOW(), INTERVAL 2 HOUR), DATE_SUB(NOW(), INTERVAL 38 DAY))
ON DUPLICATE KEY UPDATE user_id = LAST_INSERT_ID(user_id);
SET @u2 = LAST_INSERT_ID();

INSERT INTO `user` (username, password, email, nickname, avatar, role, status, last_login, create_time)
VALUES ('linzhixia', '$2a$10$OCdeEA8OCMYaEHW7gO0naOLOpqVqTfrPLAgYtWrLYuHZl2XxKgr9C', 'linzhixia@yiqiba.local', '林知夏',
        '/static/uploads/space/092ebbf0cc534b4a8a67f208382744e6.jpg', 'USER', 'ENABLED', DATE_SUB(NOW(), INTERVAL 5 HOUR), DATE_SUB(NOW(), INTERVAL 30 DAY))
ON DUPLICATE KEY UPDATE user_id = LAST_INSERT_ID(user_id);
SET @u3 = LAST_INSERT_ID();

INSERT INTO `user` (username, password, email, nickname, avatar, role, status, last_login, create_time)
VALUES ('zhouyuan', '$2a$10$OCdeEA8OCMYaEHW7gO0naOLOpqVqTfrPLAgYtWrLYuHZl2XxKgr9C', 'zhouyuan@yiqiba.local', '周予安',
        '/static/uploads/space/0d433ca948524a9d8870daa9d6ed6251.jpg', 'USER', 'ENABLED', DATE_SUB(NOW(), INTERVAL 1 DAY), DATE_SUB(NOW(), INTERVAL 25 DAY))
ON DUPLICATE KEY UPDATE user_id = LAST_INSERT_ID(user_id);
SET @u4 = LAST_INSERT_ID();

INSERT INTO `user` (username, password, email, nickname, avatar, role, status, last_login, create_time)
VALUES ('heyian', '$2a$10$OCdeEA8OCMYaEHW7gO0naOLOpqVqTfrPLAgYtWrLYuHZl2XxKgr9C', 'heyian@yiqiba.local', '何以安',
        '/static/uploads/space/1aca76723b5b443a99703a7fb82206dd.jpg', 'USER', 'ENABLED', DATE_SUB(NOW(), INTERVAL 9 HOUR), DATE_SUB(NOW(), INTERVAL 18 DAY))
ON DUPLICATE KEY UPDATE user_id = LAST_INSERT_ID(user_id);
SET @u5 = LAST_INSERT_ID();

-- ------------------------------------------------------------
-- 2. 自习室 / 共读 / 听歌 / 观影 / 语音房，共 10 间
-- ------------------------------------------------------------
INSERT INTO room (owner_id, controller_id, room_type, title, description, content_ref, content_title, read_sync, read_book_id, read_anchor_type, read_anchor, max_members, status, progress_sec, playing, start_time, end_time, create_time)
VALUES (@u1, NULL, 'FOCUS', '考研英语 · 5:30 晨读自习室', '每天早上 5:30-7:00，全程安静禁聊，25 分钟一轮番茄钟。要一起上岸的人，进来就坐下。', NULL, NULL, 0, NULL, 'PAGE', 0, 30, 'IN_PROGRESS', 0, 0, DATE_SUB(NOW(), INTERVAL 3 DAY), DATE_ADD(NOW(), INTERVAL 27 DAY), DATE_SUB(NOW(), INTERVAL 4 DAY));
SET @r1 = LAST_INSERT_ID();

INSERT INTO room (owner_id, controller_id, room_type, title, description, content_ref, content_title, read_sync, read_book_id, read_anchor_type, read_anchor, max_members, status, progress_sec, playing, start_time, end_time, create_time)
VALUES (@u1, NULL, 'READ', '《被讨厌的勇气》共读 · 每晚半小时', '每天读一章，周末晚上一起聊聊书里戳到自己的那句话。', NULL, '被讨厌的勇气', 1, NULL, 'PAGE', 0, 20, 'IN_PROGRESS', 0, 0, DATE_SUB(NOW(), INTERVAL 5 DAY), DATE_ADD(NOW(), INTERVAL 25 DAY), DATE_SUB(NOW(), INTERVAL 6 DAY));
SET @r2 = LAST_INSERT_ID();

INSERT INTO room (owner_id, controller_id, room_type, title, description, content_ref, content_title, read_sync, read_book_id, read_anchor_type, read_anchor, max_members, status, progress_sec, playing, start_time, end_time, create_time)
VALUES (@u2, NULL, 'FOCUS', '软件设计师 · 晚间刷题自习室', '19:30-23:00，安静刷题，遇到问题先记下来，休息时一起讨论。', NULL, NULL, 0, NULL, 'PAGE', 0, 25, 'IN_PROGRESS', 0, 0, DATE_SUB(NOW(), INTERVAL 6 DAY), DATE_ADD(NOW(), INTERVAL 24 DAY), DATE_SUB(NOW(), INTERVAL 7 DAY));
SET @r3 = LAST_INSERT_ID();

INSERT INTO room (owner_id, controller_id, room_type, title, description, content_ref, content_title, read_sync, read_book_id, read_anchor_type, read_anchor, max_members, status, progress_sec, playing, start_time, end_time, create_time)
VALUES (@u2, NULL, 'MUSIC', '下班后的 Lo-Fi 回血时间', '21:00 准时开始，一边听歌一边收拾房间或写日记，不强制聊天。', 'https://music.163.com/#/song?id=186016', '晴天', 0, NULL, 'PAGE', 0, 15, 'IN_PROGRESS', 126, 1, DATE_SUB(NOW(), INTERVAL 2 DAY), DATE_ADD(NOW(), INTERVAL 18 DAY), DATE_SUB(NOW(), INTERVAL 3 DAY));
SET @r4 = LAST_INSERT_ID();

INSERT INTO room (owner_id, controller_id, room_type, title, description, content_ref, content_title, read_sync, read_book_id, read_anchor_type, read_anchor, max_members, status, progress_sec, playing, start_time, end_time, create_time)
VALUES (@u3, NULL, 'FOCUS', '四六级听力精听 · 每日 40 分钟', '每天 20:00-20:40 精听一套真题，结束后在聊天区报一下今天的正确率。', NULL, NULL, 0, NULL, 'PAGE', 0, 25, 'IN_PROGRESS', 0, 0, DATE_SUB(NOW(), INTERVAL 2 DAY), DATE_ADD(NOW(), INTERVAL 19 DAY), DATE_SUB(NOW(), INTERVAL 3 DAY));
SET @r5 = LAST_INSERT_ID();

INSERT INTO room (owner_id, controller_id, room_type, title, description, content_ref, content_title, read_sync, read_book_id, read_anchor_type, read_anchor, max_members, status, progress_sec, playing, start_time, end_time, create_time)
VALUES (@u3, NULL, 'READ', '《百年孤独》共读 · 每天 20 页', '不赶进度，读完在评论区留一句今天的感受就好。', NULL, '百年孤独', 0, NULL, 'PAGE', 0, 20, 'IN_PROGRESS', 0, 0, DATE_SUB(NOW(), INTERVAL 8 DAY), DATE_ADD(NOW(), INTERVAL 22 DAY), DATE_SUB(NOW(), INTERVAL 9 DAY));
SET @r6 = LAST_INSERT_ID();

INSERT INTO room (owner_id, controller_id, room_type, title, description, content_ref, content_title, read_sync, read_book_id, read_anchor_type, read_anchor, max_members, status, progress_sec, playing, start_time, end_time, create_time)
VALUES (@u4, NULL, 'MUSIC', '睡前一小时 · 一起听歌不说话', '22:30 开始，歌单以华语民谣和 Lo-Fi 为主，进来就把手机放下吧。', 'https://music.163.com/#/song?id=1330348068', '起风了', 0, NULL, 'PAGE', 0, 20, 'IN_PROGRESS', 88, 1, DATE_SUB(NOW(), INTERVAL 1 DAY), DATE_ADD(NOW(), INTERVAL 29 DAY), DATE_SUB(NOW(), INTERVAL 2 DAY));
SET @r7 = LAST_INSERT_ID();

INSERT INTO room (owner_id, controller_id, room_type, title, description, content_ref, content_title, read_sync, read_book_id, read_anchor_type, read_anchor, max_members, status, progress_sec, playing, start_time, end_time, create_time)
VALUES (@u4, NULL, 'VIDEO', '周末电影夜 ·《海上钢琴师》', '周六 20:00 一起看，房主控进度，看完留十分钟聊聊。', 'https://www.bilibili.com/video/BV1GJ411x7h7', '海上钢琴师', 0, NULL, 'PAGE', 0, 12, 'APPROVED', 0, 0, DATE_ADD(NOW(), INTERVAL 2 DAY), DATE_ADD(NOW(), INTERVAL 30 DAY), DATE_SUB(NOW(), INTERVAL 1 DAY));
SET @r8 = LAST_INSERT_ID();

INSERT INTO room (owner_id, controller_id, room_type, title, description, content_ref, content_title, read_sync, read_book_id, read_anchor_type, read_anchor, max_members, status, progress_sec, playing, start_time, end_time, create_time)
VALUES (@u5, NULL, 'FOCUS', '早起写作 60 分钟 · 静音自习', '6:30-7:30，写论文、写日记、写代码都行，只要能安静坐满一小时。', NULL, NULL, 0, NULL, 'PAGE', 0, 20, 'IN_PROGRESS', 0, 0, DATE_SUB(NOW(), INTERVAL 12 DAY), DATE_ADD(NOW(), INTERVAL 48 DAY), DATE_SUB(NOW(), INTERVAL 13 DAY));
SET @r9 = LAST_INSERT_ID();

INSERT INTO room (owner_id, controller_id, room_type, title, description, content_ref, content_title, read_sync, read_book_id, read_anchor_type, read_anchor, max_members, status, progress_sec, playing, start_time, end_time, create_time)
VALUES (@u5, NULL, 'VOICE', '工作党深夜吐槽局 · 一起说说话', '22:00 后开放，聊聊今天遇到的糟心事，不评判、不劝、不打断。', NULL, NULL, 0, NULL, 'PAGE', 0, 12, 'APPROVED', 0, 0, DATE_SUB(NOW(), INTERVAL 1 DAY), DATE_ADD(NOW(), INTERVAL 30 DAY), DATE_SUB(NOW(), INTERVAL 2 DAY));
SET @r10 = LAST_INSERT_ID();

-- ------------------------------------------------------------
-- 3. 房间成员
-- ------------------------------------------------------------
INSERT INTO room_member (room_id, user_id, join_time) VALUES
(@r1, @u1, DATE_SUB(NOW(), INTERVAL 4 DAY)),
(@r1, @u3, DATE_SUB(NOW(), INTERVAL 3 DAY)),
(@r1, @u5, DATE_SUB(NOW(), INTERVAL 2 DAY)),
(@r2, @u1, DATE_SUB(NOW(), INTERVAL 6 DAY)),
(@r2, @u4, DATE_SUB(NOW(), INTERVAL 4 DAY)),
(@r3, @u2, DATE_SUB(NOW(), INTERVAL 7 DAY)),
(@r3, @u1, DATE_SUB(NOW(), INTERVAL 5 DAY)),
(@r3, @u5, DATE_SUB(NOW(), INTERVAL 3 DAY)),
(@r4, @u2, DATE_SUB(NOW(), INTERVAL 3 DAY)),
(@r4, @u4, DATE_SUB(NOW(), INTERVAL 2 DAY)),
(@r5, @u3, DATE_SUB(NOW(), INTERVAL 3 DAY)),
(@r5, @u1, DATE_SUB(NOW(), INTERVAL 2 DAY)),
(@r6, @u3, DATE_SUB(NOW(), INTERVAL 9 DAY)),
(@r6, @u4, DATE_SUB(NOW(), INTERVAL 6 DAY)),
(@r6, @u5, DATE_SUB(NOW(), INTERVAL 4 DAY)),
(@r7, @u4, DATE_SUB(NOW(), INTERVAL 2 DAY)),
(@r7, @u3, DATE_SUB(NOW(), INTERVAL 1 DAY)),
(@r8, @u4, DATE_SUB(NOW(), INTERVAL 1 DAY)),
(@r8, @u2, DATE_SUB(NOW(), INTERVAL 20 HOUR)),
(@r8, @u1, DATE_SUB(NOW(), INTERVAL 12 HOUR)),
(@r8, @u5, DATE_SUB(NOW(), INTERVAL 6 HOUR)),
(@r9, @u5, DATE_SUB(NOW(), INTERVAL 13 DAY)),
(@r9, @u2, DATE_SUB(NOW(), INTERVAL 8 DAY)),
(@r10, @u5, DATE_SUB(NOW(), INTERVAL 2 DAY)),
(@r10, @u3, DATE_SUB(NOW(), INTERVAL 1 DAY)),
(@r10, @u4, DATE_SUB(NOW(), INTERVAL 20 HOUR));

-- ------------------------------------------------------------
-- 4. 房间聊天（10 条）
-- ------------------------------------------------------------
INSERT INTO room_chat (room_id, user_id, type, content, create_time) VALUES
(@r1, @u3, 'TEXT', '早上好，今天先背 50 个单词，谁来监督我。', DATE_SUB(NOW(), INTERVAL 3 HOUR)),
(@r1, @u5, 'TEXT', '已就位，今天目标两篇阅读，错了也不许跑。', DATE_SUB(NOW(), INTERVAL 170 MINUTE)),
(@r1, @u1, 'TEXT', '开始了，25 分钟后见。', DATE_SUB(NOW(), INTERVAL 150 MINUTE)),
(@r3, @u1, 'TEXT', '这道时间复杂度题有人会吗？选项 B 和 C 我分不清。', DATE_SUB(NOW(), INTERVAL 5 HOUR)),
(@r3, @u2, 'TEXT', '先看最坏情况，是不是 O(n log n)，休息的时候我讲一下。', DATE_SUB(NOW(), INTERVAL 280 MINUTE)),
(@r5, @u3, 'TEXT', '听力第三篇错了 4 个，有点崩。', DATE_SUB(NOW(), INTERVAL 1 DAY)),
(@r5, @u1, 'TEXT', '正常，精听两天就会好，先把错题听懂再说。', DATE_SUB(NOW(), INTERVAL 23 HOUR)),
(@r7, @u4, 'TEXT', '这首歌前奏一响，整个人就松下来了。', DATE_SUB(NOW(), INTERVAL 2 HOUR)),
(@r7, @u3, 'TEXT', '今天加班到十点，只想安静听会儿。', DATE_SUB(NOW(), INTERVAL 100 MINUTE)),
(@r9, @u5, 'TEXT', '今天写得比昨天顺，一口气坐了 55 分钟。', DATE_SUB(NOW(), INTERVAL 4 HOUR));

-- ------------------------------------------------------------
-- 5. 听歌房队列与投票
-- ------------------------------------------------------------
INSERT INTO room_queue (room_id, media_url, title, sort, added_by, create_time) VALUES
(@r4, 'https://music.163.com/#/song?id=186016', '晴天', 1, @u2, DATE_SUB(NOW(), INTERVAL 3 DAY));
SET @q1 = LAST_INSERT_ID();
INSERT INTO room_queue (room_id, media_url, title, sort, added_by, create_time) VALUES
(@r4, 'https://music.163.com/#/song?id=1330348068', '起风了', 2, @u4, DATE_SUB(NOW(), INTERVAL 2 DAY));
SET @q2 = LAST_INSERT_ID();
INSERT INTO room_queue (room_id, media_url, title, sort, added_by, create_time) VALUES
(@r4, '/static/uploads/room/music/9/67c0c6cc5a534e30965f6028ada35167.mp3', '夜空中最亮的星', 3, @u2, DATE_SUB(NOW(), INTERVAL 2 DAY));
SET @q3 = LAST_INSERT_ID();
INSERT INTO room_queue (room_id, media_url, title, sort, added_by, create_time) VALUES
(@r4, 'https://music.163.com/#/playlist?id=2529491301', '深夜 Lo-Fi 歌单', 4, @u2, DATE_SUB(NOW(), INTERVAL 1 DAY));
SET @q4 = LAST_INSERT_ID();
INSERT INTO room_queue (room_id, media_url, title, sort, added_by, create_time) VALUES
(@r4, 'https://music.163.com/#/song?id=185809', '稻香', 5, @u4, DATE_SUB(NOW(), INTERVAL 1 DAY));
SET @q5 = LAST_INSERT_ID();
INSERT INTO room_queue (room_id, media_url, title, sort, added_by, create_time) VALUES
(@r7, 'https://music.163.com/#/song?id=1330348068', '起风了', 1, @u4, DATE_SUB(NOW(), INTERVAL 2 DAY));
SET @q6 = LAST_INSERT_ID();
INSERT INTO room_queue (room_id, media_url, title, sort, added_by, create_time) VALUES
(@r7, 'https://music.163.com/#/song?id=186016', '晴天', 2, @u3, DATE_SUB(NOW(), INTERVAL 1 DAY));
SET @q7 = LAST_INSERT_ID();
INSERT INTO room_queue (room_id, media_url, title, sort, added_by, create_time) VALUES
(@r7, '/static/uploads/room/music/9/67c0c6cc5a534e30965f6028ada35167.mp3', '夜空中最亮的星', 3, @u4, DATE_SUB(NOW(), INTERVAL 1 DAY));
SET @q8 = LAST_INSERT_ID();

INSERT INTO room_queue_vote (queue_id, user_id, create_time) VALUES
(@q1, @u4, DATE_SUB(NOW(), INTERVAL 2 DAY)),
(@q1, @u1, DATE_SUB(NOW(), INTERVAL 2 DAY)),
(@q2, @u2, DATE_SUB(NOW(), INTERVAL 1 DAY)),
(@q2, @u3, DATE_SUB(NOW(), INTERVAL 1 DAY)),
(@q3, @u4, DATE_SUB(NOW(), INTERVAL 1 DAY)),
(@q4, @u1, DATE_SUB(NOW(), INTERVAL 20 HOUR)),
(@q4, @u5, DATE_SUB(NOW(), INTERVAL 18 HOUR)),
(@q5, @u2, DATE_SUB(NOW(), INTERVAL 16 HOUR)),
(@q6, @u3, DATE_SUB(NOW(), INTERVAL 20 HOUR)),
(@q7, @u4, DATE_SUB(NOW(), INTERVAL 12 HOUR));

-- ------------------------------------------------------------
-- 6. 共读书架（10 本）与阅读进度
-- ------------------------------------------------------------
INSERT INTO room_book (room_id, title, author, file_url, file_type, tags, status, added_by, sort, create_time) VALUES
(@r2, '被讨厌的勇气', '岸见一郎 / 古贺史健', '/static/uploads/room/book/2/7750297a0cb84493a78201712f73a564.pdf', 'PDF', '心理学,自我成长', 'APPROVED', @u1, 1, DATE_SUB(NOW(), INTERVAL 6 DAY));
SET @b1 = LAST_INSERT_ID();
INSERT INTO room_book (room_id, title, author, file_url, file_type, tags, status, added_by, sort, create_time) VALUES
(@r2, '人类简史', '尤瓦尔·赫拉利', '/static/uploads/room/book/14/1bb1caa312854dfab715c9bdfb97f6f4.pdf', 'PDF', '历史,通识', 'APPROVED', @u1, 2, DATE_SUB(NOW(), INTERVAL 6 DAY));
SET @b2 = LAST_INSERT_ID();
INSERT INTO room_book (room_id, title, author, file_url, file_type, tags, status, added_by, sort, create_time) VALUES
(@r2, '小王子', '圣埃克苏佩里', '/static/uploads/room/book/14/56f205a9e7ff46b5a7be24503c785471.pdf', 'PDF', '文学,经典', 'APPROVED', @u4, 3, DATE_SUB(NOW(), INTERVAL 5 DAY));
SET @b3 = LAST_INSERT_ID();
INSERT INTO room_book (room_id, title, author, file_url, file_type, tags, status, added_by, sort, create_time) VALUES
(@r2, '蛤蟆先生去看心理医生', '罗伯特·戴博德', '/static/uploads/room/book/15/0e06309a51e4493fa86f4a621a1e8d49.pdf', 'PDF', '心理学,轻松读', 'APPROVED', @u1, 4, DATE_SUB(NOW(), INTERVAL 4 DAY));
SET @b4 = LAST_INSERT_ID();
INSERT INTO room_book (room_id, title, author, file_url, file_type, tags, status, added_by, sort, create_time) VALUES
(@r2, '非暴力沟通', '马歇尔·卢森堡', '/static/uploads/room/book/15/2b7500f31e8e4abfaa9f4741673bc0de.pdf', 'PDF', '沟通,心理学', 'APPROVED', @u1, 5, DATE_SUB(NOW(), INTERVAL 4 DAY));
SET @b5 = LAST_INSERT_ID();
INSERT INTO room_book (room_id, title, author, file_url, file_type, tags, status, added_by, sort, create_time) VALUES
(@r6, '百年孤独', '加西亚·马尔克斯', '/static/uploads/room/book/15/6d5f22a6c11f48cba35155f4ce789001.pdf', 'PDF', '文学,魔幻现实', 'APPROVED', @u3, 1, DATE_SUB(NOW(), INTERVAL 9 DAY));
SET @b6 = LAST_INSERT_ID();
INSERT INTO room_book (room_id, title, author, file_url, file_type, tags, status, added_by, sort, create_time) VALUES
(@r6, '活着', '余华', '/static/uploads/room/book/15/80d88239bb504a948d75b768d0d2d51f.pdf', 'PDF', '文学,当代', 'APPROVED', @u3, 2, DATE_SUB(NOW(), INTERVAL 8 DAY));
SET @b7 = LAST_INSERT_ID();
INSERT INTO room_book (room_id, title, author, file_url, file_type, tags, status, added_by, sort, create_time) VALUES
(@r6, '平凡的世界', '路遥', '/static/uploads/room/book/15/df906eaff8ae4ebeb4aaa82899cb6cc9.pdf', 'PDF', '文学,成长', 'APPROVED', @u5, 3, DATE_SUB(NOW(), INTERVAL 7 DAY));
SET @b8 = LAST_INSERT_ID();
INSERT INTO room_book (room_id, title, author, file_url, file_type, tags, status, added_by, sort, create_time) VALUES
(@r6, '置身事内', '兰小欢', '/static/uploads/room/book/14/1bb1caa312854dfab715c9bdfb97f6f4.pdf', 'PDF', '经济,通识', 'APPROVED', @u3, 4, DATE_SUB(NOW(), INTERVAL 6 DAY));
SET @b9 = LAST_INSERT_ID();
INSERT INTO room_book (room_id, title, author, file_url, file_type, tags, status, added_by, sort, create_time) VALUES
(@r6, '明朝那些事儿（第一部）', '当年明月', '/static/uploads/room/book/2/7750297a0cb84493a78201712f73a564.pdf', 'PDF', '历史,通俗', 'APPROVED', @u4, 5, DATE_SUB(NOW(), INTERVAL 5 DAY));
SET @b10 = LAST_INSERT_ID();

-- 共读房当前同步到第一本书
UPDATE room SET read_book_id = @b1, read_anchor = 18, read_anchor_type = 'PAGE' WHERE room_id = @r2;
UPDATE room SET read_book_id = @b6, read_anchor = 6, read_anchor_type = 'PAGE' WHERE room_id = @r6;

INSERT INTO room_read_progress (room_id, user_id, book_id, anchor_type, anchor_value, page_total, updated_at) VALUES
(@r2, @u1, @b1, 'PAGE', 18, 320, DATE_SUB(NOW(), INTERVAL 30 MINUTE)),
(@r2, @u1, @b2, 'PAGE', 42, 440, DATE_SUB(NOW(), INTERVAL 2 HOUR)),
(@r2, @u4, @b1, 'PAGE', 12, 320, DATE_SUB(NOW(), INTERVAL 1 DAY)),
(@r2, @u4, @b3, 'PAGE', 30, 208, DATE_SUB(NOW(), INTERVAL 2 DAY)),
(@r6, @u3, @b6, 'PAGE', 6, 360, DATE_SUB(NOW(), INTERVAL 40 MINUTE)),
(@r6, @u3, @b7, 'PAGE', 88, 191, DATE_SUB(NOW(), INTERVAL 3 HOUR)),
(@r6, @u5, @b6, 'PAGE', 3, 360, DATE_SUB(NOW(), INTERVAL 5 HOUR)),
(@r6, @u4, @b10, 'PAGE', 25, 288, DATE_SUB(NOW(), INTERVAL 2 DAY));

-- ------------------------------------------------------------
-- 7. 专注记录（10 条）
-- ------------------------------------------------------------
INSERT INTO focus_record (user_id, room_id, start_time, end_time, plan_minutes, duration) VALUES
(@u1, @r1, TIMESTAMP(DATE_SUB(CURDATE(), INTERVAL 1 DAY), '05:30:00'), TIMESTAMP(DATE_SUB(CURDATE(), INTERVAL 1 DAY), '05:55:00'), 25, 25),
(@u1, @r1, TIMESTAMP(DATE_SUB(CURDATE(), INTERVAL 1 DAY), '06:05:00'), TIMESTAMP(DATE_SUB(CURDATE(), INTERVAL 1 DAY), '06:30:00'), 25, 25),
(@u1, @r1, TIMESTAMP(CURDATE(), '05:30:00'), TIMESTAMP(CURDATE(), '05:55:00'), 25, 25),
(@u1, @r1, TIMESTAMP(CURDATE(), '06:05:00'), TIMESTAMP(CURDATE(), '06:30:00'), 25, 25),
(@u2, @r3, TIMESTAMP(DATE_SUB(CURDATE(), INTERVAL 1 DAY), '20:00:00'), TIMESTAMP(DATE_SUB(CURDATE(), INTERVAL 1 DAY), '20:45:00'), 45, 45),
(@u2, @r3, TIMESTAMP(CURDATE(), '19:40:00'), TIMESTAMP(CURDATE(), '20:40:00'), 60, 60),
(@u3, @r5, TIMESTAMP(DATE_SUB(CURDATE(), INTERVAL 1 DAY), '20:00:00'), TIMESTAMP(DATE_SUB(CURDATE(), INTERVAL 1 DAY), '20:25:00'), 25, 25),
(@u3, @r5, TIMESTAMP(CURDATE(), '20:00:00'), TIMESTAMP(CURDATE(), '20:25:00'), 25, 25),
(@u5, @r9, TIMESTAMP(DATE_SUB(CURDATE(), INTERVAL 1 DAY), '06:40:00'), TIMESTAMP(DATE_SUB(CURDATE(), INTERVAL 1 DAY), '07:40:00'), 60, 60),
(@u5, @r9, TIMESTAMP(CURDATE(), '06:35:00'), TIMESTAMP(CURDATE(), '07:35:00'), 60, 60);

-- ------------------------------------------------------------
-- 8. 共享目标（10 个）
-- ------------------------------------------------------------
INSERT INTO goal (creator_id, title, description, max_members, start_date, end_date, status, room_id, create_time) VALUES
(@u1, '7 天早起打卡 · 5:30 起床', '每天 5:30 前起床，起床后在目标里打卡，并写一句今天最重要的事。', 20, DATE_SUB(CURDATE(), INTERVAL 3 DAY), DATE_ADD(CURDATE(), INTERVAL 25 DAY), 'IN_PROGRESS', @r1, DATE_SUB(NOW(), INTERVAL 3 DAY));
SET @g1 = LAST_INSERT_ID();
INSERT INTO goal (creator_id, title, description, max_members, start_date, end_date, status, room_id, create_time) VALUES
(@u1, '读完《被讨厌的勇气》', '每晚读一章，读完写三句话的感受，周日晚上复盘。', 15, DATE_SUB(CURDATE(), INTERVAL 5 DAY), DATE_ADD(CURDATE(), INTERVAL 25 DAY), 'IN_PROGRESS', NULL, DATE_SUB(NOW(), INTERVAL 5 DAY));
SET @g2 = LAST_INSERT_ID();
INSERT INTO goal (creator_id, title, description, max_members, start_date, end_date, status, room_id, create_time) VALUES
(@u2, '软考中级 · 30 天刷题计划', '每天至少 20 道选择题，错题记进本子里，周末集中复盘。', 20, DATE_SUB(CURDATE(), INTERVAL 6 DAY), DATE_ADD(CURDATE(), INTERVAL 24 DAY), 'IN_PROGRESS', @r3, DATE_SUB(NOW(), INTERVAL 6 DAY));
SET @g3 = LAST_INSERT_ID();
INSERT INTO goal (creator_id, title, description, max_members, start_date, end_date, status, room_id, create_time) VALUES
(@u2, '每天写 500 字', '写什么都行，日记、随笔、工作复盘都可以，重点是每天都写。', 30, DATE_SUB(CURDATE(), INTERVAL 10 DAY), DATE_ADD(CURDATE(), INTERVAL 20 DAY), 'IN_PROGRESS', NULL, DATE_SUB(NOW(), INTERVAL 10 DAY));
SET @g4 = LAST_INSERT_ID();
INSERT INTO goal (creator_id, title, description, max_members, start_date, end_date, status, room_id, create_time) VALUES
(@u3, '四六级听力 21 天', '每天精听一套真题并记录正确率，不许跳天数。', 25, DATE_SUB(CURDATE(), INTERVAL 2 DAY), DATE_ADD(CURDATE(), INTERVAL 19 DAY), 'IN_PROGRESS', @r5, DATE_SUB(NOW(), INTERVAL 2 DAY));
SET @g5 = LAST_INSERT_ID();
INSERT INTO goal (creator_id, title, description, max_members, start_date, end_date, status, room_id, create_time) VALUES
(@u3, '每晚读书 30 分钟', '手机放远一点，读完在目标里留一句今天看到的句子。', 3, DATE_SUB(CURDATE(), INTERVAL 8 DAY), DATE_ADD(CURDATE(), INTERVAL 22 DAY), 'FULL', NULL, DATE_SUB(NOW(), INTERVAL 8 DAY));
SET @g6 = LAST_INSERT_ID();
INSERT INTO goal (creator_id, title, description, max_members, start_date, end_date, status, room_id, create_time) VALUES
(@u4, '睡前一小时放下手机', '22:30 之后不看短视频，听歌、拉伸、写日记都可以。', 15, DATE_SUB(CURDATE(), INTERVAL 1 DAY), DATE_ADD(CURDATE(), INTERVAL 29 DAY), 'IN_PROGRESS', NULL, DATE_SUB(NOW(), INTERVAL 1 DAY));
SET @g7 = LAST_INSERT_ID();
INSERT INTO goal (creator_id, title, description, max_members, start_date, end_date, status, room_id, create_time) VALUES
(@u4, '每周看一部电影', '周末挑一部电影认真看完，结束后写三句短评。', 10, DATE_SUB(CURDATE(), INTERVAL 7 DAY), DATE_ADD(CURDATE(), INTERVAL 23 DAY), 'IN_PROGRESS', NULL, DATE_SUB(NOW(), INTERVAL 7 DAY));
SET @g8 = LAST_INSERT_ID();
INSERT INTO goal (creator_id, title, description, max_members, start_date, end_date, status, room_id, create_time) VALUES
(@u5, '早起写作 60 天', '每天 6:30-7:30 写东西，小说、论文、周报都算。', 12, DATE_SUB(CURDATE(), INTERVAL 12 DAY), DATE_ADD(CURDATE(), INTERVAL 48 DAY), 'IN_PROGRESS', @r9, DATE_SUB(NOW(), INTERVAL 12 DAY));
SET @g9 = LAST_INSERT_ID();
INSERT INTO goal (creator_id, title, description, max_members, start_date, end_date, status, room_id, create_time) VALUES
(@u5, '每天走 8000 步', '通勤多走两站，午休绕楼一圈，晚上补齐。', 40, DATE_SUB(CURDATE(), INTERVAL 3 DAY), DATE_ADD(CURDATE(), INTERVAL 27 DAY), 'IN_PROGRESS', NULL, DATE_SUB(NOW(), INTERVAL 3 DAY));
SET @g10 = LAST_INSERT_ID();

-- ------------------------------------------------------------
-- 9. 目标成员
-- ------------------------------------------------------------
INSERT INTO goal_member (goal_id, user_id, join_time, nudge_muted) VALUES
(@g1, @u1, DATE_SUB(NOW(), INTERVAL 3 DAY), 0),
(@g1, @u3, DATE_SUB(NOW(), INTERVAL 3 DAY), 0),
(@g1, @u5, DATE_SUB(NOW(), INTERVAL 2 DAY), 0),
(@g2, @u1, DATE_SUB(NOW(), INTERVAL 5 DAY), 0),
(@g2, @u4, DATE_SUB(NOW(), INTERVAL 4 DAY), 0),
(@g3, @u2, DATE_SUB(NOW(), INTERVAL 6 DAY), 0),
(@g3, @u1, DATE_SUB(NOW(), INTERVAL 5 DAY), 0),
(@g3, @u5, DATE_SUB(NOW(), INTERVAL 3 DAY), 0),
(@g4, @u2, DATE_SUB(NOW(), INTERVAL 10 DAY), 0),
(@g4, @u3, DATE_SUB(NOW(), INTERVAL 8 DAY), 0),
(@g5, @u3, DATE_SUB(NOW(), INTERVAL 2 DAY), 0),
(@g5, @u1, DATE_SUB(NOW(), INTERVAL 1 DAY), 0),
(@g6, @u3, DATE_SUB(NOW(), INTERVAL 8 DAY), 0),
(@g6, @u4, DATE_SUB(NOW(), INTERVAL 6 DAY), 0),
(@g6, @u5, DATE_SUB(NOW(), INTERVAL 4 DAY), 0),
(@g7, @u4, DATE_SUB(NOW(), INTERVAL 1 DAY), 0),
(@g7, @u3, DATE_SUB(NOW(), INTERVAL 1 DAY), 0),
(@g8, @u4, DATE_SUB(NOW(), INTERVAL 7 DAY), 0),
(@g8, @u2, DATE_SUB(NOW(), INTERVAL 5 DAY), 1),
(@g9, @u5, DATE_SUB(NOW(), INTERVAL 12 DAY), 0),
(@g9, @u2, DATE_SUB(NOW(), INTERVAL 8 DAY), 0),
(@g9, @u1, DATE_SUB(NOW(), INTERVAL 6 DAY), 0),
(@g10, @u5, DATE_SUB(NOW(), INTERVAL 3 DAY), 0),
(@g10, @u3, DATE_SUB(NOW(), INTERVAL 2 DAY), 0);

-- ------------------------------------------------------------
-- 10. 打卡记录
-- ------------------------------------------------------------
INSERT INTO checkin (goal_id, user_id, check_date, streak_days, create_time) VALUES
(@g1, @u1, DATE_SUB(CURDATE(), INTERVAL 3 DAY), 3, DATE_SUB(NOW(), INTERVAL 3 DAY)),
(@g1, @u1, DATE_SUB(CURDATE(), INTERVAL 2 DAY), 4, DATE_SUB(NOW(), INTERVAL 2 DAY)),
(@g1, @u1, DATE_SUB(CURDATE(), INTERVAL 1 DAY), 5, DATE_SUB(NOW(), INTERVAL 1 DAY)),
(@g1, @u3, CURDATE(), 1, DATE_SUB(NOW(), INTERVAL 2 HOUR)),
(@g3, @u2, DATE_SUB(CURDATE(), INTERVAL 2 DAY), 7, DATE_SUB(NOW(), INTERVAL 2 DAY)),
(@g3, @u2, DATE_SUB(CURDATE(), INTERVAL 1 DAY), 8, DATE_SUB(NOW(), INTERVAL 1 DAY)),
(@g5, @u3, DATE_SUB(CURDATE(), INTERVAL 1 DAY), 4, DATE_SUB(NOW(), INTERVAL 1 DAY)),
(@g5, @u3, CURDATE(), 5, DATE_SUB(NOW(), INTERVAL 3 HOUR)),
(@g9, @u5, DATE_SUB(CURDATE(), INTERVAL 2 DAY), 11, DATE_SUB(NOW(), INTERVAL 2 DAY)),
(@g9, @u5, DATE_SUB(CURDATE(), INTERVAL 1 DAY), 12, DATE_SUB(NOW(), INTERVAL 1 DAY)),
(@g9, @u5, CURDATE(), 13, DATE_SUB(NOW(), INTERVAL 4 HOUR)),
(@g10, @u5, DATE_SUB(CURDATE(), INTERVAL 1 DAY), 2, DATE_SUB(NOW(), INTERVAL 1 DAY));

-- ------------------------------------------------------------
-- 11. 目标每日待办
-- ------------------------------------------------------------
INSERT INTO goal_todo (goal_id, user_id, todo_date, content, done, create_time) VALUES
(@g1, @u1, CURDATE(), '背 80 个考研单词', 1, DATE_SUB(NOW(), INTERVAL 6 HOUR)),
(@g1, @u1, CURDATE(), '完成两篇阅读并整理生词', 1, DATE_SUB(NOW(), INTERVAL 6 HOUR)),
(@g1, @u1, CURDATE(), '把昨天的 3 道错题重做一遍', 0, DATE_SUB(NOW(), INTERVAL 5 HOUR)),
(@g3, @u2, CURDATE(), '刷 20 道软件设计师选择题', 1, DATE_SUB(NOW(), INTERVAL 5 HOUR)),
(@g3, @u2, CURDATE(), '复盘今天的错题并标注知识点', 0, DATE_SUB(NOW(), INTERVAL 5 HOUR)),
(@g5, @u3, CURDATE(), '精听 2023 年 6 月第一套真题', 1, DATE_SUB(NOW(), INTERVAL 4 HOUR)),
(@g5, @u3, CURDATE(), '跟读 20 分钟，录音对比', 1, DATE_SUB(NOW(), INTERVAL 4 HOUR)),
(@g9, @u5, CURDATE(), '写 1200 字，推进第三章', 1, DATE_SUB(NOW(), INTERVAL 5 HOUR)),
(@g9, @u5, CURDATE(), '修改第三章开头', 1, DATE_SUB(NOW(), INTERVAL 4 HOUR)),
(@g9, @u5, CURDATE(), '傍晚散步 20 分钟', 0, DATE_SUB(NOW(), INTERVAL 3 HOUR));

-- ------------------------------------------------------------
-- 12. 目标晚间总结
-- ------------------------------------------------------------
INSERT INTO goal_daily (goal_id, user_id, daily_date, summary) VALUES
(@g1, @u1, CURDATE(), '5:35 起床，背了 80 个单词，两篇阅读错了 3 个。明天把翻译也加上。'),
(@g1, @u1, DATE_SUB(CURDATE(), INTERVAL 1 DAY), '5:40 起床，状态一般，但还是把单词背完了，没有断。'),
(@g3, @u2, CURDATE(), '刷了 30 道选择题，正确率 76%。数据结构部分还是弱，明天专项补一下。'),
(@g3, @u2, DATE_SUB(CURDATE(), INTERVAL 1 DAY), '加班到九点，只刷了 15 道，聊胜于无。'),
(@g5, @u3, CURDATE(), '精听 2023 年 6 月第一套，错了 5 个，比昨天少 2 个，继续。'),
(@g6, @u3, DATE_SUB(CURDATE(), INTERVAL 1 DAY), '读完《百年孤独》第 8 章，人名还是有点绕，但开始有感觉了。'),
(@g9, @u5, CURDATE(), '写了 1400 字，主角终于决定离开。手很酸，但很爽。'),
(@g9, @u5, DATE_SUB(CURDATE(), INTERVAL 1 DAY), '只写了 500 字，卡在第三章，明天换个视角试试。'),
(@g4, @u2, DATE_SUB(CURDATE(), INTERVAL 1 DAY), '写了 600 字的工作复盘，原来一天其实做了挺多事。'),
(@g10, @u5, CURDATE(), '走了 8600 步，午休绕楼三圈，晚上又去江边转了转。');

-- ------------------------------------------------------------
-- 13. 目标成员互相鼓励
-- ------------------------------------------------------------
INSERT INTO goal_nudge (goal_id, from_id, to_id, sticker, content, create_time) VALUES
(@g1, @u3, @u1, 'CHEER', '早起第 5 天啦，继续稳住！', DATE_SUB(NOW(), INTERVAL 4 HOUR)),
(@g1, @u5, @u1, 'STEADY', '别熬太晚，明早还要五点半。', DATE_SUB(NOW(), INTERVAL 1 DAY)),
(@g1, @u1, @u5, 'CHEER', '一起坚持，周末请你喝咖啡。', DATE_SUB(NOW(), INTERVAL 2 DAY)),
(@g3, @u1, @u2, 'SPRINT', '离考试还有 24 天，冲刺阶段加油！', DATE_SUB(NOW(), INTERVAL 5 HOUR)),
(@g3, @u5, @u2, 'CHEER', '你的正确率曲线太励志了。', DATE_SUB(NOW(), INTERVAL 1 DAY)),
(@g5, @u1, @u3, 'STEADY', '听力别急，先把错题听懂。', DATE_SUB(NOW(), INTERVAL 3 HOUR)),
(@g6, @u4, @u3, 'CHEER', '今天读到哪一章了？', DATE_SUB(NOW(), INTERVAL 1 DAY)),
(@g6, @u5, @u3, 'CHEER', '《百年孤独》我也在补，一起。', DATE_SUB(NOW(), INTERVAL 2 DAY)),
(@g9, @u2, @u5, 'SPRINT', '第 13 天，别断！', DATE_SUB(NOW(), INTERVAL 6 HOUR)),
(@g9, @u1, @u5, 'CHEER', '早上看到你房间亮着，莫名安心。', DATE_SUB(NOW(), INTERVAL 1 DAY)),
(@g10, @u3, @u5, 'STEADY', '今天步数够了吗？', DATE_SUB(NOW(), INTERVAL 2 HOUR));

-- ------------------------------------------------------------
-- 14. 发现动态（10 条）
-- ------------------------------------------------------------
INSERT INTO post (user_id, room_id, title, category, tags, content, media_url, media_type, attachment_url, attachment_name, status, create_time, audit_time) VALUES
(@u1, @r1, '上岸第 43 天：把每天切成四块就不慌了', '成长记录', '考研,早起,自习室',
 '今天在自习室坐了 6 个番茄钟。以前总觉得必须学完一整章才有资格休息，结果一想到这个量就先刷半小时手机。\n\n后来把任务拆成四块：单词、阅读、翻译、复盘，每块只干 25 分钟。一天下来居然全部完成了。\n\n原来让人焦虑的不是任务多，而是不知道从哪开始。',
 NULL, NULL, NULL, NULL, 'APPROVED', DATE_SUB(NOW(), INTERVAL 7 HOUR), DATE_SUB(NOW(), INTERVAL 6 HOUR));
SET @p1 = LAST_INSERT_ID();

INSERT INTO post (user_id, room_id, title, category, tags, content, media_url, media_type, attachment_url, attachment_name, status, create_time, audit_time) VALUES
(@u1, @r2, '读完《被讨厌的勇气》：课题分离救了我', '读书笔记', '读书,心理学',
 '读完《被讨厌的勇气》，印象最深的是「课题分离」。\n\n别人怎么看我，是别人的课题；我怎么做，是我的课题。想通这一点之后，很多拧巴的瞬间突然就松开了。\n\n推荐给每一个总在意外界评价的人。',
 NULL, NULL, NULL, NULL, 'APPROVED', DATE_SUB(NOW(), INTERVAL 1 DAY), DATE_SUB(NOW(), INTERVAL 20 HOUR));
SET @p2 = LAST_INSERT_ID();

INSERT INTO post (user_id, room_id, title, category, tags, content, media_url, media_type, attachment_url, attachment_name, status, create_time, audit_time) VALUES
(@u2, @r3, '软考刷题 20 天，正确率从 52% 到 78%', '学习打卡', '软考,学习方法',
 '30 天刷题计划第 20 天，正确率从 52% 涨到 78%。\n\n我的方法很笨：\n1. 每天 20 道选择题，限时 40 分钟；\n2. 错题当天整理，只写错因不抄题干；\n3. 每周日把错题重做一遍。\n\n错题本整理成文档放在附件里，需要的自取。',
 NULL, NULL, '/static/uploads/comment/file/c64e5f48aabf4b20876f5995fbfdcfb1.docx', '软件设计师错题整理.docx', 'APPROVED', DATE_SUB(NOW(), INTERVAL 2 DAY), DATE_SUB(NOW(), INTERVAL 32 HOUR));
SET @p3 = LAST_INSERT_ID();

INSERT INTO post (user_id, room_id, title, category, tags, content, media_url, media_type, attachment_url, attachment_name, status, create_time, audit_time) VALUES
(@u2, NULL, '写代码的人也要学会早点睡', '生活随想', '程序员,作息',
 '曾经连续三个月凌晨一点睡，白天靠咖啡续命，代码越写越乱。\n\n后来强迫自己十一点关电脑，刚开始躺在床上睡不着，就听一会儿白噪音。两周之后，早上七点自然醒，效率反而更高。\n\n写代码是长跑，别用力过猛。',
 NULL, NULL, NULL, NULL, 'APPROVED', DATE_SUB(NOW(), INTERVAL 3 DAY), DATE_SUB(NOW(), INTERVAL 50 HOUR));
SET @p4 = LAST_INSERT_ID();

INSERT INTO post (user_id, room_id, title, category, tags, content, media_url, media_type, attachment_url, attachment_name, status, create_time, audit_time) VALUES
(@u3, @r5, '四六级听力从 120 到 180，我只做了三件事', '学习打卡', '四六级,听力',
 '四六级听力从 120 分到 180 分，我只做了三件事：\n\n一是精听而不是泛听，一套真题听三遍；二是跟读，把嘴型练顺；三是把错题原因写下来，是没听懂连读，还是单词不认识。\n\n坚持 21 天，耳朵真的会变。',
 NULL, NULL, NULL, NULL, 'APPROVED', DATE_SUB(NOW(), INTERVAL 9 HOUR), DATE_SUB(NOW(), INTERVAL 7 HOUR));
SET @p5 = LAST_INSERT_ID();

INSERT INTO post (user_id, room_id, title, category, tags, content, media_url, media_type, attachment_url, attachment_name, status, create_time, audit_time) VALUES
(@u3, @r6, '《百年孤独》读不下去？试试每天只读 20 页', '读书笔记', '读书,百年孤独',
 '第一次读《百年孤独》被一长串人名劝退，第二次改成每天只读 20 页，反而读进去了。\n\n马尔克斯写的不是故事，是时间。那些重复的名字，像极了我们一遍遍走过的日子。\n\n读不下去的时候，别急着放弃，换个节奏试试。',
 NULL, NULL, NULL, NULL, 'APPROVED', DATE_SUB(NOW(), INTERVAL 2 DAY), DATE_SUB(NOW(), INTERVAL 30 HOUR));
SET @p6 = LAST_INSERT_ID();

INSERT INTO post (user_id, room_id, title, category, tags, content, media_url, media_type, attachment_url, attachment_name, status, create_time, audit_time) VALUES
(@u4, @r7, '给异地的她建了一个只属于我们的歌单', '生活随想', '异地恋,音乐',
 '和女朋友异地第 8 个月，我们约定每晚 22:30 进同一个音乐房。\n\n谁先到谁选歌，歌单来来回回就那几十首，但看到进度条同步往前走，就像坐在同一张沙发上。\n\n今天她选了《起风了》，我在这边跟着哼，突然就不那么想家了。',
 '/static/uploads/space/ed4aada249f34904abad110441121659.jpg', 'IMAGE', NULL, NULL, 'APPROVED', DATE_SUB(NOW(), INTERVAL 5 HOUR), DATE_SUB(NOW(), INTERVAL 4 HOUR));
SET @p7 = LAST_INSERT_ID();

INSERT INTO post (user_id, room_id, title, category, tags, content, media_url, media_type, attachment_url, attachment_name, status, create_time, audit_time) VALUES
(@u4, NULL, '一周一部电影：这周看了《海上钢琴师》', '观影记录', '电影,海上钢琴师',
 '这周的电影是《海上钢琴师》。\n\n1900 站在舷梯上那段，我看了三遍。他不是不敢下船，而是知道自己的世界在哪里。\n\n我们总被鼓励去更大的世界，但留下来也需要勇气。',
 NULL, NULL, NULL, NULL, 'APPROVED', DATE_SUB(NOW(), INTERVAL 1 DAY), DATE_SUB(NOW(), INTERVAL 22 HOUR));
SET @p8 = LAST_INSERT_ID();

INSERT INTO post (user_id, room_id, title, category, tags, content, media_url, media_type, attachment_url, attachment_name, status, create_time, audit_time) VALUES
(@u5, @r9, '工作三年，我重新开始早起写作', '成长记录', '写作,早起,工作党',
 '工作第三年，我把闹钟调回了六点。\n\n不是为了卷，是想在上班前留一小时给自己。写小说、写日记、或者只是发呆。\n\n早起写作第 20 天，写了将近两万字。原来时间不是挤出来的，是让出来的。',
 NULL, NULL, NULL, NULL, 'APPROVED', DATE_SUB(NOW(), INTERVAL 4 HOUR), DATE_SUB(NOW(), INTERVAL 3 HOUR));
SET @p9 = LAST_INSERT_ID();

INSERT INTO post (user_id, room_id, title, category, tags, content, media_url, media_type, attachment_url, attachment_name, status, create_time, audit_time) VALUES
(@u5, @r10, '成年人的崩溃，大多发生在晚上十点以后', '生活随想', '情绪,深夜',
 '成年人的崩溃，大多发生在晚上十点以后。\n\n白天可以开会、回消息、假装一切正常，到了深夜，所有情绪一起涌上来。\n\n如果你也睡不着，来语音房坐一会儿吧，不用说话，有人在就好。',
 NULL, NULL, NULL, NULL, 'APPROVED', DATE_SUB(NOW(), INTERVAL 3 HOUR), DATE_SUB(NOW(), INTERVAL 2 HOUR));
SET @p10 = LAST_INSERT_ID();

-- ------------------------------------------------------------
-- 15. 动态评论（10 条）
-- ------------------------------------------------------------
INSERT INTO post_comment (post_id, user_id, content, pinned, create_time) VALUES
(@p1, @u3, '同 5:30 党，看到你这条突然不孤单了。', 1, DATE_SUB(NOW(), INTERVAL 6 HOUR));
SET @c1 = LAST_INSERT_ID();
INSERT INTO post_comment (post_id, user_id, content, pinned, create_time) VALUES
(@p1, @u5, '四块具体怎么切？求一个时间表。', 0, DATE_SUB(NOW(), INTERVAL 5 HOUR));
SET @c2 = LAST_INSERT_ID();
INSERT INTO post_comment (post_id, user_id, content, pinned, create_time) VALUES
(@p2, @u4, '课题分离真的有用，我也在练。', 0, DATE_SUB(NOW(), INTERVAL 18 HOUR));
SET @c3 = LAST_INSERT_ID();
INSERT INTO post_comment (post_id, user_id, content, pinned, create_time) VALUES
(@p3, @u1, '错题本可以分享一下格式吗？', 0, DATE_SUB(NOW(), INTERVAL 30 HOUR));
SET @c4 = LAST_INSERT_ID();
INSERT INTO post_comment (post_id, user_id, content, pinned, create_time) VALUES
(@p3, @u5, '78% 很稳了，冲刺阶段保持住。', 0, DATE_SUB(NOW(), INTERVAL 28 HOUR));
SET @c5 = LAST_INSERT_ID();
INSERT INTO post_comment (post_id, user_id, content, pinned, create_time) VALUES
(@p5, @u2, '精听三件事能展开说说吗？尤其是跟读。', 0, DATE_SUB(NOW(), INTERVAL 6 HOUR));
SET @c6 = LAST_INSERT_ID();
INSERT INTO post_comment (post_id, user_id, content, pinned, create_time) VALUES
(@p5, @u1, '膜拜，我听力一直提不上去。', 0, DATE_SUB(NOW(), INTERVAL 5 HOUR));
SET @c7 = LAST_INSERT_ID();
INSERT INTO post_comment (post_id, user_id, content, pinned, create_time) VALUES
(@p7, @u3, '好浪漫，歌单叫什么名字？', 0, DATE_SUB(NOW(), INTERVAL 4 HOUR));
SET @c8 = LAST_INSERT_ID();
INSERT INTO post_comment (post_id, user_id, content, pinned, create_time) VALUES
(@p8, @u2, '海上钢琴师我也看过三遍，每次哭点都不一样。', 0, DATE_SUB(NOW(), INTERVAL 20 HOUR));
SET @c9 = LAST_INSERT_ID();
INSERT INTO post_comment (post_id, user_id, content, pinned, create_time) VALUES
(@p10, @u1, '抱抱，今晚早点睡。', 0, DATE_SUB(NOW(), INTERVAL 2 HOUR));
SET @c10 = LAST_INSERT_ID();

-- ------------------------------------------------------------
-- 16. 动态点赞 / 收藏 / 评论点赞
-- ------------------------------------------------------------
INSERT INTO post_like (post_id, user_id, create_time) VALUES
(@p1, @u2, DATE_SUB(NOW(), INTERVAL 6 HOUR)),
(@p1, @u3, DATE_SUB(NOW(), INTERVAL 6 HOUR)),
(@p1, @u5, DATE_SUB(NOW(), INTERVAL 5 HOUR)),
(@p2, @u1, DATE_SUB(NOW(), INTERVAL 20 HOUR)),
(@p2, @u4, DATE_SUB(NOW(), INTERVAL 19 HOUR)),
(@p3, @u1, DATE_SUB(NOW(), INTERVAL 31 HOUR)),
(@p3, @u4, DATE_SUB(NOW(), INTERVAL 30 HOUR)),
(@p3, @u5, DATE_SUB(NOW(), INTERVAL 29 HOUR)),
(@p5, @u1, DATE_SUB(NOW(), INTERVAL 8 HOUR)),
(@p5, @u2, DATE_SUB(NOW(), INTERVAL 7 HOUR)),
(@p6, @u4, DATE_SUB(NOW(), INTERVAL 28 HOUR)),
(@p7, @u1, DATE_SUB(NOW(), INTERVAL 4 HOUR)),
(@p7, @u3, DATE_SUB(NOW(), INTERVAL 4 HOUR)),
(@p8, @u5, DATE_SUB(NOW(), INTERVAL 21 HOUR)),
(@p9, @u2, DATE_SUB(NOW(), INTERVAL 3 HOUR)),
(@p10, @u3, DATE_SUB(NOW(), INTERVAL 2 HOUR));

INSERT INTO post_favorite (post_id, user_id, create_time) VALUES
(@p1, @u5, DATE_SUB(NOW(), INTERVAL 5 HOUR)),
(@p2, @u1, DATE_SUB(NOW(), INTERVAL 19 HOUR)),
(@p2, @u3, DATE_SUB(NOW(), INTERVAL 18 HOUR)),
(@p3, @u2, DATE_SUB(NOW(), INTERVAL 30 HOUR)),
(@p3, @u5, DATE_SUB(NOW(), INTERVAL 27 HOUR)),
(@p5, @u4, DATE_SUB(NOW(), INTERVAL 7 HOUR)),
(@p6, @u1, DATE_SUB(NOW(), INTERVAL 27 HOUR)),
(@p8, @u2, DATE_SUB(NOW(), INTERVAL 20 HOUR)),
(@p9, @u4, DATE_SUB(NOW(), INTERVAL 3 HOUR)),
(@p10, @u1, DATE_SUB(NOW(), INTERVAL 2 HOUR));

INSERT INTO post_comment_like (comment_id, user_id, create_time) VALUES
(@c1, @u1, DATE_SUB(NOW(), INTERVAL 5 HOUR)),
(@c1, @u5, DATE_SUB(NOW(), INTERVAL 5 HOUR)),
(@c2, @u1, DATE_SUB(NOW(), INTERVAL 4 HOUR)),
(@c3, @u3, DATE_SUB(NOW(), INTERVAL 17 HOUR)),
(@c4, @u2, DATE_SUB(NOW(), INTERVAL 29 HOUR)),
(@c5, @u2, DATE_SUB(NOW(), INTERVAL 27 HOUR)),
(@c6, @u3, DATE_SUB(NOW(), INTERVAL 5 HOUR)),
(@c7, @u3, DATE_SUB(NOW(), INTERVAL 4 HOUR)),
(@c9, @u4, DATE_SUB(NOW(), INTERVAL 19 HOUR)),
(@c10, @u5, DATE_SUB(NOW(), INTERVAL 1 HOUR));

-- ------------------------------------------------------------
-- 17. 私信（10 条）
-- ------------------------------------------------------------
INSERT INTO private_message (from_id, to_id, content, is_read, create_time) VALUES
(@u1, @u2, '你之前说的错题本模板还在吗？', 1, DATE_SUB(NOW(), INTERVAL 4 HOUR)),
(@u2, @u1, '在的，我整理成文档发你。', 1, DATE_SUB(NOW(), INTERVAL 3 HOUR)),
(@u1, @u2, '太好了，谢谢！晚上一起去刷题房。', 0, DATE_SUB(NOW(), INTERVAL 2 HOUR)),
(@u3, @u4, '周末电影夜还开吗？', 1, DATE_SUB(NOW(), INTERVAL 1 DAY)),
(@u4, @u3, '开，周六晚上八点，记得来。', 1, DATE_SUB(NOW(), INTERVAL 23 HOUR)),
(@u5, @u3, '听力真题你用的哪一套？', 1, DATE_SUB(NOW(), INTERVAL 2 DAY)),
(@u3, @u5, '近五年的都刷完了，先做 2023 年的。', 0, DATE_SUB(NOW(), INTERVAL 47 HOUR)),
(@u2, @u5, '早起写作真的能坚持吗？我总是起不来。', 1, DATE_SUB(NOW(), INTERVAL 4 DAY)),
(@u5, @u2, '前三天最难，过了就顺了，先从六点半开始。', 0, DATE_SUB(NOW(), INTERVAL 95 HOUR)),
(@u4, @u1, '歌单更新了几首，下次一起听。', 0, DATE_SUB(NOW(), INTERVAL 5 DAY));

-- ------------------------------------------------------------
-- 18. 站内通知（10 条）
-- ------------------------------------------------------------
INSERT INTO user_notice (user_id, type, title, level, content, link, is_read, create_time) VALUES
(NULL, 'SYSTEM', '12 月夜间维护公告', 'INFO', '本周日 02:00-04:00 进行服务升级，期间可能短暂无法访问，请提前保存内容。', NULL, 0, DATE_SUB(NOW(), INTERVAL 1 DAY)),
(@u1, 'AUDIT', '动态审核通过', 'INFO', '你的动态《读完〈被讨厌的勇气〉：课题分离救了我》已通过审核。', CONCAT('/discover?action=detail&id=', @p2), 1, DATE_SUB(NOW(), INTERVAL 20 HOUR)),
(@u3, 'AUDIT', '动态审核通过', 'INFO', '你的动态《四六级听力从 120 到 180，我只做了三件事》已通过审核。', CONCAT('/discover?action=detail&id=', @p5), 0, DATE_SUB(NOW(), INTERVAL 7 HOUR)),
(@u2, 'SYSTEM', '目标打卡提醒', 'INFO', '你今天还没有在「软考中级 · 30 天刷题计划」打卡，记得来。', CONCAT('/goal?action=detail&id=', @g3), 0, DATE_SUB(NOW(), INTERVAL 5 HOUR)),
(@u4, 'SYSTEM', '目标打卡提醒', 'INFO', '你今天还没有在「睡前一小时放下手机」打卡，记得来。', CONCAT('/goal?action=detail&id=', @g7), 0, DATE_SUB(NOW(), INTERVAL 4 HOUR)),
(@u5, 'SYSTEM', '房间成员加入', 'INFO', '顾北加入了你创建的房间「早起写作 60 分钟 · 静音自习」。', CONCAT('/room?action=detail&id=', @r9), 1, DATE_SUB(NOW(), INTERVAL 8 DAY)),
(@u1, 'SYSTEM', '房间成员加入', 'INFO', '林知夏加入了你创建的房间「考研英语 · 5:30 晨读自习室」。', CONCAT('/room?action=detail&id=', @r1), 0, DATE_SUB(NOW(), INTERVAL 3 DAY)),
(@u5, 'AUDIT', '房间审核通过', 'INFO', '你创建的房间「早起写作 60 分钟 · 静音自习」已通过审核。', CONCAT('/room?action=detail&id=', @r9), 1, DATE_SUB(NOW(), INTERVAL 12 DAY)),
(@u4, 'SYSTEM', '私信提醒', 'INFO', '林知夏给你发来一条私信。', '/message', 0, DATE_SUB(NOW(), INTERVAL 1 DAY)),
(@u3, 'SYSTEM', '账号安全提示', 'WARNING', '检测到你的账号在新设备登录，如非本人操作请及时修改密码。', NULL, 0, DATE_SUB(NOW(), INTERVAL 2 DAY));

-- ------------------------------------------------------------
-- 19. 举报记录（5 条）
-- ------------------------------------------------------------
INSERT INTO report (reporter_id, target_type, target_id, category, reason, status, handle_note, handler_id, create_time, handle_time) VALUES
(@u3, 'POST', @p3, '广告营销', '内容里附了外部文档，怀疑是引流。', 'RESOLVED', '核实为正常学习资料分享，未发现引流行为，举报不成立。', 4, DATE_SUB(NOW(), INTERVAL 30 HOUR), DATE_SUB(NOW(), INTERVAL 24 HOUR));
SET @rep1 = LAST_INSERT_ID();
INSERT INTO report (reporter_id, target_type, target_id, category, reason, status, handle_note, handler_id, create_time, handle_time) VALUES
(@u2, 'ROOM', @r7, '其他', '房名有诱导性描述，建议核实。', 'PENDING', NULL, NULL, DATE_SUB(NOW(), INTERVAL 6 HOUR), NULL);
SET @rep2 = LAST_INSERT_ID();
INSERT INTO report (reporter_id, target_type, target_id, category, reason, status, handle_note, handler_id, create_time, handle_time) VALUES
(@u1, 'USER', @u4, '人身攻击', '收到陌生私信，言语让人不舒服。', 'PROCESSING', '已联系对方核实，等待回复。', 4, DATE_SUB(NOW(), INTERVAL 2 DAY), DATE_SUB(NOW(), INTERVAL 40 HOUR));
SET @rep3 = LAST_INSERT_ID();
INSERT INTO report (reporter_id, target_type, target_id, category, reason, status, handle_note, handler_id, create_time, handle_time) VALUES
(@u5, 'POST', @p8, '其他', '内容和分类不符，更像日记。', 'REJECTED', '内容符合观影记录分类，举报不成立。', 2, DATE_SUB(NOW(), INTERVAL 3 DAY), DATE_SUB(NOW(), INTERVAL 2 DAY));
SET @rep4 = LAST_INSERT_ID();
INSERT INTO report (reporter_id, target_type, target_id, category, reason, status, handle_note, handler_id, create_time, handle_time) VALUES
(@u4, 'ROOM', @r10, '其他', '房间简介含不友善表述。', 'CLOSED', '已提醒房主修改简介，标记关闭。', 4, DATE_SUB(NOW(), INTERVAL 4 DAY), DATE_SUB(NOW(), INTERVAL 90 HOUR));
SET @rep5 = LAST_INSERT_ID();

-- ------------------------------------------------------------
-- 20. 用户反馈（10 条）
-- ------------------------------------------------------------
INSERT INTO feedback (user_id, content, status, reply, create_time, handle_time) VALUES
(@u1, '希望自习室可以支持自定义番茄钟时长的快捷按钮，每次手动输入有点麻烦。', 'HANDLED', '感谢反馈，下个版本会加入常用时长快捷按钮。', DATE_SUB(NOW(), INTERVAL 3 DAY), DATE_SUB(NOW(), INTERVAL 2 DAY));
SET @f1 = LAST_INSERT_ID();
INSERT INTO feedback (user_id, content, status, reply, create_time, handle_time) VALUES
(@u2, '手机端房间聊天输入框弹起键盘后，消息区会被挡住一部分。', 'PENDING', NULL, DATE_SUB(NOW(), INTERVAL 2 DAY), NULL);
SET @f2 = LAST_INSERT_ID();
INSERT INTO feedback (user_id, content, status, reply, create_time, handle_time) VALUES
(@u3, '发现页的标签筛选能不能记住上次的选择？每次进来都要重新点。', 'HANDLED', '当前已会记住上次选择，如仍有问题请再反馈。', DATE_SUB(NOW(), INTERVAL 4 DAY), DATE_SUB(NOW(), INTERVAL 3 DAY));
SET @f3 = LAST_INSERT_ID();
INSERT INTO feedback (user_id, content, status, reply, create_time, handle_time) VALUES
(@u4, '音频房偶尔会出现进度不同步，刷新页面之后就正常了。', 'PENDING', NULL, DATE_SUB(NOW(), INTERVAL 1 DAY), NULL);
SET @f4 = LAST_INSERT_ID();
INSERT INTO feedback (user_id, content, status, reply, create_time, handle_time) VALUES
(@u5, '希望空间照片墙支持一次上传多张照片。', 'PENDING', NULL, DATE_SUB(NOW(), INTERVAL 20 HOUR), NULL);
SET @f5 = LAST_INSERT_ID();
INSERT INTO feedback (user_id, content, status, reply, create_time, handle_time) VALUES
(@u1, '目标热力图能不能显示具体的打卡时间？现在只看到日期。', 'HANDLED', '热力图侧重展示连续性，具体时间会在详情里补充。', DATE_SUB(NOW(), INTERVAL 5 DAY), DATE_SUB(NOW(), INTERVAL 4 DAY));
SET @f6 = LAST_INSERT_ID();
INSERT INTO feedback (user_id, content, status, reply, create_time, handle_time) VALUES
(@u2, '动态审核通过或驳回的通知，能不能在消息页里更显眼一点？', 'HANDLED', '已记录，会在消息中心迭代中调整。', DATE_SUB(NOW(), INTERVAL 6 DAY), DATE_SUB(NOW(), INTERVAL 5 DAY));
SET @f7 = LAST_INSERT_ID();
INSERT INTO feedback (user_id, content, status, reply, create_time, handle_time) VALUES
(@u3, '储物柜上传大文件时没有进度提示，不确定是不是卡住了。', 'PENDING', NULL, DATE_SUB(NOW(), INTERVAL 8 HOUR), NULL);
SET @f8 = LAST_INSERT_ID();
INSERT INTO feedback (user_id, content, status, reply, create_time, handle_time) VALUES
(@u4, '共读 PDF 翻页能加个键盘左右键吗？用鼠标点有点慢。', 'HANDLED', '已加入需求列表，感谢建议。', DATE_SUB(NOW(), INTERVAL 7 DAY), DATE_SUB(NOW(), INTERVAL 6 DAY));
SET @f9 = LAST_INSERT_ID();
INSERT INTO feedback (user_id, content, status, reply, create_time, handle_time) VALUES
(@u5, '建议增加一个自习时长周报，能看看这周专注了多少小时。', 'PENDING', NULL, DATE_SUB(NOW(), INTERVAL 40 MINUTE), NULL);
SET @f10 = LAST_INSERT_ID();

-- ------------------------------------------------------------
-- 21. 空间设置 / 分页背景
-- ------------------------------------------------------------
INSERT INTO space_profile (user_id, welcome, bg_url, box_bg_url, music_url, music_title) VALUES
(@u1, '慢慢来，比较快。', '/static/uploads/space/0098066c42264510a399b1a4ddfff9af.jpg', '/static/uploads/space/629bcbf40873445299ee5bf9fbf29c5d.jpg', NULL, NULL),
(@u2, '写代码，也写生活。', '/static/uploads/space/01f994d3897b4b2d9442bd88dace052e.jpg', '/static/uploads/space/6f08d19319394f4e87fa9d48742ddd14.jpg', NULL, NULL),
(@u3, '今天也要好好读书呀。', '/static/uploads/space/092ebbf0cc534b4a8a67f208382744e6.jpg', '/static/uploads/space/76295aacceaa4177a1d151a103e5cbef.jpg', NULL, NULL),
(@u4, '把喜欢的声音都收藏起来。', '/static/uploads/space/0d433ca948524a9d8870daa9d6ed6251.jpg', '/static/uploads/space/fd8208bee9454e859f20d2c48990199f.jpg', '/static/uploads/room/music/9/67c0c6cc5a534e30965f6028ada35167.mp3', '夜空中最亮的星'),
(@u5, '早起的人先看到光。', '/static/uploads/space/1aca76723b5b443a99703a7fb82206dd.jpg', '/static/uploads/space/4430d010ff5646cfa1ea225a4713e803.jpg', NULL, NULL);

INSERT INTO space_page_bg (user_id, page_key, bg_url, box_bg_url) VALUES
(@u1, 'home', '/static/uploads/space/0098066c42264510a399b1a4ddfff9af.jpg', '/static/uploads/space/629bcbf40873445299ee5bf9fbf29c5d.jpg'),
(@u1, 'moments', '/static/uploads/space/7c5eff0dfb974826894b350a08ce9581.png', '/static/uploads/space/62e1746b044d47c5a1473c5b4af967b0.png'),
(@u2, 'home', '/static/uploads/space/01f994d3897b4b2d9442bd88dace052e.jpg', '/static/uploads/space/6f08d19319394f4e87fa9d48742ddd14.jpg'),
(@u2, 'moments', '/static/uploads/space/11a71f15a693404ea7f6ccf3854a26fc.png', '/static/uploads/space/f9f4392c23364e5bb6b1442cad005c81.jpg'),
(@u3, 'home', '/static/uploads/space/092ebbf0cc534b4a8a67f208382744e6.jpg', '/static/uploads/space/76295aacceaa4177a1d151a103e5cbef.jpg'),
(@u3, 'moments', '/static/uploads/space/638ae16d172e4ab6b802fb0a828b1381.jpg', '/static/uploads/space/50c7f549970c462dbbdd62ff1b3fa022.jpg'),
(@u4, 'home', '/static/uploads/space/0d433ca948524a9d8870daa9d6ed6251.jpg', '/static/uploads/space/fd8208bee9454e859f20d2c48990199f.jpg'),
(@u4, 'moments', '/static/uploads/space/c2fb7036a1274ce6abad30794d172aa5.jpg', '/static/uploads/space/c0448478386f4dc7bdb88faec76b09b9.jpg'),
(@u5, 'home', '/static/uploads/space/1aca76723b5b443a99703a7fb82206dd.jpg', '/static/uploads/space/4430d010ff5646cfa1ea225a4713e803.jpg'),
(@u5, 'moments', '/static/uploads/space/378603d2b21f4ffa9cdb7e5f60af4d2f.jpg', '/static/uploads/space/652877666bda40f5af90329ba39aee04.jpg');

-- ------------------------------------------------------------
-- 22. 空间照片墙（10 张）
-- ------------------------------------------------------------
INSERT INTO space_photo (user_id, url, description, is_public, create_time) VALUES
(@u1, '/static/uploads/space/50c7f549970c462dbbdd62ff1b3fa022.jpg', '晨读的窗边', 1, DATE_SUB(NOW(), INTERVAL 5 DAY)),
(@u1, '/static/uploads/space/652877666bda40f5af90329ba39aee04.jpg', '图书馆四楼自习区', 1, DATE_SUB(NOW(), INTERVAL 3 DAY)),
(@u2, '/static/uploads/space/01f994d3897b4b2d9442bd88dace052e.jpg', '深夜的代码与咖啡', 1, DATE_SUB(NOW(), INTERVAL 6 DAY)),
(@u2, '/static/uploads/space/6f08d19319394f4e87fa9d48742ddd14.jpg', '周末爬山', 0, DATE_SUB(NOW(), INTERVAL 2 DAY)),
(@u3, '/static/uploads/space/092ebbf0cc534b4a8a67f208382744e6.jpg', '这个月的书单', 1, DATE_SUB(NOW(), INTERVAL 4 DAY)),
(@u3, '/static/uploads/space/76295aacceaa4177a1d151a103e5cbef.jpg', '宿舍楼下的猫', 1, DATE_SUB(NOW(), INTERVAL 1 DAY)),
(@u4, '/static/uploads/space/c2fb7036a1274ce6abad30794d172aa5.jpg', '江边的傍晚', 1, DATE_SUB(NOW(), INTERVAL 3 DAY)),
(@u4, '/static/uploads/space/c0448478386f4dc7bdb88faec76b09b9.jpg', '演唱会现场', 1, DATE_SUB(NOW(), INTERVAL 7 DAY)),
(@u5, '/static/uploads/space/378603d2b21f4ffa9cdb7e5f60af4d2f.jpg', '清晨六点的天', 1, DATE_SUB(NOW(), INTERVAL 2 DAY)),
(@u5, '/static/uploads/space/4430d010ff5646cfa1ea225a4713e803.jpg', '手冲咖啡', 1, DATE_SUB(NOW(), INTERVAL 6 DAY));

-- ------------------------------------------------------------
-- 23. 空间留言板（10 条）
-- ------------------------------------------------------------
INSERT INTO space_message (owner_id, from_user_id, from_name, content, create_time) VALUES
(@u1, @u3, '林知夏', '晚晴，今天自习室人好多，你占到窗边的位置了吗？', DATE_SUB(NOW(), INTERVAL 5 HOUR)),
(@u1, @u4, '周予安', '歌单更新啦，记得晚上来听。', DATE_SUB(NOW(), INTERVAL 1 DAY)),
(@u2, @u1, '苏晚晴', '错题本模板收到了，排版好舒服。', DATE_SUB(NOW(), INTERVAL 3 HOUR)),
(@u2, @u5, '何以安', '早起写作的房间还缺人吗？想加入。', DATE_SUB(NOW(), INTERVAL 2 DAY)),
(@u3, @u4, '周予安', '周末电影夜给你留了位置。', DATE_SUB(NOW(), INTERVAL 4 HOUR)),
(@u3, @u1, '苏晚晴', '《百年孤独》读到第几章了？', DATE_SUB(NOW(), INTERVAL 1 DAY)),
(@u4, @u3, '林知夏', '歌单叫什么名字？想收藏。', DATE_SUB(NOW(), INTERVAL 4 HOUR)),
(@u4, @u2, '顾北', '你拍的江边照片很有感觉。', DATE_SUB(NOW(), INTERVAL 2 DAY)),
(@u5, @u2, '顾北', '今天早点睡，明天还要早起。', DATE_SUB(NOW(), INTERVAL 8 HOUR)),
(@u5, @u3, '林知夏', '听力资料我也想要一份，可以发我吗？', DATE_SUB(NOW(), INTERVAL 3 DAY));

-- ------------------------------------------------------------
-- 24. 空间说说（10 条）
-- ------------------------------------------------------------
INSERT INTO space_moment (user_id, content, images, location, weather, temp, tags, create_time) VALUES
(@u1, '五点半的闹钟第 43 天。今天背完 80 个单词，窗外天刚亮，突然觉得坚持这件事也没那么难。', '/static/uploads/space/50c7f549970c462dbbdd62ff1b3fa022.jpg', '北京 海淀', '晴', '3°', '早起,考研', DATE_SUB(NOW(), INTERVAL 2 HOUR)),
(@u1, '自习室的座位已经焊在我身上了。今天完成两篇阅读加一节翻译，奖励自己一杯热拿铁。', NULL, '北京 海淀', '晴', '5°', '自习,日常', DATE_SUB(NOW(), INTERVAL 2 DAY)),
(@u2, '改完最后一个 bug，抬头发现已经十一点半。楼下的便利店还亮着灯，买了个关东煮。', NULL, '上海 浦东', '多云', '12°', '程序员,加班', DATE_SUB(NOW(), INTERVAL 1 DAY)),
(@u2, '周末给自己放个假，去爬了趟山，耳机里一直放着《晴天》。', '/static/uploads/space/6f08d19319394f4e87fa9d48742ddd14.jpg', '杭州 西湖', '晴', '15°', '周末,爬山', DATE_SUB(NOW(), INTERVAL 4 DAY)),
(@u3, '图书馆借到一本有前人批注的《百年孤独》，像和陌生人一起读书。', NULL, '南京 鼓楼', '阴', '9°', '读书,图书馆', DATE_SUB(NOW(), INTERVAL 5 HOUR)),
(@u3, '今天精听终于全对了，奖励自己一杯热可可。', NULL, '南京 鼓楼', '阴', '8°', '四六级,学习', DATE_SUB(NOW(), INTERVAL 3 DAY)),
(@u4, '江边散步，风很大，但歌单很温柔。', '/static/uploads/space/c2fb7036a1274ce6abad30794d172aa5.jpg', '武汉 江汉', '小雨', '11°', '散步,音乐', DATE_SUB(NOW(), INTERVAL 6 HOUR)),
(@u4, '周末电影夜看了《海上钢琴师》，有人一起聊聊吗？', NULL, '武汉 江汉', '小雨', '10°', '电影,音乐', DATE_SUB(NOW(), INTERVAL 2 DAY)),
(@u5, '早起写作第 20 天，今天写了 1200 字，主角终于做了一个决定。', NULL, '成都 武侯', '晴', '14°', '写作,早起', DATE_SUB(NOW(), INTERVAL 1 HOUR)),
(@u5, '下班路上看到一只橘猫蹲在电动车座上，谁都不等，只等晚风。', '/static/uploads/space/378603d2b21f4ffa9cdb7e5f60af4d2f.jpg', '成都 武侯', '晴', '16°', '生活,猫', DATE_SUB(NOW(), INTERVAL 4 DAY));

-- ------------------------------------------------------------
-- 25. 空间展示项目（10 个）
-- ------------------------------------------------------------
INSERT INTO space_project (user_id, name, url, description, create_time) VALUES
(@u1, '考研英语错题本', 'https://github.com/suwanqing/kaoyan-notes', '按题型整理的英语错题与复盘笔记', DATE_SUB(NOW(), INTERVAL 30 DAY)),
(@u1, '晨读打卡日历', 'https://suwanqing.github.io/morning-calendar', '每天 5:30 的打卡记录', DATE_SUB(NOW(), INTERVAL 20 DAY)),
(@u2, '软考刷题记录', 'https://github.com/gubei/ruankao-log', '30 天刷题的正确率曲线', DATE_SUB(NOW(), INTERVAL 25 DAY)),
(@u2, '个人博客', 'https://gubei.dev', '写代码，也写生活', DATE_SUB(NOW(), INTERVAL 35 DAY)),
(@u3, '共读书单', 'https://www.douban.com/people/linzhixia/', '今年读完的书和短评', DATE_SUB(NOW(), INTERVAL 18 DAY)),
(@u3, '听力精听模板', 'https://github.com/linzhixia/listening-template', '一套真题精听记录表', DATE_SUB(NOW(), INTERVAL 12 DAY)),
(@u4, '深夜歌单', 'https://music.163.com/#/playlist?id=2529491301', '睡前循环的那几十首', DATE_SUB(NOW(), INTERVAL 22 DAY)),
(@u4, '观影手账', 'https://www.notion.so/zhouyuan-movies', '每周一部电影的短评', DATE_SUB(NOW(), INTERVAL 15 DAY)),
(@u5, '早起写作合集', 'https://www.zhihu.com/people/heyian', '早起 60 天写下的碎片', DATE_SUB(NOW(), INTERVAL 16 DAY)),
(@u5, '城市散步地图', 'https://www.amap.com/', '下班后走过的路线', DATE_SUB(NOW(), INTERVAL 9 DAY));

-- ------------------------------------------------------------
-- 26. 空间生活条目（10 条）
-- ------------------------------------------------------------
INSERT INTO space_life (user_id, group_name, name, content, images, create_time) VALUES
(@u1, '游戏', '星露谷物语', '种地是最便宜的治愈。每天下班回来浇浇水、钓钓鱼，好像日子也跟着慢下来了。', '/static/uploads/space/50c7f549970c462dbbdd62ff1b3fa022.jpg', DATE_SUB(NOW(), INTERVAL 20 DAY)),
(@u1, '音乐', '早读歌单：没有歌词的钢琴曲', '背书的时候听有人声的歌老走神，后来换成了纯钢琴，效率高了不少。', NULL, DATE_SUB(NOW(), INTERVAL 16 DAY)),
(@u2, '游戏', '塞尔达传说：王国之泪', '通关用了快两个月，最喜欢的是在一个没去过的地方乱逛，什么都不做。', NULL, DATE_SUB(NOW(), INTERVAL 24 DAY)),
(@u2, '电视', '硅谷', '程序员的下饭剧，每次看都觉得又想笑又想哭。', NULL, DATE_SUB(NOW(), INTERVAL 19 DAY)),
(@u3, '电视', '我的阿勒泰', '看完就想去新疆。镜头里的风都是慢的，很适合周末窝在宿舍看。', NULL, DATE_SUB(NOW(), INTERVAL 14 DAY)),
(@u3, '音乐', '图书馆白噪音清单', '翻书声、键盘声、偶尔的咳嗽声，比任何助眠音乐都管用。', NULL, DATE_SUB(NOW(), INTERVAL 10 DAY)),
(@u4, '音乐', '睡前一小时歌单', '民谣、Lo-Fi、钢琴曲混着放，听到第三首基本就困了。', '/static/uploads/space/c2fb7036a1274ce6abad30794d172aa5.jpg', DATE_SUB(NOW(), INTERVAL 13 DAY)),
(@u4, '电视', '海上钢琴师', '每次看都哭，但每次哭的地方都不一样。', NULL, DATE_SUB(NOW(), INTERVAL 8 DAY)),
(@u5, '游戏', '动物森友会', '自己的小岛种满了橘子树，每天上线就为了听树叶的声音。', NULL, DATE_SUB(NOW(), INTERVAL 11 DAY)),
(@u5, '电视', '重启人生', '如果重来一次，我还是想过现在这样的人生。', NULL, DATE_SUB(NOW(), INTERVAL 6 DAY));

-- ------------------------------------------------------------
-- 27. 四象限日记（10 篇）
-- ------------------------------------------------------------
INSERT INTO space_diary (user_id, diary_date, meals, timeline, murmurs, gratitude, create_time) VALUES
(@u1, CURDATE(),
 '早餐：豆浆 + 两个包子\n午餐：食堂番茄牛腩饭\n晚餐：鸡胸肉沙拉',
 '5:30 起床\n6:00-7:00 英语阅读\n9:00-12:00 图书馆\n14:00-17:00 专业课\n22:30 睡觉',
 '今天状态不错，就是下午三点有点困，靠一杯美式撑过去了。',
 '谢谢食堂阿姨多给了一勺牛腩。',
 DATE_SUB(NOW(), INTERVAL 3 HOUR)),
(@u1, DATE_SUB(CURDATE(), INTERVAL 1 DAY),
 '早餐：燕麦牛奶\n午餐：自选快餐\n晚餐：番茄鸡蛋面',
 '5:40 起床\n上午整理错题\n下午背单词\n晚上和朋友散步',
 '没有完成计划里的翻译，但也没有自责，明天补上。',
 '谢谢朋友听我吐槽了半小时。',
 DATE_SUB(NOW(), INTERVAL 1 DAY)),
(@u2, CURDATE(),
 '早餐：便利店三明治\n午餐：公司食堂\n晚餐：楼下面馆',
 '8:50 到公司\n10:00 需求评审\n14:00 写代码\n20:00 刷题\n23:30 睡觉',
 '今天的 bug 找了两个小时，最后发现是一个拼写错误。',
 '谢谢同事帮我 review 代码。',
 DATE_SUB(NOW(), INTERVAL 2 HOUR)),
(@u2, DATE_SUB(CURDATE(), INTERVAL 1 DAY),
 '早餐：没吃\n午餐：外卖\n晚餐：健身房附近的轻食',
 '9:00 上班\n晚上加班到九点\n回家只刷了 15 道题',
 '加班的时候很想放弃今天的计划，但最后还是做了一点。',
 '谢谢自己没断。',
 DATE_SUB(NOW(), INTERVAL 1 DAY)),
(@u3, CURDATE(),
 '早餐：面包 + 牛奶\n午餐：食堂二楼\n晚餐：水果捞',
 '7:00 起床\n8:00 图书馆\n20:00 精听真题\n22:00 回宿舍',
 '今天听力正确率比昨天高了，虽然只多了两个。',
 '谢谢图书馆管理员帮我留了常坐的位置。',
 DATE_SUB(NOW(), INTERVAL 4 HOUR)),
(@u3, DATE_SUB(CURDATE(), INTERVAL 1 DAY),
 '早餐：豆浆油条\n午餐：食堂\n晚餐：螺蛳粉',
 '上午上课\n下午写作业\n晚上读《百年孤独》',
 '读到一个句子，愣了很久，忘了做笔记。',
 '谢谢室友帮我带了晚饭。',
 DATE_SUB(NOW(), INTERVAL 1 DAY)),
(@u4, CURDATE(),
 '早餐：咖啡 + 可颂\n午餐：公司楼下简餐\n晚餐：江边的小馆子',
 '9:00 上班\n19:00 下班\n20:30 江边散步\n22:30 听歌',
 '今天风很大，但歌单很温柔。',
 '谢谢她晚上陪我听完了整张专辑。',
 DATE_SUB(NOW(), INTERVAL 5 HOUR)),
(@u4, DATE_SUB(CURDATE(), INTERVAL 1 DAY),
 '早餐：面包\n午餐：外卖\n晚餐：和朋友吃火锅',
 '周末睡到九点\n下午看电影\n晚上整理歌单',
 '《海上钢琴师》又看了一遍，还是会被最后那段独白击中。',
 '谢谢朋友请的火锅。',
 DATE_SUB(NOW(), INTERVAL 1 DAY)),
(@u5, CURDATE(),
 '早餐：粥 + 鸡蛋\n午餐：公司食堂\n晚餐：回家自己做',
 '6:30 起床写作\n9:00 上班\n19:00 下班\n20:00 散步\n22:00 洗澡',
 '今天写了 1200 字，主角终于做了决定，写到这里手都在抖。',
 '谢谢清晨安静的房间。',
 DATE_SUB(NOW(), INTERVAL 2 HOUR)),
(@u5, DATE_SUB(CURDATE(), INTERVAL 1 DAY),
 '早餐：包子 + 豆浆\n午餐：公司食堂\n晚餐：轻食',
 '6:40 起床\n7:00-7:40 写作\n晚上加班到八点',
 '只写了 500 字，卡在第三章。也许该换个视角。',
 '谢谢同事顺路载我回家。',
 DATE_SUB(NOW(), INTERVAL 1 DAY));

-- ------------------------------------------------------------
-- 28. 房间储物柜（10 个文件）
-- ------------------------------------------------------------
INSERT INTO room_locker (room_id, user_id, original_name, file_path, file_size, download_count, create_time) VALUES
(@r1, @u1, '考研英语核心词汇（整理版）.docx', '/static/uploads/post/b1289d46d0d7475480654aaea3a3b34f.docx', 58427, 12, DATE_SUB(NOW(), INTERVAL 3 DAY)),
(@r1, @u3, '高数公式速查.docx', '/static/uploads/room/locker/1/4db514a8c4cc4c878ef14a8a035ac5dc.docx', 30959, 8, DATE_SUB(NOW(), INTERVAL 2 DAY)),
(@r3, @u2, '软件设计师错题整理.docx', '/static/uploads/comment/file/c64e5f48aabf4b20876f5995fbfdcfb1.docx', 30959, 20, DATE_SUB(NOW(), INTERVAL 5 DAY)),
(@r3, @u1, '2025 年软考真题.pdf', '/static/uploads/comment/file/7e873738ca314ff9a8094e60978d5ecd.pdf', 3102449, 34, DATE_SUB(NOW(), INTERVAL 4 DAY)),
(@r5, @u3, '六级听力材料.pdf', '/static/uploads/room/book/15/0e06309a51e4493fa86f4a621a1e8d49.pdf', 576622, 15, DATE_SUB(NOW(), INTERVAL 2 DAY)),
(@r5, @u1, '精听记录表.pdf', '/static/uploads/room/book/14/1bb1caa312854dfab715c9bdfb97f6f4.pdf', 321408, 7, DATE_SUB(NOW(), INTERVAL 1 DAY)),
(@r9, @u5, '论文写作模板.pdf', '/static/uploads/room/book/14/56f205a9e7ff46b5a7be24503c785471.pdf', 321408, 6, DATE_SUB(NOW(), INTERVAL 8 DAY)),
(@r9, @u2, '复试资料合集.pdf', '/static/uploads/room/book/15/2b7500f31e8e4abfaa9f4741673bc0de.pdf', 2791110, 9, DATE_SUB(NOW(), INTERVAL 6 DAY)),
(@r7, @u4, '自习室公约.png', '/static/uploads/comment/image/286c56eab7954bbdbeb69eacd36db577.png', 461244, 3, DATE_SUB(NOW(), INTERVAL 2 DAY)),
(@r2, @u4, '《被讨厌的勇气》节选.pdf', '/static/uploads/room/book/2/7750297a0cb84493a78201712f73a564.pdf', 321408, 5, DATE_SUB(NOW(), INTERVAL 1 DAY));

-- ------------------------------------------------------------
-- 29. 后台操作日志（10 条，由管理员 / 审核员产生）
-- ------------------------------------------------------------
INSERT INTO admin_operation_log (admin_id, action, target_type, target_id, detail, create_time) VALUES
(2, '审核动态', 'POST', @p1, '通过动态审核：上岸第 43 天，把每天切成四块就不慌了', DATE_SUB(NOW(), INTERVAL 6 HOUR)),
(2, '审核动态', 'POST', @p5, '通过动态审核：四六级听力从 120 到 180', DATE_SUB(NOW(), INTERVAL 7 HOUR)),
(2, '审核房间', 'ROOM', @r9, '通过房间审核：早起写作 60 分钟 · 静音自习', DATE_SUB(NOW(), INTERVAL 12 DAY)),
(2, '审核房间', 'ROOM', @r5, '通过房间审核：四六级听力精听 · 每日 40 分钟', DATE_SUB(NOW(), INTERVAL 4 DAY)),
(4, '处理反馈', 'FEEDBACK', @f1, '已回复：下个版本会加入常用时长快捷按钮', DATE_SUB(NOW(), INTERVAL 2 DAY)),
(4, '处理反馈', 'FEEDBACK', @f3, '已回复：当前已会记住上次选择', DATE_SUB(NOW(), INTERVAL 3 DAY)),
(4, '处理举报', 'REPORT', @rep1, '核实为正常学习资料分享，举报不成立', DATE_SUB(NOW(), INTERVAL 24 HOUR)),
(4, '处理举报', 'REPORT', @rep4, '内容符合分类要求，举报不成立', DATE_SUB(NOW(), INTERVAL 2 DAY)),
(4, '处理举报', 'REPORT', @rep5, '已提醒房主修改简介，标记关闭', DATE_SUB(NOW(), INTERVAL 90 HOUR)),
(4, '导出数据', 'USER', NULL, '导出用户列表（演示数据）', DATE_SUB(NOW(), INTERVAL 6 HOUR));

COMMIT;
