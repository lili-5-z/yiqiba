-- 动态点赞与收藏迁移
-- 执行前建议备份 post 表。
-- 1) 动态点赞（同一用户对同一动态只能点一次）
CREATE TABLE IF NOT EXISTS post_like (
  post_id     BIGINT   NOT NULL COMMENT '动态ID',
  user_id     BIGINT   NOT NULL COMMENT '点赞用户',
  create_time DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (post_id, user_id),
  KEY idx_post_like_user (user_id),
  CONSTRAINT fk_post_like_post FOREIGN KEY (post_id) REFERENCES post (post_id) ON DELETE CASCADE,
  CONSTRAINT fk_post_like_user FOREIGN KEY (user_id) REFERENCES `user` (user_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='动态点赞';

-- 2) 动态收藏（同一用户对同一动态只能收藏一次）
CREATE TABLE IF NOT EXISTS post_favorite (
  post_id     BIGINT   NOT NULL COMMENT '动态ID',
  user_id     BIGINT   NOT NULL COMMENT '收藏用户',
  create_time DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (post_id, user_id),
  KEY idx_post_favorite_user (user_id),
  CONSTRAINT fk_post_favorite_post FOREIGN KEY (post_id) REFERENCES post (post_id) ON DELETE CASCADE,
  CONSTRAINT fk_post_favorite_user FOREIGN KEY (user_id) REFERENCES `user` (user_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='动态收藏';
