// vsql-file-runtime: consume plan.json, load xlsx/csv into tables, execute.
// R175: file → SQL loader (CREATE TABLE + INSERT from xlsx sheets).
// R176: plan.json consumer — extract statements[].text and merge with loader SQL.

///| 数据文件 → 全部 sheet 的装载 SQL（xlsx 走 mbtexcel；csv 走内置解析器）
fn load_data_tables(data_path : String) -> String {
  if data_path.has_suffix(".csv") {
    let text = @fs.read_file_to_string(data_path) catch {
      _ => return ""
    }
    return csv_to_sql(text, "data")
  }
  let bytes = @fs.read_file_to_bytes(data_path) catch {
    _ => return ""
  }
  let wb = @mbtexcel.read(bytes[0:bytes.length()]) catch {
    _ => return ""
  }
  let sb = StringBuilder()
  for name in wb.get_sheet_list() {
    sb.write_string(sheet_to_sql(wb, name, name))
  }
  sb.to_string()
}

///| plan.json → 提取 statements[].text（sqlite 方言语句）
fn plan_statements(plan_path : String) -> Array[String] {
  let out : Array[String] = []
  let text = @fs.read_file_to_string(plan_path) catch {
    _ => return out
  }
  let json = @json.parse(text) catch {
    _ => return out
  }
  let obj = match json.as_object() {
    Some(o) => o
    None => return out
  }
  match obj.get("version") {
    Some(v) => {
      if !Json::equal(v, Json::number(1.0)) {
        println("  [WARN] plan schema version mismatch (expected 1); continuing with best effort")
      }
    }
    None => println("  [WARN] plan.json missing version field; continuing with best effort")
  }
  let items = match obj.get("statements") {
    Some(items) => items
    None => return out
  }
  let arr = match items.as_array() {
    Some(a) => a
    None => return out
  }
  for item in arr {
    let o = match item.as_object() {
      Some(o) => o
      None => continue
    }
    match o.get("text") {
      Some(Json::String(s)) => out.push(s)
      _ => ()
    }
  }
  out
}

///| main
fn main {
  let args = @env.args()
  if args.length() < 3 {
    println("usage: vsql-file-runtime <plan.json> <data.xlsx|csv> [-o out.csv]")
    return
  }
  let plan_path = args[1]
  let data_path = args[2]
  println("vsql-file-runtime")
  println("  plan: " + plan_path)
  println("  data: " + data_path)
  let loader = load_data_tables(data_path)
  let stmts = plan_statements(plan_path)
  let sb = StringBuilder()
  sb.write_string("-- vsql-file-runtime generated output\n")
  sb.write_string("-- 1) file data load\n")
  sb.write_string(loader)
  sb.write_string("\n-- 2) plan statements (sqlite dialect)\n")
  for stmt in stmts {
    sb.write_string(stmt)
    sb.write_string(";\n")
  }
  println("  statements: \{stmts.length()}")
  let output = sb.to_string()
  match args.get(3 + 1) {
    Some(out_path) => @fs.write_string_to_file(out_path, output) catch {
      _ => println(output)
    }
    None => println(output)
  }
}
