-- 评论互动与富媒体消息迁移
-- 执行前建议备份 post_comment、private_message、room_chat 表。
-- 1) 评论支持置顶、图片、文件
ALTER TABLE post_comment
  MODIFY content VARCHAR(500) DEFAULT NULL COMMENT '评论内容',
  ADD COLUMN pinned TINYINT(1) NOT NULL DEFAULT 0 COMMENT '1置顶 0普通',
  ADD COLUMN media_url VARCHAR(300) DEFAULT NULL COMMENT '评论图片',
  ADD COLUMN media_type VARCHAR(10) DEFAULT NULL COMMENT 'IMAGE',
  ADD COLUMN attachment_url VARCHAR(300) DEFAULT NULL COMMENT '评论附件',
  ADD COLUMN attachment_name VARCHAR(200) DEFAULT NULL COMMENT '附件原始文件名',
  ADD KEY idx_comment_pinned (post_id, pinned, comment_id);

-- 2) 评论点赞（同一用户对同一评论只能点一次）
CREATE TABLE IF NOT EXISTS post_comment_like (
  comment_id BIGINT NOT NULL COMMENT '评论ID',
  user_id    BIGINT NOT NULL COMMENT '点赞用户',
  create_time DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (comment_id, user_id),
  KEY idx_comment_like_user (user_id),
  CONSTRAINT fk_comment_like_comment FOREIGN KEY (comment_id) REFERENCES post_comment (comment_id) ON DELETE CASCADE,
  CONSTRAINT fk_comment_like_user FOREIGN KEY (user_id) REFERENCES `user` (user_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='评论点赞';

-- 3) 私信支持图片、文件、语音
ALTER TABLE private_message
  MODIFY content VARCHAR(500) DEFAULT NULL COMMENT '内容',
  ADD COLUMN media_url VARCHAR(300) DEFAULT NULL COMMENT '图片地址',
  ADD COLUMN media_type VARCHAR(10) DEFAULT NULL COMMENT 'IMAGE',
  ADD COLUMN attachment_url VARCHAR(300) DEFAULT NULL COMMENT '附件地址',
  ADD COLUMN attachment_name VARCHAR(200) DEFAULT NULL COMMENT '附件原始文件名',
  ADD COLUMN audio_url VARCHAR(300) DEFAULT NULL COMMENT '语音地址';

-- 4) 房间聊天支持图片、文件（文字/语音字段沿用）
ALTER TABLE room_chat
  ADD COLUMN media_url VARCHAR(300) DEFAULT NULL COMMENT '图片地址',
  ADD COLUMN media_type VARCHAR(10) DEFAULT NULL COMMENT 'IMAGE',
  ADD COLUMN attachment_url VARCHAR(300) DEFAULT NULL COMMENT '附件地址',
  ADD COLUMN attachment_name VARCHAR(200) DEFAULT NULL COMMENT '附件原始文件名';
