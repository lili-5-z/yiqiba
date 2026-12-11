-- 目标互相提醒 / 鼓励徽章
-- 成员之间每天最多互相提醒 3 次，可在目标页一键关闭接收
ALTER TABLE goal_member
  ADD COLUMN nudge_muted TINYINT(1) NOT NULL DEFAULT 0 COMMENT '1关闭接收队友提醒/鼓励';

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
