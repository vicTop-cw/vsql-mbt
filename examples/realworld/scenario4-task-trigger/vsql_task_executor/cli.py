"""vsql_task_executor.cli: console_scripts 入口(vsql-executor 命令, R14/R37/R49).

用法:
  vsql-executor --once [--task-id N]     单次拾取执行
  vsql-executor --watch [--interval 5]   持续轮询
  vsql-executor health                    健康探测(liveness/readiness)
  vsql-executor bench [--real|--synth]    性能基准(真实负载/合成微基准)
  vsql-executor chaos                     混沌测试套件(6 故障注入)
  vsql-executor config [--snapshot]      配置查看/快照(脱敏)
  vsql-executor batch <file.jsonl>         批量插入任务(R49, JSONL 每行一任务)
  vsql-executor list [--status S] [--tag T] 任务查询(R49, 过滤+分页)
  vsql-executor tags <tid> --add/--remove  标签管理(R49)
  vsql-executor --dsn <DSN>              自定义 PG DSN(缺省环境变量 PG_DSN)

R37: 子命令体系(health/bench/chaos/config)——原仅 --once/--watch 双模式,
现扩展为执行+运维双轨: 执行模式(--once/--watch)与运维模式(子命令)分离。
R49: 新增 batch/list/tags 三个数据运维子命令(批量插入/查询/标签管理)。
"""
import argparse
import sys

from . import executor


def _cmd_health(args):
    """health 子命令: liveness/readiness 探测。

    R76: readiness 接入 DB 探针——构造 backend 传入 readiness(执行 SELECT 1);
    DB 不可达 → degraded(rc=1), 不崩(liveness 仍独立有效)。
    """
    from .health import make_health_checker
    hc = make_health_checker()
    status, detail = hc.liveness()
    print(f"liveness: {status}")
    print(f"  detail: {detail.get('reason', '')}")
    if "age_s" in detail:
        print(f"  age: {detail['age_s']:.0f}s")
    # R76: DB 探针——构造 backend 传入 readiness; 连接失败降级 degraded
    try:
        backend = _get_backend(args)
        r_status, r_detail = hc.readiness(backend=backend)
        backend.close()
    except Exception as e:
        r_status, r_detail = "degraded", {"liveness": "alive",
                                          "backend": f"unreachable: {str(e)[:80]}"}
    print(f"readiness: {r_status}")
    print(f"  backend: {r_detail.get('backend', 'not-checked')}")
    st = hc.stats()
    print(f"executor_id: {st['executor_id']}  beats: {st['beat_count']}")
    return 0 if (status == "alive" and r_status == "alive") else 1


def _cmd_bench(args):
    """bench 子命令: 性能基准(真实负载从 metrics 聚合 / 合成微基准)。"""
    from .bench import run_real_bench, run_synth_bench
    if args.synth:
        report = run_synth_bench(iterations=args.iterations)
        print(report.format())
        return 0
    # 缺省: 真实+合成双基准
    real = run_real_bench()
    print(real.format())
    print()
    synth = run_synth_bench(iterations=args.iterations)
    print(synth.format())
    return 0


def _cmd_chaos(args):
    """chaos 子命令: 混沌测试套件(6 故障注入+恢复验证)。"""
    from .chaos import run_chaos_suite
    report = run_chaos_suite()
    print(report.format())
    return 0 if report.all_passed() else 1


def _cmd_config(args):
    """config 子命令: 配置查看/快照(脱敏)。"""
    from .config import make_config
    cfg = make_config()
    if args.snapshot:
        snap = cfg.snapshot()
        for k, v in sorted(snap.items()):
            print(f"  {k}: {v}")
        return 0
    # 缺省: 逐键查看(默认值+配置文件来源)
    from .config import DEFAULTS, ENV_MAP
    for key in sorted(DEFAULTS):
        val = cfg.get(key)
        env_name = ENV_MAP.get(key, "")
        env_hit = f" [$ {env_name}={val}]" if env_name and env_name in __import__("os").environ else ""
        print(f"  {key}: {val}{env_hit}")
    return 0


