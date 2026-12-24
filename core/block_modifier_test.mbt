// SPDX-License-Identifier: Apache-2.0
// M4 (PY_MBT_VSQL_SYNC_20261223 / 特性矩阵 §15 缺口 1-2):
// `--@sink` / `--@transform` / `--@dialect` 挂在 `--@block`（多语句原子段）上
// 语义不明——Python 真源抛错（vsql.py:549/551），旧实现静默放行（fail-open）。
// 回归锁：三个错误码必须真触发，且「修饰符 → 单条语句」/「修饰符先被 SQL 段
// 消费、后面再开 block」两种合法形态不得被误伤。

///|
test "M4: --@sink on a block is E_SINK_BLOCK" {
  let src = "--@sink hive:dwd.orders\n--@block b1 {\nSELECT 1;\nINSERT INTO t VALUES (1);\n--}\n"
  match @core.scan(src) {
    Ok(_) => abort("--@sink + --@block must be rejected (fail-open regression)")
    Err(e) => assert_eq(e.code, "E_SINK_BLOCK")
  }
}

///|
test "M4: --@transform on a block is E_TRANSFORM_BLOCK" {
  let src = "--@transform py:etl.clean\n--@block b1 {\nSELECT 1;\nSELECT 2;\n--}\n"
  match @core.scan(src) {
    Ok(_) =>
      abort("--@transform + --@block must be rejected (fail-open regression)")
    Err(e) => assert_eq(e.code, "E_TRANSFORM_BLOCK")
  }
}

///|
test "M4: --@dialect on a block is E_DIALECT_BLOCK" {
  let src = "--@dialect pg\n--@block b1 {\nSELECT 1;\nSELECT 2;\n--}\n"
  match @core.scan(src) {
    Ok(_) =>
      abort("--@dialect + --@block must be rejected (fail-open regression)")
    Err(e) => assert_eq(e.code, "E_DIALECT_BLOCK")
  }
}

///|
test "M4 negative: --@sink on a single statement stays legal" {
  let src = "--@sink hive:dwd.orders\nSELECT id FROM ods.orders;\n"
  match @core.scan(src) {
    Err(e) => abort("single-statement sink must stay legal: \{e.code}")
    Ok(doc) =>
      if doc.doc_segs.length() != 1 {
        abort("expected exactly one segment")
      } else if doc.doc_segs[0].sinks.length() != 1 {
        abort("sink must attach to the single statement")
      }
  }
}

///|
test "M4 negative: modifier consumed by a statement then a block is legal" {
  // `--@transform` 先被前一条 SQL 段消费（pending 清空），随后开 block 不再算
  // 「挂到 block 上」——不得误伤。
  let src = "--@transform py:etl.clean\nSELECT 0;\n--@block b1 {\nSELECT 1;\nSELECT 2;\n--}\n"
  match @core.scan(src) {
    Err(e) =>
      abort("modifier consumed before the block must stay legal: \{e.code}")
    Ok(doc) =>
      if doc.doc_segs.length() != 2 {
        abort("expected two segments (sql + block)")
      } else if doc.doc_segs[1].transforms.length() != 0 {
        abort("block must not inherit the already-consumed transform")
      }
  }
}
