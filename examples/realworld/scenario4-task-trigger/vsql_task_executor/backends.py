"""vsql_task_executor.backends: StoreBackend 抽象(PG/SQLite 双后端, R15).

为 fist-mbt 依赖做准备: fist-mbt 的 store.mbt 有 StoreBackend trait
(memory + SQLite backends), 本包同构设计——执行器不直接碰 SQL, 经 backend 抽象。

接口(与 fist-mbt StoreBackend 对齐):
- recover_stuck(minutes): 悬挂回收(running 超阈值 → pending), 返回回收数
- pickup(task_id|None, limit): 原子拾取(FOR UPDATE SKIP LOCKED), 返回 [(task_id, name, blob)]
- mark_running(tid): 标记执行中
- revert_pending(tid): 回退 pending(预算/配额耗尽)
- write_back(tid, status, result, error_code, exit_code, duration_ms): 结果回写
- schema_sql(): 建表 SQL(双后端各一份)

SQLite 后端用 Python 内置 sqlite3(零额外依赖); PG 后端用 psycopg2(可选依赖)。
"""
import os
import io
import sqlite3

SCHEMA_SQLITE = """
CREATE TABLE IF NOT EXISTS code_tasks (
  task_id INTEGER PRIMARY KEY AUTOINCREMENT,
  task_name VARCHAR(128) NOT NULL,
  namespace VARCHAR(64) NOT NULL DEFAULT 'default',
  code_blob TEXT NOT NULL,
  status VARCHAR(16) NOT NULL DEFAULT 'pending',
  result TEXT,
  error_code VARCHAR(32),
  exit_code INTEGER,
  duration_ms INTEGER,
  retry_count INTEGER NOT NULL DEFAULT 0,
  depends_on TEXT NOT NULL DEFAULT '',
  priority INT NOT NULL DEFAULT 0,
  timeout_s INTEGER NOT NULL DEFAULT 0,
  tags TEXT NOT NULL DEFAULT '',
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  started_at TIMESTAMP,
  finished_at TIMESTAMP,
  UNIQUE(namespace, task_name)
);
CREATE INDEX IF NOT EXISTS idx_code_tasks_ns_status ON code_tasks(namespace, status);
CREATE INDEX IF NOT EXISTS idx_code_tasks_ns_prio ON code_tasks(namespace, priority, task_id);
CREATE TRIGGER IF NOT EXISTS trg_code_tasks_pending
  BEFORE INSERT ON code_tasks
BEGIN
  UPDATE code_tasks SET status = 'pending' WHERE task_id = NEW.task_id;
END;
"""

SCHEMA_PG = """
CREATE SCHEMA IF NOT EXISTS meta;
CREATE TABLE IF NOT EXISTS meta.code_tasks (
  task_id SERIAL PRIMARY KEY,
  task_name VARCHAR(128) NOT NULL,
  namespace VARCHAR(64) NOT NULL DEFAULT 'default',
  code_blob TEXT NOT NULL,
  status VARCHAR(16) NOT NULL DEFAULT 'pending',
  result TEXT,
  error_code VARCHAR(32),
  exit_code INT,
  duration_ms INT,
  retry_count INT NOT NULL DEFAULT 0,
  depends_on TEXT NOT NULL DEFAULT '',
  priority INT NOT NULL DEFAULT 0,
  timeout_s INT NOT NULL DEFAULT 0,
  tags TEXT NOT NULL DEFAULT '',
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  started_at TIMESTAMP,
  finished_at TIMESTAMP,
  UNIQUE(namespace, task_name)
);
CREATE INDEX IF NOT EXISTS idx_code_tasks_ns_status ON meta.code_tasks(namespace, status);
CREATE INDEX IF NOT EXISTS idx_code_tasks_ns_prio ON meta.code_tasks(namespace, priority, task_id);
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
"""


