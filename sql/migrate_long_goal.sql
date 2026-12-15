-- 目标页轮播：个人自定义长期目标（绑定账号，每个用户一条）
CREATE TABLE IF NOT EXISTS user_long_goal (
  id          BIGINT       NOT NULL AUTO_INCREMENT COMMENT '主键',
  user_id     BIGINT       NOT NULL COMMENT '归属用户',
  title       VARCHAR(60)  NOT NULL COMMENT '目标名称',
  content     VARCHAR(500) DEFAULT NULL COMMENT '文字内容',
  image_url   VARCHAR(300) DEFAULT NULL COMMENT '上传图片站内地址',
  create_time DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
  update_time DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (id),
  UNIQUE KEY uk_ulg_user (user_id),
  CONSTRAINT fk_ulg_user FOREIGN KEY (user_id) REFERENCES `user` (user_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='个人自定义长期目标';
