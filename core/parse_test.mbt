// SPDX-License-Identifier: Apache-2.0
// vsql-mbt core: tests for transform/sink/dialect spec parsers (P1).

///|
test "parse_transform_spec: py form with identifier chains" {
  match @core.parse_transform_spec("py:etl.clean", 1) {
    Ok(t) => {
      assert_eq(t.form, "py")
      assert_eq(t.mod_path, "etl")
      assert_eq(t.func, "clean")
    }
    Err(e) => abort("parse_transform_spec: \{e.code}")
  }
  // module 链 a.b.c
  match @core.parse_transform_spec("py:a.b.c.go", 1) {
    Ok(t) => {
      assert_eq(t.mod_path, "a.b.c")
      assert_eq(t.func, "go")
    }
    Err(e) => abort("parse_transform_spec: \{e.code}")
  }
  // 畸形 py 形态 → E_TRANSFORM_PARAM
  assert_true(@core.parse_transform_spec("py:onlymodule", 1) is Err(_))
  assert_true(@core.parse_transform_spec("py:bad name.f", 1) is Err(_))
}

///|
test "parse_transform_spec: col form, type/as exclusive, unknown key" {
  match @core.parse_transform_spec("col=dt type=string", 1) {
    Ok(t) => {
      assert_eq(t.form, "col")
      assert_eq(t.col, "dt")
      assert_eq(t.dtype, "string")
      assert_eq(t.as_name, "")
    }
    Err(e) => abort("parse_transform_spec: \{e.code}")
  }
  match @core.parse_transform_spec("col=dt as=dt2", 1) {
    Ok(t) => {
      assert_eq(t.as_name, "dt2")
      assert_eq(t.dtype, "")
    }
    Err(e) => abort("parse_transform_spec: \{e.code}")
  }
  // type 与 as 同现 → E_TRANSFORM_PARAM
  assert_true(
    @core.parse_transform_spec("col=dt type=string as=dt2", 1) is Err(_),
  )
  // 未知键 → E_TRANSFORM_PARAM
  assert_true(@core.parse_transform_spec("col=dt foo=bar", 1) is Err(_))
  // 缺 col → E_TRANSFORM_VALUE
  assert_true(@core.parse_transform_spec("type=string", 1) is Err(_))
}

///|
test "parse_sink_spec: four endpoints, params and enums" {
  match @core.parse_sink_spec("hive:dw.t1", 1) {
    Ok(s) => {
      assert_eq(s.endpoint, "hive")
      assert_eq(s.target, "dw.t1")
    }
    Err(e) => abort("parse_sink_spec: \{e.code}")
  }
  match @core.parse_sink_spec("pg:res mode=append", 1) {
    Ok(s) => {
      assert_eq(s.endpoint, "pg")
      assert_eq(s.mode, "append")
    }
    Err(e) => abort("parse_sink_spec: \{e.code}")
  }
  match @core.parse_sink_spec("mail:res name=out.csv algo=gzip", 1) {
    Ok(s) => {
      assert_eq(s.endpoint, "mail")
      assert_eq(s.name, "out.csv")
      assert_eq(s.algo, "gzip")
    }
    Err(e) => abort("parse_sink_spec: \{e.code}")
  }
  match @core.parse_sink_spec("parquet:/out/path", 1) {
    Ok(s) => {
      assert_eq(s.endpoint, "parquet")
      assert_eq(s.target, "/out/path")
    }
    Err(e) => abort("parse_sink_spec: \{e.code}")
  }
  // 错误态
  // R197: 未知 endpoint（kafka）已改为结构化透传，不再报错；
  // 仅已知 endpoint 的非法参数组合仍报 E_SINK_MODE/E_SINK_UNKNOWN。
  assert_true(@core.parse_sink_spec("kafka:topic", 1) is Ok(_)) // 未知端点透传
  assert_true(@core.parse_sink_spec("pg:t mode=fast", 1) is Err(_)) // mode 非枚举
  assert_true(@core.parse_sink_spec("hive:dw.t1 algo=gzip", 1) is Err(_)) // hive 不允许 algo
  assert_true(@core.parse_sink_spec("parquet:/p mode=append", 1) is Err(_)) // parquet 无参数
  assert_true(@core.parse_sink_spec("mail:res", 1) is Err(_)) // mail 缺 name
  // R259: 空 endpoint（`--@sink :foo`）也是非法形态——文法写死 `endpoint:target`，
  // 旧实现只判 target 非空，空端点带着一条无从分派的 sink 静默进了 plan。
  assert_true(@core.parse_sink_spec(":foo", 1) is Err(_))
  assert_true(@core.parse_sink_spec("  : foo", 1) is Err(_))
  match @core.parse_sink_spec(":foo", 1) {
    Ok(_) => abort("空 endpoint 必须被拒绝")
    Err(e) => assert_eq(e.code, "E_SINK_UNKNOWN")
  }
}

///|
test "parse_dialect_spec: alias normalization and valid set" {
  // 别名归一:输出 Clip 归一值。
  match @core.parse_dialect_spec("sparksql", 1) {
    Ok(d) => assert_eq(d, "spark")
    Err(e) => abort("parse_dialect_spec: \{e.code}")
  }
  match @core.parse_dialect_spec("postgres", 1) {
    Ok(d) => assert_eq(d, "pg")
    Err(e) => abort("parse_dialect_spec: \{e.code}")
  }
  match @core.parse_dialect_spec("PostgreSQL", 1) {
    Ok(d) => assert_eq(d, "pg")
    Err(e) => abort("parse_dialect_spec: \{e.code}")
  }
  // 合法集内原样保留(小写)。
  match @core.parse_dialect_spec("mysql", 1) {
    Ok(d) => assert_eq(d, "mysql")
    Err(e) => abort("parse_dialect_spec: \{e.code}")
  }
  // 未知 → E_DIALECT_UNKNOWN
  assert_true(@core.parse_dialect_spec("duckdb", 1) is Err(_))
}
