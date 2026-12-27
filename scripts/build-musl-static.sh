#!/usr/bin/env bash
# musl 静态构建脚本(Linux/WSL):MoonBit native 产物 → 独立静态二进制。
# 依据:reports/2026-12-03-wsl-musl-spike.md(W8-0 实证)。
# 用法:bash scripts/build-musl-static.sh [输出路径,默认 ./vsql-static]
# 前置:apt install musl-tools;moon 工具链在 PATH 或 ~/.moon/bin。
#
# 链接失败的两层原因与对策:
#   1) C 对象(仓库内 sqlite3.c / sqlite_bridge.c,以及依赖 moonbitlang/x 的
#      fs C 代码)若用 glibc 的 cc 编译,会引用 glibc 专有符号:
#      _FORTIFY_SOURCE 强化族(__*_chk)与 LFS 的 *64 变体(stat64 / pread64 …)。
#      对策 A:用 musl 的 CC/AR 编译,让这些对象从一开始就是 musl ABI。
#   2) 工具链自带的预编译对象(runtime-*.o 等)仍可能是 glibc ABI。
#      对策 B:链接期用 shim 为上述符号提供别名(x86_64 上 *64 变体与同名
#              非 64 版本布局一致),保证静态链接能闭合。
# 两层同时启用:任一层生效即可闭合链接,另一层作为冗余。
set -euo pipefail

OUT="${1:-./vsql-static}"
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"

export PATH="$HOME/.moon/bin:$PATH"

# 对策 A:用 musl 工具链编译 C 对象(不覆盖调用方已显式设置的 CC/AR)
if command -v musl-gcc >/dev/null 2>&1; then
  export CC="${CC:-musl-gcc}"
  export AR="${AR:-musl-ar}"
else
  echo "musl-gcc not found: install musl-tools (apt install musl-tools)" >&2
  exit 1
fi

# 1) 依赖解析(干净 checkout 的 CI 环境必须先拉 .mooncakes) + native 构建
moon update
moon build --target native

# 2) 全量 .o(runtime-* + 各包)
O_LIST=$(find _build -name "*.o" | tr '\n' ' ')
[ -n "$O_LIST" ] || { echo "no .o found under _build" >&2; exit 1; }

# 3) shim:glibc 专有符号在 musl 下不存在 → 提供别名/替代实现
#    - _FORTIFY_SOURCE 强化族(musl 无 __*_chk)
#    - LFS 的 *64 变体(musl 不提供 stat64/fstat64/...;x86_64 上布局一致)
#    - backtrace stub(功能退化)
SHIM="$(mktemp /tmp/vsql-shim.XXXXXX.c)"
cat > "$SHIM" <<'EOF'
#include <stdio.h>
#include <stdarg.h>
#include <string.h>
#include <fcntl.h>
#include <unistd.h>
#include <sys/stat.h>
#include <sys/types.h>

/* --- _FORTIFY_SOURCE 强化族:musl 不提供 __*_chk --- */
int __fprintf_chk(FILE *f, int flag, const char *fmt, ...) { va_list ap; va_start(ap, fmt); int r = vfprintf(f, fmt, ap); va_end(ap); return r; }
int __printf_chk(int flag, const char *fmt, ...) { va_list ap; va_start(ap, fmt); int r = vprintf(f, fmt, ap); va_end(ap); return r; }
int __fread_chk(void *d, size_t sz, size_t n, FILE *f, size_t bs) { (void)bs; return fread(d, sz, n, f); }
void *__memcpy_chk(void *d, const void *s, size_t n, size_t bs) { (void)bs; return memcpy(d, s, n); }
void *__memset_chk(void *d, int c, size_t n, size_t bs) { (void)bs; return memset(d, c, n); }
char *__strcpy_chk(char *d, const char *s, size_t bs) { (void)bs; return strcpy(d, s); }
size_t __strlen_chk(const char *s, size_t bs) { (void)bs; return strlen(s); }

/* --- LFS 的 *64 变体:musl 只提供不带 64 的名字;x86_64 上两者布局一致 --- */
int stat64(const char *p, struct stat *b) { return stat(p, b); }
int fstat64(int fd, struct stat *b) { return fstat(fd, b); }
int lstat64(const char *p, struct stat *b) { return lstat(p, b); }
int ftruncate64(int fd, off_t len) { return ftruncate(fd, len); }
int fcntl64(int fd, int cmd, long arg) { return fcntl(fd, cmd, arg); }
int open64(const char *p, int flags, mode_t mode) { return open(p, flags, mode); }
ssize_t pread64(int fd, void *buf, size_t n, off_t off) { return pread(fd, buf, n, off); }
ssize_t pwrite64(int fd, const void *buf, size_t n, off_t off) { return pwrite(fd, buf, n, off); }
void *mmap64(void *addr, size_t len, int prot, int flags, int fd, off_t off) { return mmap(addr, len, prot, flags, fd, off); }
off_t lseek64(int fd, off_t off, int whence) { return lseek(fd, off, whence); }

/* --- backtrace stub(功能退化) --- */
int backtrace_pcinfo(void *st, unsigned long pc, void *cb, void *err, void *d) { (void)st;(void)pc;(void)cb;(void)err;(void)d; return 0; }
void *backtrace_create_state(void *f, int th, void *err, void *d) { (void)f;(void)th;(void)err;(void)d; return 0; }
EOF

# 4) musl 静态重链(runtime 对象 libmoonbitrun.o + libbacktrace.a + -lm;
#    @run sqlite 分发已启用: Linux 下 native-stub 的 sqlite3.o/sqlite_bridge.o
#    由 CC 编译, find "*.o" 已涵盖)
musl-gcc -O2 -static -o "$OUT" $O_LIST "$SHIM" \
  "$HOME/.moon/lib/libmoonbitrun.o" \
  "$HOME/.moon/lib/libbacktrace.a" \
  -lm
rm -f "$SHIM"

# 5) 验证
file "$OUT"
"$OUT" >/dev/null && echo "static build OK: $OUT"