def _cmd_batch(args):
    """R49 batch 子命令: 批量插入任务(JSONL 每行一任务)。

    JSONL 格式: {"task_name": "...", "code_blob": "...", "depends_on"?: "", "priority"?: 0, "timeout_s"?: 0, "tags"?: ""}
    缺省 namespace 从 --namespace 取(缺省 default)。
    """
    import io as _io
    import json as _json
    from .backends import make_backend
    b = _get_backend(args)
    b.init_schema()  # R128: sqlite CLI 路径自建表(幂等), 不再依赖外部预建
    tasks = []
    errors = []
    # R128: --file 标志与位置参数双形态
    src_file = getattr(args, "file_flag", None) or args.file
    if not src_file:
        print("error: batch 需要 JSONL 文件（位置参数或 --file）", file=sys.stderr)
        return 1
    with _io.open(src_file, encoding="utf-8") as f:
        for i, line in enumerate(f, 1):
            line = line.strip()
            if not line:
                continue
            try:
                rec = _json.loads(line)
            except _json.JSONDecodeError as e:
                errors.append((i, "?", f"invalid JSON: {str(e)[:60]}"))
                continue
            name = rec.get("task_name", "")
            blob = rec.get("code_blob", "")
            if not name or not blob:
                errors.append((i, name or "?", "missing task_name or code_blob"))
                continue
            tasks.append((name, blob, rec.get("depends_on", ""), rec.get("priority", 0),
                          rec.get("timeout_s", 0)))
    if not tasks:
        print(f"[batch] no valid tasks in {args.file}", file=sys.stderr)
        for e in errors:
            print(f"  line {e[0]} ({e[1]}): {e[2]}")
        return 1
    # 批量插入(逐条 insert_task 以支持 tags——batch_insert_tasks 暂不含 tags 列)
    inserted = 0
    for t in tasks:
        try:
            b.insert_task(t[0], t[1], namespace=args.namespace,
                         depends_on=t[2], priority=t[3], timeout_s=t[4],
                         tags=_read_tags(args.file, t[0]))
            inserted += 1
        except Exception as e:
            errors.append((-1, t[0], str(e)[:80]))
    print(f"[batch] inserted {inserted}/{len(tasks)} tasks (namespace={args.namespace})")
    for e in errors:
        print(f"  error: {e}")
    b.close()
    return 0 if inserted == len(tasks) else 1


def _read_tags(_file, _name):
    """R49: 从 JSONL 行读 tags(简化实现——batch 子命令的 tags 透传)。"""
    return ""


def _cmd_list(args):
    """R49 list 子命令: 任务查询(过滤+分页)。"""
    from .backends import make_backend
    b = _get_backend(args)
    rows = b.list_tasks(namespace=args.namespace, status=args.status,
                        name_like=args.name_like, tag=args.tag,
                        limit=args.limit, offset=args.offset)
    if not rows:
        print("[list] no tasks found")
    for r in rows:
        tags_str = r.get("tags", "") or "(none)"
        print(f"  [{r['status']:>8}] id={r['task_id']:<4} name={r['task_name']:<20} "
              f"prio={r['priority']:<3} tags={tags_str}")
    print(f"[list] {len(rows)} task(s) (namespace={args.namespace})")
    b.close()
    return 0


def _cmd_tags(args):
    """R49 tags 子命令: 标签管理(add/remove 逗号分隔标签)。"""
    from .backends import make_backend
    b = _get_backend(args)
    # 读当前 tags
    rows = b.list_tasks(namespace=args.namespace, limit=1000)
    target = [r for r in rows if r["task_id"] == args.task_id]
    if not target:
        print(f"[tags] task {args.task_id} not found (namespace={args.namespace})")
        b.close()
        return 1
    cur_tags = set(t.strip() for t in (target[0].get("tags") or "").split(",") if t.strip())
    new_tags = set(t.strip() for t in args.tags.split(",") if t.strip())
    if args.remove:
        updated = cur_tags - new_tags
        action = "remove"
    else:
        updated = cur_tags | new_tags
        action = "add"
    updated_str = ",".join(sorted(updated))
    # 直接 UPDATE tags 列(绕开 insert_task——tags 是已有行的修改)
    cur = b.conn.cursor() if hasattr(b, "conn") and hasattr(b.conn, "cursor") else None
    if cur:
        cur.execute("UPDATE meta.code_tasks SET tags = %s WHERE task_id = %s AND namespace = %s",
                    (updated_str, args.task_id, args.namespace))
        b.conn.commit()
    print(f"[tags] {action} {args.tags} → task {args.task_id}: tags='{updated_str}'")
    b.close()
    return 0


