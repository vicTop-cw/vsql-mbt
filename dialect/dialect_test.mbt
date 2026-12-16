// SPDX-License-Identifier: Apache-2.0
// vsql-mbt dialect: SparkDialect tests.
//
// Note (toolchain): trait methods dispatch through the trait reference,
// so the concrete dialect is upcast with `as &Dialect` first.

///|
test "spark dialect name" {
  let d = @dialect.SparkDialect() as &@dialect.Dialect
  assert_eq(d.name(), "spark")
}

///|
test "spark escape_ident wraps in backticks" {
  let d = @dialect.SparkDialect() as &@dialect.Dialect
  assert_eq(d.escape_ident("my_table"), "`my_table`")
  assert_eq(d.escape_ident(""), "``")
  assert_eq(d.escape_ident("we`ird"), "`we``ird`")
}

///|
test "spark transform_statement is identity in W1" {
  let d = @dialect.SparkDialect() as &@dialect.Dialect
  let s = "SELECT 1;\n"
  assert_eq(d.transform_statement(s), s)
}

///|
test "select_dialect: spark/pg/mysql resolve, others E_DIALECT_UNSUPPORTED" {
  match @dialect.select_dialect("spark") {
    Ok(d) => assert_eq(d.name(), "spark")
    Err(m) => abort("select_dialect: \{m}")
  }
  match @dialect.select_dialect("pg") {
    Ok(d) => assert_eq(d.name(), "postgres") // 内部实现名不动(§6)
    Err(m) => abort("select_dialect: \{m}")
  }
  // R222: mysql 有专属渲染器（反引号标识符 + 类型映射）。
  match @dialect.select_dialect("mysql") {
    Ok(d) => assert_eq(d.name(), "mysql")
    Err(m) => abort("select_dialect: \{m}")
  }
  // 合法但无渲染器 → E_DIALECT_UNSUPPORTED(标注不报错由 lint 处理)。
  assert_true(@dialect.select_dialect("sqlite") is Err(_))
  assert_true(@dialect.select_dialect("oracle") is Err(_))
}

///|
test "render_dialect: --@dialect selects renderer (identity) and drops the line" {
  match @core.scan("--@dialect pg\nSELECT 1;\n") {
    Err(e) => abort("unexpected: \{e.code}")
    Ok(doc) => {
      let resolve = fn(_ : String) { Err("no fragments") }
      match @dialect.render_dialect(doc, resolve) {
        Err(e) => abort("unexpected: \{e.code}")
        Ok(s) => assert_eq(s, "SELECT 1;\n")
      }
    }
  }
}

///|
test "render_dialect: unsupported dialect keeps verbatim passthrough" {
  // oracle 合法但无渲染器:verbatim 透传(lint 另报 W_DIALECT_UNSUPPORTED)。
  match @core.scan("--@dialect oracle\nSELECT 1;\n") {
    Err(e) => abort("unexpected: \{e.code}")
    Ok(doc) => {
      let resolve = fn(_ : String) { Err("no fragments") }
      match @dialect.render_dialect(doc, resolve) {
        Err(e) => abort("unexpected: \{e.code}")
        Ok(s) => assert_eq(s, "SELECT 1;\n")
      }
    }
  }
}

///|
test "render_dialect: no --@dialect behaves like render" {
  match @core.scan("--@var dt 1\nSELECT '${dt}';\n") {
    Err(e) => abort("unexpected: \{e.code}")
    Ok(doc) => {
      let resolve = fn(_ : String) { Err("no fragments") }
      match @dialect.render_dialect(doc, resolve) {
        Err(e) => abort("unexpected: \{e.code}")
        Ok(s) => assert_eq(s, "SELECT '1';\n")
      }
    }
  }
}

///|
test "render_dialect: --@render guard line dropped, body unchanged (W8)" {
  // 守卫行在方言渲染路径与 Var/Save/Dialect 同策略: 声明行不透传。
  match @core.scan("--@render auto\n--@dialect pg\nSELECT 1;\n") {
    Err(e) => abort("unexpected: \{e.code}")
    Ok(doc) => {
      let resolve = fn(_ : String) { Err("no fragments") }
      match @dialect.render_dialect(doc, resolve) {
        Err(e) => abort("unexpected: \{e.code}")
        Ok(s) => assert_eq(s, "SELECT 1;\n")
      }
    }
  }
}

///|
test "rewrite_insert_overwrite: 边界语料(Clip 对拍)" {
  // 1. 无 TABLE 关键字的 INSERT OVERWRITE(裸表名形态)— pass through
  //    Clip 语义: INSERT OVERWRITE <table> 也是合法形态
  let s1 = "INSERT OVERWRITE dwd.t1 PARTITION (dt='1') SELECT * FROM s;"
  // 本仓 v1 只识别 "insert overwrite table " 前缀 — 裸形态 pass through
  assert_eq(@dialect.rewrite_insert_overwrite(s1), s1)
  // 2. DIRECTORY 目标 pass through
  let s2 = "INSERT OVERWRITE DIRECTORY '/x/y' SELECT 1;"
  assert_eq(@dialect.rewrite_insert_overwrite(s2), s2)
  // 3. 普通语句不动
  let s3 = "SELECT 1;"
  assert_eq(@dialect.rewrite_insert_overwrite(s3), s3)
  // 4. 带 schema 表名
  let s4 = "INSERT OVERWRITE TABLE dwd.t1 SELECT * FROM s;"
  assert_eq(
    @dialect.rewrite_insert_overwrite(s4),
    "DELETE FROM dwd.t1;\nINSERT INTO dwd.t1 SELECT * FROM s;",
  )
  // 5. 大小写不敏感
  let s5 = "insert overwrite table dwd.t1 SELECT * FROM s;"
  assert_eq(
    @dialect.rewrite_insert_overwrite(s5),
    "DELETE FROM dwd.t1;\nINSERT INTO dwd.t1 SELECT * FROM s;",
  )
  // 6. PARTITION 未闭合括号 — 安全退化 pass through
  let s6 = "INSERT OVERWRITE TABLE dwd.t1 PARTITION (dt SELECT * FROM s;"
  assert_eq(@dialect.rewrite_insert_overwrite(s6), s6)
}