class StoreBackend:
    """StoreBackend 抽象基类(PG/SQLite 双后端, 与 fist-mbt store.mbt 同构)。

    R25: namespace 多租户支持——所有接口加 namespace 参数(缺省 'default'),
    与 fist-mbt 的 multi-tenant namespaces 对齐(隔离自动化运行, 不碰 default)。
    """

    def recover_stuck(self, minutes, namespace="default"):
        raise NotImplementedError

    def pickup(self, task_id=None, limit=50, namespace="default"):
        raise NotImplementedError

    def mark_running(self, tid):
        raise NotImplementedError

    def revert_pending(self, tid, error_code=None):
        raise NotImplementedError

    def write_back(self, tid, status, result, error_code, exit_code, duration_ms):
        raise NotImplementedError

    def cancel_task(self, tid, namespace="default", reason=""):
        raise NotImplementedError

    def check_tenant_quota(self, namespace, max_pending=100):
        raise NotImplementedError

    def replay_dead(self, namespace="default", task_id=None, reset_retry=True):
        raise NotImplementedError

    def insert_task(self, task_name, code_blob, namespace="default", depends_on="", priority=0, timeout_s=0, tags=""):
        raise NotImplementedError

    def batch_insert_tasks(self, tasks, namespace="default"):
        raise NotImplementedError

    def list_tasks(self, namespace="default", status=None, name_like=None,
                   limit=100, offset=0, tag=None):
        raise NotImplementedError

    def schema_sql(self):
        raise NotImplementedError


