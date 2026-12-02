// SPDX-License-Identifier: Apache-2.0
// vsql-mbt emit: project-level segment DAG builder (W6, PLAN_DAG_MODES §3).
//
// Edges come from exactly three sources (§3.1):
//   order  — same-file adjacency: segment k -> segment k+1
//   after  — explicit `--@after` (resolved against the target file)
//   group  — loop iteration fan-out (not built here; loops are separate nodes)
//
// Lineage never creates edges (§4). The builder is pure: no IO, no execution,
// no dialect. `--only` subset lifting (§3.3 item 4) is a later slice.

///|
/// One node of the project-level segment DAG. `key` is the stable
/// `node_key` from §2.3 (`<file>#<seg_idx>`); `deps` holds the direct
/// predecessors' keys in lexicographic order (plan_hash determinism).
pub struct DagNode {
  key : String
  file : String
  idx : Int32
  name : String
  deps : Array[String]
}

///|
/// A minimization diagnostic: an explicit `--@after` edge that transitive
/// reduction removed (§3.3 item 2, `W_AFTER_REDUNDANT`).
pub struct DagWarn {
  code : String
  key : String
  message : String
}

///|
/// The built project DAG: nodes with direct-predecessor deps plus the
/// minimization warnings.
pub struct DagGraph {
  nodes : Array[DagNode]
  warnings : Array[DagWarn]
}

///|
/// Builds the project-level segment DAG from every project file's scanned
/// document. `Err(message)` carries a `E_*` code with context (`E_CYCLE`
/// reports the full path; `E_AFTER_SEG` lists all segments of the target
/// file, number + name, per §3.2).
pub fn build_dag(
  files : Array[(String, @core.Document)],
) -> Result[DagGraph, String] {
  // Segment registry per file, in document order.
  let registry : Array[(String, Array[@core.DocSeg])] = []
  for f in files {
    registry.push((f.0, f.1.doc_segs))
  }
  // Raw edge set: (from, to, is_after). Deduplicated on (from, to).
  let edges : Array[(String, String, Bool)] = []
  // Explicit `--@after` pairs (pre-dedup), for W_AFTER_REDUNDANT reporting.
  let after_pairs : Array[(String, String)] = []
  let mut warned_cycle : String = ""
  // order edges: segment k -> segment k+1 within one file (§3.1).
  for f in files {
    let segs = f.1.doc_segs
    let mut i = 1
    while i < segs.length() {
      edges.push((dag_key(f.0, segs[i - 1].idx), dag_key(f.0, segs[i].idx), false))
      i = i + 1
    }
  }
  // after edges: resolve each `--@after` against the target file (§3.2).
  for f in files {
    let fname = f.0
    for seg in f.1.doc_segs {
      for a in seg.afters {
        match lookup_file(registry, a.file) {
          None => return Err("E_AFTER_UNKNOWN: " + fname + "#" + seg.idx.to_string() + " -> unknown file " + a.file)
          Some(tsegs) => {
            if a.segs.length() == 0 {
              // Bare file: every node of the target file is a predecessor;
              // minimization collapses this to the sink node set (§3.2).
              // Edge direction: predecessor (target) -> dependent, matching
              // the `order` edge orientation.
              for t in tsegs {
                let tk = dag_key(a.file, t.idx)
                let fk = dag_key(fname, seg.idx)
                push_edge(edges, tk, fk, true)
                after_pairs.push((tk, fk))
              }
            } else {
              for r in a.segs {
                match resolve_seg_ref(tsegs, r) {
                  Some(tidx) => {
                    let tk = dag_key(a.file, tidx)
                    let fk = dag_key(fname, seg.idx)
                    push_edge(edges, tk, fk, true)
                    after_pairs.push((tk, fk))
                  }
                  None => {
                    // E_AFTER_SEG must list all segments (number + name).
                    let sb = StringBuilder()
                    sb.write_string("E_AFTER_SEG: ")
                    sb.write_string(a.file)
                    sb.write_string(" has segments:")
                    for t in tsegs {
                      sb.write_string(" ")
                      sb.write_string(t.idx.to_string())
                      sb.write_string(":")
                      if t.name.is_empty() {
                        sb.write_string(a.file)
                        sb.write_string("#")
                        sb.write_string(t.idx.to_string())
                      } else {
                        sb.write_string(t.name)
                      }
                    }
                    return Err(sb.to_string())
                  }
                }
              }
            }
          }
        }
      }
    }
  }
  // Topological cycle check (§3.3 item 1): E_CYCLE reports the full path.
  match find_cycle(edges) {
    Some(path) => {
      warned_cycle = path
      return Err(warned_cycle)
    }
    None => ()
  }
  // Transitive reduction (§3.3 item 2): drop u->v when another u->...->v
  // path exists; dropped explicit `after` edges warn W_AFTER_REDUNDANT.
  let warnings : Array[DagWarn] = []
  let kept : Array[(String, String, Bool)] = []
  for e in edges {
    let (u, v, _) = e
    if reaches(edges, u, v) {
      if has_after_pair(after_pairs, u, v) {
        warnings.push(
          {
            code: "W_AFTER_REDUNDANT",
            key: v,
            message: "edge " + u + " -> " + v + " removed (redundant)",
          },
        )
      }
    } else {
      kept.push(e)
    }
  }
  // Direct predecessors, lexicographically sorted (§3.3 item 3).
  let nodes : Array[DagNode] = []
  for f in files {
    for seg in f.1.doc_segs {
      let key = dag_key(f.0, seg.idx)
      let deps : Array[String] = []
      for e in kept {
        if e.1 == key {
          deps.push(e.0)
        }
      }
      sort_strings(deps)
      nodes.push(
        {
          key,
          file: f.0,
          idx: seg.idx,
          name: seg.name,
          deps,
        },
      )
    }
  }
  Ok({ nodes, warnings })
}