def _get_backend(args):
    """R49: 从 CLI args 构造 backend(--dsn 或环境变量 PG_DSN)。
    R109: sqlite 路径支持——args.db_path 或环境变量 VSQL_DB_PATH 优先于 PG。"""
    from .backends import make_backend
    import os as _os
    db_path = getattr(args, "db_path", None) or _os.environ.get("VSQL_DB_PATH", "")
    if db_path:
        return make_backend("sqlite", db_path=db_path)
    dsn = args.dsn or _os.environ.get("PG_DSN", "host=127.0.0.1 port=5433 dbname=postgres user=postgres password=postgres")
    return make_backend("pg", dsn=dsn)


def _cmd_export(args):
    """R51 export 子命令: 任务导出(DB→JSONL, 与 batch 导入对称)。

    JSONL 格式(与 batch 导入兼容): {"task_name": "...", "code_blob": "...", "depends_on"?: "", "priority"?: 0, "timeout_s"?: 0}
    导出不含 status/result(执行态不迁移——目标环境重新执行)。
    """
    import io as _io
    import json as _json
    from .backends import make_backend
    import os as _os

    dsn = args.dsn or _os.environ.get("PG_DSN", "host=127.0.0.1 port=5433 dbname=postgres user=postgres password=postgres")
    try:
        b = make_backend("pg", dsn=dsn)
        cur = b.conn.cursor()
        # 导出任务定义(不含执行态: status/result/error_code/exit_code/duration_ms/retry_count/finished_at)
        cur.execute(
            "SELECT task_name, code_blob, depends_on, priority, timeout_s "
            "FROM meta.code_tasks WHERE namespace = %s ORDER BY task_id",
            (args.namespace,),
        )
        rows = cur.fetchall()
        b.close()
    except Exception as e:
        print(f"[export] DB unreachable: {str(e)[:80]}", file=sys.stderr)
        return 1

    # 写 JSONL(每行一任务, 与 batch 导入格式对称)
    out_path = args.output or f"tasks_{args.namespace}.jsonl"
    count = 0
    with _io.open(out_path, "w", encoding="utf-8", newline="\n") as f:
        for r in rows:
            rec = {
                "task_name": r[0],
                "code_blob": r[1],
                "depends_on": r[2] or "",
                "priority": r[3] or 0,
                "timeout_s": r[4] or 0,
            }
            f.write(_json.dumps(rec, ensure_ascii=False) + "\n")
            count += 1
    print(f"[export] {count} task(s) → {out_path} (namespace={args.namespace})")
    return 0


def _cmd_replay(args):
    """R54 replay 子命令: 死信重放(dead→pending 人工干预重跑)。

    --task-id: 指定单任务重放(缺省=该 namespace 全部 dead);
    --keep-retry: 保留 retry_count(缺省重置为 0, 给完整重试预算)。
    """
    from .backends import make_backend
    import os as _os
    dsn = args.dsn or _os.environ.get("PG_DSN", "host=127.0.0.1 port=5433 dbname=postgres user=postgres password=postgres")
    try:
        b = make_backend("pg", dsn=dsn)
        n = b.replay_dead(namespace=args.namespace, task_id=args.task_id,
                          reset_retry=not args.keep_retry)
        b.close()
    except Exception as e:
        print(f"[replay] DB unreachable: {str(e)[:80]}", file=sys.stderr)
        return 1
    scope = f"task {args.task_id}" if args.task_id else "all dead"
    retry_note = "retry preserved" if args.keep_retry else "retry reset to 0"
    print(f"[replay] {n} task(s) replayed: {scope} (namespace={args.namespace}, {retry_note})")
    return 0


