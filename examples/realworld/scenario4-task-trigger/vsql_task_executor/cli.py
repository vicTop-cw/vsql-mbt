"""vsql_task_executor.cli: console_scripts 入口(vsql-executor 命令, R14).

用法:
  vsql-executor --once [--task-id N]     单次拾取执行
  vsql-executor --watch [--interval 5]   持续轮询
  vsql-executor --dsn <DSN>              自定义 PG DSN(缺省环境变量 PG_DSN)
"""
import argparse
import sys

from . import executor


def main(argv=None):
    ap = argparse.ArgumentParser(prog="vsql-executor",
                                description="vsql task-table trigger dynamic compile executor")
    mode = ap.add_mutually_exclusive_group(required=True)
    mode.add_argument("--once", action="store_true", help="poll once")
    mode.add_argument("--watch", action="store_true", help="poll continuously")
    ap.add_argument("--task-id", type=int, default=None, help="process only this task")
    ap.add_argument("--interval", type=int, default=5, help="watch interval seconds")
    ap.add_argument("--dsn", default=None, help="PG DSN (default: $PG_DSN)")
    ap.add_argument("--quiet", action="store_true", help="suppress progress output")
    args = ap.parse_args(argv)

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
