"""vsql_task_executor.executor: 任务拾取与执行(从 run_task_executor.py 重构).

阶段一公共 API: process_pending / run_once / watch / TaskResult / PG_DSN。
内部实现(_run_isolated/_rmtree_force/_sweep_stale_workdirs/compile_and_run/compile_vsql)
保持原逻辑, 待阶段二 StoreBackend 抽象时进一步模块化。
"""
import os
import io
import sys
import time
import base64
import gzip
import json
import zlib
import hashlib
import shutil
import subprocess
import tempfile
import argparse

from .codec import compress, decompress, V2_PREFIX
from .metrics import make_collector
from .sandbox import check_source, SandboxViolation
from .audit import make_audit_logger
from .notifier import make_notifier
from .health import make_health_checker

# 默认 PG DSN(环境变量可覆盖; 阶段二由 StoreBackend 注入)
PG_DSN = os.environ.get("PG_DSN", "host=127.0.0.1 port=5433 dbname=postgres user=postgres password=postgres")

try:
    import psycopg2
except ImportError:
    psycopg2 = None

# 资源治理常量(R5/R11 固化)
BATCH_LIMIT = 50              # R5: 单轮拾取上限
BATCH_TOTAL_BUDGET_S = 1800   # R11: 单轮总时长闸(30 分钟)
DISK_QUOTA_GB = 10             # R11: workdir 磁盘配额上限(GB)
BLOB_LIMIT = 1_000_000        # R2: blob 大小上限(1MB, 防解压 OOM)
RESULT_PAGE_SIZE = 4000       # R21: 结果分页大小(每页字符数, 大结果集分页消费)
STUCK_RECOVERY_MINUTES = 10   # R2: running 悬挂回收阈值
WORKDIR_MAX_AGE_MINUTES = 60  # R10: 泄漏清扫阈值
MAX_RETRY = 3                 # R17: 瞬时错误最大重试次数
# R82: 配额超限审计节流(namespace → 上次打点 epoch 秒; 60s 内不重复打点)
_quota_audit_ts = {}
RETRYABLE_ERRORS = {"timeout", "executor_error"}  # R17: 可重试错误码(瞬时: 超时/临时故障)
# 不可重试: build_fail/run_fail/artifact_missing/cli_missing/disk_quota/budget(确定性错误, 重试必再失败)


class TaskResult:
    """结构化任务结果(R7 五元组契约)。"""

    __slots__ = ("task_id", "status", "output", "error_code", "exit_code", "duration_ms")

    def __init__(self, task_id, status, output, error_code, exit_code, duration_ms):
        self.task_id = task_id
        self.status = status          # pending/running/done/failed
        self.output = output          # stdout/stderr 或错误文本
        self.error_code = error_code  # none/build_fail/run_fail/timeout/...
        self.exit_code = exit_code    # 子进程 returncode(null=未执行到)
        self.duration_ms = duration_ms  # 执行耗时毫秒

    def __repr__(self):
        return (f"TaskResult(task_id={self.task_id}, status={self.status}, "
                f"error_code={self.error_code}, exit_code={self.exit_code}, "
                f"duration_ms={self.duration_ms})")


def _run_isolated(cmd, cwd, timeout):
    """R10: 进程组隔离执行——start_new_session 隔离进程组, timeout 后 kill 整个组(孤儿回收)."""
    kwargs = {"cwd": cwd, "capture_output": True, "text": True, "timeout": timeout}
    if os.name == "nt":
        kwargs["creationflags"] = 0x00000200  # CREATE_NEW_PROCESS_GROUP
    else:
        kwargs["start_new_session"] = True
    return subprocess.run(cmd, **kwargs)


def _rmtree_force(path):
    """R10: workdir 强清(rmtree 失败时 chmod 重试)."""
    import stat as _stat
    def _onerr(func, p, _exc):
        try:
            os.chmod(p, _stat.S_IWRITE)
            func(p)
        except OSError:
            pass
    shutil.rmtree(path, onerror=_onerr, ignore_errors=True)


def _sweep_stale_workdirs(max_age_minutes=60):
    """R10: 泄漏累积清扫——超龄 workdir 清除, 返回清扫数。"""
    base = tempfile.gettempdir()
    cutoff = time.time() - max_age_minutes * 60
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


def _norm_dep_version(dep_text):
    """R19: 依赖版本归一化——解析 moon.mod import 块文本中的版本声明,
    未指定版本的依赖锁定到当前 moon 工具链兼容版本(防同一任务两次执行解析不同版本)。

    返回归一化后的 import 块文本(每行依赖附加版本注释)与锁定摘要。
    """
    lines = [l.strip() for l in dep_text.splitlines() if l.strip()]
    out_lines = []
    locked = []
    for line in lines:
        # 形态: "owner/repo/pkg" 或 "owner/repo/pkg" @alias, 或带版本 "owner/repo/pkg@1.2.3"
        if "@" in line and not line.startswith("@"):
            # 已带版本(如 moonbitlang/core@0.1.20261021)——保留原样, 记录锁定
            locked.append(line)
            out_lines.append(line)
        else:
            # 未带版本——锁定到工具链当前版本(环境变量 VSQL_MBT_VERSION 可覆盖, 缺省 0.1.20261021)
            ver = os.environ.get("VSQL_MBT_VERSION", "0.1.20261021")
            locked.append(f"{line}@{ver}")
            out_lines.append(f"{line}@{ver}")
    return "\n".join(out_lines), locked


