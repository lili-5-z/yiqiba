-- ============================================================
-- 共读房 v2 迁移：书架书籍 + 阅读锚点同步 + 个人阅读进度
-- 在已有 yiqiba 库上执行一次即可；schema.sql 已同步包含这些变更。
-- 若尚未执行 migrate_room_v2.sql，请先执行 v2，再执行本脚本。
-- ============================================================
USE yiqiba;

-- 同步阅读开关与锚点（NULL 读_book_id = 各读各的）
ALTER TABLE room
  ADD COLUMN read_sync       TINYINT      NOT NULL DEFAULT 0 COMMENT '共读同步阅读：0关 1开' AFTER lrc_url,
  ADD COLUMN read_book_id    BIGINT       DEFAULT NULL COMMENT '当前同步阅读的书籍ID' AFTER read_sync,
  ADD COLUMN read_anchor_type VARCHAR(10) NOT NULL DEFAULT 'PAGE' COMMENT '锚点类型：PAGE页码 / SCROLL滚动百分比' AFTER read_book_id,
  ADD COLUMN read_anchor     DOUBLE       NOT NULL DEFAULT 0 COMMENT '同步锚点值：页码或滚动百分比' AFTER read_anchor_type;

-- 书架：每间共读房一个书墙，支持上传与外链
CREATE TABLE room_book (
  book_id     BIGINT       NOT NULL AUTO_INCREMENT COMMENT '书籍ID',
  room_id     BIGINT       NOT NULL COMMENT '所属房间',
  title       VARCHAR(100) NOT NULL COMMENT '书名',
  author      VARCHAR(100) DEFAULT NULL COMMENT '作者',
  file_url    VARCHAR(300) NOT NULL COMMENT '站内上传路径或外部直链（PDF/TXT）',
  file_type   VARCHAR(10)  NOT NULL COMMENT 'PDF / TXT',
  tags        VARCHAR(200) DEFAULT NULL COMMENT '标签，逗号分隔：论文,社会学,已读完',
  status      VARCHAR(20)  NOT NULL DEFAULT 'PENDING' COMMENT 'PENDING待审核/APPROVED已上架/REJECTED已拒绝',
  added_by    BIGINT       NOT NULL COMMENT '添加人',
  sort        INT          NOT NULL DEFAULT 0 COMMENT '书墙排序，小在前',
  create_time DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (book_id),
  KEY idx_book_room (room_id, sort),
  CONSTRAINT fk_book_room FOREIGN KEY (room_id) REFERENCES room (room_id),
  CONSTRAINT fk_book_user FOREIGN KEY (added_by) REFERENCES `user` (user_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='共读书架';

-- 个人阅读进度：默认自由阅读时各读各的，停在上次页码/百分比
CREATE TABLE room_read_progress (
  room_id     BIGINT       NOT NULL COMMENT '房间',
  user_id     BIGINT       NOT NULL COMMENT '读者',
  book_id     BIGINT       NOT NULL COMMENT '书籍',
  anchor_type VARCHAR(10)  NOT NULL DEFAULT 'PAGE' COMMENT 'PAGE / SCROLL',
  anchor_value DOUBLE      NOT NULL DEFAULT 0 COMMENT '页码或滚动百分比',
  page_total  INT          DEFAULT NULL COMMENT 'PDF 总页数（SCROLL 时为空）',
  updated_at  DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (room_id, user_id, book_id),
  CONSTRAINT fk_read_room FOREIGN KEY (room_id) REFERENCES room (room_id),
  CONSTRAINT fk_read_user FOREIGN KEY (user_id) REFERENCES `user` (user_id),
  CONSTRAINT fk_read_book FOREIGN KEY (book_id) REFERENCES room_book (book_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='共读个人阅读进度';
