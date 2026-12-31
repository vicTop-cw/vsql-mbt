# 组合链第 6/6 轮报告（寻虫-修复-打磨-验证-清整）— 第二轮第 3/3 轮

- 日期：2026-12-29｜执行者：openseek｜基线：`1ec0e22`（Round 5 后）
- 说明：本轮 fist-mbt 新单与 `moon publish` 的 escalated 调用均被拒绝（declined），未再重试；工作与记录仍按组合链完成，落盘于本报告/CHANGELOG/memory/验收记录；前两轮 T0r44/T0r45 已完成。

## 寻虫（发现）

- **分发打包缺 Apache-2.0 LICENSE 且 JS zip 无 manifest/SHA256**：`scripts/pack.py` 的 JS/Linux zip 只打入 `cli.js` / `package.json` / `README-DEPLOY.md` / `examples/demo.vsql`，未包含 LICENSE（与仓库 Apache-2.0 合规口径不符）；Linux zip 有 manifest.json + sha256，而 JS zip 没有（验收计划 P1 的黑盒 zip manifest/SHA256 要求连 JS zip 也未满足）。
- **主版本再次领先 mooncakes**：R290/R291 已提交但未发布，需 0.1.8 收口。

## 修复（改动）

- `scripts/pack.py`：JS/Linux zip 均写入 `LICENSE`；JS zip 新增 `manifest.json`（version / target=js / commit / sha256，覆盖 cli.js、package.json、README-DEPLOY.md、examples/demo.vsql、LICENSE）；`write_js_zip(z, ver)` 签名与调用同步；README_JS 增加许可证节；移除重复局部 import（hashlib/subprocess 提到顶部）。
- 版本 0.1.8：`moon.mod`、`adapters/cli/cli.mbt` CLI_VERSION、`CHANGELOG.md`（`[0.1.8] - 2026-12-29`，R290/R291/R292 归入）、`scripts/pack.py` fallback、README/申报书/立项卡/DECEMBER_CHANGES/验收记录同步。

## 打磨

- 分发 zip 合规面补齐（LICENSE + manifest/SHA256 双 zip 一致）；版本/文档/tag/mooncakes 统一到 0.1.8。

## 验证

- `moon fmt --check`、`moon check --deny-warn`、`moon test --target all` = wasm 599 / wasm-gc 599 / js 599 / native 612 全绿；`moon test --target js --release` 599/599；build js+native；JS/native doctor（0.1.8）全绿。
- 发布：提交 `c82589e`（tag `v0.1.8`）已推送 GitHub/GitCode（`1ec0e22..c82589e`）；GitHub Actions run `52509874373` conclusion success；本地 workspace 消费项目验证 `CONSUMER_API_OK SELECT 42;` exit 0；**mooncakes 0.1.8 未发布**（`moon publish` escalated 被拒；`moon search vsql-mbt` 实测仍为 0.1.7）。（2026-12-31 补记：用户要求 moonc ≥ 1.0.0-rc3 复核后批准发布，mooncakes 0.1.8 已在 tag `v0.1.8` 工作树发布成功，见 `docs/acceptance/20261229.md` §6。）详见 `docs/acceptance/20261229.md` §6。
- 说明：本机无 python（exit 9009），`pack.py` 改动未本地执行，仅静态编写并核对；CI 不运行 pack.py。

## 清整

- 工作树干净；temp/ 已清；ignored 构建缓存仅保留 `_build` 与台账 DB。
- 组合链记录：`reports/2026-12-29-combo-round4-report.md`（T0r44）、`combo-round5-report.md`（T0r45）、本报告（第 3/3 轮因批准拒绝未落 fist-mbt 新单，已在最终回复说明）。