def build_temp_project(mbt_src, workdir, dependencies=""):
    """建临时 MoonBit 项目(moon.mod + src/main/{moon.pkg,main.mbt}), 返回项目根.

    R19: dependencies 经 _norm_dep_version 版本归一化(未指定版本锁定到工具链版本,
    防同一任务两次执行解析不同版本); 锁定摘要写 moon.lock(可复现构建审计)。
    """
    proj = os.path.join(workdir, "proj")
    os.makedirs(os.path.join(proj, "src", "main"), exist_ok=True)
    # R19: 依赖版本归一化 + 锁定
    norm_deps, locked = _norm_dep_version(dependencies) if dependencies.strip() else ("", [])
    mod_content = 'name = "user/task"\nversion = "0.1.0"\n'
    if norm_deps.strip():
        mod_content += norm_deps.strip() + "\n"
    with io.open(os.path.join(proj, "moon.mod"), "w", encoding="utf-8", newline="\n") as f:
        f.write(mod_content)
    # R19: 锁定文件(可复现构建审计)
    if locked:
        with io.open(os.path.join(proj, "moon.lock"), "w", encoding="utf-8", newline="\n") as f:
            f.write("# vsql-task-executor dependency lock (R19)\n")
            for entry in locked:
                f.write(entry + "\n")
    with io.open(os.path.join(proj, "src", "main", "moon.pkg"), "w", encoding="utf-8", newline="\n") as f:
        f.write('pkgtype(kind: "executable")\n')
    with io.open(os.path.join(proj, "src", "main", "main.mbt"), "w", encoding="utf-8", newline="\n") as f:
        f.write(mbt_src)
    return proj


def _paginate_result(out):
    """R21: 大结果集分页——超过 RESULT_PAGE_SIZE 时截断并附分页标记(总长/页数/取全量指引).

    返回 (page1_text, total_chars, page_count)。page1_text 含截断标记时,
    消费方可经 result_page API 取后续页(标记内含指引)。
    """
    total = len(out)
    if total <= RESULT_PAGE_SIZE:
        return out, total, 1
    pages = (total + RESULT_PAGE_SIZE - 1) // RESULT_PAGE_SIZE
    mark = "\\n... [truncated: total %d chars, page 1/%d, fetch full via result_page API]\\n" % (total, pages)
    return out[:RESULT_PAGE_SIZE] + mark, total, pages


def result_page(result_text, page, page_size=None):
    """R21: 结果分页取页 API——按页码取结果片段(0-based page, 大结果集分页消费).

    page_size 缺省 RESULT_PAGE_SIZE; 越界页抛 ValueError。
    """
    ps = page_size or RESULT_PAGE_SIZE
    if page < 0:
        raise ValueError("page must be >= 0, got %d" % page)
    total = len(result_text)
    pages = (total + ps - 1) // ps
    if page >= pages:
        raise ValueError("page %d out of range (total %d chars, %d pages)" % (page, total, pages))
    return result_text[page * ps:(page + 1) * ps]


def _norm_exit_code(rc):
    """R17: exit_code 归一化——subprocess 负退出码在 Windows 下呈无符号(4294967295),
    超出 PG INT(int4)范围致 NumericValueOutOfRange。归一化到 int4 范围:
    None→None; 超范围→clamp 到 -2147483648..2147483647(保留符号语义, 无符号大数 clamp 到 +2147483647)。
    """
    if rc is None:
        return None
    if rc > 2147483647:
        return 2147483647  # 无符号大数(如 4294967295)clamp 到 int4 max
    if rc < -2147483648:
        return -2147483648
    return rc


def compile_and_run(proj, target="js", timeout_s=0):
    """按 target 编译执行, 返回 TaskResult 五元组(status, output, error_code, exit_code, duration_ms).

    R41: timeout_s per-task 超时覆盖(秒, 0=用全局缺省 build 120s/run 30s)。
    >0 时 build 与 run 共用该值(任务级统一预算)。
    """
    t0 = time.time()
    build_to = timeout_s if timeout_s > 0 else 120
    run_to = timeout_s if timeout_s > 0 else 30
    try:
        b = _run_isolated(["moon", "build", "--target", target], cwd=proj, timeout=build_to)
    except subprocess.TimeoutExpired:
        return ("failed", f"build timeout (>{build_to}s)", "timeout", None, None)
    if b.returncode != 0:
        return ("failed", "build error:\n" + (b.stderr or b.stdout)[-2000:], "build_fail", _norm_exit_code(b.returncode), None)
    if target == "native":
        exe = os.path.join(proj, "_build", "native", "debug", "build", "src", "main", "main.exe")
        if not os.path.exists(exe):
            for root, _dirs, files in os.walk(os.path.join(proj, "_build", "native")):
                for fn in files:
                    if fn in ("main.exe", "main"):
                        exe = os.path.join(root, fn)
                        break
                if os.path.exists(exe):
                    break
        if not os.path.exists(exe):
            return ("failed", "no native artifact found after build", "artifact_missing", None, None)
        try:
            r = _run_isolated([exe], cwd=proj, timeout=run_to)
        except subprocess.TimeoutExpired:
            return ("failed", f"run timeout (>{run_to}s)", "timeout", None, None)
    else:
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
            return ("failed", "no js artifact found after build", "artifact_missing", None, None)
        try:
            r = _run_isolated(["node", js_main], cwd=proj, timeout=run_to)
        except subprocess.TimeoutExpired:
            return ("failed", f"run timeout (>{run_to}s)", "timeout", None, None)
    out = (r.stdout or "") + (("\nSTDERR:\n" + r.stderr) if r.stderr else "")
    status = "done" if r.returncode == 0 else "failed"
    error_code = "none" if r.returncode == 0 else "run_fail"
    duration_ms = int((time.time() - t0) * 1000)
    return (status, _paginate_result(out)[0], error_code, _norm_exit_code(r.returncode), duration_ms)