class SqliteBackend(StoreBackend):
    """SQLite 后端(Python 内置 sqlite3, 零额外依赖; 单写者模型无并发拾取竞态)。"""

    def __init__(self, db_path):
        self.conn = sqlite3.connect(db_path)
        self.conn.execute("PRAGMA journal_mode=WAL")
        # R73: 显式 busy_timeout(毫秒)——不依赖 Python sqlite3 默认 5s 隐式行为;
        # 多 worker 并发写时锁冲突等待 15s 后才报 database is locked
        self.conn.execute("PRAGMA busy_timeout = 15000")

    def schema_sql(self):
        return SCHEMA_SQLITE

    def init_schema(self):
        self.conn.executescript(SCHEMA_SQLITE)
        # R25: 幂等列迁移(namespace 列对已存在表生效; CREATE TABLE IF NOT EXISTS 是 no-op)
        try:
            self.conn.execute("ALTER TABLE code_tasks ADD COLUMN namespace VARCHAR(64) NOT NULL DEFAULT 'default'")
        except sqlite3.OperationalError:
            pass  # 列已存在
        # R97: started_at 列迁移(悬挂回收判据从 created_at 修正为拾取时间)
        try:
            self.conn.execute("ALTER TABLE code_tasks ADD COLUMN started_at TIMESTAMP")
        except sqlite3.OperationalError:
            pass
        # R26/R27: depends_on + priority 列迁移(旧表幂等加列)
        try:
            self.conn.execute("ALTER TABLE code_tasks ADD COLUMN depends_on TEXT NOT NULL DEFAULT ''")
        except sqlite3.OperationalError:
            pass
        try:
            self.conn.execute("ALTER TABLE code_tasks ADD COLUMN priority INT NOT NULL DEFAULT 0")
        except sqlite3.OperationalError:
            pass
        try:
            # R41: per-task 超时列(0=用全局缺省; >0=覆盖 build/run 超时)
            self.conn.execute("ALTER TABLE code_tasks ADD COLUMN timeout_s INTEGER NOT NULL DEFAULT 0")
        except sqlite3.OperationalError:
            pass
        try:
            # R43: tags 标签列(逗号分隔, 空=无标签; 按标签过滤用)
            self.conn.execute("ALTER TABLE code_tasks ADD COLUMN tags TEXT NOT NULL DEFAULT ''")
        except sqlite3.OperationalError:
            pass
        try:
            self.conn.execute("CREATE UNIQUE INDEX IF NOT EXISTS idx_code_tasks_ns_name ON code_tasks(namespace, task_name)")
        except sqlite3.OperationalError:
            pass
        try:
            self.conn.execute("CREATE INDEX IF NOT EXISTS idx_code_tasks_ns_status ON code_tasks(namespace, status)")
        except sqlite3.OperationalError:
            pass
        try:
            self.conn.execute("CREATE INDEX IF NOT EXISTS idx_code_tasks_ns_prio ON code_tasks(namespace, priority, task_id)")
        except sqlite3.OperationalError:
            pass
        self.conn.commit()

    def recover_stuck(self, minutes, namespace="default"):
        cur = self.conn.execute(
            "UPDATE code_tasks SET status = 'pending' "
            "WHERE status = 'running' AND namespace = ? "
            "AND COALESCE(started_at, created_at) < datetime('now', ?)",
            (namespace, f"-{minutes} minutes"),
        )
        self.conn.commit()
        return cur.rowcount

    def pickup(self, task_id=None, limit=50, namespace="default"):
        # R25: namespace 过滤(多租户隔离拾取)
        # R26: 依赖门控——depends_on 非空的任务仅当依赖全 done 才可拾取(应用层过滤, 避免 SQL 兼容面)
        # SQLite 单写者: 无并发拾取竞态, 直接 SELECT + UPDATE(事务内)
        if task_id is not None:
            cur = self.conn.execute(
                "SELECT task_id, task_name, code_blob FROM code_tasks "
                "WHERE task_id = ? AND namespace = ? AND status = 'pending'",
                (task_id, namespace),
            )
            rows = cur.fetchall()
            # R26: 单任务拾取也做依赖检查
            rows = [r for r in rows if self._deps_satisfied(r[0], namespace)]
        else:
            # R27: 优先级调度——priority 降序(高优先级先拾), task_id 升序 tiebreak(同优先级 FIFO)
            cur = self.conn.execute(
                "SELECT task_id, task_name, code_blob FROM code_tasks "
                "WHERE namespace = ? AND status = 'pending' ORDER BY priority DESC, task_id",
                (namespace,),
            )
            # R26: 应用层依赖过滤(全量取回后筛, limit 在筛后生效)
            all_rows = cur.fetchall()
            rows = []
            for r in all_rows:
                if len(rows) >= limit:
                    break
                if self._deps_satisfied(r[0], namespace):
                    rows.append(r)
        for tid, _name, _blob in rows:
            # R97: started_at 打点(悬挂回收判据)
            self.conn.execute("UPDATE code_tasks SET status = 'running', started_at = CURRENT_TIMESTAMP WHERE task_id = ?", (tid,))
        self.conn.commit()
        return rows

    def _deps_satisfied(self, tid, namespace):
        """R26: 依赖满足判定——depends_on 空=True; 否则依赖任务全 done。"""
        cur = self.conn.execute(
            "SELECT depends_on FROM code_tasks WHERE task_id = ? AND namespace = ?",
            (tid, namespace),
        )
        row = cur.fetchone()
        if not row:
            return False
        deps = (row[0] or "").strip()
        if not deps:
            return True
        dep_ids = [int(d) for d in deps.split(",") if d.strip().isdigit()]
        if not dep_ids:
            return True
        placeholders = ",".join("?" * len(dep_ids))
        cur2 = self.conn.execute(
            f"SELECT COUNT(*) FROM code_tasks WHERE task_id IN ({placeholders}) AND status != 'done'",
            dep_ids,
        )
        return cur2.fetchone()[0] == 0

    def insert_task(self, task_name, code_blob, namespace="default", depends_on="", priority=0, timeout_s=0, tags=""):
        """R25: 插入任务行(namespace 隔离); 触发器标记 pending。
        R26: depends_on 依赖声明(逗号分隔 task_id 串, 空=无依赖)。
        R27: priority 优先级(整数, 越大越先拾; 缺省 0=FIFO)。
        R41: timeout_s per-task 超时(秒, 0=用全局缺省 build 120s/run 30s)。
        R43: tags 标签(逗号分隔, 空=无标签; 按标签过滤用)。"""
        cur = self.conn.execute(
            "INSERT INTO code_tasks (task_name, namespace, code_blob, depends_on, priority, timeout_s, tags) VALUES (?, ?, ?, ?, ?, ?, ?)",
            (task_name, namespace, code_blob, depends_on, priority, timeout_s, tags),
        )
        self.conn.commit()
        return cur.lastrowid

    def batch_insert_tasks(self, tasks, namespace="default"):
        """R38: 批量插入任务行(execute_batch 单事务, 部分失败整体回滚)。

        tasks: [(task_name, code_blob, depends_on, priority), ...] 或
               [(task_name, code_blob), ...](depends_on/priority 缺省)。
               R41: 5 元组 (task_name, code_blob, depends_on, priority, timeout_s) 可选。
        返回 (inserted_count, errors): errors 为失败项列表 [(index, task_name, err), ...]。
        触发器逐行标记 pending; 全成功时单事务提交。
        """
        inserted = 0
        errors = []
        rows = []
        for i, t in enumerate(tasks):
            if len(t) == 2:
                rows.append((t[0], namespace, t[1], "", 0, 0))
            elif len(t) >= 5:
                rows.append((t[0], namespace, t[1], t[2], t[3], t[4]))
            elif len(t) >= 4:
                rows.append((t[0], namespace, t[1], t[2], t[3], 0))
            else:
                errors.append((i, t[0] if t else "?", "invalid tuple length (need 2, 4 or 5)"))
        try:
            cur = self.conn.executemany(
                "INSERT INTO code_tasks (task_name, namespace, code_blob, depends_on, priority, timeout_s) VALUES (?, ?, ?, ?, ?, ?)",
                rows,
            )
            self.conn.commit()
            inserted = len(rows) - len([e for e in errors if e[0] < len(rows)])
        except Exception as e:
            self.conn.rollback()
            errors.append((-1, "*", "batch insert failed: " + str(e)[:100]))
        return inserted, errors

    def list_tasks(self, namespace="default", status=None, name_like=None,
                   limit=100, offset=0, tag=None):
        """R39: 任务查询——namespace/status/name_like/tag 四过滤 + 分页。

        返回 [{task_id, task_name, status, priority, depends_on, retry_count,
               error_code, tags, created_at, finished_at}, ...](dict 列表, 不含 code_blob 大字段)。
        status: 精确匹配(None=全部); name_like: 子串匹配(None=不过滤);
        tag: 标签精确匹配(R43, tags 列逗号分隔含该标签即命中; None=不过滤);
        limit/offset: 分页(缺省 100/0)。
        """
        where = ["namespace = ?"]
        params = [namespace]
        if status is not None:
            where.append("status = ?")
            params.append(status)
        if name_like is not None:
            where.append("task_name LIKE ?")
            params.append("%" + name_like + "%")
        if tag is not None:
            # R43: tags 逗号分隔列含该标签(精确匹配单个标签, 防子串误命中:
            # LIKE '%,tag,%' 需先补首尾逗号——用 (',' || tags || ',') LIKE '%,tag,%')
            where.append("(',' || tags || ',') LIKE ?")
            params.append("%," + tag + ",%")
        sql = ("SELECT task_id, task_name, status, priority, depends_on, retry_count, "
               "error_code, tags, created_at, finished_at FROM code_tasks WHERE " +
               " AND ".join(where) + " ORDER BY task_id LIMIT ? OFFSET ?")
        params.extend([limit, offset])
        cur = self.conn.execute(sql, params)
        rows = cur.fetchall()
        cols = ("task_id", "task_name", "status", "priority", "depends_on",
                "retry_count", "error_code", "tags", "created_at", "finished_at")
        return [dict(zip(cols, r)) for r in rows]

    def mark_running(self, tid):
        self.conn.execute("UPDATE code_tasks SET status = 'running' WHERE task_id = ?", (tid,))
        self.conn.commit()

    def revert_pending(self, tid, error_code=None):
        if error_code:
            self.conn.execute(
                "UPDATE code_tasks SET status = 'pending', error_code = ? WHERE task_id = ?",
                (error_code, tid),
            )
        else:
            self.conn.execute("UPDATE code_tasks SET status = 'pending' WHERE task_id = ?", (tid,))
        self.conn.commit()

    def write_back(self, tid, status, result, error_code, exit_code, duration_ms):
        self.conn.execute(
            "UPDATE code_tasks SET status = ?, result = ?, error_code = ?, "
            "exit_code = ?, duration_ms = ?, finished_at = CURRENT_TIMESTAMP "
            "WHERE task_id = ? AND status != 'canceled'",
            (status, result, error_code, exit_code, duration_ms, tid),
        )
        self.conn.commit()

    def cancel_task(self, tid, namespace="default", reason=""):
        """R29: 取消任务——pending/running → canceled(进行中任务标记取消, 执行器下轮跳过)。

        状态语义: canceled 是终态(不再被拾取); 执行器拾取时已过滤(status='pending'),
        running 任务被取消后其 workdir 由执行器 finally 清理(进程组 kill 由 R10 保障)。
        """
        cur = self.conn.execute(
            "UPDATE code_tasks SET status = 'canceled', result = ?, error_code = 'canceled' "
            "WHERE task_id = ? AND namespace = ? AND status IN ('pending', 'running')",
            (f"canceled: {reason}" if reason else "canceled", tid, namespace),
        )
        n = cur.rowcount
        self.conn.commit()
        return n

    def check_tenant_quota(self, namespace, max_pending=100):
        """R30: per-tenant 配额检查——该 namespace 的 pending+running 任务数上限。

        返回 (within_quota, current_count)。超配额时执行器拒绝拾取该租户任务
        (防单租户灌入大量任务饿死其它租户)。max_pending 缺省 100。
        """
        cur = self.conn.execute(
            "SELECT COUNT(*) FROM code_tasks WHERE namespace = ? AND status IN ('pending', 'running')",
            (namespace,),
        )
        count = cur.fetchone()[0]
        return count <= max_pending, count

    def replay_dead(self, namespace="default", task_id=None, reset_retry=True):
        """R54: 死信重放——dead 任务回退 pending(人工干预重跑)。

        task_id: 指定单任务重放(None=该 namespace 全部 dead 任务);
        reset_retry: True 时重置 retry_count=0(给重放任务完整重试预算);
        返回重放的任务数。仅 dead → pending(终态守卫: 其它状态不受影响)。
        """
        if task_id is not None:
            cur = self.conn.execute(
                "UPDATE code_tasks SET status = 'pending', "
                + ("retry_count = 0, " if reset_retry else "")
                + "result = NULL, error_code = NULL WHERE task_id = ? AND namespace = ? AND status = 'dead'",
                (task_id, namespace),
            )
        else:
            cur = self.conn.execute(
                "UPDATE code_tasks SET status = 'pending', "
                + ("retry_count = 0, " if reset_retry else "")
                + "result = NULL, error_code = NULL WHERE namespace = ? AND status = 'dead'",
                (namespace,),
            )
        n = cur.rowcount
        self.conn.commit()
        return n

    def close(self):
        self.conn.close()


