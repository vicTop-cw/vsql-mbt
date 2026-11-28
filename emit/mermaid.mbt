// SPDX-License-Identifier: Apache-2.0
// vsql-mbt emit: mermaid dependency graph output (W2).
//
// Renders the table-level dependency report as a `graph LR` mermaid lineage
// diagram: nodes are tables (sanitized id, original dotted name as label),
// edges go from a statement's read sources to its write targets. Edges and
// nodes are deduplicated in first-seen order, so the output is deterministic.
//
// Pure rendering: no IO, no execution, no dialect. DOT output lands in W3.

///|
/// Renders the dependency report as a `graph LR` mermaid diagram:
///
/// ```text
/// graph LR
///   dwh_order_items["dwh.order_items"]
///   dwh_orders_daily["dwh.orders_daily"]
///   dwh_order_items --> dwh_orders_daily
/// ```
pub fn emit_mermaid(deps : @analyze.DepsReport) -> String {
  let sb = StringBuilder()
  sb.write_stringview("graph LR\n")
  let mut nodes : Array[(String, String)] = []
  for s in deps.statements {
    for r in s.reads {
      nodes = add_node(nodes, r.table)
    }
    for w in s.writes {
      nodes = add_node(nodes, w.table)
    }
  }
  let mut edges : Array[(String, String)] = []
  for s in deps.statements {
    for r in s.reads {
      for w in s.writes {
        edges = add_edge(
          edges,
          mermaid_node_id(r.table),
          mermaid_node_id(w.table),
        )
      }
    }
  }
  for (id, label) in nodes {
    sb.write_stringview("  " + id + "[\"" + label + "\"]\n")
  }
  for (a, b) in edges {
    sb.write_stringview("  " + a + " --> " + b + "\n")
  }
  sb.to_string()
}

///|
/// Appends `(id, label)` for `table` if not already present (first-seen order).
fn add_node(
  nodes : Array[(String, String)],
  table : String,
) -> Array[(String, String)] {
  let id = mermaid_node_id(table)
  for (nid, _l) in nodes {
    if nid == id {
      return nodes
    }
  }
  let out = nodes
  out.push((id, table))
  out
}

///|
/// Appends an edge `(a, b)` if not already present.
fn add_edge(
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
/// Sanitizes a table name into a mermaid node id: non-identifier characters
/// (e.g. dots) become underscores.
fn mermaid_node_id(table : String) -> String {
  let sb = StringBuilder()
  let n = table.length()
  let mut i : Int32 = 0
  while i < n {
    let c = table[i]
    let ok = (c >= 0x41 && c <= 0x5A) ||
      (c >= 0x61 && c <= 0x7A) ||
      (c >= 0x30 && c <= 0x39) ||
      c == 0x5F
    if ok {
      sb.write_stringview(table[i:i + 1])
    } else {
      sb.write_stringview("_")
    }
    i = i + 1
  }
  sb.to_string()
}
