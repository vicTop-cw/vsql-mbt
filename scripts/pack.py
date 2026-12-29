#!/usr/bin/env python3
"""R146/R147: 黑盒分发打包脚本。

用法: python scripts/pack.py [--musl-bin <musl cli.exe 路径>]
产物:
  out/vsql-cli-{ver}-js.zip     node 直跑（依赖 node >= 18，与 moon 无关）
  out/vsql-cli-{ver}-linux.zip  musl 二进制 + cli.js 双路径（可选，提供 --musl-bin 或
                                out/musl-cli.exe 存在时产出）

前提: 打包机先 `moon build --target js`（解压端永不需要 moon）。
"""
import argparse
import hashlib
import io
import json
import os
import subprocess
import zipfile

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
OUT = os.path.join(ROOT, "out")

README_JS = """# vsql CLI — experimental JS package

无需 moon 工具链；已验证环境以验收记录为准。依赖：node >= 18。
本包提供 Spark / PostgreSQL / MySQL 编译器方言与静态诊断（MySQL 为 R222 扩展实现），
不提供数据库连接、Spark/MySQL 执行或 native SQLite `@run`。

## 自检
    node cli.js doctor

## 编译注解 SQL 到方言
    node cli.js emit-sql examples/demo.vsql --dialect spark
    node cli.js emit-sql examples/demo.vsql --dialect postgres -o out.sql
    node cli.js emit-sql examples/demo.vsql --dialect mysql
    node cli.js emit-plan examples/demo.vsql

## 子命令
    emit-sql | emit-plan | emit-plan-db | deps | graph | lint | dialect | dialect-diff | preflight | doctor

## 许可证
    Apache-2.0（见随包 LICENSE）
"""

README_LINUX = """# vsql CLI (Linux, musl + js) — p3 部署包

按宿主环境二选一（均与 moon 工具链无关）：

## CentOS 7 / 无 musl / 无 Node（主路径）
    chmod +x cli.exe vsql.sh
    sh vsql.sh doctor       # 经随包 musl loader 运行，不要求宿主机安装 musl

## Alpine / 已有 musl
    chmod +x cli.exe
    ./cli.exe doctor

## 有 Node（>= 18）
    node cli.js doctor

## 编译注解 SQL 到方言
    sh vsql.sh emit-sql examples/demo.vsql --dialect postgres
    sh vsql.sh emit-sql examples/demo.vsql --dialect mysql
    node cli.js emit-sql examples/demo.vsql --dialect postgres -o out.sql

## 子命令
    emit-sql | emit-plan | emit-plan-db | deps | graph | lint | dialect | dialect-diff | preflight | doctor

## p3 生产集成示例

编译目录下全部 .vsql 并落盘方言 SQL（crontab 定时巡检）：
    # crontab -e
    0 2 * * * cd /opt/vsql && for f in workflows/*.vsql; do sh vsql.sh emit-sql "$f" --dialect spark -o "out/$(basename $f .vsql).sql" || logger -t vsql "emit failed: $f"; done

注意：本包是编译前端，产物 SQL 交给既有任务通道（如 PG broker / Spark 提交）执行；
本包自身不连接数据库。版本/构建信息见 manifest.json。
"""

DEMO = (
    "--@var {\n"
    "  region <- 'asia' ;\n"
    "--}\n"
    "SELECT id, amount FROM sales WHERE region = '${region}';\n"
)


def read_version():
    ver = "0.1.8"
    with io.open(os.path.join(ROOT, "moon.mod"), encoding="utf-8") as f:
        for line in f:
            if line.startswith("version"):
                ver = line.split("=")[1].strip().strip('"')
                break
    return ver


def find_cli_js():
    for channel in ("release", "debug"):
        p = os.path.join(
            ROOT, "_build", "js", channel, "build", "adapters", "cli", "cli.js")
        if os.path.exists(p):
            return p
    raise AssertionError("cli.js not found — run `moon build --target js` first")


