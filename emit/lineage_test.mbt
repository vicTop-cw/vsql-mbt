// SPDX-License-Identifier: Apache-2.0
// vsql-mbt emit: table-level lineage tests.

///|
test "lineage_json: single file reads/writes deduped and sorted" {
  let rendered = "SELECT x FROM dwh.b JOIN dwh.a ON 1;\nINSERT INTO dwh.z SELECT 1;\nINSERT INTO dwh.z SELECT 2;\n"
  let json = @emit.lineage_json([("a.vsql", rendered)])
  assert_eq(
    json, "{\"files\":[{\"file\":\"a.vsql\",\"reads\":[\"dwh.a\",\"dwh.b\"],\"writes\":[\"dwh.z\"]}]}",
  )
}

///|
test "lineage_json: multi-file order follows input, empty file ok" {
  let json = @emit.lineage_json([
    ("b.vsql", "SELECT 1;\n"),
    ("a.vsql", "INSERT INTO dwh.t SELECT 1;\n"),
  ])
  assert_eq(
    json, "{\"files\":[{\"file\":\"b.vsql\",\"reads\":[],\"writes\":[]},{\"file\":\"a.vsql\",\"reads\":[],\"writes\":[\"dwh.t\"]}]}",
  )
}

///|
test "lineage_json: empty input" {
  assert_eq(@emit.lineage_json([]), "{\"files\":[]}")
}
