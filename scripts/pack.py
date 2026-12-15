#!/usr/bin/env python3
"""R146: experimental JS CLI zip packer.

This is not yet a verified multi-platform or p3 distribution. The caller must
build the intended revision first; this script intentionally does not claim to
provide Linux native binaries, SQLite execution or database connectivity.

用法: python scripts/pack.py
产物: out/vsql-cli-{ver}-js.zip
前提: 先 `moon build --target js`（打包机需要 moon；解压端只需要 Node 18+）。
"""
import io
import json
import os
import shutil
import zipfile

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
OUT = os.path.join(ROOT, "out")

README = """# vsql CLI — experimental JS package

无需 moon 工具链；已验证环境以验收记录为准。依赖：node >= 18。
本包只提供 Spark/PostgreSQL 编译与静态诊断，不提供数据库连接、Spark/MySQL
执行或 native SQLite `@run`。Linux/p3 普通账号不在已验证范围内。

## 自检
    node cli.js doctor

## 编译注解 SQL 到方言
    node cli.js emit-sql examples/demo.vsql --dialect spark
    node cli.js emit-sql examples/demo.vsql --dialect postgres -o out.sql
    node cli.js emit-plan examples/demo.vsql

## 子命令
    emit-sql | emit-plan | deps | graph | lint | dialect | dialect-diff | preflight | doctor
"""


def main():
    build_cli = os.path.join(
        ROOT, "_build", "js", "release", "build", "adapters", "cli", "cli.js")
    if not os.path.exists(build_cli):
        build_cli = os.path.join(
            ROOT, "_build", "js", "debug", "build", "adapters", "cli", "cli.js")
    assert os.path.exists(build_cli), "cli.js not found — run `moon build --target js` first"

    ver = "0.1.1"
    mod = os.path.join(ROOT, "moon.mod")
    with io.open(mod, encoding="utf-8") as f:
        for line in f:
            if line.startswith("version"):
                ver = line.split("=")[1].strip().strip('"')
                break

    zip_name = f"vsql-cli-{ver}-js.zip"
    zip_path = os.path.join(OUT, zip_name)
    os.makedirs(OUT, exist_ok=True)

    with zipfile.ZipFile(zip_path, "w", zipfile.ZIP_DEFLATED) as z:
        z.write(build_cli, "cli.js")
        z.writestr("package.json", '{"type": "module"}')
        z.writestr("README-DEPLOY.md", README)
        # 金样工作流：内置 demo（var 块式 + 双方言可编译）
        demo = ("--@var {\n"
                "  region <- 'asia' ;\n"
                "--}\n"
                "SELECT id, amount FROM sales WHERE region = '${region}';\n")
        z.writestr("examples/demo.vsql", demo)
    size = os.path.getsize(zip_path)
    print(f"packed: {zip_path} ({size} bytes)")
    return zip_path


if __name__ == "__main__":
    main()
