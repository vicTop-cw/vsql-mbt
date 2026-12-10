#!/usr/bin/env python3
"""场景4 压缩/解压工具: MoonBit 代码 ↔ gzip+base64 ↔ PG code_blob 列.

用法:
  压缩: python codec.py compress <input.mbt>        → 输出 base64(gzip(mbt))
  解压: python codec.py decompress <b64file> <out.mbt> → 输出 mbt 源码
  往返: python codec.py roundtrip <input.mbt>       → 压缩+解压+比对(自检)

契约: gzip 级别 6(平衡), base64 标准字母表(无换行), UTF-8 源码。
"""
import sys
import gzip
import base64
import io


def compress(path: str) -> str:
    """mbt 源码 → base64(gzip(源码))。"""
    with io.open(path, encoding="utf-8") as f:
        src = f.read().encode("utf-8")
    gz = gzip.compress(src, compresslevel=6)
    return base64.b64encode(gz).decode("ascii")


def decompress(b64: str, out_path: str) -> None:
    """base64(gzip(源码)) → mbt 源码文件。"""
    gz = base64.b64decode(b64.encode("ascii"))
    src = gzip.decompress(gz)
    with io.open(out_path, "w", encoding="utf-8", newline="\n") as f:
        f.write(src.decode("utf-8"))


def roundtrip(path: str) -> bool:
    """压缩+解压+字节级比对(自检)。"""
    with io.open(path, encoding="utf-8") as f:
        original = f.read().encode("utf-8")
    b64 = compress(path)
    gz = base64.b64decode(b64.encode("ascii"))
    restored = gzip.decompress(gz)
    ok = original == restored
    ratio = len(b64) / max(1, len(original))
    print(f"roundtrip={'OK' if ok else 'FAIL'} orig={len(original)}B b64={len(b64)}B ratio={ratio:.2f}")
    return ok


def main() -> int:
    if len(sys.argv) < 3:
        print(__doc__)
        return 2
    cmd = sys.argv[1]
    if cmd == "compress":
        print(compress(sys.argv[2]))
        return 0
    if cmd == "decompress":
        if len(sys.argv) < 4:
            print("decompress needs <b64file> <out.mbt>")
            return 2
        with io.open(sys.argv[2], encoding="ascii") as f:
            b64 = f.read().strip()
        decompress(b64, sys.argv[3])
        print(f"decompressed → {sys.argv[3]}")
        return 0
    if cmd == "roundtrip":
        return 0 if roundtrip(sys.argv[2]) else 1
    print(f"unknown command: {cmd}")
    return 2


if __name__ == "__main__":
    sys.exit(main())
