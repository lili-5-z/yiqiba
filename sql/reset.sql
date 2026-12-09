-- ============================================================
-- 彻底重置数据库（危险！会删除 yiqiba 库中的所有数据）
-- 只在需要恢复干净初始状态时使用；之后依次执行 schema.sql、data.sql、migrate_read.sql
-- ============================================================
DROP DATABASE IF EXISTS yiqiba;
CREATE DATABASE yiqiba DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci;
USE yiqiba;
