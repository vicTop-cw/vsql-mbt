// SPDX-License-Identifier: Apache-2.0
// vsql-mbt analyze: table-level dependency extraction tests.

///|
test "extract deps from from clause" {
  let r = @analyze.extract_deps(
    "INSERT OVERWRITE TABLE dwh.orders_daily PARTITION (dt='2026-11-28')\nSELECT order_id FROM dwh.order_items WHERE dt = '2026-11-28';\n",
  )
  assert_eq(r.statements.length(), 1)
  let s = r.statements[0]
  assert_eq(s.start_line, 1)
  assert_eq(s.full_table_scan, false)
  assert_eq(s.partitions.length(), 1)
  assert_eq(s.partitions[0].column, "dt")
  assert_eq(s.partitions[0].value, "2026-11-28")
  assert_eq(s.writes.length(), 1)
  assert_eq(s.writes[0].table, "dwh.orders_daily")
}

///|
test "extract deps from join clause reads multiple tables" {
  let r = @analyze.extract_deps(
    "SELECT a.x, b.y FROM dwh.fct_orders a JOIN dwh.dim_customer b ON a.cid = b.cid;",
  )
  let s = r.statements[0]
  assert_eq(s.reads.length(), 2)
}

///|
test "create table yields write dep" {
  let r = @analyze.extract_deps("CREATE TABLE dwh.orders_new AS SELECT 1 AS x;")
  let s = r.statements[0]
  assert_eq(s.writes.length(), 1)
  assert_eq(s.writes[0].table, "dwh.orders_new")
}

///|
test "deps render text contains statement label and edge" {
  let r = @analyze.extract_deps("SELECT 1 FROM dwh.t1;")
  let text = @analyze.render_deps_text(r)
  assert_true(text.contains("S1"))
}
