-- 我的空间：按页面（主页 / 照片墙 / 留言板 / 说说 / 项目 / 生活 / 归档 / 日记）分别保存背景
CREATE TABLE IF NOT EXISTS space_page_bg (
  user_id     BIGINT      NOT NULL COMMENT '空间主人',
  page_key    VARCHAR(32) NOT NULL COMMENT '页面标识：home/photos/messages/moments/projects/life/archive/diary',
  bg_url      VARCHAR(200) DEFAULT NULL COMMENT '页面背景图',
  box_bg_url  VARCHAR(200) DEFAULT NULL COMMENT '内容框背景图',
  update_time DATETIME    NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (user_id, page_key),
  CONSTRAINT fk_space_page_bg_user FOREIGN KEY (user_id) REFERENCES `user` (user_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='空间分页背景表';
