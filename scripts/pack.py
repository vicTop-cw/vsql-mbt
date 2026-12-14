#!/usr/bin/env python3
"""R146: 黑盒分发打包脚本——产出与 moon 工具链无关的 zip。

用法: python scripts/pack.py
产物: out/vsql-cli-{ver}-js.zip
  cli.js            # node 直跑，零第三方依赖（与 moon 无关）
  doctor 说明       # README-DEPLOY.md（解压即用）
  examples/*.vsql   # 金样工作流（emit-sql/plan 直跑验证）
前提: 先 `moon build --target js`（打包机需要 moon；解压端永不需要）。
"""
import io
import json
import os
import shutil
import zipfile

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
OUT = os.path.join(ROOT, "out")

README = """# vsql CLI — 黑盒使用说明

解压即用，无需 moon 工具链。唯一依赖：node >= 18。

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
                "  region <- 'asia'\n"
                "--}\n"
                "SELECT id, amount FROM sales WHERE region = ${region};\n")
        z.writestr("examples/demo.vsql", demo)
    size = os.path.getsize(zip_path)
    print(f"packed: {zip_path} ({size} bytes)")
    return zip_path


if __name__ == "__main__":
    main()
