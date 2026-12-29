# 组合链第 5/6 轮报告（寻虫-修复-打磨-验证-清整）— T0r45

- 日期：2026-12-29｜执行者：openseek｜fist-mbt 任务：T0r45（新一轮组合链 2/3）
- 基线：`0c45ca9`（Round 4 后）

## 寻虫（发现）

- **USAGE `lint examples/daily_etl.vsql` 示例输出过期**：`USAGE.md` §5 只列 1 行 `W_UNCOVERED_DEP`，实际 CLI 实跑输出 3 行（还有 line 1 和 line 2 两条 `W_VAR_LINE_DEPRECATED`，由于 daily_etl 仍使用行式 `--@var`）。按文档复现会看到多出的 warning，与文档不符（也与上轮修的 demo_bad/preflight 示例同族）。

## 修复（改动）

- `USAGE.md` §5：按 `moon run adapters/cli --target js -- lint examples/daily_etl.vsql` 实跑输出补齐 `W_VAR_LINE_DEPRECATED` 两行，文案说明 warning 来源（R267 段归属 + 弃用行式 @var）。

## 打磨

- 文档示例与实际 CLI 输出逐行一致；USAGE §5/§8 的 demo_bad、daily_etl、preflight 三个示例全部已对齐。

## 验证

- `moon fmt --check` / `moon check --deny-warn` / `moon test --target js`（599/599）全绿（本轮仅改文档）。
- 实跑 `lint examples/daily_etl.vsql` exit=0，输出与文档 3 行一致。

## 清整

- 无临时文件残留；工作树仅 USAGE/CHANGELOG/记录改动。
- fist-mbt T0r45：claim → execute → submit → verify。