///|
/// Looks up one project file's segments in the registry.
fn lookup_file(
  registry : Array[(String, Array[@core.DocSeg])],
  file : String,
) -> Array[@core.DocSeg]? {
  for r in registry {
    if r.0 == file {
      return Some(r.1)
    }
  }
  None
}

///|
/// Stable node key `<file>#<seg_idx>` (§2.3).
fn dag_key(file : String, idx : Int32) -> String {
  file + "#" + idx.to_string()
}

///|
/// Pushes an edge unless an identical (from, to) pair is already present.
fn push_edge(
  edges : Array[(String, String, Bool)],
  from : String,
  to : String,
  is_after : Bool,
) -> Unit {
  for e in edges {
    if e.0 == from && e.1 == to {
      return
    }
  }
  edges.push((from, to, is_after))
}

///|
/// True when the (from, to) pair was explicitly introduced by an
/// `--@after` (the deduped edge set may store it as an `order` edge).
fn has_after_pair(
  pairs : Array[(String, String)],
  from : String,
  to : String,
) -> Bool {
  for p in pairs {
    if p.0 == from && p.1 == to {
      return true
    }
  }
  false
}

///|
/// Resolves one `#N` / `#<name>` reference against the target file's
/// segments; `None` = unresolved (`E_AFTER_SEG`). Digits address the 1-based
/// segment index, anything else (validated by the scanner) is a segment name.
fn resolve_seg_ref(segs : Array[@core.DocSeg], seg_ref : String) -> Int32? {
  let mut digits = true
  let n = seg_ref.length()
  let mut i = 0
  while i < n {
    let c = seg_ref[i]
    if c < 0x30 || c > 0x39 {
      digits = false
    }
    i = i + 1
  }
  if digits {
    let mut num = 0
    let mut i = 0
    while i < n {
      num = num * 10 + (seg_ref[i].to_int() - 0x30)
      i = i + 1
    }
    for seg in segs {
      if seg.idx == num {
        return Some(num)
      }
    }
    return None
  }
  for seg in segs {
    if seg.name == seg_ref {
      return Some(seg.idx)
    }
  }
  None
}

///|
/// Reachability for one edge: true when `to` is reachable from `from`
/// without using the edge (from, to) itself.
fn reaches(
  edges : Array[(String, String, Bool)],
  from : String,
  to : String,
) -> Bool {
  dfs_reach(edges, from, to, to, from)
}

