# 组合链第 1/3 轮报告（寻虫-修复-打磨-验证-清整）— T0r41

- 日期：2026-12-29｜执行者：openseek｜fist-mbt 任务：T0r41（vsql-mbt 组合链第 1/3 轮）
- 基线：`40bb1be`（v0.1.6 发布后 docs 回填提交）

## 寻虫（发现）

1. **脚本/钩子缺可执行位**：`git ls-files -s` 显示 `.githooks/pre-commit`、`playground/build.sh`、`scripts/run_dag_check.sh`、`scripts/build-musl-static.sh` 均为 `100644`；README/USAGE 明确让用户 `cd playground && ./build.sh`，在 Linux/macOS 会直接 `Permission denied`；提交钩子也要求可执行位才能由 git 调用。
2. **`scripts/pack.py` 打包内 README 口径过期**：内嵌 `README_JS` 仍写“只提供 Spark/PostgreSQL”，未写已实现的 MySQL R222 扩展实现；子命令列表缺 `emit-plan-db`；`README_LINUX` 同样缺 mysql 示例。fallback 版本仍写 0.1.1（读不到 moon.mod 时漂移）。
3. **`.githooks/pre-commit` 未对齐零告警门**：钩子只跑 `moon check`，而 AGENTS/CI 的提交门禁是 `moon check --deny-warn`；告警会在本地提交时溜过、到 CI 才红。

## 修复（改动）

- `git add --chmod=+x` 将 `.githooks/pre-commit`、`playground/build.sh`、`scripts/run_dag_check.sh`、`scripts/build-musl-static.sh` 置为 `100755`。
- `scripts/pack.py`：README_JS/README_LINUX 更新为 Spark/PostgreSQL/MySQL（注明 MySQL 为 R222 扩展实现）并补 `--dialect mysql` 示例与 `emit-plan-db`；fallback 版本改 `0.1.6`。
- `.githooks/pre-commit`：`moon check` → `moon check --deny-warn`。
- `analyze/deps_test.mbt` 未改（本轮不改编译器代码）；无回归风险面。

## 打磨（可维护性）

- 脚本权限/打包说明与 README v0.1.6 口径一致；钩子与 CI 门禁同宽（零告警）。
- 验证 `scripts/pack.py` 语法未在本机运行（本机 `python` 不可用，exit 9009）；改动仅为内嵌字符串与 fallback 常量，CI/审核可在有 python 环境复跑。

## 验证

- `moon fmt --check` exit 0；`moon check --deny-warn` exit 0。
- `moon test --target all` = wasm 598/598、wasm-gc 598/598、js 598/598、native 611/611（failed 0）。
- `moon build --target js` / `--target native` exit 0；JS/native `doctor` all checks passed。
- `git diff --check` exit 0；`git ls-files -s` 确认四文件 `100755`。

## 清整

- 临时 `out/`（若被 pack 尝试产生）与 `temp/` 已清；工作树仅保留本轮 7 个改动文件，无未跟踪残留。
- fist-mbt T0r41：claim → execute → submit → verify（详见台账）。
