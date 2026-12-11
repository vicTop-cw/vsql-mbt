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
  task_name VARCHAR(128) NOT NULL UNIQUE,
  code_blob TEXT NOT NULL,
  status VARCHAR(16) NOT NULL DEFAULT 'pending',
  result TEXT,
  error_code VARCHAR(32),
  exit_code INTEGER,
  duration_ms INTEGER,
  retry_count INTEGER NOT NULL DEFAULT 0,
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  finished_at TIMESTAMP
);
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
  task_name VARCHAR(128) NOT NULL UNIQUE,
  code_blob TEXT NOT NULL,
  status VARCHAR(16) NOT NULL DEFAULT 'pending',
  result TEXT,
  error_code VARCHAR(32),
  exit_code INT,
  duration_ms INT,
  retry_count INT NOT NULL DEFAULT 0,
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  finished_at TIMESTAMP
);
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
    """StoreBackend 抽象基类(PG/SQLite 双后端, 与 fist-mbt store.mbt 同构)。"""

    def recover_stuck(self, minutes):
        raise NotImplementedError

    def pickup(self, task_id=None, limit=50):
        raise NotImplementedError

    def mark_running(self, tid):
        raise NotImplementedError

    def revert_pending(self, tid, error_code=None):
        raise NotImplementedError

    def write_back(self, tid, status, result, error_code, exit_code, duration_ms):
        raise NotImplementedError

    def schema_sql(self):
        raise NotImplementedError


class SqliteBackend(StoreBackend):
    """SQLite 后端(Python 内置 sqlite3, 零额外依赖; 单写者模型无并发拾取竞态)。"""

    def __init__(self, db_path):
        self.conn = sqlite3.connect(db_path)
        self.conn.execute("PRAGMA journal_mode=WAL")

    def schema_sql(self):
        return SCHEMA_SQLITE

    def init_schema(self):
        self.conn.executescript(SCHEMA_SQLITE)
        self.conn.commit()

    def recover_stuck(self, minutes):
        cur = self.conn.execute(
            "UPDATE code_tasks SET status = 'pending' "
            "WHERE status = 'running' AND created_at < datetime('now', ?)",
            (f"-{minutes} minutes",),
        )
        self.conn.commit()
        return cur.rowcount

    def pickup(self, task_id=None, limit=50):
        # SQLite 单写者: 无并发拾取竞态, 直接 SELECT + UPDATE(事务内)
        if task_id is not None:
            cur = self.conn.execute(
                "SELECT task_id, task_name, code_blob FROM code_tasks "
                "WHERE task_id = ? AND status = 'pending'",
                (task_id,),
            )
        else:
            cur = self.conn.execute(
                "SELECT task_id, task_name, code_blob FROM code_tasks "
                "WHERE status = 'pending' ORDER BY task_id LIMIT ?",
                (limit,),
            )
        rows = cur.fetchall()
        for tid, _name, _blob in rows:
            self.conn.execute("UPDATE code_tasks SET status = 'running' WHERE task_id = ?", (tid,))
        self.conn.commit()
        return rows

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
            "exit_code = ?, duration_ms = ? WHERE task_id = ?",
            (status, result, error_code, exit_code, duration_ms, tid),
        )
        self.conn.commit()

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
        cur = self.conn.cursor()
        cur.execute(SCHEMA_PG)
        self.conn.commit()

    def recover_stuck(self, minutes):
        cur = self.conn.cursor()
        cur.execute(
            "UPDATE meta.code_tasks SET status = 'pending' "
            f"WHERE status = 'running' AND created_at < CURRENT_TIMESTAMP - INTERVAL '{int(minutes)} minutes'"
        )
        n = cur.rowcount
        self.conn.commit()
        return n

    def pickup(self, task_id=None, limit=50):
        cur = self.conn.cursor()
        if task_id is not None:
            cur.execute(
                "SELECT task_id, task_name, code_blob FROM meta.code_tasks "
                "WHERE task_id = %s AND status = 'pending' "
                "FOR UPDATE SKIP LOCKED",
                (task_id,),
            )
        else:
            cur.execute(
                "SELECT task_id, task_name, code_blob FROM meta.code_tasks "
                f"WHERE status = 'pending' ORDER BY task_id LIMIT {int(limit)} "
                "FOR UPDATE SKIP LOCKED"
            )
        rows = cur.fetchall()
        for tid, _name, _blob in rows:
            cur.execute("UPDATE meta.code_tasks SET status = 'running' WHERE task_id = %s", (tid,))
        self.conn.commit()
        return rows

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
            "error_code = %s, exit_code = %s, duration_ms = %s WHERE task_id = %s",
            (status, result, error_code, exit_code, duration_ms, tid),
        )
        self.conn.commit()

    def close(self):
        self.conn.close()


def make_backend(kind="sqlite", **kwargs):
    """工厂: make_backend('sqlite', db_path=...) 或 make_backend('pg', dsn=...)。"""
    if kind == "sqlite":
        return SqliteBackend(kwargs.get("db_path", "vsql_tasks.db"))
    if kind == "pg":
        return PgBackend(kwargs.get("dsn"))
    raise ValueError(f"unknown backend kind: {kind} (sqlite|pg)")
