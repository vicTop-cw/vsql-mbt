// vsql-file-runtime: consume plan.json, load xlsx/csv into tables, execute.
// R175: file → SQL loader (CREATE TABLE + INSERT from xlsx sheets).
// R176: plan.json consumer — extract statements[].text and merge with loader SQL.
// R209: multiple data files → multiple tables (basename as table name, JOIN-ready).

///| 数据文件 → 全部 sheet 的装载 SQL（xlsx 走 mbtexcel；csv 走内置解析器）
fn load_data_tables(data_path : String, table : String) -> String {
  if data_path.has_suffix(".csv") {
    let text = @fs.read_file_to_string(data_path) catch {
      _ => return ""
    }
    return csv_to_sql(text, table)
  }
  let bytes = @fs.read_file_to_bytes(data_path) catch {
    _ => return ""
  }
  let opts = @xlsx.Options::with_values(
    raw_cell_value=false,
    short_date_pattern="yyyy-MM-dd",
  )
  let wb = @mbtexcel.read(bytes[0:bytes.length()], options=opts) catch {
    _ => return ""
  }
  let names = wb.get_sheet_list()
  let sb = StringBuilder()
  for name in names {
    // R209: 多 sheet 时表名 = <文件名>_<sheet>，避免跨文件同名冲突
    let table = if names.length() > 1 {
      table + "_" + name
    } else {
      table
    }
    sb.write_string(sheet_to_sql(wb, name, table))
  }
  sb.to_string()
}

///| 路径取 basename 并去掉最后一个扩展名（orders.xlsx → orders）
fn basename_no_ext(path : String) -> String {
  let base = path
  let len = path.length()
  let mut cut = -1
  let mut dot = -1
  let mut i = 0
  for ch in path {
    let c = ch.to_int()
    if c == 47 || c == 92 {
      cut = i
      dot = -1
    } else if c == 46 {
      dot = i
    }
    i = i + 1
  }
  let name = if cut >= 0 && cut + 1 <= len {
    base[cut + 1:]
  } else {
    base
  }
  if dot > cut && dot >= 0 {
    return name[0:dot - (cut + 1)].trim().to_string()
  }
  name.trim().to_string()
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
    println("usage: vsql-file-runtime <plan.json> <data1.xlsx> [data2.csv ...] [-o out.sql]")
    return
  }
  let plan_path = args[1]
  // R209: 多数据文件——args[2..] 里排除 -o 及其值
  let data_paths : Array[String] = []
  let mut out_path : String? = None
  let mut i = 2
  while i < args.length() {
    let a = args[i]
    if a == "-o" {
      if i + 1 < args.length() {
        out_path = Some(args[i + 1])
        i = i + 1
      }
    } else {
      data_paths.push(a)
    }
    i = i + 1
  }
  if data_paths.length() == 0 {
    println("usage: vsql-file-runtime <plan.json> <data1.xlsx> [data2.csv ...] [-o out.sql]")
    return
  }
  // R227: 多文件同名表冲突检测（两个文件 basename 相同 → 装载表名冲突）
  let seen : Array[String] = []
  for dp in data_paths {
    let t = basename_no_ext(dp)
    for s in seen {
      if s == t {
        println("  [ERROR] table name conflict: '" + t + "' (multiple data files with the same basename); rename the files")
        return
      }
    }
    seen.push(t)
  }
  println("vsql-file-runtime")
  println("  plan: " + plan_path)
  let sb = StringBuilder()
  sb.write_string("-- vsql-file-runtime generated output\n")
  sb.write_string("-- 1) file data load\n")
  for dp in data_paths {
    let table = basename_no_ext(dp)
    println("  data: " + dp + " -> table " + table)
    sb.write_string(load_data_tables(dp, table))
  }
  let stmts = plan_statements(plan_path)
  sb.write_string("\n-- 2) plan statements (sqlite dialect)\n")
  for stmt in stmts {
    sb.write_string(stmt)
    sb.write_string(";\n")
  }
  println("  statements: \{stmts.length()}")
  let output = sb.to_string()
  match out_path {
    Some(p) => @fs.write_string_to_file(p, output) catch {
      _ => println(output)
    }
    None => println(output)
  }
}
