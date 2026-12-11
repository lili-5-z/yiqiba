-- 共享目标与专注自习房间关联迁移
-- 目标创建时自动建一个 FOCUS 房间，goal.room_id 指向该房间
ALTER TABLE goal
  ADD COLUMN room_id BIGINT DEFAULT NULL COMMENT '关联的专注自习房间',
  ADD KEY idx_goal_room (room_id);
