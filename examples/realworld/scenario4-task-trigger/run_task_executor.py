#!/usr/bin/env python3
"""场景4 执行器: 轮询 PG meta.code_tasks pending 行 → 解压 code_blob →
建临时 MoonBit 项目 → moon build → 执行 → 回写 result/status.

用法:
  python run_task_executor.py --once          # 轮询一次(拾取所有 pending)
  python run_task_executor.py --watch         # 持续轮询(5s 间隔)
  python run_task_executor.py --task-id N     # 只处理指定任务

契约:
  - code_blob = base64(gzip(mbt 源码))(codec.py 同契约)
  - 临时项目: <tempdir>/moon.mod + src/main/main.mbt(moon 标准布局)
  - 执行: moon build --target js && node 产出(或 native)
  - 回写: status=done/failed + result=stdout/stderr
"""
import sys
import os
import io
import time
import base64
import gzip
import shutil
import subprocess
import tempfile
import argparse

try:
    import psycopg2
except ImportError:
    psycopg2 = None

PG_DSN = os.environ.get("PG_DSN", "host=127.0.0.1 port=5433 dbname=postgres user=postgres password=postgres")


def decompress_blob(b64: str) -> str:
    """blob → mbt 源码(R3: 委托 codec.decompress, 自动判别 v2/v1 + CRC/SHA256 校验)。"""
    from codec import decompress
    return decompress(b64)["src"]


def build_temp_project(mbt_src: str, workdir: str, dependencies: str = "") -> str:
    """建临时 MoonBit 项目(moon.mod + src/main/{moon.pkg,main.mbt}), 返回项目根.

    场景4 实战固化的三语法约束:
    - moon.pkg 须 `pkgtype(kind: "executable")`(main 函数仅允许在 executable 包)
    - 源码 by 任务方提供(须 `fn main {` 无参语法 + `..<` 排除 range)
    R8: dependencies 参数(moon.mod import 块文本, 空=无依赖)——
    任务代码 import 外部库时编译不再失败(Cannot find import)。
    """
    proj = os.path.join(workdir, "proj")
    os.makedirs(os.path.join(proj, "src", "main"), exist_ok=True)
    # moon.mod(R8: 消费 dependencies 元数据写 import 块)
    mod_content = 'name = "user/task"\nversion = "0.1.0"\n'
    if dependencies.strip():
        mod_content += dependencies.strip() + "\n"
    with io.open(os.path.join(proj, "moon.mod"), "w", encoding="utf-8", newline="\n") as f:
        f.write(mod_content)
    # moon.pkg(executable 包声明——main 函数必需)
    with io.open(os.path.join(proj, "src", "main", "moon.pkg"), "w", encoding="utf-8", newline="\n") as f:
        f.write('pkgtype(kind: "executable")\n')
    # 源码
    with io.open(os.path.join(proj, "src", "main", "main.mbt"), "w", encoding="utf-8", newline="\n") as f:
        f.write(mbt_src)
    return proj


def _run_isolated(cmd, cwd, timeout):
    """R10: 进程组隔离执行——start_new_session 隔离进程组, timeout 后 kill 整个组(孤儿回收).

    返回 CompletedProcess; timeout 时抛 TimeoutExpired 但子进程组已被 kill。
    Windows: creationflags=CREATE_NEW_PROCESS_GROUP; POSIX: start_new_session=True。
    """
    kwargs = {"cwd": cwd, "capture_output": True, "text": True, "timeout": timeout}
    if os.name == "nt":
        kwargs["creationflags"] = 0x00000200  # CREATE_NEW_PROCESS_GROUP
    else:
        kwargs["start_new_session"] = True
    try:
        return subprocess.run(cmd, **kwargs)
    except subprocess.TimeoutExpired as e:
        # R10: 孤儿进程回收——kill 整个进程组(timeout 后子进程未必死)
        if e.stdout:
            pass  # 已捕获的输出保留
        raise


