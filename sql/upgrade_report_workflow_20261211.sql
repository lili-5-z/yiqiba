ALTER TABLE report
    ADD COLUMN category VARCHAR(30) NOT NULL DEFAULT '其他' COMMENT '举报标签' AFTER target_id,
    ADD COLUMN handle_note VARCHAR(500) DEFAULT NULL COMMENT '处理意见' AFTER status,
    ADD COLUMN handler_id BIGINT DEFAULT NULL COMMENT '处理人ID' AFTER handle_note;

UPDATE report SET category='其他' WHERE category IS NULL OR category='';
