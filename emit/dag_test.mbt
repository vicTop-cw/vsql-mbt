// SPDX-License-Identifier: Apache-2.0
// vsql-mbt emit: tests for the project-level segment DAG builder (W6).
//
// Segment model reminder (core): consecutive SQL lines form ONE segment;
// annotations (loop / block / `--@sql <name>` naming) interrupt and open a
// new segment. Tests below build multi-segment files with those rules.

///|
/// Scans a source string into a Document, aborting on failure.
fn scan_ok(src : String) -> @core.Document {
  match @core.scan(src) {
    Err(e) => abort("scan failed: \{e.code}")
    Ok(doc) => doc
  }
}

///|
/// Builds the DAG, aborting with the message on error.
fn dag_of(files : Array[(String, @core.Document)]) -> @emit.DagGraph {
  match @emit.build_dag(files) {
    Ok(g) => g
    Err(m) => abort("build_dag: \{m}")
  }
}

///|
test "order edges chain the segments of one file" {
  let doc = scan_ok(
    "SELECT 0;\n--@loop i in 1..2\nSELECT 1;\n--@endloop\nSELECT 9;\n",
  )
  let g = dag_of([("a.vsql", doc)])
  assert_eq(g.nodes.length(), 3)
  assert_eq(g.nodes[0].deps.length(), 0)
  assert_eq(g.nodes[1].deps[0], "a.vsql#1")
  assert_eq(g.nodes[2].deps[0], "a.vsql#2")
  assert_eq(g.warnings.length(), 0)
}

///|
test "after single segment builds a cross-file edge" {
  let d1 = scan_ok("SELECT 1;\nSELECT 2;\n")
  let d2 = scan_ok("--@after a.vsql#1\nSELECT 3;\n")
  let g = dag_of([("a.vsql", d1), ("b.vsql", d2)])
  assert_eq(g.nodes.length(), 2)
  assert_eq(g.nodes[1].deps[0], "a.vsql#1")
}

///|
test "after bare file is minimized to the sink node" {
  let d1 = scan_ok("SELECT 0;\n--@loop i in 1..2\nSELECT 1;\n--@endloop\n")
  let d2 = scan_ok("--@after a.vsql\nSELECT 3;\n")
  let g = dag_of([("a.vsql", d1), ("b.vsql", d2)])
  // Raw after edges hit both a#1 and a#2; order edge a1->a2 makes a#2 the
  // only direct predecessor of b#1 after reduction (§3.2/§3.3).
  assert_eq(g.nodes[2].deps[0], "a.vsql#2")
  assert_eq(g.warnings.length(), 1)
  assert_eq(g.warnings[0].code, "W_AFTER_REDUNDANT")
}

///|
test "after explicit edge removed by minimization warns W_AFTER_REDUNDANT" {
  // Chain 1 -> 2 -> 3 (order) plus explicit --@after #1 on segment 3:
  // the spec §3.3 example; 3's direct predecessor collapses to [2].
  let d = scan_ok(
    "SELECT 1;\n--@after a.vsql#1\nSELECT 2;\n--@after a.vsql#1\nSELECT 3;\n",
  )
  let g = dag_of([("a.vsql", d)])
  assert_eq(g.nodes.length(), 3)
  assert_eq(g.nodes[2].deps[0], "a.vsql#2")
  assert_eq(g.warnings.length(), 1)
  assert_eq(g.warnings[0].code, "W_AFTER_REDUNDANT")
}

///|
test "after segment name addressing resolves via @sql naming" {
  let d1 = scan_ok("--@sql agg\nSELECT 1;\nSELECT 2;\n")
  let d2 = scan_ok("--@after a.vsql#agg\nSELECT 3;\n")
  let g = dag_of([("a.vsql", d1), ("b.vsql", d2)])
  assert_eq(g.nodes.length(), 2)
  assert_eq(g.nodes[1].deps[0], "a.vsql#1")
}

///|
test "unknown target file is E_AFTER_UNKNOWN" {
  let d = scan_ok("--@after nope.vsql#1\nSELECT 1;\n")
  assert_true(@emit.build_dag([("a.vsql", d)]) is Err(_))
}

///|
test "unresolved segment lists all segments (E_AFTER_SEG)" {
  let d1 = scan_ok("SELECT 1;\n--@sql second\nSELECT 2;\n")
  let d2 = scan_ok("--@after a.vsql#99\nSELECT 3;\n")
  match @emit.build_dag([("a.vsql", d1), ("b.vsql", d2)]) {
    Err(m) => {
      assert_true(m.contains("E_AFTER_SEG"))
      assert_true(m.contains("1:a.vsql#1"))
      assert_true(m.contains("2:second"))
    }
    Ok(_) => abort("expected E_AFTER_SEG")
  }
}

