#!/usr/bin/env bash
# musl 静态构建脚本(Linux/WSL):MoonBit native 产物 → 独立静态二进制。
# 依据:reports/2026-12-03-wsl-musl-spike.md(W8-0 实证)。
# 用法:bash scripts/build-musl-static.sh [输出路径,默认 ./vsql-static]
# 前置:apt install musl-tools;moon 工具链在 PATH 或 ~/.moon/bin。
set -euo pipefail

OUT="${1:-./vsql-static}"
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"

export PATH="$HOME/.moon/bin:$PATH"

# 1) 依赖解析(干净 checkout 的 CI 环境必须先拉 .mooncakes) + native 构建
moon update
moon build --target native

# 2) 全量 .o(runtime-* + 各包)
O_LIST=$(find _build -name "*.o" | tr '\n' ' ')
[ -n "$O_LIST" ] || { echo "no .o found under _build" >&2; exit 1; }

# 3) shim:_FORTIFY 强化族(musl 无 __*_chk)+ backtrace stub(功能退化)
SHIM="$(mktemp /tmp/vsql-shim.XXXXXX.c)"
cat > "$SHIM" <<'EOF'
#include <stdio.h>
#include <stdarg.h>
#include <string.h>
int __fprintf_chk(FILE *f, int flag, const char *fmt, ...) { va_list ap; va_start(ap, fmt); int r = vfprintf(f, fmt, ap); va_end(ap); return r; }
int __printf_chk(int flag, const char *fmt, ...) { va_list ap; va_start(ap, fmt); int r = vprintf(fmt, ap); va_end(ap); return r; }
int __fread_chk(void *d, size_t sz, size_t n, FILE *f, size_t bs) { (void)bs; return fread(d, sz, n, f); }
void *__memcpy_chk(void *d, const void *s, size_t n, size_t bs) { (void)bs; return memcpy(d, s, n); }
char *__strcpy_chk(char *d, const char *s, size_t bs) { (void)bs; return strcpy(d, s); }
size_t __strlen_chk(const char *s, size_t bs) { (void)bs; return strlen(s); }
int backtrace_pcinfo(void *st, unsigned long pc, void *cb, void *err, void *d) { (void)st;(void)pc;(void)cb;(void)err;(void)d; return 0; }
void *backtrace_create_state(const char *f, int th, void *err, void *d) { (void)f;(void)th;(void)err;(void)d; return 0; }
EOF

# 4) musl 静态重链(runtime 对象 libmoonbitrun.o + libbacktrace.a + -lm;
#    @run sqlite 分发已启用: Linux 下 native-stub 的 sqlite3.o/sqlite_bridge.o
#    由 gcc 编译, find "*.o" 已涵盖)
musl-gcc -O2 -static -o "$OUT" $O_LIST "$SHIM" \
  "$HOME/.moon/lib/libmoonbitrun.o" \
  "$HOME/.moon/lib/libbacktrace.a" \
  -lm
rm -f "$SHIM"

# 5) 验证
file "$OUT"
"$OUT" >/dev/null && echo "static build OK: $OUT"
