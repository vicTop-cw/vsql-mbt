// SPDX-License-Identifier: Apache-2.0
// vsql-mbt emit: table-level lineage (血缘辅助, PLAN_DAG_MODES §6).

///|
/// Builds deterministic table-level lineage JSON over rendered files
/// (§6 血缘辅助; §8 golden 311 口径: 血缘进 lineage_json).
///
/// `entries` pairs each file name with its rendered SQL. Per file, the
/// reads (FROM/JOIN) and writes (INSERT/CREATE) are deduplicated and
/// sorted lexicographically; the file order follows the input. Pure
/// static analysis: no IO, no execution, no database (R1).
pub fn lineage_json(entries : Array[(String, String)]) -> String {
  let files : Array[@json.Json] = []
  for entry in entries {
    let file = entry.0
    let rendered = entry.1
    let deps = @analyze.extract_deps(rendered)
    let reads : Array[String] = []
    let writes : Array[String] = []
    for st in deps.statements {
      for e in st.reads {
        if !lineage_has(reads, e.table) {
          reads.push(e.table)
        }
      }
      for e in st.writes {
        if !lineage_has(writes, e.table) {
          writes.push(e.table)
        }
      }
    }
    lineage_sort(reads)
    lineage_sort(writes)
    let reads_json : Array[@json.Json] = []
    for t in reads {
      reads_json.push(@json.Json::string(t))
    }
    let writes_json : Array[@json.Json] = []
    for t in writes {
      writes_json.push(@json.Json::string(t))
    }
    files.push(
      obj([
        ("file", @json.Json::string(file)),
        ("reads", @json.Json::array(reads_json)),
        ("writes", @json.Json::array(writes_json)),
      ]),
    )
  }
  obj([("files", @json.Json::array(files))]).stringify()
}

///|
/// True when `table` is already present in `tables`.
fn lineage_has(tables : Array[String], table : String) -> Bool {
  for t in tables {
    if t == table {
      return true
    }
  }
  false
}

///|
/// In-place lexicographic insertion sort; small table counts only.
fn lineage_sort(tables : Array[String]) -> Unit {
  let mut i = 1
  while i < tables.length() {
    let key = tables[i]
    let mut j = i - 1
    while j >= 0 && tables[j] > key {
      tables[j + 1] = tables[j]
      j = j - 1
    }
    tables[j + 1] = key
    i = i + 1
  }
}
