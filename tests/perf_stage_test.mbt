// SPDX-License-Identifier: Apache-2.0
// vsql-mbt tests: W2 stage-by-stage perf micro-bench (profiling).

///|
test "w2 perf stage breakdown" {
  let text = @xfs.read_file_to_string("tests/perf_1000.vsql") catch {
    _ => abort("cannot read tests/perf_1000.vsql")
  }
  let resolve = fn(_p : String) -> Result[String, String] {
    Err("no fragments in perf template")
  }
  let b = @bench.Bench()
  b.bench(
    () => {
      let doc = match @core.scan(text) {
        Err(_) => abort("scan")
        Ok(d) => d
      }
      let _ = doc
    },
    name="scan",
    count=20,
  )
  let doc0 = match @core.scan(text) {
    Err(_) => abort("scan")
    Ok(d) => d
  }
  b.bench(
    () => {
      let r = match @core.render(doc0, resolve) {
        Err(_) => abort("render")
        Ok(s) => s
      }
      let _ = r
    },
    name="render",
    count=20,
  )
  let rendered0 = match @core.render(doc0, resolve) {
    Err(_) => abort("render")
    Ok(s) => s
  }
  b.bench(
    () => {
      let d = @analyze.extract_deps(rendered0)
      let _ = d
    },
    name="extract_deps",
    count=20,
  )
  let deps0 = @analyze.extract_deps(rendered0)
  let lines0 = @analyze.split_sql_lines(rendered0)
  b.bench(
    () => {
      let _ = @emit.build_plan(doc0, rendered0, "tests/perf_1000.vsql")
    },
    name="build_plan",
    count=20,
  )
  let plan0 = @emit.build_plan(doc0, rendered0, "tests/perf_1000.vsql")
  b.bench(
    () => {
      let _ = @emit.emit_plan(plan0)
    },
    name="emit_plan",
    count=20,
  )
  let _ = deps0
  let _ = lines0
  // Read out each mean via JSON.
  for (n, mean) in parse_summaries(b.dump_summaries()) {
    println("  " + n + " mean=" + mean + "us")
  }
}

///|
fn parse_summaries(json_arr : String) -> Array[(String, String)] {
  let empty : Array[(String, String)] = []
  let parsed = @json.parse(json_arr) catch { _ => return empty }
  let out : Array[(String, String)] = []
  match parsed {
    @json.Array(items) =>
      for it in items {
        match it {
          @json.Object(m) => {
            let n = match m.get("name") {
              Some(@json.String(s)) => s
              _ => "?"
            }
            let mean = match m.get("mean") {
              Some(@json.Number(v, ..)) => v.to_string()
              _ => "?"
            }
            out.push((n, mean))
          }
          _ => ()
        }
      }
    _ => ()
  }
  out
}