///|
test "cycle across files is E_CYCLE with the full path" {
  let d1 = scan_ok("--@after b.vsql#1\nSELECT 1;\n")
  let d2 = scan_ok("--@after a.vsql#1\nSELECT 2;\n")
  match @emit.build_dag([("a.vsql", d1), ("b.vsql", d2)]) {
    Err(m) => assert_true(m.contains("E_CYCLE"))
    Ok(_) => abort("expected E_CYCLE")
  }
}

///|
test "deps are lexicographically sorted" {
  let d1 = scan_ok("SELECT 1;\n")
  let d3 = scan_ok("SELECT 9;\n")
  let d4 = scan_ok("--@after b.vsql#1, a.vsql#1\nSELECT 4;\n")
  let g = dag_of([("a.vsql", d1), ("b.vsql", d3), ("c.vsql", d4)])
  assert_eq(g.nodes[2].deps[0], "a.vsql#1")
  assert_eq(g.nodes[2].deps[1], "b.vsql#1")
}

///|
/// Builds a 4-segment order chain a#1 -> a#2 -> a#3 -> a#4.
fn chain4() -> @emit.DagGraph {
  let d = scan_ok(
    "SELECT 1;\n--@loop i in 1..2\nSELECT 2;\n--@endloop\n--@sql s3\nSELECT 3;\n--@sql s4\nSELECT 4;\n",
  )
  dag_of([("a.vsql", d)])
}

///|
test "lift: no surviving ancestor drops the edge with W_AFTER_PRUNED" {
  let g = chain4()
  let lifted = @emit.lift_dag(g, ["a.vsql#4"])
  assert_eq(lifted.nodes.length(), 1)
  assert_eq(lifted.nodes[0].deps.length(), 0)
  assert_eq(lifted.warnings.length(), 1)
  assert_eq(lifted.warnings[0].code, "W_AFTER_PRUNED")
}

///|
test "lift: in-subset predecessors are kept, missing ones are lifted or pruned" {
  let g = chain4()
  let lifted = @emit.lift_dag(g, ["a.vsql#3", "a.vsql#4"])
  assert_eq(lifted.nodes.length(), 2)
  // a#3's dep a#2 has no surviving ancestor -> pruned.
  assert_eq(lifted.nodes[0].deps.length(), 0)
  // a#4's dep a#3 survives -> kept.
  assert_eq(lifted.nodes[1].deps[0], "a.vsql#3")
  assert_eq(lifted.warnings.length(), 1)
  assert_eq(lifted.warnings[0].code, "W_AFTER_PRUNED")
}

///|
test "lift: edge is replaced by the nearest surviving ancestor" {
  let g = chain4()
  let lifted = @emit.lift_dag(g, ["a.vsql#1", "a.vsql#4"])
  assert_eq(lifted.nodes.length(), 2)
  assert_eq(lifted.nodes[0].deps.length(), 0)
  assert_eq(lifted.nodes[1].deps[0], "a.vsql#1")
  assert_eq(lifted.warnings.length(), 0)
}

///|
test "lift: unknown only-keys are ignored" {
  let g = chain4()
  let lifted = @emit.lift_dag(g, ["a.vsql#2", "nope#9"])
  assert_eq(lifted.nodes.length(), 1)
  assert_eq(lifted.nodes[0].key, "a.vsql#2")
}

///|
test "dag_to_json snapshot: byte-exact deterministic output" {
  let d1 = scan_ok("SELECT 1;\n--@loop i in 1..2\nSELECT 2;\n--@endloop\n")
  let d2 = scan_ok("--@after a.vsql#2\nSELECT 3;\n")
  let g = dag_of([("a.vsql", d1), ("b.vsql", d2)])
  let out = @emit.dag_to_json(g).stringify(indent=2) + "\n"
  // 逐字节断言:两次构建输出完全一致(plan_hash 确定性)。
  let d1b = scan_ok("SELECT 1;\n--@loop i in 1..2\nSELECT 2;\n--@endloop\n")
  let d2b = scan_ok("--@after a.vsql#2\nSELECT 3;\n")
  let out2 = @emit.dag_to_json(dag_of([("a.vsql", d1b), ("b.vsql", d2b)])).stringify(
      indent=2,
    ) +
    "\n"
  assert_eq(out, out2)
  // 内容断言:节点序、deps 字典序、warnings 空。
  assert_true(out.contains("\"key\": \"a.vsql#1\""))
  assert_true(out.contains("\"key\": \"a.vsql#2\""))
  assert_true(out.contains("\"key\": \"b.vsql#1\""))
  assert_true(out.contains("\"deps\": [\n        \"a.vsql#2\"\n      ]"))
  assert_true(out.contains("\"warnings\": []"))
}