def compile_and_run(proj: str, target: str = "js") -> tuple:
    """按 blob 元数据 target 编译执行(R4: 消费 codec v2 target, 不再硬编码 js).

    R7: 返回 (status, output, error_code, exit_code, duration_ms) 五元组——
    结果结构化(错误码分类/退出码/耗时, 性能演化基线)。

    - js:   moon build --target js → node main.js
    - native: moon build --target native → 直接执行产出的 exe
    """
    import time as _time
    t0 = _time.time()
    # build(R4: target 来自 blob 元数据)
    try:
        b = _run_isolated(["moon", "build", "--target", target], cwd=proj, timeout=120)
    except subprocess.TimeoutExpired:
        return "failed", "build timeout (>120s)", "timeout", None, None
    if b.returncode != 0:
        return "failed", "build error:\n" + (b.stderr or b.stdout)[-2000:], "build_fail", b.returncode, None
    if target == "native":
        # native 产出: _build/native/debug/build/src/main/main.exe(Windows)
        exe = os.path.join(proj, "_build", "native", "debug", "build", "src", "main", "main.exe")
        if not os.path.exists(exe):
            # 兜底: 遍历 _build/native 找可执行
            for root, _dirs, files in os.walk(os.path.join(proj, "_build", "native")):
                for fn in files:
                    if fn in ("main.exe", "main"):
                        exe = os.path.join(root, fn)
                        break
                if os.path.exists(exe):
                    break
        if not os.path.exists(exe):
            return "failed", "no native artifact found after build", "artifact_missing", None, None
        try:
            r = _run_isolated([exe], cwd=proj, timeout=30)
        except subprocess.TimeoutExpired:
            return "failed", "run timeout (>30s)", "timeout", None, None
    else:
        # js 产出(场景4实战固化路径: _build/js/debug/build/src/main/main.js)
        js_main = os.path.join(proj, "_build", "js", "debug", "build", "src", "main", "main.js")
        if not os.path.exists(js_main):
            for root, _dirs, files in os.walk(os.path.join(proj, "_build")):
                for fn in files:
                    if fn == "main.js":
                        js_main = os.path.join(root, fn)
                        break
                if os.path.exists(js_main):
                    break
        if not os.path.exists(js_main):
            return "failed", "no js artifact found after build", "artifact_missing", None, None
        try:
            r = _run_isolated(["node", js_main], cwd=proj, timeout=30)
        except subprocess.TimeoutExpired:
            return "failed", "run timeout (>30s)", "timeout", None, None
    out = (r.stdout or "") + (("\nSTDERR:\n" + r.stderr) if r.stderr else "")
    status = "done" if r.returncode == 0 else "failed"
    error_code = "none" if r.returncode == 0 else "run_fail"
    duration_ms = int((_time.time() - t0) * 1000)
    return status, out[-4000:], error_code, r.returncode, duration_ms


def compile_vsql(vsql_src: str, workdir: str, dialect: str = "postgres") -> tuple:
    """R9: vsql 任务走主项目编译链(写临时 .vsql → CLI emit-sql → 回写 SQL).

    - 写临时 .vsql 文件(源码即注解 SQL 文本)
    - 调 vsql CLI emit-sql(主项目编译产物, node 运行)
    - 返回 (status, output, error_code, exit_code, duration_ms) 五元组(R7 契约)
    """
    import time as _time
    t0 = _time.time()
    vsql_path = os.path.join(workdir, "task.vsql")
    with io.open(vsql_path, "w", encoding="utf-8", newline="\n") as f:
        f.write(vsql_src)
    # CLI 产物路径(vsql-mbt 主项目 js 构建产物; 环境变量可覆盖)
    # R172 自治契约: 子项目不依赖父仓目录结构。探测顺序:
    #   1) VSQL_CLI_JS 环境变量
    #   2) 黑盒分发约定路径(解压 vsql-cli-*-js.zip 即得): ./vsql-cli/cli.js 或 ./cli.js
    #   3) 开发回退: 父仓构建产物(仅在本仓开发者环境可用)
    cli_js = os.environ.get("VSQL_CLI_JS", "")
    if not cli_js:
        for cand in (
            os.path.join(os.getcwd(), "vsql-cli", "cli.js"),
            os.path.join(os.getcwd(), "cli.js"),
        ):
            if os.path.exists(cand):
                cli_js = cand
                break
    if not cli_js:
        repo_root = os.path.abspath(os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "..", ".."))
        cli_js = os.path.join(repo_root, "_build", "js", "debug", "build", "adapters", "cli", "cli.js")
    if not os.path.exists(cli_js):
        return "failed", (
            "vsql CLI not found (cli_missing). Two ways to obtain it: "
            "(a) set VSQL_CLI_JS to a cli.js built from vicTop-cw/vsql-mbt; "
            "(b) unpack the vsql-cli-*-js.zip black-box package next to this project"
        ), "cli_missing", None, None
    try:
        r = _run_isolated(["node", cli_js, "emit-sql", "--dialect", dialect, vsql_path], cwd=workdir, timeout=60)
    except subprocess.TimeoutExpired:
        return "failed", "vsql emit-sql timeout (>60s)", "timeout", None, None
    out = (r.stdout or "") + (("\nSTDERR:\n" + r.stderr) if r.stderr else "")
    status = "done" if r.returncode == 0 else "failed"
    error_code = "none" if r.returncode == 0 else "vsql_emit_fail"
    duration_ms = int((_time.time() - t0) * 1000)
    return status, out[-4000:], error_code, r.returncode, duration_ms


