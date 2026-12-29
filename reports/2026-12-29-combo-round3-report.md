# 组合链第 3/3 轮报告（寻虫-修复-打磨-验证-清整）— T0r43

- 日期：2026-12-29｜执行者：openseek｜fist-mbt 任务：T0r43（vsql-mbt 组合链第 3/3 轮）
- 基线：`29a9f07`（Round 2 后）

## 寻虫（发现）

1. **USAGE lint/preflight 示例路径与输出过期**：`USAGE.md` §5/§8 仍写不存在的 `/tmp/lint_demo.vsql`，输出只有 2 行；当前 `examples/demo_bad.vsql` 实跑还包含 `W_UNCOVERED_DEP`、`W_VAR_LINE_DEPRECATED`，preflight 末尾还有 `sink: 0 / transform: 0 / dialect:`。
2. **R287/R288 后 main 与 mooncakes 再次漂移**：v0.1.6 发布后 R287/R288 已入库但未发布，正式快照前需版本 0.1.7（tag/mooncakes 同版），并把验收记录/申报材料测试数刷新为 599/612。
3. **本地 ignored 残留**：`examples/realworld/scenario5-file-runtime/{_build,.mooncakes}` 与 `runtime/jvm/acceptance/{lib,build}` 仍占本地目录（不进 git，但违反清整纪律）。

## 修复（改动）

- `USAGE.md` §5/§8：改用已入库 `examples/demo_bad.vsql`，补齐 lint/preflight 实际输出行（与 `docs/demo-script.md`、CLI 实测一致）。
- 版本发布 0.1.7：`moon.mod`、`adapters/cli/cli.mbt` CLI_VERSION、`CHANGELOG.md`（`[0.1.7] - 2026-12-29`，R287/R288/R289 归入）、`scripts/pack.py` fallback、README/申报书/立项卡/DECEMBER_CHANGES/验收记录同步；playground bundle 随 0.1.7 重新构建同步。
- 清整：删除 scenario5 `_build`/`.mooncakes` 与 runtime/jvm acceptance `lib`/`build` 本地缓存。

## 打磨

- 版本/文档/打包/验收记录全口径统一到 v0.1.7，测试数更新为 wasm/wasm-gc/js 599 + native 612；正式发布 tag/mooncakes 与 main 对齐。
- USAGE 示例路径现在真实可复制执行（`examples/demo_bad.vsql` 已入库）。

## 验证

- `moon fmt --check` exit 0；`moon check --deny-warn` exit 0。
- `moon test --target all` = wasm 599/599、wasm-gc 599/599、js 599/599、native 612/612（failed 0）；`moon test --target js --release` = 599/599 passed。
- `moon build --target js` / `--target native` exit 0；JS/native `doctor` all checks passed（version 0.1.7）。
- 发布：`d88f31bffb5fbd4d61e5f52d4ddac858c02e1356`（tag `v0.1.7`）；mooncakes `vicTop-cw/vsql-mbt@0.1.7` 已发布（moon search 确认）；全新消费项目 `moon add @0.1.7` + `@core.scan`/`@core.render` → `CONSUMER_API_OK SELECT 42;`；GitHub Actions `check` run `52495259870` success（详见 `docs/acceptance/20261229.md` §6）。

## 清整

- 工作树干净，无 temp/out/ignored 本地残留（除构建缓存 `_build` 与台账 DB）。
- fist-mbt T0r43：claim → execute → submit → verify；三轮组合链 T0r41/T0r42/T0r43 全部完成。
