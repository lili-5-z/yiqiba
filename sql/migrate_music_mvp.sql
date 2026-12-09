-- ============================================================
-- 听歌房 MVP 迁移：歌单点歌去重 + 投票
-- 可重复执行；schema.sql 已同步包含这些变更。
-- ============================================================
USE yiqiba;

-- 先清掉历史重复（若存在），再补唯一约束
DELETE q1 FROM room_queue q1
JOIN room_queue q2 ON q1.room_id = q2.room_id AND q1.media_url = q2.media_url AND q1.id > q2.id;

SET @sql = (SELECT IF(COUNT(*) = 0,
    'ALTER TABLE room_queue ADD UNIQUE KEY uk_queue_room_media (room_id, media_url)',
    'SELECT 1')
  FROM information_schema.STATISTICS
  WHERE TABLE_SCHEMA = 'yiqiba' AND TABLE_NAME = 'room_queue' AND INDEX_NAME = 'uk_queue_room_media');
PREPARE stmt FROM @sql;
EXECUTE stmt;
DEALLOCATE PREPARE stmt;

CREATE TABLE IF NOT EXISTS room_queue_vote (
  queue_id  BIGINT   NOT NULL COMMENT '队列项',
  user_id   BIGINT   NOT NULL COMMENT '投票人',
  create_time DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (queue_id, user_id),
  CONSTRAINT fk_qvote_queue FOREIGN KEY (queue_id) REFERENCES room_queue (id) ON DELETE CASCADE,
  CONSTRAINT fk_qvote_user FOREIGN KEY (user_id) REFERENCES `user` (user_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='歌曲投票';
