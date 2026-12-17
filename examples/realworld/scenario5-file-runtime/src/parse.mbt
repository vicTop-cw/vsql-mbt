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
  // R226: 日期特征列标记（表头 dt/date/time/日期/时间）
  let date_cols : Array[Bool] = []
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
    date_cols.push(is_date_header(h))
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
      let raw : String? = try {
        sheet.get_cell_rc(r, c2)
      } catch {
        _ => None
      }
      match raw {
        Some(v) => {
          // R226: 日期列的纯数字序列值 → SQLite date 表达式（epoch 1899-12-30）
          let is_date_serial = c2 <= date_cols.length() && date_cols[c2 - 1] && is_numeric_in_range(v, 1, 300000)
          if is_date_serial {
            sb.write_string("date('1899-12-30', '+" + v + " days')")
          } else {
            sb.write_string("'")
            sb.write_string(sql_quote(v))
            sb.write_string("'")
          }
        }
        None => sb.write_string("NULL")
      }
      c2 = c2 + 1
    }
    sb.write_string(");\n")
    r = r + 1
  }
  sb.to_string()
}

///| R226: 表头是否为日期特征列（dt/date/day/time/日期/时间）
fn is_date_header(h : String) -> Bool {
  let low = h.to_lower()
  low.contains("dt") || low.contains("date") || low.contains("day") || low.contains("time") || low.contains("日期") || low.contains("时间")
}

///| R226: 整数序列值范围检测（容忍小数尾，如 46082.52 带时间部分）
fn is_numeric_in_range(s : String, lo : Int, hi : Int) -> Bool {
  let mut val = 0
  let mut has_digit = false
  for ch in s {
    let c = ch.to_int()
    if c >= 48 && c <= 57 {
      val = val * 10 + (c - 48)
      has_digit = true
    } else if c == 46 {
      // 小数部分（时间）不参与整数累积，整数部分已足够判定
      break
    } else {
      return false
    }
  }
  has_digit && val >= lo && val <= hi
}
