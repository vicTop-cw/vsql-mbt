#!/usr/bin/env python3
"""场景4 回归自检: 四个隐形 bug 的固化断言(实战暴露→修复→回归).

Bug1: codec 往返字节级一致(gzip+base64 无损)
Bug2: 临时项目须 pkgtype(kind: "executable")(main 函数必需, 否则 [4069])
Bug3: js 产出路径固化(_build/js/debug/build/src/main/main.js)
Bug4: 触发器强制 status='pending'(BEFORE INSERT 覆盖显式默认值)

用法: python regression_check.py  (需 PG 5433 在跑 + moon CLI)
"""
import io
import os
import sys
import tempfile
import shutil
import subprocess

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from codec import compress, decompress
from run_task_executor import build_temp_project

PASS = 0
FAIL = 0


def check(name, cond):
    global PASS, FAIL
    if cond:
        PASS += 1
        print(f"  PASS: {name}")
    else:
        FAIL += 1
        print(f"  FAIL: {name}")


def bug1_codec_roundtrip():
    """codec 往返字节级一致。"""
    with tempfile.NamedTemporaryFile(mode="w", suffix=".mbt", delete=False, encoding="utf-8") as f:
        f.write('fn main {\n  println("x")\n}\n')
        src = f.name
    b64 = compress(src)
    out = src + ".out"
    decompress(b64, out)
    with io.open(src, encoding="utf-8") as f1, io.open(out, encoding="utf-8") as f2:
        check("Bug1 codec roundtrip byte-exact", f1.read() == f2.read())
    os.unlink(src)
    os.unlink(out)


def bug2_executable_pkgtype():
    """临时项目须 pkgtype(kind: executable)。"""
    wd = tempfile.mkdtemp(prefix="sc4-b2-")
    proj = build_temp_project('fn main {\n  println("y")\n}\n', wd)
    pkg = io.open(os.path.join(proj, "src", "main", "moon.pkg"), encoding="utf-8").read()
    check("Bug2 temp project has executable pkgtype", 'pkgtype(kind: "executable")' in pkg)
    shutil.rmtree(wd, ignore_errors=True)


def bug3_js_artifact_path():
    """js 产出路径固化。"""
    wd = tempfile.mkdtemp(prefix="sc4-b3-")
    proj = build_temp_project('fn main {\n  println("z")\n}\n', wd)
    r = subprocess.run(["moon", "build", "--target", "js"], cwd=proj,
                       capture_output=True, text=True, timeout=120)
    js = os.path.join(proj, "_build", "js", "debug", "build", "src", "main", "main.js")
    check("Bug3 js artifact at fixed path", r.returncode == 0 and os.path.exists(js))
    shutil.rmtree(wd, ignore_errors=True)


def bug4_trigger_pending():
    """触发器强制 status='pending'(需 PG)。"""
    try:
        import psycopg2
        conn = psycopg2.connect(os.environ.get(
            "PG_DSN", "host=127.0.0.1 port=5433 dbname=postgres user=postgres password=postgres"))
        conn.autocommit = True
        cur = conn.cursor()
        cur.execute("INSERT INTO meta.code_tasks (task_name, code_blob, status) "
                    "VALUES ('regress_probe', 'x', 'done') RETURNING status")
        row = cur.fetchone()
        check("Bug4 trigger overrides status to pending", row[0] == "pending")
        cur.execute("DELETE FROM meta.code_tasks WHERE task_name = 'regress_probe'")
        conn.close()
    except Exception as e:
        check(f"Bug4 trigger (PG unavailable: {e})", False)


def bug5_pg_connect_captured():
    """PG 连接失败须捕获优雅退出(R1 寻虫修复: main 裸奔 psycopg2.connect)。"""
    src = io.open(os.path.join(os.path.dirname(os.path.abspath(__file__)),
                    "run_task_executor.py"), encoding="utf-8").read()
    # 修复特征: connect 包在 try/except 里 + 失败 return 1
    has_try = "try:\n        conn = psycopg2.connect" in src
    has_except = "except Exception as e:" in src and "PG connect failed" in src
    check("Bug5 PG connect failure captured (try/except + graceful exit)",
          has_try and has_except)


def main():
    print("scenario4 regression check:")
    bug1_codec_roundtrip()
    bug2_executable_pkgtype()
    bug3_js_artifact_path()
    bug4_trigger_pending()
    bug5_pg_connect_captured()
    print(f"total: PASS={PASS} FAIL={FAIL}")
    return 0 if FAIL == 0 else 1


if __name__ == "__main__":
    sys.exit(main())
