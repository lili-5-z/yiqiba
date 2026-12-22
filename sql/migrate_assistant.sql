-- 伴伴 AI 助手：会话与消息存储
-- 未登录访客用 visitor_key 隔离会话，登录用户用 user_id 隔离。

SET NAMES utf8mb4;

CREATE TABLE IF NOT EXISTS ai_chat_session (
    session_id  BIGINT AUTO_INCREMENT PRIMARY KEY,
    user_id     BIGINT NOT NULL DEFAULT 0 COMMENT '登录用户ID，0=访客',
    visitor_key VARCHAR(64) NOT NULL DEFAULT '' COMMENT '访客标识(cookie)，登录用户为空',
    title       VARCHAR(80) NOT NULL DEFAULT '新对话',
    created_at  DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at  DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    INDEX idx_ai_session_owner (user_id, visitor_key, updated_at)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='伴伴-聊天会话';

CREATE TABLE IF NOT EXISTS ai_chat_message (
    message_id      BIGINT AUTO_INCREMENT PRIMARY KEY,
    session_id      BIGINT NOT NULL,
    role            VARCHAR(16) NOT NULL COMMENT 'USER / ASSISTANT',
    content         TEXT NOT NULL,
    recommendations TEXT NULL COMMENT '目标/房间推荐 JSON 数组',
    mode            VARCHAR(16) NOT NULL DEFAULT 'ai' COMMENT 'ai=智谱, keyword=降级关键词',
    created_at      DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    INDEX idx_ai_msg_session (session_id, message_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='伴伴-聊天消息';
