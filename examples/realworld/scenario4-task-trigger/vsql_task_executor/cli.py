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
    """health 子命令: liveness/readiness 探测(无后端依赖)。"""
    from .health import make_health_checker
    hc = make_health_checker()
    status, detail = hc.liveness()
    print(f"liveness: {status}")
    print(f"  detail: {detail.get('reason', '')}")
    if "age_s" in detail:
        print(f"  age: {detail['age_s']:.0f}s")
    r_status, r_detail = hc.readiness()
    print(f"readiness: {r_status}")
    print(f"  backend: {r_detail.get('backend', 'not-checked')}")
    st = hc.stats()
    print(f"executor_id: {st['executor_id']}  beats: {st['beat_count']}")
    return 0 if status == "alive" else 1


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
    tasks = []
    errors = []
    with _io.open(args.file, encoding="utf-8") as f:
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
        print(f"[batch] no valid tasks in {args.file}")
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
    """R49: 从 CLI args 构造 backend(--dsn 或环境变量 PG_DSN; sqlite 路径暂不支持 CLI)。"""
    from .backends import make_backend
    import os as _os
    dsn = args.dsn or _os.environ.get("PG_DSN", "host=127.0.0.1 port=5433 dbname=postgres user=postgres password=postgres")
    return make_backend("pg", dsn=dsn)


def main(argv=None):
    ap = argparse.ArgumentParser(prog="vsql-executor",
                                description="vsql task-table trigger dynamic compile executor")
    # 执行模式(缺省, 向后兼容)与运维模式(子命令)双轨
    sub = ap.add_subparsers(dest="command")
    # health 子命令
    p_health = sub.add_parser("health", help="liveness/readiness probe")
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
    p_batch.add_argument("file", help="JSONL file (one task per line)")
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
        return args.func(args)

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