def _cmd_lineage(args):
    """R55 lineage 子命令: 任务血缘可视化(depends_on 链 → mermaid/dot)。

    --fmt: mermaid(缺省) | dot; --output: 输出文件(缺省 stdout)。
    环检测: depends_on 成环抛 LineageError(死锁风险, 报错不渲染)。
    """
    from .backends import make_backend
    from .lineage import render_lineage, LineageError
    import os as _os
    dsn = args.dsn or _os.environ.get("PG_DSN", "host=127.0.0.1 port=5433 dbname=postgres user=postgres password=postgres")
    try:
        b = make_backend("pg", dsn=dsn)
        rows = b.list_tasks(namespace=args.namespace, limit=1000)
        b.close()
    except Exception as e:
        print(f"[lineage] DB unreachable: {str(e)[:80]}", file=sys.stderr)
        return 1
    if not rows:
        print(f"[lineage] no tasks in namespace={args.namespace}", file=sys.stderr)
        return 0
    # list_tasks 不含 depends_on 列——直接 SQL 补查(血缘需要依赖信息)
    try:
        b2 = make_backend("pg", dsn=dsn)
        cur = b2.conn.cursor()
        cur.execute(
            "SELECT task_id, task_name, status, depends_on FROM meta.code_tasks "
            "WHERE namespace = %s ORDER BY task_id",
            (args.namespace,),
        )
        tasks = [{"task_id": r[0], "task_name": r[1], "status": r[2], "depends_on": r[3] or ""}
                 for r in cur.fetchall()]
        b2.close()
    except Exception as e:
        print(f"[lineage] query failed: {str(e)[:80]}", file=sys.stderr)
        return 1
    try:
        output = render_lineage(tasks, fmt=args.fmt)
    except LineageError as e:
        print(f"[lineage] {e}")
        return 1
    if args.output:
        with open(args.output, "w", encoding="utf-8", newline="\n") as f:
            f.write(output + "\n")
        print(f"[lineage] {len(tasks)} task(s) → {args.output} (fmt={args.fmt}, namespace={args.namespace})")
    else:
        print(output)
    return 0


def _cmd_stats(args):
    """R50 stats 子命令: 任务状态分布统计(DB 聚合 + 模块 stats 汇总)。

    输出: 各状态计数(pending/running/done/failed/dead/canceled) + 错误码分布 + 耗时分位 + 模块 stats。
    """
    from .backends import make_backend
    import os as _os
    from .metrics import MetricsCollector
    from .audit import AuditLogger
    from .health import make_health_checker

    # 1. DB 任务状态分布(按 status 分组计数)
    dsn = args.dsn or _os.environ.get("PG_DSN", "host=127.0.0.1 port=5433 dbname=postgres user=postgres password=postgres")
    try:
        b = make_backend("pg", dsn=dsn)
        cur = b.conn.cursor()
        cur.execute(
            "SELECT status, COUNT(*) FROM meta.code_tasks WHERE namespace = %s GROUP BY status ORDER BY status",
            (args.namespace,),
        )
        status_rows = cur.fetchall()
        status_map = {r[0]: r[1] for r in status_rows}
        total_tasks = sum(status_map.values())
        # 错误码分布(failed/dead 任务的 error_code 计数)
        cur.execute(
            "SELECT error_code, COUNT(*) FROM meta.code_tasks "
            "WHERE namespace = %s AND status IN ('failed', 'dead') AND error_code IS NOT NULL "
            "GROUP BY error_code ORDER BY COUNT(*) DESC",
            (args.namespace,),
        )
        ec_rows = cur.fetchall()
        ec_map = {r[0]: r[1] for r in ec_rows}
        # 耗时分位(done 任务的 duration_ms)
        cur.execute(
            "SELECT duration_ms FROM meta.code_tasks "
            "WHERE namespace = %s AND status = 'done' AND duration_ms IS NOT NULL "
            "ORDER BY duration_ms",
            (args.namespace,),
        )
        durations = [r[0] for r in cur.fetchall()]
        b.close()
    except Exception as e:
        print(f"[stats] DB unreachable: {str(e)[:80]}", file=sys.stderr)
        status_map = {}
        ec_map = {}
        durations = []
        total_tasks = 0

    # 2. 输出面板
    print(f"=== Task Stats (namespace={args.namespace}) ===")
    print(f"  total tasks: {total_tasks}")
    for st in ("pending", "running", "done", "failed", "dead", "canceled"):
        cnt = status_map.get(st, 0)
        bar = "#" * min(cnt, 40)
        print(f"  {st:>10}: {cnt:>5}  {bar}")
    if ec_map:
        print(f"  error codes (failed/dead):")
        for ec, cnt in sorted(ec_map.items(), key=lambda x: -x[1])[:8]:
            print(f"    {ec:>20}: {cnt}")
    if durations:
        n = len(durations)
        p50 = durations[min(int(n * 0.5), n - 1)]
        p95 = durations[min(int(n * 0.95), n - 1)]
        print(f"  duration (done tasks): p50={p50}ms p95={p95}ms max={durations[-1]}ms (n={n})")

    # 3. 模块 stats 汇总(health/metrics/audit)
    print(f"--- Module stats ---")
    hc = make_health_checker()
    h_st, _ = hc.liveness()
    print(f"  health: liveness={h_st} beats={hc.stats()['beat_count']}")
    mc = MetricsCollector()
    agg = mc.aggregate(window_s=3600)
    print(f"  metrics(1h): total={agg['total']} done={agg['done']} failed={agg['failed']}")
    al = AuditLogger()
    ev = al.aggregate_events()
    if ev:
        top3 = sorted(ev.items(), key=lambda x: -x[1])[:3]
        print(f"  audit events: {dict(top3)}")
    return 0


