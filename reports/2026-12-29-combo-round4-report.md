# 组合链第 4/6 轮报告（寻虫-修复-打磨-验证-清整）— T0r44

- 日期：2026-12-29｜执行者：openseek｜fist-mbt 任务：T0r44（新一轮组合链 1/3）
- 基线：`392c2ec`（v0.1.7 发布后 docs 回填）

## 寻虫（发现）

1. **`scripts/run_dag_check.sh` 的 `moon test` 实际没跑 js 权威门禁**：脚本头注释写“零告警检查 + 全仓测试（js 后端为权威门禁）”，但 `moon.mod` 设置 `preferred_target = "wasm"`；`moon test` 不带 `--target` 时按 preferred target 只跑 wasm。按该判据脚本验收会得到“通过”但从未执行注释承诺的 js 轴（假绿）。
2. **验收计划 §五 证据仍停留在 v0.1.6**：`vsql_contest_conservative_acceptance_plan.md` 的 CI 行仍写 run 52457042669 / v0.1.6，消费项目仍写 `@0.1.6`，口径行仍写 tag `v0.1.6`=`8d41b7d`，新增贡献行仍写 CHANGELOG `0.1.6`。

## 修复（改动）

- `scripts/run_dag_check.sh`：`moon test` → `moon test --target js`，注释明确“moon.mod preferred_target=wasm，所以必须显式 --target js”。
- `docs/competition/vsql_contest_conservative_acceptance_plan.md` §五 更新到 v0.1.7：CI run 52495259870 + docs 52495682579、消费项目 `@0.1.7`、tag `v0.1.7`=`d88f31b`、CHANGELOG `0.1.7`；黑盒 zip 保留 `[ ]` 并注明本机无 python。

## 打磨

- 消除“脚本注释承诺 js 权威、实际跑 wasm”的口径/行为分叉；验收计划清单与当前 v0.1.7 发布证据同源。

## 验证

- `moon fmt --check` exit 0；`moon check --deny-warn` exit 0；`moon test --target all` 全目标绿（wasm/wasm-gc/js 599、native 612）；`moon test --target js` 599/599；`moon build --target js` exit 0。
- 直接等价执行脚本判据：`moon check --deny-warn` + `moon test --target js` 通过。

## 清整

- 无新增临时文件；工作树只含本轮脚本/文档改动。
- fist-mbt T0r44：claim → execute → submit → verify。
