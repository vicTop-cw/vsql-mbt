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
  // 两遍式: 先收集原始表名 → 冲突检测 → 仅冲突者加哈希后缀。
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
  let nodes : Array[(String, String)] = []
  for t in raw_nodes {
    nodes.push((id_of(id_entries, t), t))
  }
  let mut edges : Array[(String, String)] = []
  for s in deps.statements {
    for r in s.reads {
      for w in s.writes {
        edges = add_edge(
          edges,
          id_of(id_entries, r.table),
          id_of(id_entries, w.table),
        )
      }
    }
  }
  for (id, label) in nodes {
    sb.write_stringview(
      "  " + id + "[\"" + mermaid_label_escape(label) + "\"]\n",
    )
  }
  for (a, b) in edges {
    sb.write_stringview("  " + a + " --> " + b + "\n")
  }
  sb.to_string()
}

///|
/// Escapes a mermaid node label for the quoted `["..."]` form (R258).
///
/// A dependency table name may legally carry a double quote (PG/Spark
/// identifier `"a""b"` folds to `a"b`), and the label used to be written
/// verbatim — `a_b["a"b"]` is not parseable mermaid, so the whole graph
/// silently broke. Mermaid's own escape for a quote inside a quoted label
/// is the `#quot;` entity; backslashes are not reassembled by mermaid, so
/// nothing else needs escaping.
fn mermaid_label_escape(label : String) -> String {
  if !label.contains("\"") {
    return label
  }
  let sb = StringBuilder()
  let n = label.length()
  for i = 0; i < n; i = i + 1 {
    if label[i] == 0x22 {
      sb.write_string("#quot;")
    } else {
      sb.write_stringview(label[i:i + 1])
    }
  }
  sb.to_string()
}

///|
/// 两遍式第一步: 收集原始表名(保序去重)。
fn add_raw(raw_nodes : Array[String], table : String) -> Array[String] {
  for x in raw_nodes {
    if x == table {
      return raw_nodes
    }
  }
  let out = raw_nodes
  out.push(table)
  out
}

///|
/// 两遍式第二步: 清洗 → 碰撞检测 → 仅冲突者追加哈希短后缀。
/// 返回 table → node_id 的映射(所有原始名都有条目)。
///
/// R281: 第一版只在 **base id** 之间做冲突检测，因此还留了一个缺口——
/// 当某张表的 base id 恰好等于另一张表**追加后缀后的 id** 时，两遍式给出的
/// node id 仍然重复，mermaid/DOT 把两张真表画成同一个节点（USAGE 承诺
/// 「两张表都保留」）。实测：`ods.users` 与 `ods_users`（base 撞车 →
/// `ods_users__50yd` / `ods_users__kj3w`）再加第三张真表 `ods_users__50yd`
/// （base 唯一 → 不加后缀）时，前两者与第三者撞成同一个 id。
///
/// 现在追加一步**收敛环**：只要还有重复 id，就把所有卷入重复的条目换成
/// `<base>__<hash(table#salt)>`（salt 逐轮递增），直到无重复或到达上限。
/// 每轮都有条目换 id，且 hash 输入包含轮次，故必然收敛。
fn resolve_node_ids(raw_nodes : Array[String]) -> Array[(String, String)] {
  // 第一步: 全部清洗为 base id
  let base : Array[(String, String)] = []
  for t in raw_nodes {
    base.push((t, mermaid_node_id_base(t)))
  }
  // 第二步: 统计 base id 出现次数(数组扫描, 避免 Map 语法), 仅 >=2 冲突者加后缀
  let out : Array[(String, String)] = []
  for (t, b) in base {
    let mut count = 0
    for (_, b2) in base {
      if b2 == b {
        count = count + 1
      }
    }
    if count >= 2 {
      out.push((t, b + "__" + hash_suffix(t)))
    } else {
      out.push((t, b))
    }
  }
  // 第三步: 收敛环——后缀 id 与别的表 base id 撞车时继续加盐重算
  let mut salt = 0
  while salt < 64 && has_duplicate_id(out) {
    salt = salt + 1
    for idx = 0; idx < out.length(); idx = idx + 1 {
      let (t, id) = out[idx]
      if id_count(out, id) >= 2 {
        let b = mermaid_node_id_base(t)
        out[idx] = (t, b + "__" + hash_suffix(t + "#" + salt.to_string()))
      }
    }
  }
  out
}

///|
/// R281: how many entries carry `id`.
fn id_count(entries : Array[(String, String)], id : String) -> Int32 {
  let mut n = 0
  for (_, x) in entries {
    if x == id {
      n = n + 1
    }
  }
  n
}

///|
/// R281: true when two entries share a node id.
fn has_duplicate_id(entries : Array[(String, String)]) -> Bool {
  let n = entries.length()
  for i = 0; i < n; i = i + 1 {
    for j = i + 1; j < n; j = j + 1 {
      if entries[i].1 == entries[j].1 {
        return true
      }
    }
  }
  false
}

///|
/// 从 resolve_node_ids 结果查 id。
fn id_of(entries : Array[(String, String)], table : String) -> String {
  for (t, id) in entries {
    if t == table {
      return id
    }
  }
  table
}

///|
/// 清洗 base id(不含冲突后缀)。
fn mermaid_node_id_base(table : String) -> String {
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
/// Deterministic short hash for collision suffix (djb2, base-36, 4 chars).
/// 用 Int 而非 Int64(MoonBit 无 Int64 字面量, 32 位 djb2 足够消解碰撞)。
fn hash_suffix(s : String) -> String {
  let mut h : Int32 = 5381
  let n = s.length()
  let mut i = 0
  while i < n {
    h = h * 33 + s[i].to_int()
    i = i + 1
  }
  if h < 0 {
    h = -h
  }
  // 收集 4 位 base-36 数字(逆序), 再逆序输出
  let digits = "0123456789abcdefghijklmnopqrstuvwxyz"
  let dn = digits.length()
  let mut v = h
  let chars : Array[Char] = []
  let mut k = 0
  while k < 4 {
    chars.push(digits[(v % dn).to_int()].to_char().unwrap_or('0'))
    v = v / dn
    k = k + 1
  }
  let sb = StringBuilder()
  // chars 是低位在前 — 逆序输出(高位在前)
  let mut j = 3
  while j >= 0 {
    sb.write_char(chars[j])
    j = j - 1
  }
  sb.to_string()
}