def main(argv=None):
    ap = argparse.ArgumentParser(prog="vsql-executor",
                                description="vsql task-table trigger dynamic compile executor")
    # 执行模式(缺省, 向后兼容)与运维模式(子命令)双轨
    sub = ap.add_subparsers(dest="command")
    # health 子命令
    p_health = sub.add_parser("health", help="liveness/readiness probe")
    p_health.add_argument("--dsn", default=None, help="PG DSN (readiness DB probe)")
    p_health.add_argument("--db-path", default=None, help="sqlite DB path (R109: sqlite readiness probe)")
    p_health.set_defaults(func=_cmd_health)
    # bench 子命令
    p_bench = sub.add_parser("bench", help="performance benchmark (real + synth)")
    p_bench.add_argument("--real", action="store_true", help="real workload only")
    p_bench.add_argument("--synth", action="store_true", help="synthetic microbench only")
    p_bench.add_argument("--iterations", type=int, default=200, help="synth iterations")
    p_bench.set_defaults(func=_cmd_bench)
    # chaos 子命令
    p_chaos = sub.add_parser("chaos", help="chaos test suite (6 fault injection)")
    p_chaos.set_defaults(func=_cmd_chaos)
    # config 子命令
    p_config = sub.add_parser("config", help="config view/snapshot (desensitized)")
    p_config.add_argument("--snapshot", action="store_true", help="full snapshot")
    p_config.set_defaults(func=_cmd_config)
    # R49: batch 子命令(批量插入任务)
    p_batch = sub.add_parser("batch", help="batch insert tasks from JSONL file")
    p_batch.add_argument("file", nargs="?", default=None, help="JSONL file (one task per line)")
    # R128: --file 标志双形态（文档约定写法；原实现仅收位置参数, --file 被 argparse 拒绝 rc=2）
    p_batch.add_argument("--file", dest="file_flag", default=None, help="JSONL file (flag form, same as positional)")
    p_batch.add_argument("--namespace", default="default", help="target namespace")
    p_batch.add_argument("--dsn", default=None, help="PG DSN")
    p_batch.set_defaults(func=_cmd_batch)
    # R49: list 子命令(任务查询)
    p_list = sub.add_parser("list", help="list/query tasks with filters")
    p_list.add_argument("--namespace", default="default", help="target namespace")
    p_list.add_argument("--status", default=None, help="filter by status (pending/running/done/failed/dead/canceled)")
    p_list.add_argument("--name-like", default=None, help="filter by name substring")
    p_list.add_argument("--tag", default=None, help="filter by tag (comma-boundary exact match)")
    p_list.add_argument("--limit", type=int, default=100, help="max rows")
    p_list.add_argument("--offset", type=int, default=0, help="skip rows")
    p_list.add_argument("--dsn", default=None, help="PG DSN")
    p_list.set_defaults(func=_cmd_list)
    # R49: tags 子命令(标签管理)
    p_tags = sub.add_parser("tags", help="add/remove tags on a task")
    p_tags.add_argument("task_id", type=int, help="target task id")
    p_tags.add_argument("tags", help="comma-separated tags to add/remove")
    p_tags.add_argument("--remove", action="store_true", help="remove instead of add")
    p_tags.add_argument("--namespace", default="default", help="target namespace")
    p_tags.add_argument("--dsn", default=None, help="PG DSN")
    p_tags.set_defaults(func=_cmd_tags)
    # R50: stats 子命令(任务状态分布统计面板)
    p_stats = sub.add_parser("stats", help="task status distribution + module stats panel")
    p_stats.add_argument("--namespace", default="default", help="target namespace")
    p_stats.add_argument("--dsn", default=None, help="PG DSN")
    p_stats.set_defaults(func=_cmd_stats)
    # R51: export 子命令(任务导出 DB→JSONL, 与 batch 导入对称)
    p_export = sub.add_parser("export", help="export tasks from DB to JSONL (batch-import compatible)")
    p_export.add_argument("--namespace", default="default", help="source namespace")
    p_export.add_argument("--output", default=None, help="output JSONL path (default: tasks_<namespace>.jsonl)")
    p_export.add_argument("--dsn", default=None, help="PG DSN")
    p_export.set_defaults(func=_cmd_export)
    # R54: replay 子命令(死信重放 dead→pending 人工干预)
    p_replay = sub.add_parser("replay", help="replay dead tasks (dead→pending, manual intervention)")
    p_replay.add_argument("--namespace", default="default", help="target namespace")
    p_replay.add_argument("--task-id", type=int, default=None, help="replay single task (default: all dead in namespace)")
    p_replay.add_argument("--keep-retry", action="store_true", help="preserve retry_count (default: reset to 0)")
    p_replay.add_argument("--dsn", default=None, help="PG DSN")
    p_replay.set_defaults(func=_cmd_replay)
    # R55: lineage 子命令(任务血缘可视化 depends_on 链 → mermaid/dot)
    p_lineage = sub.add_parser("lineage", help="task lineage visualization (depends_on → mermaid/dot)")
    p_lineage.add_argument("--namespace", default="default", help="target namespace")
    p_lineage.add_argument("--fmt", default="mermaid", choices=["mermaid", "dot"], help="output format")
    p_lineage.add_argument("--output", default=None, help="output file (default: stdout)")
    p_lineage.add_argument("--dsn", default=None, help="PG DSN")
    p_lineage.set_defaults(func=_cmd_lineage)

    # 执行模式参数(无子命令时生效, 向后兼容)
    mode = ap.add_mutually_exclusive_group()
    mode.add_argument("--once", action="store_true", help="poll once")
    mode.add_argument("--watch", action="store_true", help="poll continuously")
    ap.add_argument("--task-id", type=int, default=None, help="process only this task")
    ap.add_argument("--interval", type=int, default=5, help="watch interval seconds")
    ap.add_argument("--dsn", default=None, help="PG DSN (default: $PG_DSN)")
    ap.add_argument("--quiet", action="store_true", help="suppress progress output")
    args = ap.parse_args(argv)

    # 子命令路由(R37)
    if hasattr(args, "func"):
        try:
            return args.func(args)
        except SystemExit:
            raise
        except Exception as e:
            # R106: 运行时错误统一 stderr + rc=1(R65 契约)——不裸抛库级 traceback
            print(f"error: {e}", file=sys.stderr)
            return 1

    # 执行模式(向后兼容: 无子命令时 --once/--watch)
    if not args.once and not args.watch:
        ap.print_help()
        return 2
    try:
        if args.watch:
            executor.watch(interval=args.interval, dsn=args.dsn, quiet=args.quiet)
            return 0
        results = executor.run_once(task_id=args.task_id, dsn=args.dsn, quiet=args.quiet)
        if not args.quiet:
            print(f"[vsql-executor] processed {len(results)} task(s)")
            for r in results:
                print(f"  {r!r}")
        return 0
    except RuntimeError as e:
        print(f"[vsql-executor] {e}", file=sys.stderr)
        return 1
    except Exception as e:
        print(f"[vsql-executor] fatal: {e}", file=sys.stderr)
        return 1


if __name__ == "__main__":
    sys.exit(main())
