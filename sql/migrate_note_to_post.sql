-- ============================================================
-- 成长笔记 → 发现动态 迁移脚本（在已有数据库上执行一次即可）
-- 幂等：重复执行不会重复加列/重复迁移数据
-- ============================================================
USE yiqiba;

-- 1) post 表新增 room_id 列
SET @has_col := (SELECT COUNT(*) FROM information_schema.COLUMNS
                 WHERE TABLE_SCHEMA = 'yiqiba' AND TABLE_NAME = 'post' AND COLUMN_NAME = 'room_id');
SET @sql := IF(@has_col = 0,
    'ALTER TABLE post ADD COLUMN room_id BIGINT DEFAULT NULL COMMENT ''关联房间'' AFTER user_id',
    'SELECT 1');
PREPARE s FROM @sql; EXECUTE s; DEALLOCATE PREPARE s;

-- 2) post 表新增 idx_post_room 索引
SET @has_idx := (SELECT COUNT(*) FROM information_schema.STATISTICS
                 WHERE TABLE_SCHEMA = 'yiqiba' AND TABLE_NAME = 'post' AND INDEX_NAME = 'idx_post_room');
SET @sql := IF(@has_idx = 0, 'ALTER TABLE post ADD KEY idx_post_room (room_id)', 'SELECT 1');
PREPARE s FROM @sql; EXECUTE s; DEALLOCATE PREPARE s;

-- 3) 动态评论表
CREATE TABLE IF NOT EXISTS post_comment (
  comment_id  BIGINT       NOT NULL AUTO_INCREMENT COMMENT '评论ID',
  post_id     BIGINT       NOT NULL COMMENT '动态',
  user_id     BIGINT       NOT NULL COMMENT '评论人',
  content     VARCHAR(500) NOT NULL COMMENT '评论内容',
  create_time DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (comment_id),
  KEY idx_comment_post (post_id),
  CONSTRAINT fk_comment_post FOREIGN KEY (post_id) REFERENCES post (post_id),
  CONSTRAINT fk_comment_user FOREIGN KEY (user_id) REFERENCES `user` (user_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='动态评论';

-- 4) 迁移已审核笔记为发现动态（按作者+标题+发布时间去重）
INSERT INTO post (user_id, room_id, title, category, tags, content, media_url, media_type,
                  status, reject_reason, create_time, audit_time)
SELECT n.user_id, n.room_id, n.title, NULL, NULL, n.content, n.image_path,
       CASE WHEN n.image_path IS NULL OR n.image_path = '' THEN NULL ELSE 'IMAGE' END,
       n.status, n.reject_reason, n.create_time, n.audit_time
FROM note n
WHERE n.status = 'APPROVED'
  AND NOT EXISTS (
      SELECT 1 FROM post p
      WHERE p.user_id = n.user_id AND p.title = n.title AND p.create_time = n.create_time
  );

-- 5) 笔记表保留但不再被业务引用（不删除物理表，降低误删风险）
