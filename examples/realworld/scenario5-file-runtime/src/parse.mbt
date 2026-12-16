// vsql-file-runtime: consume plan.json, load xlsx/csv into tables, execute.
// R175: file → SQL loader (CREATE TABLE + INSERT from xlsx sheets).

///| 解析维度 "A1:C10" -> (行数, 列数)
fn parse_dimension(dim : String) -> (Int, Int) {
  let mut colon = -1
  let mut i = 0
  let len = dim.length()
  for ch in dim {
    let c = ch.to_int()
    if c == 58 {
      colon = i
    }
    i = i + 1
  }
  if colon < 0 {
    return (0, 0)
  }
  let mut max_col = 0
  let mut max_row = 0
  let mut j = 0
  for ch in dim {
    let c = ch.to_int()
    if j >= colon + 1 {
      if c >= 65 && c <= 90 {
        max_col = max_col * 26 + (c - 64)
      } else if c >= 48 && c <= 57 {
        max_row = max_row * 10 + (c - 48)
      }
    }
    j = j + 1
  }
  (max_row, max_col)
}

///| SQL 字符串转义（单引号）
fn sql_quote(v : String) -> String {
  v.replace(old="'", new="''")
}

///| 单个 sheet → CREATE TABLE + INSERT SQL
fn sheet_to_sql(
  wb : @xlsx.Workbook,
  sheet_name : String,
  table : String
) -> String {
  let dim = wb.get_sheet_dimension(sheet_name) catch {
    _ => return ""
  }
  let (rows, cols) = parse_dimension(dim)
  if rows <= 0 || cols <= 0 {
    return ""
  }
  let sheet = match wb.sheet(sheet_name) {
    Some(s) => s
    None => return ""
  }
  let sb = StringBuilder()
  sb.write_string("CREATE TABLE ")
  sb.write_string(table)
  sb.write_string(" (")
  let mut c = 1
  while c <= cols {
    if c > 1 {
      sb.write_string(", ")
    }
    let h : String = try {
      match sheet.get_cell_rc(1, c) {
        Some(v) => v
        None => "c\{c}"
      }
    } catch {
      _ => ""
    }
    sb.write_string(h)
    sb.write_string(" TEXT")
    c = c + 1
  }
  sb.write_string(");\n")
  let mut r = 2
  while r <= rows {
    sb.write_string("INSERT INTO ")
    sb.write_string(table)
    sb.write_string(" VALUES (")
    let mut c2 = 1
    while c2 <= cols {
      if c2 > 1 {
        sb.write_string(", ")
      }
      let v : String = try {
        match sheet.get_cell_rc(r, c2) {
          Some(v) => "'" + sql_quote(v) + "'"
          None => "NULL"
        }
      } catch {
        _ => "NULL"
      }
      sb.write_string(v)
      c2 = c2 + 1
    }
    sb.write_string(");\n")
    r = r + 1
  }
  sb.to_string()
}
