"""vsql_task_executor.cli: console_scripts 入口(vsql-executor 命令, R14/R37).

用法:
  vsql-executor --once [--task-id N]     单次拾取执行
  vsql-executor --watch [--interval 5]   持续轮询
  vsql-executor health                    健康探测(liveness/readiness)
  vsql-executor bench [--real|--synth]    性能基准(真实负载/合成微基准)
  vsql-executor chaos                     混沌测试套件(6 故障注入)
  vsql-executor config [--snapshot]      配置查看/快照(脱敏)
  vsql-executor --dsn <DSN>              自定义 PG DSN(缺省环境变量 PG_DSN)

R37: 子命令体系(health/bench/chaos/config)——原仅 --once/--watch 双模式,
现扩展为执行+运维双轨: 执行模式(--once/--watch)与运维模式(子命令)分离。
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
