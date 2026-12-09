-- 番茄钟支持自定义单轮时长：记录本轮计划分钟数，用于倒计时恢复与超时结算
ALTER TABLE focus_record
  ADD COLUMN plan_minutes INT NOT NULL DEFAULT 25 COMMENT '本轮计划时长（分钟）' AFTER end_time;

-- 历史未结束的记录按 25 分钟补一个计划值，避免结算时取不到
UPDATE focus_record SET plan_minutes = 25 WHERE plan_minutes IS NULL OR plan_minutes <= 0;
