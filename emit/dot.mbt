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
    sb.write_stringview(
      "  \"" + id + "\" [label=\"" + label + "\"];\n",
    )
  }
  for (a, b) in edges {
    sb.write_stringview("  \"" + a + "\" -> \"" + b + "\";\n")
  }
  sb.write_stringview("}\n")
  sb.to_string()
}
