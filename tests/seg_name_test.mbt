// SPDX-License-Identifier: Apache-2.0
// vsql-mbt tests: `--@sql` segment-name binding (R268).

///|
fn scan_seg_name_doc(text : String) -> @core.Document {
  match @core.scan(text) {
    Ok(d) => d
    Err(e) => abort("scan: [\{e.code}] \{e.message}")
  }
}

///|
/// R268: `--@sql <name>` names the segment that follows it. A `--@block`
/// segment carries its own name, so the pending `--@sql` name must be
/// CONSUMED there — it used to leak onto the next plain SQL segment, making
/// `--@after f#<name>` address a different node than the one the author
/// pointed at (silent DAG mis-addressing).
test "R268: --@sql name is consumed by a block segment" {
  let d = scan_seg_name_doc(
    "--@sql frag\n--@block b {\nSET a=1;\n--}\nSELECT 1;\n",
  )
  assert_eq(d.doc_segs.length(), 2)
  assert_eq(d.doc_segs[0].kind, "block")
  assert_eq(d.doc_segs[0].name, "b")
  assert_eq(d.doc_segs[1].kind, "sql")
  assert_eq(d.doc_segs[1].name, "")
  // `#frag` no longer resolves — the block is named `b`, not the next SELECT.
  assert_eq(d.seg_idx_of_name("frag"), None)
  assert_eq(d.seg_idx_of_name("b"), Some(1))
}

///|
/// R268: same for a `--@loop` segment (its name belongs to the loop, not to
/// the `--@sql` line above it).
test "R268: --@sql name is consumed by a loop segment" {
  let d = scan_seg_name_doc(
    "--@sql frag2\n--@loop i in 1..2\nSELECT 1;\n--@endloop\nSELECT 2;\n",
  )
  assert_eq(d.doc_segs.length(), 2)
  assert_eq(d.doc_segs[0].kind, "loop")
  assert_eq(d.doc_segs[1].name, "")
  assert_eq(d.seg_idx_of_name("frag2"), None)
}

///|
/// R268: the control case — `--@sql` in front of a plain SQL segment still
/// names that segment (the consume-on-block fix must not break the normal
/// binding).
test "R268: --@sql names the next plain SQL segment" {
  let d = scan_seg_name_doc("--@sql frag3\nSELECT 1;\nSELECT 2;\n")
  // Consecutive body lines form ONE segment (statements, not segments, split).
  assert_eq(d.doc_segs.length(), 1)
  assert_eq(d.doc_segs[0].name, "frag3")
  assert_eq(d.doc_segs[0].stmts, 2)
  assert_eq(d.seg_idx_of_name("frag3"), Some(1))
}
