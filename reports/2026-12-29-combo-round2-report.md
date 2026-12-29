# 组合链第 2/3 轮报告（寻虫-修复-打磨-验证-清整）— T0r42

- 日期：2026-12-29｜执行者：openseek｜fist-mbt 任务：T0r42（vsql-mbt 组合链第 2/3 轮）
- 基线：`1113554`（Round 1 后）

## 寻虫（发现）

1. **main 包 blackbox 测试布局告警**：`moon test` 持续打印 `Main package adapters/cli uses blackbox-only test inputs (_test.mbt files) ... Main packages will stop generating blackbox tests in a future release`。根因是 native sqlite 测试以 blackbox 形态放在可执行 main 包（`adapters/cli/sqlite_ffi_test.native.mbt`，调用 `@cli.*`）。这会在未来工具链升级时导致测试消失，属真实可维护性风险。
2. **R286 字符迭代改写缺 Unicode 回归锁**：`analyze/deps.mbt::strip_quotes` 在 R286 从 UTF-16 code unit 索引改为 Char 迭代，但现有 `R266` 测试仅覆盖 ASCII `a''b`，没有锁定非 ASCII/非 BMP 分区值不被截断或 panic。

## 修复（改动）

- `git mv adapters/cli/sqlite_ffi_test.native.mbt → adapters/cli/sqlite_ffi_wbtest.native.mbt`，13 处 `@cli.sqlite_eval` / `@cli.run_eval` 改为包内直呼 `sqlite_eval` / `run_eval`（whitebox 形态）；工具链不再告警，native sqlite 测试仍全部运行（native 测试数 611 → 612 含新增回归锁）。
- `analyze/deps_test.mbt` 新增 `partition value unescape preserves unicode (R288)`：`label='中''文-é🙂'` → `中'文-é🙂`，锁定 Char 迭代行为。

## 打磨

- 消除工具链包布局告警，未来 moon 升级不会静默停生成 `adapters/cli` 黑盒测试。
- 分区值字符串处理增加 Unicode/非 BMP 回归锁。

## 验证

- `moon fmt --check` exit 0；`moon check --deny-warn` exit 0。
- `moon test --target all` = wasm 599/599、wasm-gc 599/599、js 599/599、native 612/612（failed 0）；输出中已无 blackbox-only 布局告警。
- `moon build --target js` / `--target native` exit 0；JS/native `doctor` all checks passed。
- `git diff --check` exit 0。

## 清整

- 原 `sqlite_ffi_test.native.mbt` 已删除（git mv），无副本残留；临时文件已清。
- fist-mbt T0r42：claim → execute → submit → verify（详见台账）。
