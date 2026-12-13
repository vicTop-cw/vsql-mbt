#!/usr/bin/env python3
"""场景4 压缩/解压工具 v2: 版本化 blob 格式 + 完整性校验 + 元数据 + 哈希去重.

格式 v2(向后兼容 v1 纯 base64(gzip)):
  blob = "V2:" + base64(gzip(json({ver, algo, crc32, sha256, target, lang, src})))
  - ver:    格式版本(当前 2)
  - algo:   压缩算法(gzip, 预留 zstd)
  - crc32:  源码 CRC32(完整性校验, 传输损坏可判别)
  - sha256: 源码 SHA256(哈希去重键)
  - target: 编译目标(js/native, 执行器不再硬编码)
  - lang:   源码语言(moonbit)
  - src:    源码本体

用法:
  压缩:   python codec.py compress <input.mbt> [--target js]     → V2 blob(含元数据)
  解压:   python codec.py decompress <b64file> <out.mbt>          → 源码+元数据报告
  往返:   python codec.py roundtrip <input.mbt>                   → 压缩+解压+比对(自检)
  指纹:   python codec.py fingerprint <input.mbt>                 → sha256(去重键)
  兼容:   旧 v1 blob(纯 base64(gzip), 无 "V2:" 前缀)仍可解压(降级路径)

契约: gzip 级别 6, base64 标准字母表(无换行), UTF-8 源码, JSON 元数据。
"""
import sys
import os
import io
import gzip
import json
import base64
import binascii
import zlib
import hashlib
import argparse

FORMAT_VERSION = 2
V2_PREFIX = "V2:"


def compress(path: str, target: str = "js", lang: str = "moonbit",
             task_type: str = "moonbit", annotations: str = "",
             dependencies: str = "", dialect: str = "") -> str:
    """mbt 源码 → V2 blob(版本头+元数据+CRC+SHA256+gzip+base64)。

    R6 扩展(子项目孵化): task_type/annotations 元数据——
    - task_type: moonbit(代码任务, 默认) | vsql(注解 SQL 任务, 走主项目编译链)
    - annotations: vsql 任务的注解文本(--@var 等), moonbit 任务留空
    R8 扩展: dependencies 依赖声明(moon.mod import 块文本, 空=无依赖)——
    任务代码 import 外部库时编译不再失败(Cannot find import)。
    R9 扩展: dialect 目标方言(vsql 任务用, 默认空=postgres)——
    执行器 compile_vsql 消费(emit-sql --dialect)。
    """
    with io.open(path, encoding="utf-8") as f:
        try:
            src_bytes = f.read().encode("utf-8")
        except UnicodeDecodeError as e:
            # R86: 非 UTF-8 源码→清晰错误(裸 UnicodeDecodeError 难定位)
            raise ValueError(f"source file is not valid UTF-8: {path} ({e})") from e
    meta = {
        "ver": FORMAT_VERSION,
        "algo": "gzip",
        "crc32": zlib.crc32(src_bytes) & 0xFFFFFFFF,
        "sha256": hashlib.sha256(src_bytes).hexdigest(),
        "target": target,
        "lang": lang,
        "task_type": task_type,   # R6: 任务类型区分
        "annotations": annotations,  # R6: vsql 注解文本
        "dependencies": dependencies,  # R8: 依赖声明(moon.mod import)
        "dialect": dialect,      # R9: vsql 目标方言
        "src": src_bytes.decode("utf-8"),
    }
    payload = json.dumps(meta, ensure_ascii=False).encode("utf-8")
    gz = gzip.compress(payload, compresslevel=6)
    return V2_PREFIX + base64.b64encode(gz).decode("ascii")


def _decompress_v2(b64: str) -> dict:
    """V2 blob → 元数据 dict(含校验: CRC 不符抛异常)。"""
    gz = base64.b64decode(b64.encode("ascii"))
    payload = gzip.decompress(gz)
    meta = json.loads(payload.decode("utf-8"))
    # 完整性校验: CRC32 不符 = 传输损坏(可判别错误)
    src_bytes = meta["src"].encode("utf-8")
    actual_crc = zlib.crc32(src_bytes) & 0xFFFFFFFF
    if actual_crc != meta.get("crc32"):
        raise ValueError(
            f"blob CRC mismatch: expected {meta.get('crc32'):08x}, got {actual_crc:08x} "
            "(corrupted in transit)"
        )
    # SHA256 校验(双保险, 可选)
    actual_sha = hashlib.sha256(src_bytes).hexdigest()
    if actual_sha != meta.get("sha256"):
        raise ValueError("blob SHA256 mismatch (corrupted in transit)")
    return meta


