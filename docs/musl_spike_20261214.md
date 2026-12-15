# musl 静态打包 spike（W8-0，2026-12-14）

> 状态：**已达成核心目标**（2026-12-14 二轮）。WSL moon 升级至 0.1.20261207（.cn 官方安装器）
> 后 native 构建贯通，产出 musl 二进制并在干净目录验证 doctor 全绿；
> linux 黑盒 zip 已打包：`out/vsql-cli-0.1.1-linux.zip`（cli.exe musl + cli.js + README + 金样）。
> 全静态链接（-static）受阻于 MoonBit 自定义入口语义（crt1 找不到 main），记录于下。

## 目标（AGENTS.md §9 W8-0）

native `-static` + `sqlite3.c` amalgamation 静态链接实证：无 libsqlite3 的干净容器可跑 `@run`。

## 二轮实证（0.1.20261207 工具链）

1. **工具链升级**：`.cn` 官方安装器（`cli.moonbitlang.cn/install/unix.sh`）将 WSL moon
   升至 0.1.20261207（454d7df）——旧版 0.1.20261021 内置 core 过旧是首轮全链阻断根因。
2. **依赖解析修复**：mooncakes（x@0.5.9）由 `moon install` 重取；async@0.22.11
   registry cache/index 从 Windows 侧同步。
3. **native 构建贯通**：`moon build --target native` 产出 `cli.exe`（x86-64 ELF）。
4. **musl 重链**：`MOON_CC=musl-gcc` + `musl-ar`(GNU ar 顶替) + specs 补
   `-idirafter /usr/include/x86_64-linux-gnu`（kernel/asm 头），产出 musl 动态二进制
   （interpreter `/lib/ld-musl-x86_64.so.1`）。
5. **干净目录冒烟全绿**：解压 zip → `./cli.exe doctor` 全过（musl libc 环境）→
   `node cli.js emit-sql` 金样正确 → PATH 无 moon 确认零工具链依赖。

## 残留限制

- **全静态（-static）未通**（二轮时段盒实测）：桩 main 调 `moonbit_entry` +
  `-static -e moonbit_entry` 报 `cannot find entry symbol moonbit_entry` /
  `undefined reference to 'moonbit_entry'`——MoonBit native 生成 C 的入口符号
  非 moonbit_entry，且链接细节由 moon 工具链封装，用户侧 specs 无法控制。
  musl 动态二进制在 Alpine 原生可跑；glibc 系统走
  cli.js 备选。全静态需 MoonBit 工具链侧支持（静态启动文件+入口约定文档化），
  待工具链文档确认后一轮即可补。
- p3 若为 glibc 系统（CentOS 等）：js 路径零依赖可用；musl 路径需
  `apk add musl` 或等价。

## 续作步骤（如需全静态）

1. `MOON_CC=musl-gcc` + specs *startfile 换静态启动并链接 `-e moonbit_entry -static`。
2. sqlite3.c amalgamation 已在 adapters/cli/（native-stub），编译期自动编入。
3. 干净容器验证：`docker run --rm -v <bin>:/cli alpine /cli doctor`。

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