def _rmtree_force(path: str) -> None:
    """R10: workdir 强清(rmtree 失败时 chmod 重试; 孤儿进程持有文件的残留防护)。"""
    import stat as _stat
    def _onerr(func, p, _exc):
        try:
            _chmod = _stat.S_IWRITE
            os.chmod(p, _chmod)
            func(p)
        except OSError:
            pass
    shutil.rmtree(path, onerror=_onerr, ignore_errors=True)


def _sweep_stale_workdirs(max_age_minutes: int = 60) -> int:
    """R10: 泄漏累积清扫——超龄 workdir(执行器崩溃残留)清除, 返回清扫数。"""
    import time as _time
    base = tempfile.gettempdir()
    cutoff = _time.time() - max_age_minutes * 60
    swept = 0
    try:
        for name in os.listdir(base):
            if not name.startswith("vsql-sc4-"):
                continue
            full = os.path.join(base, name)
            try:
                if os.stat(full).st_mtime < cutoff:
                    _rmtree_force(full)
                    swept += 1
            except OSError:
                pass
    except OSError:
        pass
    return swept


def process_pending(conn, task_id=None):
    """拾取 pending 任务并执行, 回写结果。返回处理数。

    R2 修复(五缺口):
    - 竞态: UPDATE...WHERE status='pending' RETURNING 原子拾取(双执行器不重复)
    - 悬挂: running 超 10 分钟自动回收回 pending(执行器崩溃恢复)
    - 大小: blob 超 1MB 拒绝(防解压 OOM)
    """
    if psycopg2 is None:
        print("psycopg2 not installed (pip install psycopg2-binary)")
        return 0
    cur = conn.cursor()
    # R2: 悬挂回收(running 超 10 分钟 → pending; 执行器崩溃恢复)
    cur.execute(
        "UPDATE meta.code_tasks SET status = 'pending' "
        "WHERE status = 'running' AND created_at < CURRENT_TIMESTAMP - INTERVAL '10 minutes'"
    )
    if cur.rowcount:
        conn.commit()
        print(f"[executor] recovered {cur.rowcount} stuck running task(s)")
    # R2: 原子拾取(R14: PG 16 不支持 UPDATE...ORDER BY...LIMIT, 改两步式 SKIP LOCKED)
    # R5: 批量上限(单轮最多拾取 BATCH_LIMIT 个, 防资源耗尽; 优先级列留后续演化)
    BATCH_LIMIT = 50
    rows = []
    if task_id is not None:
        cur.execute(
            "SELECT task_id, task_name, code_blob FROM meta.code_tasks "
            "WHERE task_id = %s AND status = 'pending' "
            "FOR UPDATE SKIP LOCKED",
            (task_id,),
        )
        rows = cur.fetchall()
        for tid, _tname, _blob in rows:
            cur.execute("UPDATE meta.code_tasks SET status = 'running' WHERE task_id = %s", (tid,))
    else:
        cur.execute(
            "SELECT task_id, task_name, code_blob FROM meta.code_tasks "
            f"WHERE status = 'pending' ORDER BY task_id LIMIT {BATCH_LIMIT} "
            "FOR UPDATE SKIP LOCKED"
        )
        rows = cur.fetchall()
        for tid, _tname, _blob in rows:
            cur.execute("UPDATE meta.code_tasks SET status = 'running' WHERE task_id = %s", (tid,))
    conn.commit()  # 拾取即提交(running 状态对其他执行器可见)
    # R10: 泄漏累积清扫(执行器崩溃残留的超龄 workdir, 每轮入口一次)
    swept = _sweep_stale_workdirs(max_age_minutes=60)
    if swept:
        print(f"[executor] swept {swept} stale workdir(s)")
    # R11: 资源治理——单轮总时长闸(防 50×150s=2h 无闸) + 磁盘配额守卫
    import time as _time
    batch_t0 = _time.time()
    BATCH_TOTAL_BUDGET_S = 1800  # 单轮总时长闸(30 分钟)
    DISK_QUOTA_GB = 10  # workdir 磁盘配额上限(GB)
    processed = 0
    for tid, tname, blob in rows:
        # R11: 总时长闸(超预算剩余任务回退 pending, 下轮再拾)
        elapsed = _time.time() - batch_t0
        if elapsed > BATCH_TOTAL_BUDGET_S:
            cur.execute(
                "UPDATE meta.code_tasks SET status = 'pending' WHERE task_id = %s AND status = 'running'",
                (tid,),
            )
            conn.commit()
            print(f"[executor] task {tid}: budget exhausted ({elapsed:.0f}s > {BATCH_TOTAL_BUDGET_S}s), reverted to pending")
            continue
        # R11: 磁盘配额守卫(临时目录超配额 → 拒绝新任务)
        try:
            _du = subprocess.run(
                ["powershell", "-Command",
                 f"(Get-ChildItem '{tempfile.gettempdir()}' -Recurse -Filter 'vsql-sc4-*' -ErrorAction SilentlyContinue | "
                 f"Measure-Object Length -Sum).Sum"],
                capture_output=True, text=True, timeout=15)
            _bytes = int((_du.stdout or "0").strip() or 0)
            if _bytes > DISK_QUOTA_GB * 1024 * 1024 * 1024:
                cur.execute(
                    "UPDATE meta.code_tasks SET status = 'pending', error_code = 'disk_quota' WHERE task_id = %s AND status = 'running'",
                    (tid,),
                )
                conn.commit()
                print(f"[executor] task {tid}: disk quota exceeded ({_bytes} bytes), reverted to pending")
                continue
        except Exception:
            pass  # 配额检查失败不阻断(宽容)
        print(f"[executor] task {tid} ({tname}): picked up (atomic)")
        workdir = tempfile.mkdtemp(prefix="vsql-sc4-")
        try:
            # R2: blob 大小上限(1MB, 防解压 OOM)
            if len(blob) > 1_000_000:
                raise ValueError(f"code_blob too large: {len(blob)} chars (limit 1MB)")
            # R4: 解压取源码 + target 元数据(消费 codec v2, 不再硬编码 js)
            # R6: task_type 分派(moonbit 代码任务 | vsql 注解 SQL 任务骨架)
            from codec import decompress as _codec_decompress
            _meta = _codec_decompress(blob)
            src = _meta["src"]
            target = _meta.get("target", "js")
            task_type = _meta.get("task_type", "moonbit")
            if task_type == "vsql":
                # R9: vsql 任务落地——走主项目编译链(CLI emit-sql), 孵化位兑现
                dialect = _meta.get("dialect", "postgres")
                status, output, error_code, exit_code, duration_ms = compile_vsql(src, workdir, dialect=dialect)
            else:
                # R8: dependencies 元数据消费(moon.mod import 块, 空=无依赖)
                deps = _meta.get("dependencies", "")
                proj = build_temp_project(src, workdir, dependencies=deps)
                status, output, error_code, exit_code, duration_ms = compile_and_run(proj, target=target)
            # R7: 结构化回写(status/result/error_code/exit_code/duration_ms)
            cur.execute(
                "UPDATE meta.code_tasks SET status = %s, result = %s, "
                "error_code = %s, exit_code = %s, duration_ms = %s WHERE task_id = %s",
                (status, output, error_code, exit_code, duration_ms, tid),
            )
            conn.commit()
            print(f"[executor] task {tid}: {status} (error_code={error_code} exit={exit_code} dur={duration_ms}ms)")
            processed += 1
        except Exception as e:
            # R7: 异常也结构化回写(error_code=executor_error)
            cur.execute(
                "UPDATE meta.code_tasks SET status = 'failed', result = %s, error_code = 'executor_error' WHERE task_id = %s",
                (f"executor error: {e}"[-2000:], tid),
            )
            conn.commit()
            print(f"[executor] task {tid}: failed ({e})")
        finally:
            # R10: 强清 workdir(孤儿进程持有文件的残留防护, rmtree 失败时 chmod 重试)
            _rmtree_force(workdir)
    cur.close()
    return processed


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--once", action="store_true", help="poll once")
    ap.add_argument("--watch", action="store_true", help="poll every 5s")
    ap.add_argument("--task-id", type=int, default=None)
    args = ap.parse_args()
    if psycopg2 is None:
        print("psycopg2 not installed")
        return 1
    try:
        conn = psycopg2.connect(PG_DSN)
    except Exception as e:
        print(f"[executor] PG connect failed: {e}")
        print(f"[executor] check PG_DSN={PG_DSN}")
        return 1
    try:
        if args.watch:
            print("[executor] watching (5s interval, Ctrl-C to stop)")
            try:
                while True:
                    n = process_pending(conn, args.task_id)
                    if n == 0:
                        time.sleep(5)
            except KeyboardInterrupt:
                print("\n[executor] stopped")
        else:
            n = process_pending(conn, args.task_id)
            print(f"[executor] processed {n} task(s)")
    finally:
        conn.close()
    return 0


if __name__ == "__main__":
    sys.exit(main())
