#!/bin/sh
# T0.1.1 验收判据（fist-mbt run_check 判据脚本）：
# 零告警检查 + 全仓测试（js 后端为权威门禁；moon.mod preferred_target=wasm，
# 所以必须显式 --target js，否则 moon test 默认跑 wasm）。
set -e
cd "$(dirname "$0")/.."
moon check --deny-warn
moon test --target js
