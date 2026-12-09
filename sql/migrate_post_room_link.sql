-- 修复历史动态：标签里写了房间名（可带 # 前缀）却没关联上房间的记录
-- 说明：新发布的动态已由 PostService 在发布时自动关联，这里只是一次性回填
UPDATE post p
JOIN room r
  ON FIND_IN_SET(r.title, REPLACE(REPLACE(p.tags, ', ', ','), '#', '')) > 0
SET p.room_id = r.room_id
WHERE p.room_id IS NULL
  AND p.tags IS NOT NULL
  AND p.tags <> ''
  AND r.status IN ('APPROVED', 'IN_PROGRESS');
