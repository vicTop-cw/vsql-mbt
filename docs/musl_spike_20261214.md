# musl 静态打包 spike 计划（W8-0，2026-12-14）

> 状态：**受阻于工具链版本分发**，非技术路线问题。本文档记录实证过程、根因与续作步骤。

## 目标（AGENTS.md §9 W8-0）

native `-static` + `sqlite3.c` amalgamation 静态链接实证：无 libsqlite3 的干净容器可跑 `@run`。

## 已实证（本机实测）

1. **WSL musl-tools 就绪**：`musl-gcc`（Ubuntu 11.4.0 wrapper）+ `x86_64-linux-musl-gcc` 可用。
2. **WSL moon 工具链可用**：0.1.20261021（a4f8933）。
3. **Windows native 构建通过**：`moon build --target native` 产出
   `_build/native/debug/build/adapters/cli/cli.exe`（与 mcp_stdio.exe）。
4. **spike 源码副本就绪**：WSL `~/fist-spike`（moon.mod 去掉 async 依赖、
   移除 mcp_stdio 适配器——仅 CLI 需要；analyze/emit/dialect 已补齐）。

## 根因（阻断点）

- 主仓 registry 依赖 `moonbitlang/async@0.22.11` 构建于 core `093cb8f9c`
  （对应 moon **0.1.20261126**）。
- WSL moon 0.1.20261021 内置 core 较旧，级联缺 `compress/gzip`、`simd`、
  `internal/checksum` 等包；整库同步 Windows core lib（344M，71 目录）后仍失败——
  moon 按版本 hash 解析 registry 包，旧工具链不认新 core。
- **修复必须换匹配版本工具链**：WSL 安装 moon 0.1.20261126。
- 阻断：`cli.moonbitlang.com`（含 installers/binaries 全路径）从本网络访问
  一律 403（WSL 与 Windows 侧同）；官方安装器脚本静默不生效。
  镜像/代理未测（下一轮第一动作）。

## 续作步骤（解除 403 后，预计 <1h）

1. WSL 安装 moon 0.1.20261126 Linux 版（moonup 或手动放置 `~/.moon/bin`）。
2. `cd ~/fist-spike && moon build --target native`（registry cache/index 已就位）。
3. musl 静态链接：生成 C 后以 `musl-gcc -static` 重链
   （或在 spike 的 moon.pkg 加 `-static` link-flag；sqlite3.c amalgamation 一并编入）。
4. 干净容器验证：`docker run --rm -v <bin>:/cli alpine /cli doctor`
   （无 libsqlite3 环境跑 `@run` 用例）。
5. 双平台产物 + doctor 自检入 `out/` 分发。

## spike 副产物

- WSL `~/fist-spike`：可复用的 Linux 构建工作副本（registry cache/index/core lib
  已同步，换 moon 版本后即时可建）。
- sqlite 执行路径对等性已先行落地（`process_pending_sqlite`，commit 7cae0c1）。