class PgBackend(StoreBackend):
    """PG 后端(psycopg2, 生产路径; SKIP LOCKED 并发拾取)。"""

    def __init__(self, dsn):
        import psycopg2
        self._psycopg2 = psycopg2
        self.conn = psycopg2.connect(dsn)
        self.conn.autocommit = False

    def schema_sql(self):
        return SCHEMA_PG

    def init_schema(self):
        # R25: 幂等列迁移前置(autocommit 独立执行; SCHEMA_PG 的触发器函数引用 NEW.namespace,
        # 旧表无此列时 CREATE TRIGGER/FUNCTION 会失败——必须先加列再跑 schema)
        # R26: depends_on 列也需迁移(旧表无此列致 INSERT 报 UndefinedColumn)
        # R27: priority 列也需迁移(旧表无此列致 ORDER BY priority 报错)
        self.conn.autocommit = True
        cur = self.conn.cursor()
        for stmt in (
            "ALTER TABLE meta.code_tasks ADD COLUMN namespace VARCHAR(64) NOT NULL DEFAULT 'default'",
            "ALTER TABLE meta.code_tasks ADD COLUMN depends_on TEXT NOT NULL DEFAULT ''",
            "ALTER TABLE meta.code_tasks ADD COLUMN priority INT NOT NULL DEFAULT 0",
            "ALTER TABLE meta.code_tasks ADD COLUMN timeout_s INT NOT NULL DEFAULT 0",
            "ALTER TABLE meta.code_tasks ADD COLUMN tags TEXT NOT NULL DEFAULT ''",
            "ALTER TABLE meta.code_tasks ADD COLUMN started_at TIMESTAMP",
            "CREATE UNIQUE INDEX IF NOT EXISTS idx_code_tasks_ns_name ON meta.code_tasks(namespace, task_name)",
            "CREATE INDEX IF NOT EXISTS idx_code_tasks_ns_status ON meta.code_tasks(namespace, status)",
            "CREATE INDEX IF NOT EXISTS idx_code_tasks_ns_prio ON meta.code_tasks(namespace, priority, task_id)",
        ):
            try:
                cur.execute(stmt)
            except Exception:
                pass  # 列/索引已存在(幂等)
        self.conn.autocommit = False
        cur.execute(SCHEMA_PG)
        self.conn.commit()

    def recover_stuck(self, minutes, namespace="default"):
        cur = self.conn.cursor()
        cur.execute(
            "UPDATE meta.code_tasks SET status = 'pending' "
            "WHERE status = 'running' AND namespace = %s "
            f"AND COALESCE(started_at, created_at) < CURRENT_TIMESTAMP - INTERVAL '{int(minutes)} minutes'",
            (namespace,),
        )
        n = cur.rowcount
        self.conn.commit()
        return n

    def pickup(self, task_id=None, limit=50, namespace="default"):
        # R25: namespace 过滤(多租户隔离拾取, 与 fist-mbt 对齐)
        # R26: 依赖门控——depends_on 非空的任务仅当依赖全 done 才可拾取(应用层过滤)
        cur = self.conn.cursor()
        if task_id is not None:
            cur.execute(
                "SELECT task_id, task_name, code_blob FROM meta.code_tasks "
                "WHERE task_id = %s AND namespace = %s AND status = 'pending' "
                "FOR UPDATE SKIP LOCKED",
                (task_id, namespace),
            )
            rows = cur.fetchall()
            # R26: 单任务拾取也做依赖检查
            rows = [r for r in rows if self._deps_satisfied(r[0], namespace)]
        else:
            # R27: 优先级调度——priority 降序(高优先级先拾), task_id 升序 tiebreak(同优先级 FIFO)
            cur.execute(
                "SELECT task_id, task_name, code_blob FROM meta.code_tasks "
                "WHERE namespace = %s AND status = 'pending' ORDER BY priority DESC, task_id "
                "FOR UPDATE SKIP LOCKED",
                (namespace,),
            )
            # R26: 应用层依赖过滤(SKIP LOCKED 已取回, 筛后截断 limit)
            all_rows = cur.fetchall()
            rows = []
            for r in all_rows:
                if len(rows) >= limit:
                    break
                if self._deps_satisfied(r[0], namespace):
                    rows.append(r)
        for tid, _name, _blob in rows:
            # R97: started_at 打点(悬挂回收判据)
            cur.execute("UPDATE meta.code_tasks SET status = 'running', started_at = CURRENT_TIMESTAMP WHERE task_id = %s", (tid,))
        self.conn.commit()
        return rows

    def _deps_satisfied(self, tid, namespace):
        """R26: 依赖满足判定——depends_on 空=True; 否则依赖任务全 done。"""
        cur = self.conn.cursor()
        cur.execute(
            "SELECT depends_on FROM meta.code_tasks WHERE task_id = %s AND namespace = %s",
            (tid, namespace),
        )
        row = cur.fetchone()
        if not row:
            return False
        deps = (row[0] or "").strip()
        if not deps:
            return True
        dep_ids = [int(d) for d in deps.split(",") if d.strip().isdigit()]
        if not dep_ids:
            return True
        cur.execute(
            "SELECT COUNT(*) FROM meta.code_tasks WHERE task_id = ANY(%s) AND status != 'done'",
            (dep_ids,),
        )
        return cur.fetchone()[0] == 0

    def insert_task(self, task_name, code_blob, namespace="default", depends_on="", priority=0, timeout_s=0, tags=""):
        """R25: 插入任务行(namespace 隔离); 触发器标记 pending。
        R26: depends_on 依赖声明(逗号分隔 task_id 串, 空=无依赖)。
        R27: priority 优先级(整数, 越大越先拾; 缺省 0=FIFO)。
        R41: timeout_s per-task 超时(秒, 0=用全局缺省 build 120s/run 30s)。
        R43: tags 标签(逗号分隔, 空=无标签; 按标签过滤用)。"""
        cur = self.conn.cursor()
        try:
            cur.execute(
                "INSERT INTO meta.code_tasks (task_name, namespace, code_blob, depends_on, priority, timeout_s, tags) "
                "VALUES (%s, %s, %s, %s, %s, %s, %s) RETURNING task_id",
                (task_name, namespace, code_blob, depends_on, priority, timeout_s, tags),
            )
        except self._psycopg2.errors.UniqueViolation:
            # R100: 唯一冲突→回滚, 不毒化事务(否则后续操作全部 InFailedSqlTransaction)
            self.conn.rollback()
            raise ValueError(f"duplicate task_name '{task_name}' in namespace '{namespace}'") from None
        tid = cur.fetchone()[0]
        self.conn.commit()
        return tid

    def batch_insert_tasks(self, tasks, namespace="default"):
        """R38: 批量插入任务行(execute_batch 单事务, 部分失败整体回滚)。

        tasks: [(task_name, code_blob, depends_on, priority), ...] 或
               [(task_name, code_blob), ...](depends_on/priority 缺省)。
               R41: 5 元组 (task_name, code_blob, depends_on, priority, timeout_s) 可选。
        返回 (inserted_count, errors): errors 为失败项列表 [(index, task_name, err), ...]。
        触发器逐行标记 pending; 全成功时单事务提交。
        """
        inserted = 0
        errors = []
        rows = []
        for i, t in enumerate(tasks):
            if len(t) == 2:
                rows.append((t[0], namespace, t[1], "", 0, 0))
            elif len(t) >= 5:
                rows.append((t[0], namespace, t[1], t[2], t[3], t[4]))
            elif len(t) >= 4:
                rows.append((t[0], namespace, t[1], t[2], t[3], 0))
            else:
                errors.append((i, t[0] if t else "?", "invalid tuple length (need 2, 4 or 5)"))
        cur = self.conn.cursor()
        try:
            cur.executemany(
                "INSERT INTO meta.code_tasks (task_name, namespace, code_blob, depends_on, priority, timeout_s) "
                "VALUES (%s, %s, %s, %s, %s, %s)",
                rows,
            )
            self.conn.commit()
            inserted = len(rows)
        except Exception as e:
            self.conn.rollback()
            errors.append((-1, "*", "batch insert failed: " + str(e)[:100]))
        return inserted, errors

    def list_tasks(self, namespace="default", status=None, name_like=None,
                   limit=100, offset=0, tag=None):
        """R39: 任务查询——namespace/status/name_like/tag 四过滤 + 分页(PG 版)。

        返回 [{task_id, task_name, status, priority, depends_on, retry_count,
               error_code, tags, created_at, finished_at}, ...](dict 列表, 不含 code_blob 大字段)。
        R43: tag 标签精确匹配(tags 逗号分隔含该标签即命中, 首尾补逗号防子串误命中)。
        """
        where = ["namespace = %s"]
        params = [namespace]
        if status is not None:
            where.append("status = %s")
            params.append(status)
        if name_like is not None:
            where.append("task_name LIKE %s")
            params.append("%" + name_like + "%")
        if tag is not None:
            # R43: tags 逗号分隔列含该标签(精确匹配单个标签, 防子串误命中)
            where.append("(',' || tags || ',') LIKE %s")
            params.append("%," + tag + ",%")
        sql = ("SELECT task_id, task_name, status, priority, depends_on, retry_count, "
               "error_code, tags, created_at, finished_at FROM meta.code_tasks WHERE " +
               " AND ".join(where) + " ORDER BY task_id LIMIT %s OFFSET %s")
        params.extend([limit, offset])
        cur = self.conn.cursor()
        cur.execute(sql, params)
        rows = cur.fetchall()
        cols = ("task_id", "task_name", "status", "priority", "depends_on",
                "retry_count", "error_code", "tags", "created_at", "finished_at")
        return [dict(zip(cols, r)) for r in rows]

    def mark_running(self, tid):
        cur = self.conn.cursor()
        cur.execute("UPDATE meta.code_tasks SET status = 'running' WHERE task_id = %s", (tid,))
        self.conn.commit()

    def revert_pending(self, tid, error_code=None):
        cur = self.conn.cursor()
        if error_code:
            cur.execute(
                "UPDATE meta.code_tasks SET status = 'pending', error_code = %s WHERE task_id = %s",
                (error_code, tid),
            )
        else:
            cur.execute("UPDATE meta.code_tasks SET status = 'pending' WHERE task_id = %s", (tid,))
        self.conn.commit()

    def write_back(self, tid, status, result, error_code, exit_code, duration_ms):
        cur = self.conn.cursor()
        cur.execute(
            "UPDATE meta.code_tasks SET status = %s, result = %s, "
            "error_code = %s, exit_code = %s, duration_ms = %s, "
            "finished_at = CURRENT_TIMESTAMP WHERE task_id = %s AND status != 'canceled'",
            (status, result, error_code, exit_code, duration_ms, tid),
        )
        self.conn.commit()

    def cancel_task(self, tid, namespace="default", reason=""):
        """R29: 取消任务——pending/running → canceled(进行中任务标记取消, 执行器下轮跳过)。

        状态语义: canceled 是终态(不再被拾取); 执行器拾取时已过滤(status='pending'),
        running 任务被取消后其 workdir 由执行器 finally 清理(进程组 kill 由 R10 保障)。
        """
        cur = self.conn.cursor()
        cur.execute(
            "UPDATE meta.code_tasks SET status = 'canceled', result = %s, error_code = 'canceled' "
            "WHERE task_id = %s AND namespace = %s AND status IN ('pending', 'running')",
            (f"canceled: {reason}" if reason else "canceled", tid, namespace),
        )
        n = cur.rowcount
        self.conn.commit()
        return n

    def check_tenant_quota(self, namespace, max_pending=100):
        """R30: per-tenant 配额检查——该 namespace 的 pending+running 任务数上限。

        返回 (within_quota, current_count)。超配额时执行器拒绝拾取该租户任务
        (防单租户灌入大量任务饿死其它租户)。max_pending 缺省 100。
        """
        cur = self.conn.cursor()
        cur.execute(
            "SELECT COUNT(*) FROM meta.code_tasks WHERE namespace = %s AND status IN ('pending', 'running')",
            (namespace,),
        )
        count = cur.fetchone()[0]
        return count <= max_pending, count

    def replay_dead(self, namespace="default", task_id=None, reset_retry=True):
        """R54: 死信重放——dead 任务回退 pending(人工干预重跑)。

        task_id: 指定单任务重放(None=该 namespace 全部 dead 任务);
        reset_retry: True 时重置 retry_count=0(给重放任务完整重试预算);
        返回重放的任务数。仅 dead → pending(终态守卫: 其它状态不受影响)。
        """
        cur = self.conn.cursor()
        if task_id is not None:
            cur.execute(
                "UPDATE meta.code_tasks SET status = 'pending', "
                + ("retry_count = 0, " if reset_retry else "")
                + "result = NULL, error_code = NULL WHERE task_id = %s AND namespace = %s AND status = 'dead'",
                (task_id, namespace),
            )
        else:
            cur.execute(
                "UPDATE meta.code_tasks SET status = 'pending', "
                + ("retry_count = 0, " if reset_retry else "")
                + "result = NULL, error_code = NULL WHERE namespace = %s AND status = 'dead'",
                (namespace,),
            )
        n = cur.rowcount
        self.conn.commit()
        return n

    def close(self):
        self.conn.close()


def make_backend(kind="sqlite", **kwargs):
    """工厂: make_backend('sqlite', db_path=...) 或 make_backend('pg', dsn=...)。"""
    if kind == "sqlite":
        return SqliteBackend(kwargs.get("db_path", "vsql_tasks.db"))
    if kind == "pg":
        return PgBackend(kwargs.get("dsn"))
    raise ValueError(f"unknown backend kind: {kind} (sqlite|pg)")