///|
/// 边界四问（T0r2.3.1）之空输入：无文件 → 空图、零告警。
test "boundary: empty input yields empty graph" {
  let g = dag_of([])
  assert_eq(g.nodes.length(), 0)
  assert_eq(g.warnings.length(), 0)
}

///|
/// 边界四问（T0r2.3.1）之非法输入：跨文件 after 互指构成环 → E_CYCLE。
test "boundary: mutually-referencing after edges are E_CYCLE" {
  let d1 = scan_ok("--@after b.vsql#1\nSELECT 1;\n")
  let d2 = scan_ok("--@after a.vsql#1\nSELECT 2;\n")
  match @emit.build_dag([("a.vsql", d1), ("b.vsql", d2)]) {
    Err(m) => assert_true(m.contains("E_CYCLE"))
    Ok(_) => abort("expected E_CYCLE for mutually-referencing after edges")
  }
}

///|
/// 边界四问（T0r2.3.1）之极值 + 资源极限：100 段线性链 + 跨链直达 after 边。
/// 最小化应消除直达边（传递冗余）并打 W_AFTER_REDUNDANT，链上 order 边全保留。
/// 资源极限声明：dfs_reach 为递归实现，本轮验证至 100 段（深度 100 无栈溢出）；
/// 更深链（>1000 段）声明不适用当前巡检规模。
test "boundary: 100-segment chain minimization stays linear" {
  let sb = StringBuilder()
  for i in 0..<100 {
    sb.write_string("--@sql s\{i}\n")
    sb.write_string("SELECT \{i};\n")
  }
  sb.write_string("--@after a.vsql#1\n")
  sb.write_string("SELECT z;\n")
  let doc = scan_ok(sb.to_string())
  let g = dag_of([("a.vsql", doc)])
  assert_eq(g.nodes.length(), 101)
  // 尾段直接前驱 = order 前驱（s_99 段）；跨链 after s_0 被传递冗余消除
  let tail = g.nodes[100]
  assert_eq(tail.deps.length(), 1)
  assert_eq(tail.deps[0], "a.vsql#100")
  assert_eq(g.warnings.length(), 1)
  assert_eq(g.warnings[0].code, "W_AFTER_REDUNDANT")
}

///|
/// 边界四问（T0r2.3.2）之空输入：空子集 → 空节点图、零告警。
test "lift boundary: empty subset yields empty graph" {
  let g = chain4()
  let lifted = @emit.lift_dag(g, [])
  assert_eq(lifted.nodes.length(), 0)
  assert_eq(lifted.warnings.length(), 0)
}

///|
/// 边界四问（T0r2.3.2）之深链多级上溯：4 的直接前驱 3 被剔除，
/// 沿链上溯穿透 3 到最近的存活祖先 1（多级），而非停在最近被剔节点。
test "lift boundary: deep chain lifts through pruned levels" {
  let g = chain4()
  let lifted = @emit.lift_dag(g, ["a.vsql#1", "a.vsql#4"])
  assert_eq(lifted.nodes.length(), 2)
  let deps4 = lifted.nodes[1].deps
  assert_eq(deps4.length(), 1)
  assert_eq(deps4[0], "a.vsql#1")
  assert_eq(lifted.warnings.length(), 0)
}

///|
/// 边界四问（T0r2.3.2）之单节点：单段图的唯一节点自身在子集内 → 原样保留、零告警。
test "lift boundary: single-node graph survives intact" {
  let d = scan_ok("--@sql only\nSELECT 42;\n")
  let g = dag_of([("a.vsql", d)])
  let lifted = @emit.lift_dag(g, ["a.vsql#1"])
  assert_eq(lifted.nodes.length(), 1)
  assert_eq(lifted.nodes[0].key, "a.vsql#1")
  assert_eq(lifted.nodes[0].deps.length(), 0)
  assert_eq(lifted.warnings.length(), 0)
}
