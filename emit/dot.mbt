// SPDX-License-Identifier: Apache-2.0
// vsql-mbt emit: DOT dependency graph output (W8 second format).
//
// Renders the table-level dependency report as a `digraph` DOT graph: same
// nodes (sanitized id, original dotted name as label) and first-seen order as
// `emit_mermaid`, so the two formats are structurally identical.
//
// Pure rendering: no IO, no execution, no dialect.

///|
/// Renders the dependency report as a DOT `digraph` (rankdir=LR):
///
/// ```text
/// digraph G {
///   rankdir=LR;
///   "dwh_order_items" [label="dwh.order_items"];
///   "dwh_order_items" -> "dwh_orders_daily";
/// }
/// ```
pub fn emit_dot(deps : @analyze.DepsReport) -> String {
  let sb = StringBuilder()
  sb.write_stringview("digraph G {\n  rankdir=LR;\n")
  // R258: 与 `emit_mermaid` 共用同一套两遍式 id 解析（清洗 → 冲突检测 →
  // 仅冲突者加哈希后缀）。旧实现用 `add_node` 按清洗后的 id 去重，于是
  // `a.b` 与 `a_b` 两张真实表塌成一个节点(`a_b`)，还留下 `a_b -> a_b`
  // 自环——文件头声称的「两种格式结构一致」被打破，且丢了一张表。
  let mut raw_nodes : Array[String] = []
  for s in deps.statements {
    for r in s.reads {
      raw_nodes = add_raw(raw_nodes, r.table)
    }
    for w in s.writes {
      raw_nodes = add_raw(raw_nodes, w.table)
    }
  }
  let id_entries = resolve_node_ids(raw_nodes)
  let mut edges : Array[(String, String)] = []
  for s in deps.statements {
    for r in s.reads {
      for w in s.writes {
        edges = add_edge_strict(
          edges,
          id_of(id_entries, r.table),
          id_of(id_entries, w.table),
        )
      }
    }
  }
  for t in raw_nodes {
    sb.write_stringview(
      "  \"" +
      id_of(id_entries, t) +
      "\" [label=\"" +
      dot_label_escape(t) +
      "\"];\n",
    )
  }
  for (a, b) in edges {
    sb.write_stringview("  \"" + a + "\" -> \"" + b + "\";\n")
  }
  sb.write_stringview("}\n")
  sb.to_string()
}

///|
/// Appends an edge `(a, b)` if not already present (DOT-local copy so the two
/// renderers stay independent of each other's private helpers).
fn add_edge_strict(
  edges : Array[(String, String)],
  a : String,
  b : String,
) -> Array[(String, String)] {
  for (x, y) in edges {
    if x == a && y == b {
      return edges
    }
  }
  let out = edges
  out.push((a, b))
  out
}

///|
/// Escapes a DOT label body (R258).
///
/// A table name may legally carry `"` (PG/Spark identifier `"a""b"` folds to
/// `a"b`) and `\`; written verbatim it produced `label="a"b"`, which is not
/// parseable DOT and broke the whole graph. Inside a quoted DOT string the
/// only special characters are the backslash and the double quote.
fn dot_label_escape(label : String) -> String {
  if !label.contains("\\") && !label.contains("\"") {
    return label
  }
  let sb = StringBuilder()
  let n = label.length()
  for i = 0; i < n; i = i + 1 {
    let c = label[i]
    if c == 0x5C {
      sb.write_string("\\\\")
    } else if c == 0x22 {
      sb.write_string("\\\"")
    } else {
      sb.write_stringview(label[i:i + 1])
    }
  }
  sb.to_string()
}