def _decompress_v1(b64: str) -> dict:
    """v1 blob(纯 base64(gzip), 无版本头)→ 元数据 dict(降级路径, 无校验)。"""
    gz = base64.b64decode(b64.encode("ascii"))
    src = gzip.decompress(gz).decode("utf-8")
    return {
        "ver": 1,
        "algo": "gzip",
        "crc32": None,
        "sha256": hashlib.sha256(src.encode("utf-8")).hexdigest(),
        "target": "js",  # v1 默认 js(执行器旧硬编码)
        "lang": "moonbit",
        "src": src,
    }


def decompress(blob: str) -> dict:
    """blob → 元数据 dict(自动判别 v2/v1, v2 带 CRC+SHA256 校验)。

    R86: 库级异常(EOFError/BadGzipFile/binascii.Error)统一包装为
    ValueError("blob corrupted: ...")——截断/损坏 blob 报清晰错误不崩。
    """
    blob = blob.strip()
    try:
        if blob.startswith(V2_PREFIX):
            return _decompress_v2(blob[len(V2_PREFIX):])
        return _decompress_v1(blob)
    except (ValueError, KeyError):
        raise  # CRC/SHA256 校验错误已是清晰 ValueError, 原样抛出
    except (EOFError, OSError, binascii.Error, zlib.error) as e:
        raise ValueError(f"blob corrupted (truncated or not gzip/base64): {e}") from e


def decompress_to_file(b64: str, out_path: str) -> dict:
    """blob → 源码文件 + 返回元数据(兼容旧 CLI 接口)。"""
    meta = decompress(b64)
    with io.open(out_path, "w", encoding="utf-8", newline="\n") as f:
        f.write(meta["src"])
    return meta


def fingerprint(path: str) -> str:
    """源码 SHA256(哈希去重键)。"""
    with io.open(path, encoding="utf-8") as f:
        return hashlib.sha256(f.read().encode("utf-8")).hexdigest()


def roundtrip(path: str, target: str = "js") -> bool:
    """压缩+解压+字节级比对+校验和验证(自检)。"""
    with io.open(path, encoding="utf-8") as f:
        original = f.read().encode("utf-8")
    blob = compress(path, target=target)
    meta = decompress(blob)
    restored = meta["src"].encode("utf-8")
    ok = original == restored
    ratio = len(blob) / max(1, len(original))
    print(f"roundtrip={'OK' if ok else 'FAIL'} ver={meta['ver']} "
          f"orig={len(original)}B blob={len(blob)}B ratio={ratio:.2f} "
          f"sha256={meta['sha256'][:16]}... target={meta['target']}")
    return ok


def main() -> int:
    ap = argparse.ArgumentParser(description=__doc__,
                                formatter_class=argparse.RawDescriptionHelpFormatter)
    sub = ap.add_subparsers(dest="cmd")
    p_comp = sub.add_parser("compress", help="mbt → V2 blob")
    p_comp.add_argument("input")
    p_comp.add_argument("--target", default="js", choices=["js", "native"])
    p_comp.add_argument("--lang", default="moonbit")
    p_decomp = sub.add_parser("decompress", help="blob → mbt + 元数据报告")
    p_decomp.add_argument("b64file")
    p_decomp.add_argument("out")
    p_rt = sub.add_parser("roundtrip", help="压缩+解压+比对(自检)")
    p_rt.add_argument("input")
    p_rt.add_argument("--target", default="js")
    p_fp = sub.add_parser("fingerprint", help="源码 SHA256(去重键)")
    p_fp.add_argument("input")
    args = ap.parse_args()
    if args.cmd == "compress":
        print(compress(args.input, target=args.target, lang=args.lang))
        return 0
    if args.cmd == "decompress":
        with io.open(args.b64file, encoding="ascii") as f:
            blob = f.read().strip()
        meta = decompress_to_file(blob, args.out)
        print(f"decompressed → {args.out} (ver={meta['ver']} target={meta['target']} "
              f"sha256={meta['sha256'][:16]}...)")
        return 0
    if args.cmd == "roundtrip":
        return 0 if roundtrip(args.input, target=args.target) else 1
    if args.cmd == "fingerprint":
        print(fingerprint(args.input))
        return 0
    ap.print_help()
    return 2


if __name__ == "__main__":
    sys.exit(main())
