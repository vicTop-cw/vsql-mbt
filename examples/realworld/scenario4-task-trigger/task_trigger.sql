-- 场景4: PG 任务表触发器 + 行内压缩 MoonBit 代码 + 执行器编译执行
--
-- 架构(PG 原生触发器无法直接跑 shell, 采用触发器记录 pending + 执行器轮询):
--   1. meta.code_tasks 表: task_id / code_blob(base64 gzip mbt) / status / result
--   2. AFTER INSERT 触发器: 新行 → status='pending'(仅标记, 不执行)
--   3. 执行器(run_task_executor.py): 轮询 pending → 解压 code_blob →
--      建临时 MoonBit 项目 → moon build → 执行 → 回写 result/status
--
-- 这模拟了"任务表记录行里直接写压缩后的 MoonBit 代码,
-- 执行到此行时直接解压建立临时项目编译并执行然后拿到结果"。

CREATE SCHEMA IF NOT EXISTS meta;

CREATE TABLE IF NOT EXISTS meta.code_tasks (
  task_id SERIAL PRIMARY KEY,
  task_name VARCHAR(128) NOT NULL UNIQUE,   -- R2: 重名任务唯一约束(缺口5)
  code_blob TEXT NOT NULL,               -- base64(gzip(mbt 源码))
  status VARCHAR(16) NOT NULL DEFAULT 'pending',  -- pending/running/done/failed
  result TEXT,                          -- 执行结果(stdout 或错误)
  -- R7: 结果结构化(错误码分类/退出码/耗时/重试计数)
  error_code VARCHAR(32),                -- build_fail/run_fail/decompress_fail/timeout/size_limit/none
  exit_code INT,                        -- 子进程 returncode(null=未执行到)
  duration_ms INT,                     -- 执行耗时毫秒(性能演化基线)
  retry_count INT NOT NULL DEFAULT 0,   -- 重试计数(瞬时失败自动重试依据)
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  finished_at TIMESTAMP
);

-- 触发器: 新行标记 pending(执行器轮询拾取)
CREATE OR REPLACE FUNCTION meta.mark_task_pending() RETURNS TRIGGER AS $$
BEGIN
  NEW.status := 'pending';
  RETURN NEW;
END;
$$ LANGUAGE plpgsql;

DROP TRIGGER IF EXISTS trg_code_tasks_pending ON meta.code_tasks;
CREATE TRIGGER trg_code_tasks_pending
  BEFORE INSERT ON meta.code_tasks
  FOR EACH ROW
  EXECUTE FUNCTION meta.mark_task_pending();

-- 执行器状态更新触发器(可选: done/failed 时记 finished_at)
CREATE OR REPLACE FUNCTION meta.stamp_finished() RETURNS TRIGGER AS $$
BEGIN
  IF NEW.status IN ('done', 'failed') AND OLD.status NOT IN ('done', 'failed') THEN
    NEW.finished_at := CURRENT_TIMESTAMP;
  END IF;
  RETURN NEW;
END;
$$ LANGUAGE plpgsql;

DROP TRIGGER IF EXISTS trg_code_tasks_finished ON meta.code_tasks;
CREATE TRIGGER trg_code_tasks_finished
  BEFORE UPDATE ON meta.code_tasks
  FOR EACH ROW
  EXECUTE FUNCTION meta.stamp_finished();
