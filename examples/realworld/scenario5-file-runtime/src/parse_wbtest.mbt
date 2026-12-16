// R216: 白盒单测——维度解析 / basename / CSV 装载（转义/NULL）

///| parse_dimension: "A1:B3" -> (3 行, 2 列)
test "parse_dimension basic" {
  let (rows, cols) = parse_dimension("A1:B3")
  assert_eq(rows, 3)
  assert_eq(cols, 2)
}

///| parse_dimension: 单单元格 "A1" -> (1, 1)
test "parse_dimension single cell" {
  let (rows, cols) = parse_dimension("A1:A1")
  assert_eq(rows, 1)
  assert_eq(cols, 1)
}

///| parse_dimension: 空串 -> (0, 0)
test "parse_dimension empty" {
  let (rows, cols) = parse_dimension("")
  assert_eq(rows, 0)
  assert_eq(cols, 0)
}

///| basename_no_ext: 带目录与扩展名
test "basename_no_ext basic" {
  assert_eq(
    basename_no_ext("E:/data/orders.xlsx"),
    "orders",
  )
}

///| basename_no_ext: 无扩展名
test "basename_no_ext no dot" {
  assert_eq(basename_no_ext("E:/data/orders"), "orders")
}

///| basename_no_ext: Windows 反斜杠
test "basename_no_ext backslash" {
  assert_eq(basename_no_ext("E:\\data\\orders.xlsx"), "orders")
}

///| csv_to_sql: 表头 + 数据行（含转义/NULL）
test "csv_to_sql escape and null" {
  let sql = csv_to_sql("name,note\nO'Brien,\n", "edge")
  assert_true(sql.contains("CREATE TABLE edge (name TEXT, note TEXT);"))
  assert_true(sql.contains("INSERT INTO edge VALUES ('O''Brien', NULL);"))
}

///| csv_to_sql: 空输入 → 空输出
test "csv_to_sql empty input" {
  assert_eq(csv_to_sql("", "t"), "")
}
