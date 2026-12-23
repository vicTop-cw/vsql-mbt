// R238 巡检：锁 BUG-3（legacy 三元组回退）——防止日后 mode 默认分支再吞掉 v0 语法。

///|
test "check parse: v0 legacy triplet falls back to legacy mode (BUG-3)" {
  let spec = @core.parse_check_spec("rows_loaded > 0", 7)
  assert_eq(spec.mode, "legacy")
  // 原样保留 spec，供 emit 恢复 target/op/expected 三元组。
  assert_eq(spec.spec, "rows_loaded > 0")
  assert_eq(spec.codes.length(), 0)
}

///|
test "check parse: mode heads are still recognized (BUG-3 non-regression)" {
  assert_eq(@core.parse_check_spec("depgate need=a", 1).mode, "dep")
  assert_eq(@core.parse_check_spec("resgate need=b", 2).mode, "result")
  // 结构化 depgate（无 mode 头）：仍走 dep，而非误判 legacy。
  assert_eq(@core.parse_check_spec("need=c", 3).mode, "dep")
}

///|
/// R244: option values holding non-BMP characters must survive intact. The
/// old per-character tokenizer rebuilt each token byte by byte, splitting
/// surrogate pairs so `need=表😀` degraded to `need=表`.
test "check parse: non-BMP option value survives tokenization (R244)" {
  let spec = @core.parse_check_spec("need=表😀 expect=1", 4)
  assert_eq(spec.mode, "dep")
  assert_eq(spec.codes.length(), 0)
  match @core.opt_get(spec.opts, "need") {
    Some(v) => assert_eq(v, "表😀")
    None => abort("need option missing")
  }
  match @core.opt_get(spec.opts, "expect") {
    Some(v) => assert_eq(v, "1")
    None => abort("expect option missing")
  }
}

///|
/// 边界四问（T0r2.5.3）：E_CHECK_PARAM——未知选项与无键值。
test "check boundary: E_CHECK_PARAM for unknown and keyless tokens" {
  // 未知键
  let spec = @core.parse_check_spec("nope=1", 1)
  assert_true(spec.codes.length() >= 1)
  assert_eq(spec.codes[0], @core.E_CHECK_PARAM)
  // 无键值（=开头）
  let spec2 = @core.parse_check_spec("=1", 2)
  assert_true(spec2.codes.length() >= 1)
  assert_eq(spec2.codes[0], @core.E_CHECK_PARAM)
  // 裸 token 走 v0 legacy 三元组回退（非 E_CHECK_PARAM——v0 语法保留是既有语义）
  let spec3 = @core.parse_check_spec("bare_token", 3)
  assert_eq(spec3.mode, "legacy")
  assert_eq(spec3.codes.length(), 0)
}

///|
/// 边界四问（T0r2.5.3）：E_CHECK_INT——min/max/wait.interval 非非负整数。
test "check boundary: E_CHECK_INT for non-negative-int violations" {
  let spec = @core.parse_check_spec("min=-1", 1)
  assert_true(spec.codes.length() >= 1)
  assert_eq(spec.codes[0], @core.E_CHECK_INT)
  let spec2 = @core.parse_check_spec("max=abc", 2)
  assert_true(spec2.codes.length() >= 1)
  assert_eq(spec2.codes[0], @core.E_CHECK_INT)
}

///|
/// 边界四问（T0r2.5.3）：E_CHECK_CONFLICT——assert/result 模式带 rule/tb、
/// wait 前缀与 assert/result 组合、skip 与 expect 组合。
test "check boundary: E_CHECK_CONFLICT for incompatible combos" {
  let spec = @core.parse_check_spec("assert rule=r1", 1)
  assert_true(spec.codes.length() >= 1)
  assert_eq(spec.codes[0], @core.E_CHECK_CONFLICT)
  let spec2 = @core.parse_check_spec("result wait(interval=60)", 2)
  assert_true(spec2.codes.length() >= 1)
  assert_eq(spec2.codes[0], @core.E_CHECK_CONFLICT)
  let spec3 = @core.parse_check_spec("skip expect=>0", 3)
  assert_true(spec3.codes.length() >= 1)
  assert_eq(spec3.codes[0], @core.E_CHECK_CONFLICT)
}

///|
/// 六例语义断言（T0r2.5.1 金样对照）：mode 归一与 opts 键集合。
test "check six: mode normalization matches 331-336 golden semantics" {
  // 331 depgate
  let s331 = @core.parse_check_spec("depgate need=20261112", 1)
  assert_eq(s331.mode, "dep")
  // 332 resgate
  let s332 = @core.parse_check_spec("resgate min=1", 2)
  assert_eq(s332.mode, "result")
  // 333 result=off（结构化 depgate 归一，非 result 模式）
  let s333 = @core.parse_check_spec("result=off", 3)
  assert_eq(s333.mode, "dep")
  // 334 assert
  let s334 = @core.parse_check_spec("assert expect=>0 meta=1", 4)
  assert_eq(s334.mode, "assert")
  // 335 wait 前缀（dep 模式 + wait opt）
  let s335 = @core.parse_check_spec("wait(interval=60, timeout=1200)", 5)
  assert_eq(s335.mode, "dep")
  // 336 legacy 三元组
  let s336 = @core.parse_check_spec("rows_loaded > 0", 6)
  assert_eq(s336.mode, "legacy")
}

///|
/// G2（PLAN_CLIP_FEATURE_GAP_20261223）：@depgate growth= 维度——PartitionGrowth
/// 声明（clip Checker.CheckMode.PartitionGrowth 对账），growth=<col> 进 opts。
test "check parse: growth dimension lands in opts" {
  let spec = @core.parse_check_spec("depgate need=ods.t1 growth=dt", 1)
  assert_eq(spec.mode, "dep")
  match @core.opt_get(spec.opts, "growth") {
    Some(v) => assert_eq(v, "dt")
    None => abort("growth 未进 opts")
  }
  // need 与 growth 并存（同依赖表既须存在又须日增）
  match @core.opt_get(spec.opts, "need") {
    Some(v) => assert_eq(v, "ods.t1")
    None => abort("need 未进 opts")
  }
}

///|
/// G2：growth= 空值拒（E_CHECK_PARAM）——growth 无列名无意义（下游 runtime 无法比较）。
test "check parse: growth empty value rejected" {
  let spec = @core.parse_check_spec("depgate growth=", 1)
  assert_true(spec.codes.length() >= 1)
  assert_eq(spec.codes[0], @core.E_CHECK_PARAM)
  // 空 growth 不进 opts（拒收后不残留）
  match @core.opt_get(spec.opts, "growth") {
    Some(_) => abort("空 growth 不应进 opts")
    None => ()
  }
}

///|
/// G2：growth 非 depgate 模式也收（k=v 通收，mode 由 head 定）——result/assert 带 growth
/// 不报 E_CHECK_PARAM（growth 是通用维度键，非 dep 专属；clip PartitionGrowth 在
/// TableCheck 上亦可挂 result 侧产出校验）。
test "check parse: growth accepted in non-dep modes" {
  let spec = @core.parse_check_spec("resgate growth=ds", 1)
  assert_eq(spec.mode, "result")
  match @core.opt_get(spec.opts, "growth") {
    Some(v) => assert_eq(v, "ds")
    None => abort("growth 未进 result opts")
  }
}