///|
/// Plain DFS: is `target` reachable from `cur`, never traversing the single
/// edge (skip_from, skip_to)? Used for transitive reduction.
fn dfs_reach(
  edges : Array[(String, String, Bool)],
  skip_from : String,
  skip_to : String,
  target : String,
  cur : String,
) -> Bool {
  let mut found = false
  for e in edges {
    if e.0 == cur {
      if e.0 == skip_from && e.1 == skip_to {
        continue
      }
      if e.1 == target {
        found = true
      } else if dfs_reach(edges, skip_from, skip_to, target, e.1) {
        found = true
      }
    }
  }
  found
}

///|
/// Finds a cycle over the raw edge set; `Some(path)` reports the full
/// route (`E_CYCLE` §3.3 item 1), `None` = acyclic.
fn find_cycle(edges : Array[(String, String, Bool)]) -> String? {
  let starts : Array[String] = []
  for e in edges {
    let mut seen = false
    for s in starts {
      if s == e.0 {
        seen = true
      }
    }
    if !seen {
      starts.push(e.0)
    }
  }
  for s in starts {
    let path : Array[String] = [s]
    match cycle_dfs(edges, s, s, path) {
      Some(p) => {
        let sb = StringBuilder()
        sb.write_string("E_CYCLE: ")
        let mut first = true
        for n in p {
          if !first {
            sb.write_string(" -> ")
          }
          sb.write_string(n)
          first = false
        }
        return Some(sb.to_string())
      }
      None => ()
    }
  }
  None
}

///|
/// DFS over raw edges looking for a route back to `root`; the partial
/// `path` is returned on success for error reporting.
fn cycle_dfs(
  edges : Array[(String, String, Bool)],
  root : String,
  cur : String,
  path : Array[String],
) -> Array[String]? {
  for e in edges {
    if e.0 == cur {
      if e.1 == root {
        let out : Array[String] = []
        for n in path {
          out.push(n)
        }
        out.push(root)
        return Some(out)
      }
      let mut on_path = false
      for n in path {
        if n == e.1 {
          on_path = true
        }
      }
      if !on_path {
        path.push(e.1)
        match cycle_dfs(edges, root, e.1, path) {
          Some(p) => return Some(p)
          None => {
            let _ = path.pop()
          }
        }
      }
    }
  }
  None
}

///|
/// In-place lexicographic insertion sort (stable, tiny N).
fn sort_strings(a : Array[String]) -> Unit {
  let n = a.length()
  let mut i = 1
  while i < n {
    let v = a[i]
    let mut j = i - 1
    while j >= 0 && a[j].compare(v) > 0 {
      a[j + 1] = a[j]
      j = j - 1
    }
    a[j + 1] = v
    i = i + 1
  }
}

///|
/// Serializes the DAG into the plan-side JSON view (PLAN_DAG_MODES §6
/// `nodes`): nodes in registry order, deps already lexicographically
/// sorted, minimization warnings appended — all deterministic for
/// plan_hash stability.
pub fn dag_to_json(graph : DagGraph) -> @json.Json {
  let nodes : Array[@json.Json] = []
  for n in graph.nodes {
    let deps : Array[@json.Json] = []
    for d in n.deps {
      deps.push(@json.Json::string(d))
    }
    nodes.push(
      obj(
        [
          ("key", @json.Json::string(n.key)),
          ("file", @json.Json::string(n.file)),
          ("idx", @json.Json::number(n.idx.to_double())),
          ("name", @json.Json::string(n.name)),
          ("deps", @json.Json::array(deps)),
        ],
      ),
    )
  }
  let warnings : Array[@json.Json] = []
  for w in graph.warnings {
    warnings.push(
      obj(
        [
          ("code", @json.Json::string(w.code)),
          ("key", @json.Json::string(w.key)),
          ("message", @json.Json::string(w.message)),
        ],
      ),
    )
  }
  obj([("nodes", @json.Json::array(nodes)), ("warnings", @json.Json::array(warnings))])
}