def write_js_zip(z, ver):
    cli_bytes = open(find_cli_js(), "rb").read()
    license_bytes = open(os.path.join(ROOT, "LICENSE"), "rb").read()
    manifest = {
        "version": ver,
        "target": "js",
        "commit": subprocess.run(
            ["git", "rev-parse", "HEAD"], capture_output=True, text=True,
            cwd=str(ROOT)).stdout.strip() if _git_ok() else "",
        "sha256": {},
    }
    entries = [
        ("cli.js", cli_bytes),
        ("package.json", json.dumps({"type": "module"}).encode()),
        ("README-DEPLOY.md", README_JS.encode()),
        ("examples/demo.vsql", DEMO.encode()),
        ("LICENSE", license_bytes),
    ]
    for name, data in entries:
        z.writestr(name, data)
        manifest["sha256"][name] = hashlib.sha256(data).hexdigest()
    z.writestr("manifest.json", json.dumps(manifest, indent=2))


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("--musl-bin", default=os.path.join(OUT, "musl-cli.exe"),
                        help="musl native cli.exe 路径（存在则产出 linux zip）")
    args = parser.parse_args()

    ver = read_version()
    os.makedirs(OUT, exist_ok=True)

    # js zip：恒产
    js_zip = os.path.join(OUT, f"vsql-cli-{ver}-js.zip")
    with zipfile.ZipFile(js_zip, "w", zipfile.ZIP_DEFLATED) as z:
        write_js_zip(z, ver)
    print(f"packed: {js_zip} ({os.path.getsize(js_zip)} bytes)")

    # linux zip：提供 musl 二进制时产出
    if os.path.exists(args.musl_bin):
        linux_zip = os.path.join(OUT, f"vsql-cli-{ver}-linux.zip")
        loader = os.path.join(OUT, "ld-musl-x86_64.so.1")
        vsql_sh = (
            "#!/bin/sh\n"
            'DIR="$(cd "$(dirname "$0")" && pwd)"\n'
            'exec "$DIR/ld-musl-x86_64.so.1" --library-path "$DIR" "$DIR/cli.exe" "$@"\n'
        )
        files = {"cli.exe": None, "cli.js": None, "README-DEPLOY.md": None,
                 "examples/demo.vsql": None}
        manifest = {
            "version": ver,
            "target": "linux-x86_64",
            "commit": subprocess.run(
                ["git", "rev-parse", "HEAD"], capture_output=True, text=True,
                cwd=str(ROOT)).stdout.strip() if _git_ok() else "",
            "musl_loader_included": os.path.exists(loader),
        }
        with zipfile.ZipFile(linux_zip, "w", zipfile.ZIP_DEFLATED) as z:
            def _add(name, data_bytes=None):
                if data_bytes is None:
                    return
                z.writestr(name, data_bytes)
                manifest["sha256"][name] = hashlib.sha256(data_bytes).hexdigest()

            manifest["sha256"] = {}
            with open(args.musl_bin, "rb") as f:
                bin_bytes = f.read()
            _add("cli.exe", bin_bytes)
            _add("cli.js", open(find_cli_js(), "rb").read())
            _add("package.json", json.dumps({"type": "module"}).encode())
            _add("README-DEPLOY.md", README_LINUX.encode())
            _add("examples/demo.vsql", DEMO.encode())
            _add("LICENSE", open(os.path.join(ROOT, "LICENSE"), "rb").read())
            _add("vsql.sh", vsql_sh.encode())
            if os.path.exists(loader):
                with open(loader, "rb") as f:
                    _add("ld-musl-x86_64.so.1", f.read())
            z.writestr("manifest.json", json.dumps(manifest, indent=2))
        print(f"packed: {linux_zip} ({os.path.getsize(linux_zip)} bytes)")
    else:
        print("linux zip skipped (no musl binary; pass --musl-bin)")
    return None


def _git_ok():
    try:
        subprocess.run(["git", "rev-parse", "--git-dir"], capture_output=True,
                       check=True, cwd=str(ROOT))
        return True
    except Exception:
        return False


if __name__ == "__main__":
    main()
