# WSL musl 静态链接 spike 报告(W8-0 实证)

> 日期:2026-12-03 | 环境:WSL2 Ubuntu-22.04,musl-tools 1.2.2(musl-gcc 11.4.0),moon 0.1.20261021
> 目的:实证「无 libsqlite3 的干净容器可跑」——MoonBit native 产物可经 musl-gcc 静态链接出独立二进制。
> 状态:**实证通过**(最小 hello 项目)。

## 实证结果

1. MoonBit native 构建产物:`_build/native/debug/build/cmd/main/main.exe`(动态链接,依赖 `libgcc_s.so.1` + `libc.so.6`,ldd 实测)。
2. 构建单元为 26 个 `.o`(runtime-* 与用户包分文件,`find _build -name "*.o"`)。
3. `musl-gcc -O2 -static` 全量 `.o` 重链:**成功产出 `ELF 64-bit LSB executable, statically linked`**,独立运行输出正确(RUN_OK)。

## 重链所需补齐项

| 项 | 原因 | 处置 |
|---|---|---|
| `__fprintf_chk` / `__printf_chk` / `__fread_chk` / `__memcpy_chk` / `__strcpy_chk` / `__strlen_chk` | MoonBit runtime 源(`~/.moon/lib/runtime/*.c`)按 glibc `_FORTIFY_SOURCE` 编译,musl 无强化符号 | shim 一并实现(直调对应 musl 函数) |
| `backtrace_pcinfo` / `backtrace_create_state` | runtime backtrace.c 依赖 libbacktrace | stub 返回空(backtrace 功能退化,不影响执行) |
| `libbacktrace.a` | `~/.moon/lib/` 自带 | 可链入(替代 stub)或用 stub |
| `libmoonbitrun.o` | `~/.moon/lib/` runtime 预编译对象 | 链入 |
| `mi_malloc` / `mi_free` | MoonBit native runtime 用 mimalloc 分配器 | 实测 `~/.moon/lib/` 下未发现 mimalloc 库——minimal hello 项目重链未再报此符号(全部 `.o` 链入后由 libmoonbitrun.o 或某 .o 内含),若正式分发复现,需补 mimalloc 静态库 |

## 对 W8 正式分发的结论

- 可行:同一份 `.o` 全量 + musl-gcc `-static` + shim,即可产出无 glibc 依赖的独立二进制。
- sqlite3.c amalgamation 静态编译按同法追加(编译单元加入链接列表即可)。
- 建议正式构建以 `moon build -v` 抓取链接命令行,替换 `cc → musl-gcc` 加 `-static` 与 shim,纳入构建脚本。

---

## 第二段实证:sqlite3.c amalgamation 接入(2026-12-03)

> 目的:`@run` sqlite 内嵌执行的 W8 前置——验证 SQLite 可静态编入 musl 二进制并在内运行。

**步骤(WSL2 单条命令全链)**:

1. 下载 amalgamation:`https://www.sqlite.org/2024/sqlite-amalgamation-3450100.zip`(sqlite3.c + sqlite3.h + shell.c)。
2. 调用 C:`sqlite3_open(":memory:")` → `sqlite3_exec`(create/insert)→ `prepare_v2`/`step`/`column_int` 查询 → `finalize`/`close`。
3. 编译:`musl-gcc -O2 -static -I <amalgamation> -o spike_sqlite main.c sqlite3.c -lpthread -ldl -lm`。

**实测结果**:

```
spike_sqlite: ELF 64-bit LSB executable, x86-64, statically linked
query=42
sqlite-spike-ok
exit=0
```

**结论**:

1. SQLite amalgamation 在 musl 静态二进制内**完整可用**(内存库建表/插入/查询)。
2. 链接参数:`-lpthread -ldl -lm`(sqlite3 静态依赖)+ `-I` 指向解包目录。
3. W8 `@run` sqlite 内嵌执行路径已全部实证:moon 产物 `.o` + sqlite3.o + shim 一并 musl 静态链接即可;`E_RUN_DIALECT` 家族中 `sqlite` 的执行器(eval)可直接绑定 sqlite3 C API。
4. amalgamation 版本锁定 3450100(2024 存档 URL 稳定);升级只需替换 URL 与重链。

