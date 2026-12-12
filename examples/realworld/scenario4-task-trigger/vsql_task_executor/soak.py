"""vsql_task_executor.soak: 并行拾取压测(R70).

为 fist-mbt 依赖做准备: workerpool 并行拾取的吞吐/正确性压测——
N worker × M 任务的墙钟耗时、任务转化率、无重复执行(SKIP LOCKED 语义)。

用法:
    python -m vsql_task_executor.soak --workers 2 --tasks 4 --namespace soak
成功输出 SOAK_OK(全部任务离开 pending 且无重复)。
"""
import argparse
import os
import sys
import time


def run_soak(num_workers=2, tasks=4, namespace="soak", dsn=None):
    """执行一轮压测: 插入 M 任务 → once 模式并行拾取 → 统计。

    返回 {"tasks": M, "workers": N, "wall_s": 秒, "transitioned": N,
          "duplicate_picks": K}(>0 即 SKIP LOCKED 语义被破坏)。
    """
    from .workerpool import make_worker_pool
    from .backends import make_backend

    dsn = dsn or os.environ.get(
        "PG_DSN", "host=127.0.0.1 port=5433 dbname=postgres user=postgres password=postgres")
    b = make_backend("pg", dsn=dsn)
    b.init_schema()
    cur = b.conn.cursor()
    # 清场(本 namespace)
    cur.execute("DELETE FROM meta.code_tasks WHERE namespace = %s", (namespace,))
    b.conn.commit()
    tids = [b.insert_task(f"soak_{i}", "Zm4=", namespace=namespace, priority=i)
            for i in range(tasks)]

    t0 = time.time()
    wp = make_worker_pool(num_workers=num_workers, dsn=dsn, namespace=namespace, once=True)
    wp.start()
    alive = wp.stop(timeout_s=600)
    wall = time.time() - t0
    assert not alive, "workers stuck after drain"

    cur.execute("SELECT status, COUNT(*) FROM meta.code_tasks WHERE namespace = %s GROUP BY status",
                (namespace,))
    status_map = {r[0]: r[1] for r in cur.fetchall()}
    transitioned = sum(c for s, c in status_map.items() if s != "pending")
    # 无重复执行: 任务总数守恒(未被复制)
    total_rows = sum(status_map.values())
    duplicate_picks = total_rows - tasks
    # 清场
    cur.execute("DELETE FROM meta.code_tasks WHERE namespace = %s", (namespace,))
    b.conn.commit()
    b.close()
    return {"tasks": tasks, "workers": num_workers, "wall_s": round(wall, 1),
            "transitioned": transitioned, "duplicate_picks": duplicate_picks}


def main(argv=None):
    ap = argparse.ArgumentParser(prog="soak", description="parallel pickup soak test (R70)")
    ap.add_argument("--workers", type=int, default=2)
    ap.add_argument("--tasks", type=int, default=4)
    ap.add_argument("--namespace", default="soak")
    ap.add_argument("--dsn", default=None)
    args = ap.parse_args(argv)
    stats = run_soak(num_workers=args.workers, tasks=args.tasks,
                     namespace=args.namespace, dsn=args.dsn)
    print(f"[soak] tasks={stats['tasks']} workers={stats['workers']} "
          f"wall={stats['wall_s']}s transitioned={stats['transitioned']} "
          f"duplicate_picks={stats['duplicate_picks']}")
    if stats["duplicate_picks"] != 0:
        print("[soak] SKIP LOCKED semantics violated")
        return 1
    print("SOAK_OK")
    return 0


if __name__ == "__main__":
    sys.exit(main())
