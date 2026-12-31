# 2026 年 12 月新增贡献与验收映射

> 用途：区分本届赛事期间的新增工作与历史代码量。赛事启动日、实际 Proposal 和提交 SHA 尚未由用户提供；当前暂按 2026-12-01 起统计，最终必须按赛方记录修正。

## 已有提交证据（待按实际起点复核）

- 12 月上旬：日期渲染与两阶段模式、渲染守卫、sink/transform/dialect、plan 与依赖、实战场景及回归。
- 12 月 10 日：mooncakes v0.1.1 发布及相关文档。
- 12 月 11 日：初审缺口诊断、申报材料修订、验收脚本与工程格式治理。
- 12 月 14 日：黑盒分发与 musl 缺口盘点、SQLite 执行路径对等、doctor 与 JS zip 初步实现。

以上仅为主题索引，不直接等同于“本届有效新增贡献”。最终清单使用：

```sh
git log --since="<赛事启动日期>" --until="<验收提交日期>" \
  --date=short --pretty=format:"%h %ad %s"
```

## 本次验收整改（R147，待提交 SHA）

1. `emit-sql` 与 `dialect` 共用严格方言选择，修复 `emit-sql --dialect` 被忽略；支持 `postgres`/`pg`，未知方言报 `E_DIALECT_UNSUPPORTED` 并非 0 退出。
2. `--dialect` 可位于模板路径前后；修复从索引 1 开始扫描导致的前置参数遗漏。
3. `doctor` 改为纯内存精确检查 Spark/PG 输出、plan JSON version=1 和 `E_LOOP_UNCLOSED`，不再在用户目录固定写删文件。
4. CI 必需轴收敛为 Ubuntu + MoonBit 0.1.20261126 的 check/fmt/build/js/native tests/doctor；musl 改为手动实验，不把未承诺功能作为主门禁。
5. 申报与 README 统一为“两个编译器方言 + 离线编译/静态检查”；p3、Linux、多库执行、JVM runtime 等移出本期承诺。

## 验收时必须补充

- 实际赛事启动日期与 Proposal 版本；
- 本整改的 commit SHA、是否合并 main、是否 push；
- 公开 CI run 链接与结论；
- 0.1.2 是否发布、tag 与 mooncakes 链接；
- 当次测试实际数量，而非沿用旧报告中的 337/347。

## 验收前收尾（2026-12-29）

- 目标版本：`moon.mod` / `CLI_VERSION` / tag 为 **v0.1.8**（tag `v0.1.8` 指向本次验收发布提交；R282–R292 均在 v0.1.8）；历史 tag `v0.1.1`–`v0.1.7` 均在仓库。线上 mooncakes 2026-12-31 实测（`moon search vsql-mbt`）最新为 0.1.8：在 tag `v0.1.8` 工作树执行 `moon publish` exit 0（Server status 200 OK），发布前以 `moonc v1.0.0-rc3+59b6157b9` 复跑全量门禁全绿。
- 本地实测（2026-12-29）：`moon fmt --check` rc=0；`moon check --deny-warn` rc=0；`moon test --target all` = wasm 599/599、wasm-gc 599/599、js 599/599、native 612/612；`moon build --target js|native` rc=0；JS/native `doctor` all checks passed；`emit-sql` 的 Spark/PG/MySQL 与未知方言 `oracle` 非 0 退出均实测。
- 仓库清理：仅保留 `main` 分支与单工作树，已并入的远端分支清理；`git worktree list` 只有主工作树。
- 当次详细记录（含目标提交 SHA 与 CI run 链接）：`docs/acceptance/20261229.md`。