///|
/// Renders the DAG in the deterministic text form used by the project
/// golden files (`tests/golden/project/<case>.dag.txt`): one node per
/// line `key deps: <dep> <dep>`, then one warning per line
/// `W <code> <key> <message>`.
pub fn render_dag_text(graph : DagGraph) -> String {
  let sb = StringBuilder()
  for n in graph.nodes {
    sb.write_string(n.key)
    sb.write_string(" deps:")
    for d in n.deps {
      sb.write_string(" ")
      sb.write_string(d)
    }
    sb.write_string("\n")
  }
  for w in graph.warnings {
    sb.write_string("W ")
    sb.write_string(w.code)
    sb.write_string(" ")
    sb.write_string(w.key)
    sb.write_string(" ")
    sb.write_string(w.message)
    sb.write_string("\n")
  }
  sb.to_string()
}

///|
/// True when `key` is a member of `keys` (tiny N, linear scan).
fn key_in(key : String, keys : Array[String]) -> Bool {
  for k in keys {
    if k == key {
      return true
    }
  }
  false
}

///|
/// Pushes `s` unless already present (order-preserving dedup).
fn push_unique(a : Array[String], s : String) -> Unit {
  for x in a {
    if x == s {
      return
    }
  }
  a.push(s)
}

///|
/// The deps of node `key`, or an empty array when the node is unknown.
fn deps_of(nodes : Array[DagNode], key : String) -> Array[String] {
  for n in nodes {
    if n.key == key {
      return n.deps
    }
  }
  []
}

///|
/// Collects the nearest surviving ancestors of `start` within `only`
/// (§3.3 item 4): BFS up the predecessor chains; a subset member stops
/// the walk along its chain, so the first survivors found are the nearest.
/// Returns them sorted; empty when no ancestor survives.
fn nearest_ancestors(
  nodes : Array[DagNode],
  start : String,
  only : Array[String],
) -> Array[String] {
  let out : Array[String] = []
  let visited : Array[String] = [start]
  let queue : Array[String] = deps_of(nodes, start)
  let mut i = 0
  while i < queue.length() {
    let cur = queue[i]
    i = i + 1
    let mut seen = false
    for v in visited {
      if v == cur {
        seen = true
      }
    }
    if !seen {
      visited.push(cur)
      if key_in(cur, only) {
        push_unique(out, cur)
      } else {
        for d in deps_of(nodes, cur) {
          queue.push(d)
        }
      }
    }
  }
  sort_strings(out)
  out
}

///|
/// Subset construction with ancestor lifting (§3.3 item 4): restrict the
/// graph to the `only` node keys; a predecessor outside the subset is
/// replaced along its chain by the nearest surviving ancestor; when none
/// exists the edge is dropped and `W_AFTER_PRUNED` is recorded. Unknown
/// `only` keys are ignored. Minimization warnings are carried through.
pub fn lift_dag(graph : DagGraph, only : Array[String]) -> DagGraph {
  let warnings : Array[DagWarn] = []
  for w in graph.warnings {
    warnings.push(w)
  }
  let nodes : Array[DagNode] = []
  for key in only {
    let mut found : DagNode? = None
    for n in graph.nodes {
      if n.key == key {
        found = Some(n)
      }
    }
    match found {
      None => ()
      Some(n) => {
        let deps : Array[String] = []
        for d in n.deps {
          if key_in(d, only) {
            push_unique(deps, d)
          } else {
            let anc = nearest_ancestors(graph.nodes, d, only)
            if anc.length() == 0 {
              warnings.push(
                {
                  code: "W_AFTER_PRUNED",
                  key: n.key,
                  message: "edge " + d + " -> " + n.key + " pruned (no surviving ancestor)",
                },
              )
            } else {
              for a in anc {
                push_unique(deps, a)
              }
            }
          }
        }
        sort_strings(deps)
        nodes.push(
          {
            key: n.key,
            file: n.file,
            idx: n.idx,
            name: n.name,
            deps,
          },
        )
      }
    }
  }
  { nodes, warnings }
}
