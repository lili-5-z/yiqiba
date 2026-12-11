-- ============================================================
-- 「一起吧」陪伴式同步共伴平台  数据库初始化脚本
-- MySQL 8.0+  utf8mb4
-- ============================================================
-- 安全说明：本脚本可重复执行，不会删除已有数据。
-- 若要彻底重置数据库，请改用 sql/reset.sql（会 DROP DATABASE）。
CREATE DATABASE IF NOT EXISTS yiqiba DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci;
USE yiqiba;

-- 表1 用户表
CREATE TABLE IF NOT EXISTS `user` (
  user_id       BIGINT       NOT NULL AUTO_INCREMENT COMMENT '用户ID',
  username      VARCHAR(50)  NOT NULL COMMENT '登录账号',
  password      VARCHAR(100) NOT NULL COMMENT 'BCrypt哈希密码',
  email         VARCHAR(120) DEFAULT NULL COMMENT '邮箱（可选，唯一）',
  nickname      VARCHAR(50)  NOT NULL COMMENT '昵称',
  avatar        VARCHAR(200) DEFAULT NULL COMMENT '头像地址',
  role          VARCHAR(20)  NOT NULL DEFAULT 'USER' COMMENT 'USER/AUDITOR/ADMIN',
  status        VARCHAR(20)  NOT NULL DEFAULT 'ENABLED' COMMENT 'ENABLED/DISABLED',
  last_login    DATETIME     DEFAULT NULL COMMENT '最后登录时间',
  create_time   DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (user_id),
  UNIQUE KEY uk_username (username),
  UNIQUE KEY uk_user_email (email)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='用户表';

-- 表2 历史实名认证审核记录表（新业务不再使用，仅为兼容历史数据保留）
CREATE TABLE IF NOT EXISTS verify_record (
  verify_id     BIGINT       NOT NULL AUTO_INCREMENT COMMENT '记录ID',
  user_id       BIGINT       NOT NULL COMMENT '申请用户',
  real_name     VARCHAR(50)  NOT NULL COMMENT '真实姓名',
  student_no    VARCHAR(20)  NOT NULL COMMENT '学号',
  status        VARCHAR(20)  NOT NULL DEFAULT 'PENDING' COMMENT 'PENDING/APPROVED/REJECTED',
  reject_reason VARCHAR(200) DEFAULT NULL COMMENT '驳回理由',
  create_time   DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
  audit_time    DATETIME     DEFAULT NULL COMMENT '审核时间',
  PRIMARY KEY (verify_id),
  KEY idx_verify_user (user_id),
  CONSTRAINT fk_verify_user FOREIGN KEY (user_id) REFERENCES `user` (user_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='实名认证审核记录表';

-- 表3 房间表
CREATE TABLE IF NOT EXISTS room (
  room_id        BIGINT       NOT NULL AUTO_INCREMENT COMMENT '房间ID',
  owner_id       BIGINT       NOT NULL COMMENT '房主',
  controller_id  BIGINT       DEFAULT NULL COMMENT '控场者，NULL=房主',
  room_type      VARCHAR(20)  NOT NULL COMMENT 'FOCUS/MUSIC/VIDEO/READ',
  title          VARCHAR(100) NOT NULL COMMENT '房间名称',
  description    VARCHAR(300) DEFAULT NULL COMMENT '房间简介',
  content_ref    VARCHAR(300) DEFAULT NULL COMMENT 'songId/白名单视频URL/书号',
  content_title  VARCHAR(100) DEFAULT NULL COMMENT '当前内容名称',
  lrc_url        VARCHAR(300) DEFAULT NULL COMMENT '歌词文件地址(.lrc)',
  read_sync      TINYINT      NOT NULL DEFAULT 0 COMMENT '共读同步阅读：0关 1开',
  read_book_id   BIGINT       DEFAULT NULL COMMENT '当前同步阅读的书籍ID',
  read_anchor_type VARCHAR(10) NOT NULL DEFAULT 'PAGE' COMMENT 'PAGE页码 / SCROLL滚动百分比',
  read_anchor    DOUBLE       NOT NULL DEFAULT 0 COMMENT '同步锚点：页码或滚动百分比',
  max_members    INT          NOT NULL DEFAULT 30 COMMENT '人数上限',
  status         VARCHAR(20)  NOT NULL DEFAULT 'PENDING' COMMENT 'PENDING/APPROVED/IN_PROGRESS/ARCHIVED/REJECTED',
  progress_sec   INT          NOT NULL DEFAULT 0 COMMENT '同步进度（秒）',
  playing        TINYINT      NOT NULL DEFAULT 0 COMMENT '1播放中 0暂停',
  start_time     DATETIME     NOT NULL COMMENT '活动开始时间',
  end_time       DATETIME     NOT NULL COMMENT '活动结束时间',
  reject_reason  VARCHAR(200) DEFAULT NULL COMMENT '驳回理由',
  ban_until      DATETIME     DEFAULT NULL COMMENT '封禁截止时间，NULL=永久封禁',
  create_time    DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
  update_time    DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (room_id),
  KEY idx_room_owner (owner_id),
  KEY idx_room_controller (controller_id),
  KEY idx_room_status (status),
  CONSTRAINT fk_room_owner FOREIGN KEY (owner_id) REFERENCES `user` (user_id),
  CONSTRAINT fk_room_controller FOREIGN KEY (controller_id) REFERENCES `user` (user_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='房间表';

-- 表3b 房间歌曲队列（MUSIC 房）
CREATE TABLE IF NOT EXISTS room_queue (
  id          BIGINT       NOT NULL AUTO_INCREMENT COMMENT '队列项ID',
  room_id     BIGINT       NOT NULL COMMENT '房间',
  media_url   VARCHAR(300) NOT NULL COMMENT '音频直链或 bilibili:BVxxx',
  title       VARCHAR(100) DEFAULT NULL COMMENT '曲名',
  sort        INT          NOT NULL DEFAULT 0 COMMENT '播放顺序，小在前',
  added_by    BIGINT       NOT NULL COMMENT '添加人',
  create_time DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (id),
  UNIQUE KEY uk_queue_room_media (room_id, media_url),
  KEY idx_queue_room (room_id, sort),
  CONSTRAINT fk_queue_room FOREIGN KEY (room_id) REFERENCES room (room_id),
  CONSTRAINT fk_queue_user FOREIGN KEY (added_by) REFERENCES `user` (user_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='房间歌曲队列';

-- 表3b-2 歌曲投票（一人一歌一票）
CREATE TABLE IF NOT EXISTS room_queue_vote (
  queue_id  BIGINT   NOT NULL COMMENT '队列项',
  user_id   BIGINT   NOT NULL COMMENT '投票人',
  create_time DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (queue_id, user_id),
  CONSTRAINT fk_qvote_queue FOREIGN KEY (queue_id) REFERENCES room_queue (id) ON DELETE CASCADE,
  CONSTRAINT fk_qvote_user FOREIGN KEY (user_id) REFERENCES `user` (user_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='歌曲投票';

-- 表3c 共读书架
CREATE TABLE IF NOT EXISTS room_book (
  book_id     BIGINT       NOT NULL AUTO_INCREMENT COMMENT '书籍ID',
  room_id     BIGINT       NOT NULL COMMENT '所属房间',
  title       VARCHAR(100) NOT NULL COMMENT '书名',
  author      VARCHAR(100) DEFAULT NULL COMMENT '作者',
  file_url    VARCHAR(300) NOT NULL COMMENT '站内上传路径或外部直链（PDF/TXT）',
  file_type   VARCHAR(10)  NOT NULL COMMENT 'PDF / TXT',
  tags        VARCHAR(200) DEFAULT NULL COMMENT '标签，逗号分隔：论文,社会学,已读完',
  status      VARCHAR(20)  NOT NULL DEFAULT 'PENDING' COMMENT 'PENDING待审核/APPROVED已上架/REJECTED已拒绝',
  added_by    BIGINT       NOT NULL COMMENT '添加人',
  sort        INT          NOT NULL DEFAULT 0 COMMENT '书墙排序，小在前',
  create_time DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (book_id),
  KEY idx_book_room (room_id, sort),
  CONSTRAINT fk_book_room FOREIGN KEY (room_id) REFERENCES room (room_id),
  CONSTRAINT fk_book_user FOREIGN KEY (added_by) REFERENCES `user` (user_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='共读书架';

-- 表3d 共读个人阅读进度
CREATE TABLE IF NOT EXISTS room_read_progress (
  room_id     BIGINT       NOT NULL COMMENT '房间',
  user_id     BIGINT       NOT NULL COMMENT '读者',
  book_id     BIGINT       NOT NULL COMMENT '书籍',
  anchor_type VARCHAR(10)  NOT NULL DEFAULT 'PAGE' COMMENT 'PAGE / SCROLL',
  anchor_value DOUBLE      NOT NULL DEFAULT 0 COMMENT '页码或滚动百分比',
  page_total  INT          DEFAULT NULL COMMENT 'PDF 总页数',
  updated_at  DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (room_id, user_id, book_id),
  CONSTRAINT fk_read_room FOREIGN KEY (room_id) REFERENCES room (room_id),
  CONSTRAINT fk_read_user FOREIGN KEY (user_id) REFERENCES `user` (user_id),
  CONSTRAINT fk_read_book FOREIGN KEY (book_id) REFERENCES room_book (book_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='共读个人阅读进度';

-- 表4 房间成员表
CREATE TABLE IF NOT EXISTS room_member (
  id        BIGINT   NOT NULL AUTO_INCREMENT,
  room_id   BIGINT   NOT NULL,
  user_id   BIGINT   NOT NULL,
  join_time DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (id),
  UNIQUE KEY uk_room_user (room_id, user_id),
  KEY idx_member_user (user_id),
  CONSTRAINT fk_member_room FOREIGN KEY (room_id) REFERENCES room (room_id),
  CONSTRAINT fk_member_user FOREIGN KEY (user_id) REFERENCES `user` (user_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='房间成员表';

-- 表5 专注记录表
CREATE TABLE IF NOT EXISTS focus_record (
  focus_id   BIGINT   NOT NULL AUTO_INCREMENT COMMENT '记录ID',
  user_id    BIGINT   NOT NULL,
  room_id    BIGINT   NOT NULL,
  start_time DATETIME NOT NULL COMMENT '专注开始',
  end_time   DATETIME DEFAULT NULL COMMENT '专注结束',
  plan_minutes INT    NOT NULL DEFAULT 25 COMMENT '本轮计划时长（分钟）',
  duration   INT      DEFAULT NULL COMMENT '实际时长（分钟）',
  PRIMARY KEY (focus_id),
  UNIQUE KEY uk_room_user_start (user_id, room_id, start_time),
  KEY idx_focus_user (user_id),
  CONSTRAINT fk_focus_user FOREIGN KEY (user_id) REFERENCES `user` (user_id),
  CONSTRAINT fk_focus_room FOREIGN KEY (room_id) REFERENCES room (room_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='专注记录表';

-- 表6 共享目标表
CREATE TABLE IF NOT EXISTS goal (
  goal_id     BIGINT       NOT NULL AUTO_INCREMENT COMMENT '目标ID',
  creator_id  BIGINT       NOT NULL COMMENT '创建人',
  title       VARCHAR(100) NOT NULL COMMENT '目标名称',
  description VARCHAR(300) DEFAULT NULL COMMENT '目标说明',
  max_members INT          NOT NULL DEFAULT 20 COMMENT '人数上限',
  start_date  DATE         NOT NULL COMMENT '开始日期',
  end_date    DATE         NOT NULL COMMENT '截止日期',
  status      VARCHAR(20)  NOT NULL DEFAULT 'IN_PROGRESS' COMMENT 'IN_PROGRESS/FULL/FINISHED',
  room_id     BIGINT       DEFAULT NULL COMMENT '关联的专注自习房间',
  create_time DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (goal_id),
  KEY idx_goal_creator (creator_id),
  KEY idx_goal_room (room_id),
  CONSTRAINT fk_goal_creator FOREIGN KEY (creator_id) REFERENCES `user` (user_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='共享目标表';

-- 表7 目标成员表
CREATE TABLE IF NOT EXISTS goal_member (
  id        BIGINT   NOT NULL AUTO_INCREMENT,
  goal_id   BIGINT   NOT NULL,
  user_id   BIGINT   NOT NULL,
  join_time DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  nudge_muted TINYINT(1) NOT NULL DEFAULT 0 COMMENT '1关闭接收队友提醒/鼓励',
  PRIMARY KEY (id),
  UNIQUE KEY uk_goal_member (goal_id, user_id),
  KEY idx_gm_user (user_id),
  CONSTRAINT fk_gm_goal FOREIGN KEY (goal_id) REFERENCES goal (goal_id),
  CONSTRAINT fk_gm_user FOREIGN KEY (user_id) REFERENCES `user` (user_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='目标成员表';

-- 表8 打卡表
CREATE TABLE IF NOT EXISTS checkin (
  checkin_id  BIGINT   NOT NULL AUTO_INCREMENT COMMENT '打卡ID',
  goal_id     BIGINT   NOT NULL,
  user_id     BIGINT   NOT NULL,
  check_date  DATE     NOT NULL COMMENT '打卡日期',
  streak_days INT      NOT NULL DEFAULT 1 COMMENT '连续打卡天数',
  create_time DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (checkin_id),
  UNIQUE KEY uk_goal_user_date (goal_id, user_id, check_date),
  KEY idx_checkin_user (user_id),
  CONSTRAINT fk_checkin_goal FOREIGN KEY (goal_id) REFERENCES goal (goal_id),
  CONSTRAINT fk_checkin_user FOREIGN KEY (user_id) REFERENCES `user` (user_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='打卡表';

-- 表8b 目标每日待办（每天每目标独立，仅本人可见）
CREATE TABLE IF NOT EXISTS goal_todo (
  todo_id     BIGINT       NOT NULL AUTO_INCREMENT COMMENT '待办ID',
  goal_id     BIGINT       NOT NULL COMMENT '目标',
  user_id     BIGINT       NOT NULL COMMENT '待办归属用户',
  todo_date   DATE         NOT NULL COMMENT '待办日期',
  content     VARCHAR(100) NOT NULL COMMENT '待办内容',
  done        TINYINT(1)   NOT NULL DEFAULT 0 COMMENT '1已完成 0未完成',
  create_time DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (todo_id),
  KEY idx_gt_user_day (goal_id, user_id, todo_date),
  CONSTRAINT fk_gt_goal FOREIGN KEY (goal_id) REFERENCES goal (goal_id),
  CONSTRAINT fk_gt_user FOREIGN KEY (user_id) REFERENCES `user` (user_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='目标每日待办';

-- 表8c 目标晚间总结（每天每目标一条，仅本人可见）
CREATE TABLE IF NOT EXISTS goal_daily (
  id          BIGINT        NOT NULL AUTO_INCREMENT,
  goal_id     BIGINT        NOT NULL COMMENT '目标',
  user_id     BIGINT        NOT NULL COMMENT '总结归属用户',
  daily_date  DATE          NOT NULL COMMENT '总结日期',
  summary     VARCHAR(1000) DEFAULT NULL COMMENT '晚间总结',
  update_time DATETIME      NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (id),
  UNIQUE KEY uk_gd_goal_user_date (goal_id, user_id, daily_date),
  CONSTRAINT fk_gd_goal FOREIGN KEY (goal_id) REFERENCES goal (goal_id),
  CONSTRAINT fk_gd_user FOREIGN KEY (user_id) REFERENCES `user` (user_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='目标晚间总结';

-- 表8d 目标互相提醒 / 鼓励徽章
CREATE TABLE IF NOT EXISTS goal_nudge (
  nudge_id    BIGINT       NOT NULL AUTO_INCREMENT,
  goal_id     BIGINT       NOT NULL COMMENT '目标',
  from_id     BIGINT       NOT NULL COMMENT '发送人',
  to_id       BIGINT       NOT NULL COMMENT '接收人',
  sticker     VARCHAR(20)  NOT NULL COMMENT 'CHEER加油/STEADY稳住/SPRINT冲刺',
  content     VARCHAR(100) DEFAULT NULL COMMENT '一句话提醒',
  create_time DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (nudge_id),
  KEY idx_gn_goal (goal_id, create_time),
  KEY idx_gn_to (to_id),
  KEY idx_gn_from_day (goal_id, from_id, to_id, create_time),
  CONSTRAINT fk_gn_goal FOREIGN KEY (goal_id) REFERENCES goal (goal_id),
  CONSTRAINT fk_gn_from FOREIGN KEY (from_id) REFERENCES `user` (user_id),
  CONSTRAINT fk_gn_to FOREIGN KEY (to_id) REFERENCES `user` (user_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='目标互相提醒与鼓励';

-- 表9 举报记录表
CREATE TABLE IF NOT EXISTS report (
  report_id   BIGINT       NOT NULL AUTO_INCREMENT COMMENT '举报ID',
  reporter_id BIGINT       NOT NULL COMMENT '举报人',
  target_type VARCHAR(20)  NOT NULL COMMENT 'ROOM/POST/USER',
  target_id   BIGINT       NOT NULL COMMENT '被举报对象ID',
  category    VARCHAR(30)  NOT NULL DEFAULT '其他' COMMENT '举报标签',
  reason      VARCHAR(200) NOT NULL COMMENT '举报原因',
  status      VARCHAR(20)  NOT NULL DEFAULT 'PENDING' COMMENT 'PENDING/PROCESSING/RESOLVED/REJECTED/CLOSED',
  handle_note VARCHAR(500) DEFAULT NULL COMMENT '处理意见',
  handler_id  BIGINT       DEFAULT NULL COMMENT '处理人ID',
  create_time DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
  handle_time DATETIME     DEFAULT NULL,
  PRIMARY KEY (report_id),
  KEY idx_report_reporter (reporter_id),
  CONSTRAINT fk_report_user FOREIGN KEY (reporter_id) REFERENCES `user` (user_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='举报记录表';

-- ============================================================
-- 我的空间（迁移自 LiLinBlog，改用 MySQL）
-- ============================================================

-- 表12 空间设置表（欢迎语 / 背景 / 背景音乐）
CREATE TABLE IF NOT EXISTS space_profile (
  user_id      BIGINT       NOT NULL COMMENT '空间主人',
  welcome      VARCHAR(200) DEFAULT NULL COMMENT '欢迎语',
  bg_url       VARCHAR(200) DEFAULT NULL COMMENT '页面背景图',
  box_bg_url   VARCHAR(200) DEFAULT NULL COMMENT '内容框背景图',
  music_url    VARCHAR(200) DEFAULT NULL COMMENT '背景音乐地址',
  music_title  VARCHAR(100) DEFAULT NULL COMMENT '背景音乐名称',
  update_time  DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (user_id),
  CONSTRAINT fk_space_profile_user FOREIGN KEY (user_id) REFERENCES `user` (user_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='空间设置表';

-- 表13 空间照片墙
CREATE TABLE IF NOT EXISTS space_photo (
  photo_id    BIGINT       NOT NULL AUTO_INCREMENT COMMENT '照片ID',
  user_id     BIGINT       NOT NULL COMMENT '空间主人',
  url         VARCHAR(200) NOT NULL COMMENT '图片地址',
  description VARCHAR(60)  DEFAULT NULL COMMENT '照片描述',
  is_public   TINYINT(1)   NOT NULL DEFAULT 1 COMMENT '1公开 0私密',
  create_time DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (photo_id),
  KEY idx_space_photo_user (user_id),
  CONSTRAINT fk_space_photo_user FOREIGN KEY (user_id) REFERENCES `user` (user_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='空间照片墙';

-- 表14 空间留言板
CREATE TABLE IF NOT EXISTS space_message (
  message_id   BIGINT       NOT NULL AUTO_INCREMENT COMMENT '留言ID',
  owner_id     BIGINT       NOT NULL COMMENT '空间主人',
  from_user_id BIGINT       NOT NULL COMMENT '留言人',
  from_name    VARCHAR(50)  NOT NULL COMMENT '留言人昵称',
  content      VARCHAR(300) NOT NULL COMMENT '留言内容',
  create_time  DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (message_id),
  KEY idx_space_msg_owner (owner_id),
  CONSTRAINT fk_space_msg_owner FOREIGN KEY (owner_id) REFERENCES `user` (user_id),
  CONSTRAINT fk_space_msg_from FOREIGN KEY (from_user_id) REFERENCES `user` (user_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='空间留言板';

-- 表15 空间说说
CREATE TABLE IF NOT EXISTS space_moment (
  moment_id   BIGINT        NOT NULL AUTO_INCREMENT COMMENT '说说ID',
  user_id     BIGINT        NOT NULL COMMENT '空间主人',
  content     TEXT          NOT NULL COMMENT '正文',
  images      VARCHAR(1000) DEFAULT NULL COMMENT '配图，逗号分隔',
  location    VARCHAR(20)   DEFAULT NULL COMMENT '定位',
  weather     VARCHAR(10)   DEFAULT NULL COMMENT '天气',
  temp        VARCHAR(8)    DEFAULT NULL COMMENT '温度',
  tags        VARCHAR(200)  DEFAULT NULL COMMENT '标签，逗号分隔',
  create_time DATETIME      NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (moment_id),
  KEY idx_space_moment_user (user_id),
  CONSTRAINT fk_space_moment_user FOREIGN KEY (user_id) REFERENCES `user` (user_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='空间说说';

-- 表16 空间展示项目
CREATE TABLE IF NOT EXISTS space_project (
  project_id  BIGINT       NOT NULL AUTO_INCREMENT COMMENT '项目ID',
  user_id     BIGINT       NOT NULL COMMENT '空间主人',
  name        VARCHAR(50)  NOT NULL COMMENT '项目名称',
  url         VARCHAR(300) NOT NULL COMMENT '项目链接',
  description VARCHAR(120) DEFAULT NULL COMMENT '一句话介绍',
  create_time DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (project_id),
  KEY idx_space_project_user (user_id),
  CONSTRAINT fk_space_project_user FOREIGN KEY (user_id) REFERENCES `user` (user_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='空间展示项目';

-- 表17 空间生活条目（游戏 / 电视 / 音乐）
CREATE TABLE IF NOT EXISTS space_life (
  life_id     BIGINT        NOT NULL AUTO_INCREMENT COMMENT '条目ID',
  user_id     BIGINT        NOT NULL COMMENT '空间主人',
  group_name  VARCHAR(10)   NOT NULL COMMENT '分组：游戏/电视/音乐',
  name        VARCHAR(30)   NOT NULL COMMENT '条目名称',
  content     MEDIUMTEXT    COMMENT '正文（可含简单 HTML）',
  images      VARCHAR(1000) DEFAULT NULL COMMENT '配图，逗号分隔',
  create_time DATETIME      NOT NULL DEFAULT CURRENT_TIMESTAMP,
  update_time DATETIME      NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (life_id),
  KEY idx_space_life_user (user_id),
  CONSTRAINT fk_space_life_user FOREIGN KEY (user_id) REFERENCES `user` (user_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='空间生活条目';

-- 表18 四象限日记（每人每天一篇）
CREATE TABLE IF NOT EXISTS space_diary (
  diary_id    BIGINT      NOT NULL AUTO_INCREMENT COMMENT '日记ID',
  user_id     BIGINT      NOT NULL COMMENT '作者',
  diary_date  DATE        NOT NULL COMMENT '日记日期',
  meals       TEXT        COMMENT '三餐饮食',
  timeline    TEXT        COMMENT '时间轴',
  murmurs     TEXT        COMMENT '碎碎念',
  gratitude   TEXT        COMMENT '感恩日记',
  create_time DATETIME    NOT NULL DEFAULT CURRENT_TIMESTAMP,
  update_time DATETIME    NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (diary_id),
  UNIQUE KEY uk_space_diary_user_date (user_id, diary_date),
  CONSTRAINT fk_space_diary_user FOREIGN KEY (user_id) REFERENCES `user` (user_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='四象限日记';

-- ============================================================
-- 分级敏感词 / 发现 / 消息
-- ============================================================

-- 表19 敏感词库
CREATE TABLE IF NOT EXISTS sensitive_word (
  word_id     BIGINT      NOT NULL AUTO_INCREMENT COMMENT '词ID',
  word        VARCHAR(50) NOT NULL COMMENT '敏感词',
  level       VARCHAR(10) NOT NULL DEFAULT 'LOW' COMMENT 'LOW/MEDIUM/HIGH',
  category    VARCHAR(20) DEFAULT NULL COMMENT '分类',
  create_time DATETIME    NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (word_id),
  UNIQUE KEY uk_sensitive_word (word)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='敏感词库';

-- 表20 发现动态
CREATE TABLE IF NOT EXISTS post (
  post_id       BIGINT       NOT NULL AUTO_INCREMENT COMMENT '动态ID',
  user_id       BIGINT       NOT NULL COMMENT '作者',
  room_id       BIGINT       DEFAULT NULL COMMENT '关联房间',
  title         VARCHAR(120) DEFAULT NULL COMMENT '标题',
  category      VARCHAR(40)  DEFAULT NULL COMMENT '分类',
  tags          VARCHAR(200) DEFAULT NULL COMMENT '标签，逗号分隔，最多5个',
  content       MEDIUMTEXT   NOT NULL COMMENT '正文（富文本 HTML）',
  media_url     VARCHAR(300) DEFAULT NULL COMMENT '图片/视频地址',
  media_type    VARCHAR(10)  DEFAULT NULL COMMENT 'IMAGE/VIDEO',
  attachment_url  VARCHAR(300) DEFAULT NULL COMMENT '附件地址',
  attachment_name VARCHAR(200) DEFAULT NULL COMMENT '附件原始文件名',
  status        VARCHAR(20)  NOT NULL DEFAULT 'PENDING' COMMENT 'PENDING/APPROVED/REJECTED',
  reject_reason VARCHAR(200) DEFAULT NULL COMMENT '驳回理由',
  create_time   DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
  audit_time    DATETIME     DEFAULT NULL COMMENT '审核时间',
  PRIMARY KEY (post_id),
  KEY idx_post_user (user_id),
  KEY idx_post_room (room_id),
  KEY idx_post_status (status),
  CONSTRAINT fk_post_user FOREIGN KEY (user_id) REFERENCES `user` (user_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='发现动态';

-- 表20b 动态评论
CREATE TABLE IF NOT EXISTS post_comment (
  comment_id  BIGINT       NOT NULL AUTO_INCREMENT COMMENT '评论ID',
  post_id     BIGINT       NOT NULL COMMENT '动态',
  user_id     BIGINT       NOT NULL COMMENT '评论人',
  content     VARCHAR(500) DEFAULT NULL COMMENT '评论内容',
  pinned      TINYINT(1)   NOT NULL DEFAULT 0 COMMENT '1置顶 0普通',
  media_url   VARCHAR(300) DEFAULT NULL COMMENT '评论图片',
  media_type  VARCHAR(10)  DEFAULT NULL COMMENT 'IMAGE',
  attachment_url  VARCHAR(300) DEFAULT NULL COMMENT '评论附件',
  attachment_name VARCHAR(200) DEFAULT NULL COMMENT '附件原始文件名',
  create_time DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (comment_id),
  KEY idx_comment_post (post_id),
  KEY idx_comment_pinned (post_id, pinned, comment_id),
  CONSTRAINT fk_comment_post FOREIGN KEY (post_id) REFERENCES post (post_id),
  CONSTRAINT fk_comment_user FOREIGN KEY (user_id) REFERENCES `user` (user_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='动态评论';

-- 表20c 评论点赞
CREATE TABLE IF NOT EXISTS post_comment_like (
  comment_id BIGINT NOT NULL COMMENT '评论ID',
  user_id    BIGINT NOT NULL COMMENT '点赞用户',
  create_time DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (comment_id, user_id),
  KEY idx_comment_like_user (user_id),
  CONSTRAINT fk_comment_like_comment FOREIGN KEY (comment_id) REFERENCES post_comment (comment_id) ON DELETE CASCADE,
  CONSTRAINT fk_comment_like_user FOREIGN KEY (user_id) REFERENCES `user` (user_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='评论点赞';

-- 表20d 动态点赞
CREATE TABLE IF NOT EXISTS post_like (
  post_id     BIGINT   NOT NULL COMMENT '动态ID',
  user_id     BIGINT   NOT NULL COMMENT '点赞用户',
  create_time DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (post_id, user_id),
  KEY idx_post_like_user (user_id),
  CONSTRAINT fk_post_like_post FOREIGN KEY (post_id) REFERENCES post (post_id) ON DELETE CASCADE,
  CONSTRAINT fk_post_like_user FOREIGN KEY (user_id) REFERENCES `user` (user_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='动态点赞';

-- 表20e 动态收藏
CREATE TABLE IF NOT EXISTS post_favorite (
  post_id     BIGINT   NOT NULL COMMENT '动态ID',
  user_id     BIGINT   NOT NULL COMMENT '收藏用户',
  create_time DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (post_id, user_id),
  KEY idx_post_favorite_user (user_id),
  CONSTRAINT fk_post_favorite_post FOREIGN KEY (post_id) REFERENCES post (post_id) ON DELETE CASCADE,
  CONSTRAINT fk_post_favorite_user FOREIGN KEY (user_id) REFERENCES `user` (user_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='动态收藏';

-- 表21 私信
CREATE TABLE IF NOT EXISTS private_message (
  message_id  BIGINT       NOT NULL AUTO_INCREMENT COMMENT '私信ID',
  from_id     BIGINT       NOT NULL COMMENT '发送者',
  to_id       BIGINT       NOT NULL COMMENT '接收者',
  content     VARCHAR(500) DEFAULT NULL COMMENT '内容',
  media_url   VARCHAR(300) DEFAULT NULL COMMENT '图片地址',
  media_type  VARCHAR(10)  DEFAULT NULL COMMENT 'IMAGE',
  attachment_url  VARCHAR(300) DEFAULT NULL COMMENT '附件地址',
  attachment_name VARCHAR(200) DEFAULT NULL COMMENT '附件原始文件名',
  audio_url   VARCHAR(300) DEFAULT NULL COMMENT '语音地址',
  is_read     TINYINT(1)   NOT NULL DEFAULT 0 COMMENT '1已读 0未读',
  create_time DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (message_id),
  KEY idx_pm_from (from_id),
  KEY idx_pm_to (to_id),
  CONSTRAINT fk_pm_from FOREIGN KEY (from_id) REFERENCES `user` (user_id),
  CONSTRAINT fk_pm_to FOREIGN KEY (to_id) REFERENCES `user` (user_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='私信';

-- 表22 用户通知/公告
CREATE TABLE IF NOT EXISTS user_notice (
  notice_id   BIGINT       NOT NULL AUTO_INCREMENT COMMENT '通知ID',
  user_id     BIGINT       DEFAULT NULL COMMENT 'NULL=全体公告',
  type        VARCHAR(20)  NOT NULL DEFAULT 'SYSTEM' COMMENT 'MENTION/SYSTEM/AUDIT',
  title       VARCHAR(100) DEFAULT NULL COMMENT '公告标题',
  level       VARCHAR(20)  NOT NULL DEFAULT 'INFO' COMMENT '公告级别：INFO/WARNING/URGENT',
  content     VARCHAR(500) NOT NULL COMMENT '内容',
  link        VARCHAR(300) DEFAULT NULL COMMENT '跳转链接',
  is_read     TINYINT(1)   NOT NULL DEFAULT 0 COMMENT '1已读 0未读',
  create_time DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (notice_id),
  KEY idx_notice_user (user_id),
  CONSTRAINT fk_notice_user FOREIGN KEY (user_id) REFERENCES `user` (user_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='用户通知/公告';

-- 表23 房间聊天（支持文字与语音消息）
CREATE TABLE IF NOT EXISTS room_chat (
  chat_id     BIGINT       NOT NULL AUTO_INCREMENT COMMENT '消息ID',
  room_id     BIGINT       NOT NULL COMMENT '房间',
  user_id     BIGINT       NOT NULL COMMENT '发送者',
  type        VARCHAR(10)  NOT NULL DEFAULT 'TEXT' COMMENT 'TEXT/AUDIO/IMAGE/FILE',
  content     VARCHAR(500) DEFAULT NULL COMMENT '文字内容',
  media_url   VARCHAR(300) DEFAULT NULL COMMENT '图片地址',
  media_type  VARCHAR(10)  DEFAULT NULL COMMENT 'IMAGE',
  attachment_url  VARCHAR(300) DEFAULT NULL COMMENT '附件地址',
  attachment_name VARCHAR(200) DEFAULT NULL COMMENT '附件原始文件名',
  audio_url   VARCHAR(300) DEFAULT NULL COMMENT '语音地址',
  create_time DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (chat_id),
  KEY idx_chat_room (room_id),
  CONSTRAINT fk_chat_room FOREIGN KEY (room_id) REFERENCES room (room_id),
  CONSTRAINT fk_chat_user FOREIGN KEY (user_id) REFERENCES `user` (user_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='房间聊天';

-- 表24 房间共享白板笔迹
CREATE TABLE IF NOT EXISTS room_stroke (
  stroke_id   BIGINT      NOT NULL AUTO_INCREMENT COMMENT '笔迹ID',
  room_id     BIGINT      NOT NULL COMMENT '房间',
  user_id     BIGINT      NOT NULL COMMENT '绘制者',
  color       VARCHAR(20) NOT NULL DEFAULT '#2B2A27' COMMENT '颜色',
  width       INT         NOT NULL DEFAULT 3 COMMENT '线宽',
  points      MEDIUMTEXT  NOT NULL COMMENT '坐标点 JSON',
  create_time DATETIME    NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (stroke_id),
  KEY idx_stroke_room (room_id),
  CONSTRAINT fk_stroke_room FOREIGN KEY (room_id) REFERENCES room (room_id),
  CONSTRAINT fk_stroke_user FOREIGN KEY (user_id) REFERENCES `user` (user_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='房间共享白板笔迹';

-- 表25 用户反馈
CREATE TABLE IF NOT EXISTS feedback (
  feedback_id BIGINT       NOT NULL AUTO_INCREMENT COMMENT '反馈ID',
  user_id     BIGINT       NOT NULL COMMENT '提交人',
  content     VARCHAR(1000) NOT NULL COMMENT '反馈内容',
  status      VARCHAR(20)  NOT NULL DEFAULT 'PENDING' COMMENT 'PENDING/HANDLED',
  reply       VARCHAR(500) DEFAULT NULL COMMENT '管理员回复',
  create_time DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
  handle_time DATETIME     DEFAULT NULL COMMENT '处理时间',
  PRIMARY KEY (feedback_id),
  KEY idx_feedback_user (user_id),
  KEY idx_feedback_status (status),
  CONSTRAINT fk_feedback_user FOREIGN KEY (user_id) REFERENCES `user` (user_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='用户反馈';

-- 表26 房间储物柜
CREATE TABLE IF NOT EXISTS room_locker (
  file_id        BIGINT       NOT NULL AUTO_INCREMENT COMMENT '文件ID',
  room_id        BIGINT       NOT NULL COMMENT '房间',
  user_id        BIGINT       NOT NULL COMMENT '上传者',
  original_name  VARCHAR(200) NOT NULL COMMENT '原始文件名',
  file_path      VARCHAR(300) NOT NULL COMMENT '存储路径',
  file_size      BIGINT       NOT NULL DEFAULT 0 COMMENT '文件大小(字节)',
  download_count INT          NOT NULL DEFAULT 0 COMMENT '下载次数',
  create_time    DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (file_id),
  KEY idx_locker_room (room_id),
  CONSTRAINT fk_locker_room FOREIGN KEY (room_id) REFERENCES room (room_id),
  CONSTRAINT fk_locker_user FOREIGN KEY (user_id) REFERENCES `user` (user_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='房间储物柜文件';

-- 表27 后台操作日志
CREATE TABLE IF NOT EXISTS admin_operation_log (
  log_id      BIGINT       NOT NULL AUTO_INCREMENT,
  admin_id    BIGINT       NOT NULL,
  action      VARCHAR(80)  NOT NULL,
  target_type VARCHAR(40)  DEFAULT NULL,
  target_id   BIGINT       DEFAULT NULL,
  detail      VARCHAR(500) DEFAULT NULL,
  create_time DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (log_id),
  KEY idx_admin_log_time (create_time),
  CONSTRAINT fk_admin_log_admin FOREIGN KEY (admin_id) REFERENCES `user` (user_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='后台操作日志';

-- 空间分页背景：每个空间子页面单独设置页面背景 / 内容框背景
CREATE TABLE IF NOT EXISTS space_page_bg (
  user_id     BIGINT      NOT NULL COMMENT '空间主人',
  page_key    VARCHAR(32) NOT NULL COMMENT '页面标识：home/photos/messages/moments/projects/life/archive/diary',
  bg_url      VARCHAR(200) DEFAULT NULL COMMENT '页面背景图',
  box_bg_url  VARCHAR(200) DEFAULT NULL COMMENT '内容框背景图',
  update_time DATETIME    NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (user_id, page_key),
  CONSTRAINT fk_space_page_bg_user FOREIGN KEY (user_id) REFERENCES `user` (user_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='空间分页背景表';
