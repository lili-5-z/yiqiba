-- 性能优化：列表/发现页高频查询索引（2026-12-22）
-- MySQL 8.0；脚本可重复执行（通过 information_schema 判断索引是否存在）。
-- 1) 发现页：WHERE status='APPROVED' ORDER BY post_id DESC LIMIT/OFFSET 与 COUNT(*)，
--    复合索引同时覆盖过滤与排序，避免 filesort。
-- 2) 房间列表：WHERE status IN ('APPROVED','IN_PROGRESS') 的分页与计数。
-- 3) post.idx_post_status 已被 (status, post_id) 最左前缀覆盖，删除以减少写入维护成本。

SET NAMES utf8mb4;

SET @sql := (SELECT IF(
    (SELECT COUNT(*) FROM information_schema.statistics
     WHERE table_schema = DATABASE() AND table_name = 'post' AND index_name = 'idx_post_status_id') = 0,
    'ALTER TABLE post ADD INDEX idx_post_status_id (status, post_id)',
    'SELECT ''idx_post_status_id already exists'''));
PREPARE stmt FROM @sql; EXECUTE stmt; DEALLOCATE PREPARE stmt;

SET @sql := (SELECT IF(
    (SELECT COUNT(*) FROM information_schema.statistics
     WHERE table_schema = DATABASE() AND table_name = 'room' AND index_name = 'idx_room_status_id') = 0,
    'ALTER TABLE room ADD INDEX idx_room_status_id (status, room_id)',
    'SELECT ''idx_room_status_id already exists'''));
PREPARE stmt FROM @sql; EXECUTE stmt; DEALLOCATE PREPARE stmt;

SET @sql := (SELECT IF(
    (SELECT COUNT(*) FROM information_schema.statistics
     WHERE table_schema = DATABASE() AND table_name = 'post' AND index_name = 'idx_post_status') > 0,
    'ALTER TABLE post DROP INDEX idx_post_status',
    'SELECT ''idx_post_status already dropped'''));
PREPARE stmt FROM @sql; EXECUTE stmt; DEALLOCATE PREPARE stmt;
