-- 后台重构与账号模型迁移
-- 执行前请备份 user、post、post_comment、room 表。

ALTER TABLE `user`
  ADD COLUMN email VARCHAR(120) DEFAULT NULL COMMENT '邮箱（可选，唯一）',
  ADD COLUMN status VARCHAR(20) NOT NULL DEFAULT 'ENABLED' COMMENT 'ENABLED/DISABLED',
  ADD COLUMN last_login DATETIME DEFAULT NULL COMMENT '最后登录时间',
  ADD UNIQUE KEY uk_user_email (email);

-- 旧学号只有在格式合法时才迁移为邮箱，避免把学号伪装成邮箱。
UPDATE `user`
SET email = student_no
WHERE student_no REGEXP '^[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\\.[A-Za-z]{2,}$';

-- 取消审核员角色：原审核员降为普通用户，管理员仍为 ADMIN。
UPDATE `user` SET role='USER' WHERE role='AUDITOR';

-- 旧字段不再参与业务，迁移完成后移除。
ALTER TABLE `user` DROP COLUMN student_no, DROP COLUMN verify_status;

-- 公开内容作者承接账号：不可登录，不进入普通用户统计。
INSERT INTO `user` (username,password,nickname,role,status,create_time)
SELECT '__deleted_user__',
       '$2a$10$OCdeEA8OCMYaEHW7gO0naOLOpqVqTfrPLAgYtWrLYuHZl2XxKgr9C',
       '已注销用户','USER','DISABLED',NOW()
WHERE NOT EXISTS (SELECT 1 FROM `user` WHERE username='__deleted_user__');

CREATE TABLE IF NOT EXISTS admin_operation_log (
  log_id BIGINT NOT NULL AUTO_INCREMENT,
  admin_id BIGINT NOT NULL,
  action VARCHAR(80) NOT NULL,
  target_type VARCHAR(40) DEFAULT NULL,
  target_id BIGINT DEFAULT NULL,
  detail VARCHAR(500) DEFAULT NULL,
  create_time DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (log_id),
  KEY idx_admin_log_time (create_time),
  CONSTRAINT fk_admin_log_admin FOREIGN KEY (admin_id) REFERENCES `user` (user_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='后台操作日志';
