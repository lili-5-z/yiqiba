-- ============================================================
-- 恢复内容审核员角色 AUDITOR（可重复执行）
-- 审核员可进入后台处理内容审核、房间审核与举报，
-- 不能访问用户管理、操作日志、敏感词库、公告、反馈与导出。
-- ============================================================
USE yiqiba;

ALTER TABLE `user`
  MODIFY role VARCHAR(20) NOT NULL DEFAULT 'USER' COMMENT 'USER/AUDITOR/ADMIN';

-- 演示账号 auditor / 123456，已存在则跳过
INSERT INTO `user` (username, password, email, nickname, role, status, create_time)
SELECT 'auditor',
       '$2a$10$OCdeEA8OCMYaEHW7gO0naOLOpqVqTfrPLAgYtWrLYuHZl2XxKgr9C',
       'auditor@yiqiba.local',
       '内容审核员',
       'AUDITOR',
       'ENABLED',
       NOW()
FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM `user` WHERE username = 'auditor');
