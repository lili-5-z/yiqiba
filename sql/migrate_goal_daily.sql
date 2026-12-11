-- 目标每日闭环：待办 + 晚间总结
-- 每日每目标独立记录，仅本人可见；历史天只读回看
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