def compile_vsql(vsql_src, workdir, dialect="postgres", timeout_s=0):
    """R9: vsql 任务走主项目编译链(CLI emit-sql), 返回五元组.

    R41: timeout_s per-task 超时覆盖(秒, 0=用全局缺省 60s)。
    """
    t0 = time.time()
    vsql_to = timeout_s if timeout_s > 0 else 60
    vsql_path = os.path.join(workdir, "task.vsql")
    with io.open(vsql_path, "w", encoding="utf-8", newline="\n") as f:
        f.write(vsql_src)
    cli_js = os.environ.get("VSQL_CLI_JS", "")
    if not cli_js:
        # 默认: 仓库根 _build/js/debug/build/adapters/cli/cli.js(从包位置向上推断)
        pkg_dir = os.path.dirname(os.path.abspath(__file__))
        repo_root = os.path.abspath(os.path.join(pkg_dir, "..", "..", "..", "..", ".."))
        cli_js = os.path.join(repo_root, "_build", "js", "debug", "build", "adapters", "cli", "cli.js")
    if not os.path.exists(cli_js):
        return ("failed", f"vsql CLI not found: {cli_js} (set VSQL_CLI_JS)", "cli_missing", None, None)
    try:
        r = _run_isolated(["node", cli_js, "emit-sql", "--dialect", dialect, vsql_path], cwd=workdir, timeout=vsql_to)
    except subprocess.TimeoutExpired:
        return ("failed", f"vsql emit-sql timeout (>{vsql_to}s)", "timeout", None, None)
    out = (r.stdout or "") + (("\nSTDERR:\n" + r.stderr) if r.stderr else "")
    status = "done" if r.returncode == 0 else "failed"
    error_code = "none" if r.returncode == 0 else "vsql_emit_fail"
    duration_ms = int((time.time() - t0) * 1000)
    return (status, _paginate_result(out)[0], error_code, _norm_exit_code(r.returncode), duration_ms)


