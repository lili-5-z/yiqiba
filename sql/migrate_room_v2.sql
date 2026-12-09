-- ============================================================
-- 房间 v2 迁移：控场模型 + 唱片机歌词 + 歌曲队列
-- 在已有 yiqiba 库上执行一次即可；schema.sql 已同步包含这些变更。
-- ============================================================
USE yiqiba;

-- 控场者：NULL=默认房主控场；四类房间通用（影院换片/共读带读/唱片机切歌）
ALTER TABLE room
  ADD COLUMN controller_id BIGINT DEFAULT NULL COMMENT '控场者，NULL=房主' AFTER owner_id,
  ADD COLUMN lrc_url VARCHAR(300) DEFAULT NULL COMMENT '歌词文件地址(.lrc)' AFTER content_title,
  ADD CONSTRAINT fk_room_controller FOREIGN KEY (controller_id) REFERENCES `user` (user_id);

-- 歌曲队列（MUSIC 房，第 2 期唱片机使用）
CREATE TABLE room_queue (
  id         BIGINT       NOT NULL AUTO_INCREMENT COMMENT '队列项ID',
  room_id    BIGINT       NOT NULL COMMENT '房间',
  media_url  VARCHAR(300) NOT NULL COMMENT '音频直链或 bilibili:BVxxx',
  title      VARCHAR(100) DEFAULT NULL COMMENT '曲名',
  sort       INT          NOT NULL DEFAULT 0 COMMENT '播放顺序，小在前',
  added_by   BIGINT       NOT NULL COMMENT '添加人',
  create_time DATETIME    NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (id),
  KEY idx_queue_room (room_id, sort),
  CONSTRAINT fk_queue_room FOREIGN KEY (room_id) REFERENCES room (room_id),
  CONSTRAINT fk_queue_user FOREIGN KEY (added_by) REFERENCES `user` (user_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='房间歌曲队列';
