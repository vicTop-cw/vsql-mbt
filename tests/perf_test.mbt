// SPDX-License-Identifier: Apache-2.0
// vsql-mbt tests: W2 performance micro-bench (1000-line template).
//
// Measures the pure pipeline (scan -> render -> extract_deps -> build_plan ->
// emit_plan) on `tests/perf_1000.vsql` using the core `bench` package, which
// times in microseconds and excludes node process startup (the W1 report
// notes e2e wall clock is startup-dominated; the PLAN.md "< 50ms" target is
// a pipeline micro-benchmark).
//
// The file is read ONCE outside the measured callback so IO is not timed.

///|
/// Non-gating performance record (PLAN.md §4: 50ms release target, record only,
/// never blocks CI). Measures the exact emit-plan pipeline (scan -> render ->
/// build_plan -> emit_plan; build_plan already includes extract_deps) and prints
/// stage means. 2026-12-29 release js measured pipeline mean≈57.6ms /
/// no-json≈46.9ms (see docs/acceptance/20261229.md); the tag is descriptive,
/// not an assertion, to keep normal debug test output free of false alarms.
test "w2 perf pipeline 1000 lines (record)" {
  let text = @xfs.read_file_to_string("tests/perf_1000.vsql") catch {
    _ => abort("cannot read tests/perf_1000.vsql")
  }
  let resolve = fn(_p : String) -> Result[String, String] {
    Err("no fragments in perf template")
  }
  let count : UInt32 = 12
  let b = @bench.Bench()
  b.bench(
    () => {
      let doc = match @core.scan(text) {
        Err(_) => abort("perf scan failed")
        Ok(d) => d
      }
      let rendered = match @core.render(doc, resolve) {
        Err(_) => abort("perf render failed")
        Ok(s) => s
      }
      let plan = @emit.build_plan(doc, rendered, "tests/perf_1000.vsql")
      let _ = @emit.emit_plan(plan)
    },
    name="pipeline",
    count~,
  )
  b.bench(
    () => {
      let doc = match @core.scan(text) {
        Err(_) => abort("perf scan failed")
        Ok(d) => d
      }
      let rendered = match @core.render(doc, resolve) {
        Err(_) => abort("perf render failed")
        Ok(s) => s
      }
      let _ = @emit.build_plan(doc, rendered, "tests/perf_1000.vsql")
    },
    name="no-json",
    count~,
  )
  for (name, mean, median) in parse_bench(b.dump_summaries()) {
    let status = if mean < 50000.0 {
      "within-50ms-target"
    } else {
      "above-50ms-target(non-gating)"
    }
    let msg = "w2 perf: " +
      name +
      " mean=" +
      mean.to_string() +
      "us median=" +
      median.to_string() +
      "us [" +
      status +
      "]"
    println(msg)
  }
}

///|
fn parse_bench(json_arr : String) -> Array[(String, Double, Double)] {
  let empty : Array[(String, Double, Double)] = []
  let parsed = @json.parse(json_arr) catch { _ => return empty }
  let out : Array[(String, Double, Double)] = []
  match parsed {
    @json.Array(items) =>
      for it in items {
        match it {
          @json.Object(m) => {
            let name = match m.get("name") {
              Some(@json.String(s)) => s
              _ => "?"
            }
            let mean = match m.get("mean") {
              Some(@json.Number(v, ..)) => v
              _ => 0.0
            }
            let median = match m.get("median") {
              Some(@json.Number(v, ..)) => v
              _ => 0.0
            }
            out.push((name, mean, median))
          }
          _ => ()
        }
      }
    _ => ()
  }
  out
}