def process_pending(conn, task_id=None, quiet=False, namespace="default"):
    """拾取 pending 任务并执行, 回写结果。返回 TaskResult 列表。

    R28: namespace 参数透传(多租户拾取); 审计日志打点(状态全变迁 JSONL)。
    """
    if psycopg2 is None:
        raise RuntimeError("psycopg2 not installed (pip install psycopg2-binary)")
    # R16: 监控指标收集器(JSONL 追加, 路径可经 VSQL_METRICS_FILE 覆盖)
    _mc = make_collector()
    # R28: 审计日志收集器(任务生命周期全记录, 路径可经 VSQL_AUDIT_FILE 覆盖)
    _al = make_audit_logger()
    # R31: 事件通知器(webhook+callback, webhook 经 VSQL_WEBHOOK_URL 配置; 无配置时仅 callback 通道)
    _nt = make_notifier()
    # R57: 慢任务告警器(duration 超阈检测, 阈值经 VSQL_SLOW_TASK_MS 配置; 冷却防风暴)
    from .slowalert import make_slow_alerter
    _slow_alerter = make_slow_alerter()
    # R32: 健康检查器(心跳打点, 路径经 VSQL_HEARTBEAT_FILE 配置; watch 循环每轮 beat)
    _hc = make_health_checker()
    cur = conn.cursor()
    # R2: 悬挂回收(running 超阈值 → pending)
    # R14: 不用 % 拼接(psycopg2 把 % 当参数占位符), 改 f-string 安全插值(常量为 int 无注入面)
    cur.execute(
        "UPDATE meta.code_tasks SET status = 'pending' "
        f"WHERE status = 'running' AND created_at < CURRENT_TIMESTAMP - INTERVAL '{STUCK_RECOVERY_MINUTES} minutes'"
    )
    # R28: 审计打点——悬挂回收(running → pending; 聚合一条, 不逐任务)
    if cur.rowcount:
        try:
            _al.log(None, namespace, "stuck_recovered", "running", "pending",
                    reason=f"stuck > {STUCK_RECOVERY_MINUTES}min, count={cur.rowcount} (executor crash recovery)")
        except OSError:
            pass  # 审计写入失败不阻断主链
    if cur.rowcount and not quiet:
        print(f"[executor] recovered {cur.rowcount} stuck running task(s)")
    # R30: per-tenant 配额检查——该 namespace 的 pending+running 超上限则拒绝拾取
    # (防单租户灌入大量任务饿死其它租户)
    # R56: 动态配额——QuotaManager 三级优先(运行时覆盖 > TOML per-tenant > 默认), 热重载生效
    from .quota import make_quota_manager
    _quota_mgr = make_quota_manager()
    _tenant_quota = _quota_mgr.get_quota(namespace)
    cur.execute(
        "SELECT COUNT(*) FROM meta.code_tasks WHERE namespace = %s AND status IN ('pending', 'running')",
        (namespace,),
    )
    _tq_count = cur.fetchone()[0]
    if _tq_count > _tenant_quota:
        # R82: 配额超限审计打点(60s 节流——拾取循环每轮都会到这里, 防刷屏)
        _now = time.time()
        _last = _quota_audit_ts.get(namespace, 0)
        if _now - _last >= 60:
            _quota_audit_ts[namespace] = _now
            try:
                _al.log(None, namespace, "quota_exceeded", None, None,
                        reason=f"{_tq_count} > quota {_tenant_quota}, pickup skipped")
            except OSError:
                pass
        if not quiet:
            print(f"[executor] namespace '{namespace}' quota exceeded: {_tq_count} > {_tenant_quota}, pickup skipped")
        cur.close()
        return []
    # R2: 原子拾取 + R5: 批量上限
    # R22: 两路径统一——if 路径也先 fetch 再逐行 UPDATE(消除重复 fetchall)
    # R41: pickup 返回 timeout_s 列(per-task 超时覆盖, 0=用全局缺省)
    if task_id is not None:
        cur.execute(
            "SELECT task_id, task_name, code_blob, timeout_s FROM meta.code_tasks "
            "WHERE task_id = %s AND status = 'pending' "
            "FOR UPDATE SKIP LOCKED",
            (task_id,),
        )
        rows = cur.fetchall()
        for tid, _tname, _blob, _ts in rows:
            cur.execute("UPDATE meta.code_tasks SET status = 'running' WHERE task_id = %s", (tid,))
            # R28: 审计打点——拾取(pending → running)
            try:
                _al.log(tid, namespace, "picked", "pending", "running", reason="executor pickup")
            except OSError:
                pass
            # R31: 通知发布——拾取(pending → running)
            try:
                _nt.notify("picked", tid, namespace, "pending", "running", reason="executor pickup")
            except Exception:
                pass  # 通知失败不阻断主链
    else:
        # R77: 依赖门控——depends_on 引用未 done 任务的任务不拾取(应用层过滤;
        # 空串→NULL→无阻塞行; 外部依赖(任务不在本表)由 NOT EXISTS 自然放行)
        cur.execute(
            "SELECT task_id, task_name, code_blob, timeout_s FROM meta.code_tasks t "
            "WHERE t.status = 'pending' "
            "AND NOT EXISTS ("
            "  SELECT 1 FROM meta.code_tasks d"
            "  WHERE d.task_id = ANY(string_to_array(NULLIF(t.depends_on, ''), ',')::bigint[])"
            "    AND d.status <> 'done') "
            f"ORDER BY t.task_id LIMIT {BATCH_LIMIT} "
            "FOR UPDATE SKIP LOCKED"
        )
        rows = cur.fetchall()
        for tid, _tname, _blob, _ts in rows:
            cur.execute("UPDATE meta.code_tasks SET status = 'running' WHERE task_id = %s", (tid,))
            # R28: 审计打点——拾取(pending → running)
            try:
                _al.log(tid, namespace, "picked", "pending", "running", reason="executor pickup")
            except OSError:
                pass
    conn.commit()
    # R10: 泄漏清扫
    swept = _sweep_stale_workdirs(max_age_minutes=WORKDIR_MAX_AGE_MINUTES)
    if swept and not quiet:
        print(f"[executor] swept {swept} stale workdir(s)")
    # R11: 资源治理
    batch_t0 = time.time()
    results = []
    # R41: rows 现为 4 列(task_id, task_name, code_blob, timeout_s)——解包 timeout_s 供 compile 覆盖
    for tid, tname, blob, task_timeout in rows:
        # R29: 取消检查点——任务已 canceled 则跳过(批量拾取后可能已被取消)
        cur.execute(
            "SELECT status FROM meta.code_tasks WHERE task_id = %s", (tid,)
        )
        _st_row = cur.fetchone()
        if _st_row and _st_row[0] == "canceled":
            if not quiet:
                print(f"[executor] task {tid}: canceled, skipped")
            results.append(TaskResult(tid, "canceled", "canceled before execute", "canceled", None, None))
            # R28: 审计打点——取消跳过(running → canceled)
            try:
                _al.log(tid, namespace, "canceled", "running", "canceled",
                        reason="canceled between pickup and execute")
            except OSError:
                pass
            # R31: 通知发布——取消跳过(running → canceled)
            try:
                _nt.notify("canceled", tid, namespace, "running", "canceled",
                           reason="canceled between pickup and execute")
            except Exception:
                pass  # 通知失败不阻断主链
            continue
        elapsed = time.time() - batch_t0
        if elapsed > BATCH_TOTAL_BUDGET_S:
            cur.execute(
                "UPDATE meta.code_tasks SET status = 'pending' WHERE task_id = %s AND status = 'running'",
                (tid,),
            )
            conn.commit()
            if not quiet:
                print(f"[executor] task {tid}: budget exhausted, reverted to pending")
            results.append(TaskResult(tid, "pending", "budget exhausted", "budget", None, None))
            continue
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
                if not quiet:
                    print(f"[executor] task {tid}: disk quota exceeded, reverted to pending")
                results.append(TaskResult(tid, "pending", "disk quota", "disk_quota", None, None))
                continue
        except Exception:
            pass
        if not quiet:
            print(f"[executor] task {tid} ({tname}): picked up (atomic)")
        workdir = tempfile.mkdtemp(prefix="vsql-sc4-")
        try:
            if len(blob) > BLOB_LIMIT:
                raise ValueError(f"code_blob too large: {len(blob)} chars (limit 1MB)")
            _meta = decompress(blob)
            src = _meta["src"]
            target = _meta.get("target", "js")
            task_type = _meta.get("task_type", "moonbit")
            if task_type == "vsql":
                dialect = _meta.get("dialect", "postgres")
                # R41: per-task 超时覆盖(任务行 timeout_s 列优先于 blob 元数据)
                task_timeout = task_timeout or int(_meta.get("timeout_s", 0) or 0)
                status, output, error_code, exit_code, duration_ms = compile_vsql(src, workdir, dialect=dialect, timeout_s=task_timeout)
            else:
                # R18: 沙箱静态检查(编译前, 危险模式拒绝 error_code='sandbox_deny')
                try:
                    _warns = check_source(src)
                except SandboxViolation as _sv:
                    cur.execute(
                        "UPDATE meta.code_tasks SET status = 'failed', result = %s, "
                        "error_code = 'sandbox_deny' WHERE task_id = %s",
                        (f"sandbox deny: {_sv.reason}", tid),
                    )
                    conn.commit()
                    if not quiet:
                        print(f"[executor] task {tid}: sandbox deny ({_sv.reason})")
                    results.append(TaskResult(tid, "failed", f"sandbox deny: {_sv.reason}", "sandbox_deny", None, None))
                    continue
                deps = _meta.get("dependencies", "")
                proj = build_temp_project(src, workdir, dependencies=deps)
                # R41: per-task 超时覆盖(任务行 timeout_s 列优先于 blob 元数据)
                task_timeout = task_timeout or int(_meta.get("timeout_s", 0) or 0)
                status, output, error_code, exit_code, duration_ms = compile_and_run(proj, target=target, timeout_s=task_timeout)
            cur.execute(
                "UPDATE meta.code_tasks SET status = %s, result = %s, "
                "error_code = %s, exit_code = %s, duration_ms = %s WHERE task_id = %s",
                (status, output, error_code, exit_code, duration_ms, tid),
            )
            conn.commit()
            # R16: 监控指标 emit(JSONL 追加, fist-mbt 看板消费)
            try:
                _mc.emit(tid, tname, status, error_code, exit_code,
                         duration_ms, target=target, task_type=task_type)
            except OSError:
                pass  # 指标写入失败不阻断任务主链
            # R28: 审计打点——done/failed(running → 终态)
            try:
                _al.log(tid, namespace, "done" if status == "done" else "failed",
                        "running", status,
                        reason=f"error_code={error_code}",
                        extra={"exit_code": exit_code, "duration_ms": duration_ms})
            except OSError:
                pass
            # R31: 通知发布——done/failed(running → 终态)
            try:
                _nt.notify("done" if status == "done" else "failed", tid, namespace,
                           "running", status,
                           reason=f"error_code={error_code}",
                           extra={"exit_code": exit_code, "duration_ms": duration_ms})
            except Exception:
                pass  # 通知失败不阻断主链
            # R57: 慢任务告警——duration 超阈且不在冷却窗 → 发布 "slow" 通知(容错不阻断)
            try:
                _slow_payload = _slow_alerter.check(duration_ms, namespace, tid, tname)
                if _slow_payload:
                    _nt.notify("slow", tid, namespace, "running", status,
                               reason=f"slow task: {_slow_payload['duration_ms']}ms "
                                      f"> threshold {_slow_payload['threshold_ms']}ms",
                               extra=_slow_payload)
                    if not quiet:
                        print(f"[executor] slow task alert: task {tid} ({tname}) took "
                              f"{_slow_payload['duration_ms']}ms (threshold {_slow_payload['threshold_ms']}ms)")
            except Exception:
                pass  # 告警链路异常不阻断任务主链
            # R17: 重试判定——瞬时错误(timeout/executor_error)且 retry_count < MAX 时回退 pending 自动重试
            if status == "failed" and error_code in RETRYABLE_ERRORS:
                cur.execute("SELECT retry_count FROM meta.code_tasks WHERE task_id = %s", (tid,))
                _rc_row = cur.fetchone()
                _rc = _rc_row[0] if _rc_row else 0
                if _rc < MAX_RETRY:
                    cur.execute(
                        "UPDATE meta.code_tasks SET status = 'pending', retry_count = retry_count + 1 "
                        "WHERE task_id = %s AND status = 'failed'",
                        (tid,),
                    )
                    conn.commit()
                    # R135: 守卫落空(status 已非 running——被取消/被恢复回收)则不回退不审计
                    if cur.rowcount == 0:
                        results.append(TaskResult(tid, "skipped", "stale worker: status changed", error_code, exit_code, duration_ms))
                        continue
                    # R28: 审计打点——重试回退(failed → pending)
                    try:
                        _al.log(tid, namespace, "retried", "failed", "pending",
                                reason=f"retryable {error_code}, retry {_rc + 1}/{MAX_RETRY}",
                                extra={"retry_count": _rc + 1})
                    except OSError:
                        pass
                    # R31: 通知发布——重试回退(failed → pending)
                    try:
                        _nt.notify("retried", tid, namespace, "failed", "pending",
                                 reason=f"retryable {error_code}, retry {_rc + 1}/{MAX_RETRY}",
                                 extra={"retry_count": _rc + 1})
                    except Exception:
                        pass  # 通知失败不阻断主链
                    if not quiet:
                        print(f"[executor] task {tid}: retryable ({error_code}), retry {_rc + 1}/{MAX_RETRY}, reverted to pending")
                    results.append(TaskResult(tid, "pending", f"retry {_rc + 1}/{MAX_RETRY} ({error_code})", error_code, exit_code, duration_ms))
                    continue
                # R44: 死信队列——重试耗尽进 dead(不再回退 pending, 终态可查询)
                cur.execute(
                    "UPDATE meta.code_tasks SET status = 'dead' WHERE task_id = %s",
                    (tid,),
                )
                conn.commit()
                try:
                    _al.log(tid, namespace, "dead", "failed", "dead",
                            reason=f"retry exhausted ({_rc + 1}/{MAX_RETRY}, {error_code})",
                            extra={"retry_count": _rc, "error_code": error_code})
                except OSError:
                    pass
                try:
                    _nt.notify("dead", tid, namespace, "failed", "dead",
                             reason=f"retry exhausted ({_rc + 1}/{MAX_RETRY}, {error_code})")
                except Exception:
                    pass
                if not quiet:
                    print(f"[executor] task {tid}: retry exhausted → dead ({error_code})")
                results.append(TaskResult(tid, "dead", f"retry exhausted ({error_code})", error_code, exit_code, duration_ms))
                continue
            if not quiet:
                print(f"[executor] task {tid}: {status} (error_code={error_code} exit={exit_code} dur={duration_ms}ms)")
            results.append(TaskResult(tid, status, output, error_code, exit_code, duration_ms))
        except Exception as e:
            # R17: 异常也走重试判定(executor_error 是瞬时错误)
            # 事务模型修复: 异常路径先 rollback(恢复 InFailedSqlTransaction 污染), 再写错误状态
            try:
                conn.rollback()
            except Exception:
                pass  # rollback 失败不阻断(连接可能已断)
            cur.execute(
                "UPDATE meta.code_tasks SET status = 'failed', result = %s, error_code = 'executor_error' WHERE task_id = %s",
                (f"executor error: {e}"[-2000:], tid),
            )
            conn.commit()
            # R28: 审计打点——异常失败(running → failed)
            try:
                _al.log(tid, namespace, "failed", "running", "failed",
                        reason=f"executor_error: {str(e)[:100]}")
            except OSError:
                pass
            cur.execute("SELECT retry_count FROM meta.code_tasks WHERE task_id = %s", (tid,))
            _rc_row = cur.fetchone()
            _rc = _rc_row[0] if _rc_row else 0
            if _rc < MAX_RETRY:
                cur.execute(
                    "UPDATE meta.code_tasks SET status = 'pending', retry_count = retry_count + 1 "
                    "WHERE task_id = %s AND status = 'failed'",
                    (tid,),
                )
                conn.commit()
                if not quiet:
                    print(f"[executor] task {tid}: retryable exception, retry {_rc + 1}/{MAX_RETRY}")
                results.append(TaskResult(tid, "pending", f"retry {_rc + 1}/{MAX_RETRY} (executor_error)", "executor_error", None, None))
            else:
                # R44: dead letter queue — exception path retry exhausted → dead
                cur.execute(
                    "UPDATE meta.code_tasks SET status = 'dead' WHERE task_id = %s",
                    (tid,),
                )
                conn.commit()
                try:
                    _al.log(tid, namespace, "dead", "failed", "dead",
                            reason=f"retry exhausted (exception, {_rc + 1}/{MAX_RETRY})",
                            extra={"retry_count": _rc, "error_code": "executor_error"})
                except OSError:
                    pass
                try:
                    _nt.notify("dead", tid, namespace, "failed", "dead",
                             reason=f"retry exhausted (exception, {_rc + 1}/{MAX_RETRY})")
                except Exception:
                    pass
                if not quiet:
                    print(f"[executor] task {tid}: retry exhausted → dead ({e})")
                results.append(TaskResult(tid, "dead", f"retry exhausted (executor_error)", "executor_error", None, None))
        finally:
            _rmtree_force(workdir)
    cur.close()
    return results


