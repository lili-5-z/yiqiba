-- 房间封禁期限：NULL 表示永久封禁，到期后由系统查询时自动解除。
ALTER TABLE room
  ADD COLUMN ban_until DATETIME DEFAULT NULL COMMENT '封禁截止时间，NULL=永久封禁' AFTER reject_reason;
