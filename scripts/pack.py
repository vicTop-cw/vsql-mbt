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
import io
import json
import os
import zipfile

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
OUT = os.path.join(ROOT, "out")

README_JS = """# vsql CLI — experimental JS package

无需 moon 工具链；已验证环境以验收记录为准。依赖：node >= 18。
本包只提供 Spark/PostgreSQL 编译与静态诊断，不提供数据库连接、Spark/MySQL
执行或 native SQLite `@run`。

## 自检
    node cli.js doctor

## 编译注解 SQL 到方言
    node cli.js emit-sql examples/demo.vsql --dialect spark
    node cli.js emit-sql examples/demo.vsql --dialect postgres -o out.sql
    node cli.js emit-plan examples/demo.vsql

## 子命令
    emit-sql | emit-plan | deps | graph | lint | dialect | dialect-diff | preflight | doctor
"""

README_LINUX = """# vsql CLI (Linux, musl + js) — p3 部署包

两个产物二选一（均与 moon 工具链无关）：
1. cli.exe — musl 动态链接二进制（Alpine 原生可跑；其他发行版需已装 musl libc）
2. cli.js  — node 直跑（node >= 18，任何 Linux 通用）

## 自检
    chmod +x cli.exe
    ./cli.exe doctor        # musl 系统
    node cli.js doctor      # 通用（需 node）

## 编译注解 SQL 到方言
    ./cli.exe emit-sql examples/demo.vsql --dialect postgres
    node cli.js emit-sql examples/demo.vsql --dialect postgres -o out.sql
    node cli.js emit-plan examples/demo.vsql

## 子命令
    emit-sql | emit-plan | deps | graph | lint | dialect | dialect-diff | preflight | doctor
"""

DEMO = (
    "--@var {\n"
    "  region <- 'asia' ;\n"
    "--}\n"
    "SELECT id, amount FROM sales WHERE region = '${region}';\n"
)


def read_version():
    ver = "0.1.1"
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


def write_js_zip(z):
    z.write(find_cli_js(), "cli.js")
    z.writestr("package.json", json.dumps({"type": "module"}))
    z.writestr("README-DEPLOY.md", README_JS)
    z.writestr("examples/demo.vsql", DEMO)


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
        write_js_zip(z)
    print(f"packed: {js_zip} ({os.path.getsize(js_zip)} bytes)")

    # linux zip：提供 musl 二进制时产出
    if os.path.exists(args.musl_bin):
        linux_zip = os.path.join(OUT, f"vsql-cli-{ver}-linux.zip")
        with zipfile.ZipFile(linux_zip, "w", zipfile.ZIP_DEFLATED) as z:
            z.write(args.musl_bin, "cli.exe")
            z.write(find_cli_js(), "cli.js")
            z.writestr("package.json", json.dumps({"type": "module"}))
            z.writestr("README-DEPLOY.md", README_LINUX)
            z.writestr("examples/demo.vsql", DEMO)
        print(f"packed: {linux_zip} ({os.path.getsize(linux_zip)} bytes)")
    else:
        print("linux zip skipped (no musl binary; pass --musl-bin)")
    return None


if __name__ == "__main__":
    main()