def run_once(task_id=None, dsn=None, quiet=False):
    """单次拾取执行(公共 API)。返回 TaskResult 列表。"""
    if psycopg2 is None:
        raise RuntimeError("psycopg2 not installed")
    conn = psycopg2.connect(dsn or PG_DSN)
    try:
        return process_pending(conn, task_id=task_id, quiet=quiet)
    finally:
        conn.close()


def watch(interval=5, dsn=None, quiet=False, drain_timeout=30):
    """持续轮询(公共 API)。阻塞直到 SIGTERM/SIGINT/KeyboardInterrupt。

    R32: 每轮心跳打点(watch 循环健康探测的基础)。
    R47: 优雅关停——SIGTERM/SIGINT 触发 drain 模式:
      1. 停止拾取新任务(signal 置位后循环退出拾取)
      2. 等待进行中任务完成(process_pending 剩余任务跑完, 最多 drain_timeout 秒)
      3. 心跳打 dead 标记(监控方判活从 alive → dead)
      4. 清理连接退出
    drain_timeout: 进行中任务最长等待秒数(缺省 30; 0=不等直接退)。
    """
    if psycopg2 is None:
        raise RuntimeError("psycopg2 not installed")
    conn = psycopg2.connect(dsn or PG_DSN)
    # R32: 健康检查器(watch 循环每轮 beat, 监控方读最新心跳判活)
    _hc_watch = make_health_checker()
    # R47: 优雅关停——signal handler 置位 draining 标志(SIGTERM/SIGINT 均触发)
    _draining = [False]  # list 闭包可变(signal handler 内赋值)

    def _stop_handler(signum, frame):
        _draining[0] = True
        if not quiet:
            print(f"\n[executor] signal {signum} received, draining (wait up to {drain_timeout}s)...")

    # signal 注册(主线程; Windows SIGTERM 支持有限但 SIGINT 必支持)
    import signal as _signal
    _prev_handlers = {}
    for _sig in (_signal.SIGTERM, _signal.SIGINT):
        try:
            _prev_handlers[_sig] = _signal.signal(_sig, _stop_handler)
        except (OSError, ValueError, AttributeError):
            pass  # 平台不支持某信号(Windows SIGTERM 可能缺失)——跳过不阻断
    if not quiet:
        print(f"[executor] watching ({interval}s interval, SIGTERM/SIGINT to drain-stop)")
    try:
        while not _draining[0]:
            n = len(process_pending(conn, quiet=quiet))
            # R32: 心跳打点(每轮, 无论有无任务)
            try:
                _hc_watch.beat()
            except OSError:
                pass  # 心跳写入失败不阻断轮询
            if n == 0 and not _draining[0]:
                # R47: sleep 拆分为小段(每 0.5s 检查 draining 标志, 关停响应 <0.5s)
                _waited = 0.0
                while _waited < interval and not _draining[0]:
                    _t_sleep = min(0.5, interval - _waited)
                    time.sleep(_t_sleep)
                    _waited += _t_sleep
        # R47: drain 阶段——循环退出(信号置位), 进行中的 process_pending 已跑完当前批次
        # 心跳打 dead 标记(监控方判活 alive → dead, 区分崩溃与优雅关停)
        try:
            _hc_watch.beat(status="dead")
        except OSError:
            pass
        if not quiet:
            print("[executor] drained, stopped gracefully")
    except KeyboardInterrupt:
        # R47: Ctrl-C 也走 drain(Ctrl-C 在 signal handler 注册后可能直接到此处)
        try:
            _hc_watch.beat(status="dead")
        except OSError:
            pass
        if not quiet:
            print("\n[executor] interrupted, stopped")
    finally:
        # R47: 恢复原 signal handler(库代码不永久改全局状态)
        for _sig, _prev in _prev_handlers.items():
            try:
                _signal.signal(_sig, _prev)
            except (OSError, ValueError, AttributeError):
                pass
        conn.close()


