// R184: CSV → 装载 SQL（内置解析器，支持双引号包裹字段）

///| CSV 文本 → CREATE TABLE + INSERT SQL（表名由调用方给定）
fn csv_to_sql(text : String, table : String) -> String {
  let sb = StringBuilder()
  let mut fields : Array[String] = []
  let mut cur = StringBuilder()
  let mut row_idx = 0
  let mut in_quotes = false
  let mut pending = false
  for ch in text {
    let c = ch.to_int()
    if in_quotes {
      if c == 34 {
        in_quotes = false
      } else {
        cur.write_char(ch)
      }
    } else if c == 34 {
      in_quotes = true
    } else if c == 44 {
      fields.push(cur.to_string())
      cur = StringBuilder()
      pending = true
    } else if c == 10 {
      fields.push(cur.to_string())
      cur = StringBuilder()
      emit_csv_row(sb, fields, table, row_idx)
      row_idx = row_idx + 1
      fields = []
      pending = false
    } else if c != 13 {
      cur.write_char(ch)
    }
  }
  if pending || cur.to_string().length() > 0 {
    fields.push(cur.to_string())
    emit_csv_row(sb, fields, table, row_idx)
  }
  sb.to_string()
}

///| 输出一行：row_idx==0 为表头（CREATE TABLE），其余为 INSERT
fn emit_csv_row(
  sb : StringBuilder,
  fields : Array[String],
  table : String,
  row_idx : Int
) -> Unit {
  if fields.length() == 1 && fields[0] == "" {
    return  // 空行跳过
  }
  if row_idx == 0 {
    sb.write_string("CREATE TABLE ")
    sb.write_string(table)
    sb.write_string(" (")
    let mut i = 0
    for f in fields {
      if i > 0 {
        sb.write_string(", ")
      }
      let col = if f == "" { "c\{i + 1}" } else { f }
      sb.write_string(col)
      sb.write_string(" TEXT")
      i = i + 1
    }
    sb.write_string(");\n")
  } else {
    sb.write_string("INSERT INTO ")
    sb.write_string(table)
    sb.write_string(" VALUES (")
    let mut i = 0
    for f in fields {
      if i > 0 {
        sb.write_string(", ")
      }
      if f == "" {
        sb.write_string("NULL")
      } else {
        sb.write_string("'")
        sb.write_string(sql_quote(f))
        sb.write_string("'")
      }
      i = i + 1
    }
    sb.write_string(");\n")
  }
}
