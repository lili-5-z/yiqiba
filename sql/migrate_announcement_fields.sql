-- 公告增加标题与级别；link 字段继续供审核、提及等其他通知使用。
ALTER TABLE user_notice
  ADD COLUMN title VARCHAR(100) DEFAULT NULL COMMENT '公告标题' AFTER type,
  ADD COLUMN level VARCHAR(20) NOT NULL DEFAULT 'INFO' COMMENT '公告级别：INFO/WARNING/URGENT' AFTER title;