def process_pending_sqlite(backend, quiet=False, namespace="default", limit=None):
    """R145: sqlite 执行路径——与 process_pending(PG) 语义对等。

    复用 backend.pickup(应用层依赖门控+置 running)/
    recover_stuck/write_back(canceled 守卫), 执行段与 PG 路径同源
    (sandbox→compile_and_run/compile_vsql→metrics/审计/通知/慢告警)。
    limit: 单轮拾取上限(缺省 None=全部 pending 可拾取)。
    返回 TaskResult 列表。
    """
    _mc = make_collector()
    _al = make_audit_logger()
    _nt = make_notifier()
    from .slowalert import make_slow_alerter
    _slow_alerter = make_slow_alerter()
    # 悬挂回收(与 PG 路径同语义: started_at 超龄回退 pending)
    try:
        backend.recover_stuck(STUCK_RECOVERY_MINUTES, namespace=namespace)
    except Exception:
        pass
    # 配额检查(与 PG 路径同源 QuotaManager)
    from .quota import make_quota_manager
    _quota_mgr = make_quota_manager()
    _tenant_quota = _quota_mgr.get_quota(namespace)
    cur = backend.conn.cursor()
    cur.execute(
        "SELECT COUNT(*) FROM code_tasks WHERE namespace = ? AND status IN ('pending', 'running')",
        (namespace,),
    )
    if cur.fetchone()[0] > _tenant_quota:
        if not quiet:
            print(f"[executor] namespace '{namespace}' quota exceeded: pickup skipped")
        return []
    rows = backend.pickup(namespace=namespace)
    if limit:
        rows = rows[:limit]
    results = []
    batch_t0 = time.time()
    for tid, tname, blob in rows:
        # 取消检查点(与 PG 路径同语义)
        cur.execute("SELECT status FROM code_tasks WHERE task_id = ?", (tid,))
        row = cur.fetchone()
        if row and row[0] == "canceled":
            results.append(TaskResult(tid, "canceled", "canceled before execute", "canceled", None, None))
            continue
        elapsed = time.time() - batch_t0
        if elapsed > BATCH_TOTAL_BUDGET_S:
            backend.write_back(tid, "pending", "budget exhausted", "budget", None, None)
            results.append(TaskResult(tid, "pending", "budget exhausted", "budget", None, None))
            continue
        # 读取 per-task timeout_s(拾取 3 元组未含, 补查)
        cur.execute("SELECT timeout_s FROM code_tasks WHERE task_id = ?", (tid,))
        task_timeout = (cur.fetchone() or [0])[0] or 0
        workdir = tempfile.mkdtemp(prefix="vsql-sc4-")
        try:
            if len(blob) > BLOB_LIMIT:
                raise ValueError(f"code_blob too large: {len(blob)} chars (limit 1MB)")
            _meta = decompress(blob)
            src = _meta["src"]
            target = _meta.get("target", "js")
            task_type = _meta.get("task_type", "moonbit")
            if task_type == "vsql":
                dialect = _meta.get("dialect", "postgres")
                task_timeout = task_timeout or int(_meta.get("timeout_s", 0) or 0)
                status, output, error_code, exit_code, duration_ms = compile_vsql(src, workdir, dialect=dialect, timeout_s=task_timeout)
            else:
                try:
                    check_source(src)
                except SandboxViolation as _sv:
                    backend.write_back(tid, "failed", f"sandbox deny: {_sv.reason}", "sandbox_deny", None, None)
                    results.append(TaskResult(tid, "failed", f"sandbox deny: {_sv.reason}", "sandbox_deny", None, None))
                    continue
                deps = _meta.get("dependencies", "")
                proj = build_temp_project(src, workdir, dependencies=deps)
                task_timeout = task_timeout or int(_meta.get("timeout_s", 0) or 0)
                status, output, error_code, exit_code, duration_ms = compile_and_run(proj, target=target, timeout_s=task_timeout)
            backend.write_back(tid, status, output, error_code, exit_code, duration_ms)
            try:
                _mc.emit(tid, tname, status, error_code, exit_code, duration_ms, target=target, task_type=task_type)
            except OSError:
                pass
            try:
                _al.log(tid, namespace, "done" if status == "done" else "failed",
                        "running", status, reason=f"error_code={error_code}",
                        extra={"exit_code": exit_code, "duration_ms": duration_ms})
            except OSError:
                pass
            try:
                _nt.notify("done" if status == "done" else "failed", tid, namespace,
                           "running", status, reason=f"error_code={error_code}",
                           extra={"exit_code": exit_code, "duration_ms": duration_ms})
            except Exception:
                pass
            try:
                _slow_payload = _slow_alerter.check(duration_ms, namespace, tid, tname)
                if _slow_payload:
                    _nt.notify("slow", tid, namespace, "running", status,
                               reason=f"slow task: {_slow_payload['duration_ms']}ms",
                               extra=_slow_payload)
                    if not quiet:
                        print(f"[executor] slow task alert: task {tid} took {_slow_payload['duration_ms']}ms")
            except Exception:
                pass
            results.append(TaskResult(tid, status, _paginate_result(output)[0], error_code, exit_code, duration_ms))
        except Exception as e:
            # 异常走重试判定(与 PG 路径同语义: retryable 且未耗尽→回退 pending)
            _rc_row = cur.execute("SELECT retry_count FROM code_tasks WHERE task_id = ?", (tid,)).fetchone()
            _rc = _rc_row[0] if _rc_row else 0
            error_code = "executor_error"
            if _rc < MAX_RETRY:
                cur.execute(
                    "UPDATE code_tasks SET status = 'pending', retry_count = retry_count + 1 "
                    "WHERE task_id = ? AND status = 'running'",
                    (tid,),
                )
                backend.conn.commit()
                results.append(TaskResult(tid, "pending", f"retry {_rc + 1}/{MAX_RETRY} (executor_error)", error_code, None, None))
            else:
                backend.write_back(tid, "dead", f"executor error: {str(e)[:100]}", "executor_error", None, None)
                results.append(TaskResult(tid, "dead", f"executor error: {str(e)[:100]}", "executor_error", None, None))
    return results
