var $reinterpret_view = new DataView(new ArrayBuffer(8));
function $i64_reinterpret_f64(a) {
  $reinterpret_view.setBigUint64(0, BigInt.asUintN(64, a), false);
  return $reinterpret_view.getFloat64(0, false);
}
function _M0TPC16string10StringView(param0, param1, param2) {
  this.str = param0;
  this.start = param1;
  this.end = param2;
}
function $oob() {
  throw new Error("Index out of bounds");
}
class $PanicError extends Error {}
function $panic(message) {
  throw new $PanicError(message);
}
function _M0TPB13StringBuilder(param0) {
  this.val = param0;
}
var _M0FPB12random__seed = () => {
  const cryptoObj = globalThis.crypto;
  if (cryptoObj != null && typeof cryptoObj.getRandomValues === "function") {
    try {
      const array = new Uint32Array(1);
      cryptoObj.getRandomValues(array);
      return array[0] | 0; // Convert to signed 32
    } catch (_) {
      // The host refuses Web Crypto here, e.g. Workers at module load
    }
  }
  return Math.floor(Math.random() * 0x100000000) | 0; // Fallback to Math.random
};
var _M0FPB19int__to__string__js = (x, radix) => {
  return x.toString(radix);
};
function _M0TPB4IterGUsRPC14json4JsonEE(param0, param1) {
  this.f = param0;
  this.size_hint = param1;
}
function _M0TPB4IterGcE(param0, param1) {
  this.f = param0;
  this.size_hint = param1;
}
function _M0TPB8MutLocalGiE(param0) {
  this.val = param0;
}
function $make_array_len_and_init(a, b) {
  const arr = new Array(a);
  arr.fill(b);
  return arr;
}
var _M0FPB13js__index__of = (s, start, end, p) => {
  if (end - start < p.length) return -1;
  if (end === s.length) return s.indexOf(p, start);
  const i = s.substring(start, end).indexOf(p);
  return i < 0 ? i : start + i;
};
var _M0FPB13js__substring = (s, start, end) => start === 0 && end === s.length ? s : s.substring(start, end);
var _M0FPB22js__code__unit__string = (c) => String.fromCharCode(c);
function _M0TPB5ArrayGcE(param0, param1) {
  this.buf = param0;
  this.len = param1;
}
function _M0TPB4IterGRPC16string10StringViewE(param0, param1) {
  this.f = param0;
  this.size_hint = param1;
}
function _M0TPB8MutLocalGORPC16string10StringViewE(param0) {
  this.val = param0;
}
function _M0TPB3MapGssE(param0, param1, param2, param3, param4, param5, param6) {
  this.entries = param0;
  this.size = param1;
  this.capacity = param2;
  this.capacity_mask = param3;
  this.grow_at = param4;
  this.head = param5;
  this.tail = param6;
}
function _M0TPB5EntryGsRPC14json4JsonE(param0, param1, param2, param3, param4, param5) {
  this.prev = param0;
  this.next = param1;
  this.psl = param2;
  this.hash = param3;
  this.key = param4;
  this.value = param5;
}
function _M0TPB5EntryGssE(param0, param1, param2, param3, param4, param5) {
  this.prev = param0;
  this.next = param1;
  this.psl = param2;
  this.hash = param3;
  this.key = param4;
  this.value = param5;
}
function _M0TPB8MutLocalGORPB5EntryGsRPC14json4JsonEE(param0) {
  this.val = param0;
}
function _M0TPB9ArrayViewGcE(param0, param1, param2) {
  this.buf = param0;
  this.start = param1;
  this.end = param2;
}
function _M0TPB9ArrayViewGsE(param0, param1, param2) {
  this.buf = param0;
  this.start = param1;
  this.end = param2;
}
function _M0DTPC14json4Json4Null() {}
_M0DTPC14json4Json4Null.prototype.$tag = 0;
function _M0DTPC14json4Json4True() {}
_M0DTPC14json4Json4True.prototype.$tag = 1;
var _M0DTPC14json4Json4True__ = new _M0DTPC14json4Json4True();
function _M0DTPC14json4Json5False() {}
_M0DTPC14json4Json5False.prototype.$tag = 2;
var _M0DTPC14json4Json5False__ = new _M0DTPC14json4Json5False();
function _M0DTPC14json4Json6Number(param0, param1) {
  this._0 = param0;
  this._1 = param1;
}
_M0DTPC14json4Json6Number.prototype.$tag = 3;
function _M0DTPC14json4Json6String(param0) {
  this._0 = param0;
}
_M0DTPC14json4Json6String.prototype.$tag = 4;
function _M0DTPC14json4Json5Array(param0) {
  this._0 = param0;
}
_M0DTPC14json4Json5Array.prototype.$tag = 5;
function _M0DTPC14json4Json6Object(param0) {
  this._0 = param0;
}
_M0DTPC14json4Json6Object.prototype.$tag = 6;
function _M0TPB5ArrayGsE(param0, param1) {
  this.buf = param0;
  this.len = param1;
}
function _M0TPB5ArrayGRPC14json10WriteFrameE(param0, param1) {
  this.buf = param0;
  this.len = param1;
}
function _M0DTPC14json10WriteFrame5Array(param0, param1) {
  this._0 = param0;
  this._1 = param1;
}
_M0DTPC14json10WriteFrame5Array.prototype.$tag = 0;
function _M0DTPC14json10WriteFrame6Object(param0, param1) {
  this._0 = param0;
  this._1 = param1;
}
_M0DTPC14json10WriteFrame6Object.prototype.$tag = 1;
function _M0TP311vicTop_2dcw10vsql_2dmbt4core9VsqlError(param0, param1, param2) {
  this.code = param0;
  this.line = param1;
  this.message = param2;
}
function _M0DTPB6ResultGRP311vicTop_2dcw10vsql_2dmbt4core15TransformParsedRP311vicTop_2dcw10vsql_2dmbt4core9VsqlErrorE3Err(param0) {
  this._0 = param0;
}
_M0DTPB6ResultGRP311vicTop_2dcw10vsql_2dmbt4core15TransformParsedRP311vicTop_2dcw10vsql_2dmbt4core9VsqlErrorE3Err.prototype.$tag = 0;
function _M0DTPB6ResultGRP311vicTop_2dcw10vsql_2dmbt4core15TransformParsedRP311vicTop_2dcw10vsql_2dmbt4core9VsqlErrorE2Ok(param0) {
  this._0 = param0;
}
_M0DTPB6ResultGRP311vicTop_2dcw10vsql_2dmbt4core15TransformParsedRP311vicTop_2dcw10vsql_2dmbt4core9VsqlErrorE2Ok.prototype.$tag = 1;
function _M0TP311vicTop_2dcw10vsql_2dmbt4core15TransformParsed(param0, param1, param2, param3, param4, param5) {
  this.form = param0;
  this.mod_path = param1;
  this.func = param2;
  this.col = param3;
  this.dtype = param4;
  this.as_name = param5;
}
function _M0TPB8MutLocalGsE(param0) {
  this.val = param0;
}
function _M0TPB8MutLocalGbE(param0) {
  this.val = param0;
}
function _M0DTPB6ResultGsRP311vicTop_2dcw10vsql_2dmbt4core12StrFuncErrorE3Err(param0) {
  this._0 = param0;
}
_M0DTPB6ResultGsRP311vicTop_2dcw10vsql_2dmbt4core12StrFuncErrorE3Err.prototype.$tag = 0;
function _M0DTPB6ResultGsRP311vicTop_2dcw10vsql_2dmbt4core12StrFuncErrorE2Ok(param0) {
  this._0 = param0;
}
_M0DTPB6ResultGsRP311vicTop_2dcw10vsql_2dmbt4core12StrFuncErrorE2Ok.prototype.$tag = 1;
function _M0DTP311vicTop_2dcw10vsql_2dmbt4core12StrFuncError11UnknownFunc(param0) {
  this._0 = param0;
}
_M0DTP311vicTop_2dcw10vsql_2dmbt4core12StrFuncError11UnknownFunc.prototype.$tag = 0;
function _M0DTP311vicTop_2dcw10vsql_2dmbt4core12StrFuncError8ArgCount(param0, param1) {
  this._0 = param0;
  this._1 = param1;
}
_M0DTP311vicTop_2dcw10vsql_2dmbt4core12StrFuncError8ArgCount.prototype.$tag = 1;
function _M0DTP311vicTop_2dcw10vsql_2dmbt4core12StrFuncError6BadArg(param0, param1) {
  this._0 = param0;
  this._1 = param1;
}
_M0DTP311vicTop_2dcw10vsql_2dmbt4core12StrFuncError6BadArg.prototype.$tag = 2;
function _M0TP311vicTop_2dcw10vsql_2dmbt4core12SqlScanState(param0, param1, param2, param3, param4, param5) {
  this.depth = param0;
  this.squote = param1;
  this.dquote = param2;
  this.backtick = param3;
  this.block = param4;
  this.dollar_tag = param5;
}
function _M0TPB8MutLocalGRP311vicTop_2dcw10vsql_2dmbt4core12SqlScanStateE(param0) {
  this.val = param0;
}
function _M0DTPB6ResultGRP311vicTop_2dcw10vsql_2dmbt4core10SinkParsedRP311vicTop_2dcw10vsql_2dmbt4core9VsqlErrorE3Err(param0) {
  this._0 = param0;
}
_M0DTPB6ResultGRP311vicTop_2dcw10vsql_2dmbt4core10SinkParsedRP311vicTop_2dcw10vsql_2dmbt4core9VsqlErrorE3Err.prototype.$tag = 0;
function _M0DTPB6ResultGRP311vicTop_2dcw10vsql_2dmbt4core10SinkParsedRP311vicTop_2dcw10vsql_2dmbt4core9VsqlErrorE2Ok(param0) {
  this._0 = param0;
}
_M0DTPB6ResultGRP311vicTop_2dcw10vsql_2dmbt4core10SinkParsedRP311vicTop_2dcw10vsql_2dmbt4core9VsqlErrorE2Ok.prototype.$tag = 1;
function _M0TPB9ArrayViewGUssEE(param0, param1, param2) {
  this.buf = param0;
  this.start = param1;
  this.end = param2;
}
function _M0TP311vicTop_2dcw10vsql_2dmbt4core10SinkParsed(param0, param1, param2, param3, param4, param5) {
  this.endpoint = param0;
  this.target = param1;
  this.mode = param2;
  this.algo = param3;
  this.name = param4;
  this.extras = param5;
}
function _M0DTPB6ResultGUsssssERP311vicTop_2dcw10vsql_2dmbt4core9VsqlErrorE3Err(param0) {
  this._0 = param0;
}
_M0DTPB6ResultGUsssssERP311vicTop_2dcw10vsql_2dmbt4core9VsqlErrorE3Err.prototype.$tag = 0;
function _M0DTPB6ResultGUsssssERP311vicTop_2dcw10vsql_2dmbt4core9VsqlErrorE2Ok(param0) {
  this._0 = param0;
}
_M0DTPB6ResultGUsssssERP311vicTop_2dcw10vsql_2dmbt4core9VsqlErrorE2Ok.prototype.$tag = 1;
function _M0TP311vicTop_2dcw10vsql_2dmbt4core6VarDef(param0, param1, param2, param3, param4, param5) {
  this.name = param0;
  this.value = param1;
  this.line = param2;
  this.kind = param3;
  this.dialect = param4;
  this.run_form = param5;
}
function _M0DTPB6ResultGuRP311vicTop_2dcw10vsql_2dmbt4core9VsqlErrorE3Err(param0) {
  this._0 = param0;
}
_M0DTPB6ResultGuRP311vicTop_2dcw10vsql_2dmbt4core9VsqlErrorE3Err.prototype.$tag = 0;
function _M0DTPB6ResultGuRP311vicTop_2dcw10vsql_2dmbt4core9VsqlErrorE2Ok(param0) {
  this._0 = param0;
}
_M0DTPB6ResultGuRP311vicTop_2dcw10vsql_2dmbt4core9VsqlErrorE2Ok.prototype.$tag = 1;
function _M0DTP311vicTop_2dcw10vsql_2dmbt4core7Segment3Var(param0, param1, param2, param3) {
  this._0 = param0;
  this._1 = param1;
  this._2 = param2;
  this._3 = param3;
}
_M0DTP311vicTop_2dcw10vsql_2dmbt4core7Segment3Var.prototype.$tag = 0;
function _M0DTP311vicTop_2dcw10vsql_2dmbt4core7Segment5Check(param0, param1, param2) {
  this._0 = param0;
  this._1 = param1;
  this._2 = param2;
}
_M0DTP311vicTop_2dcw10vsql_2dmbt4core7Segment5Check.prototype.$tag = 1;
function _M0DTP311vicTop_2dcw10vsql_2dmbt4core7Segment3Sql(param0, param1, param2) {
  this._0 = param0;
  this._1 = param1;
  this._2 = param2;
}
_M0DTP311vicTop_2dcw10vsql_2dmbt4core7Segment3Sql.prototype.$tag = 2;
function _M0DTP311vicTop_2dcw10vsql_2dmbt4core7Segment7Include(param0, param1, param2) {
  this._0 = param0;
  this._1 = param1;
  this._2 = param2;
}
_M0DTP311vicTop_2dcw10vsql_2dmbt4core7Segment7Include.prototype.$tag = 3;
function _M0DTP311vicTop_2dcw10vsql_2dmbt4core7Segment4Save(param0, param1, param2) {
  this._0 = param0;
  this._1 = param1;
  this._2 = param2;
}
_M0DTP311vicTop_2dcw10vsql_2dmbt4core7Segment4Save.prototype.$tag = 4;
function _M0DTP311vicTop_2dcw10vsql_2dmbt4core7Segment9LoopStart(param0, param1, param2, param3, param4) {
  this._0 = param0;
  this._1 = param1;
  this._2 = param2;
  this._3 = param3;
  this._4 = param4;
}
_M0DTP311vicTop_2dcw10vsql_2dmbt4core7Segment9LoopStart.prototype.$tag = 5;
function _M0DTP311vicTop_2dcw10vsql_2dmbt4core7Segment7LoopEnd(param0, param1) {
  this._0 = param0;
  this._1 = param1;
}
_M0DTP311vicTop_2dcw10vsql_2dmbt4core7Segment7LoopEnd.prototype.$tag = 6;
function _M0DTP311vicTop_2dcw10vsql_2dmbt4core7Segment3Raw(param0, param1) {
  this._0 = param0;
  this._1 = param1;
}
_M0DTP311vicTop_2dcw10vsql_2dmbt4core7Segment3Raw.prototype.$tag = 7;
function _M0DTP311vicTop_2dcw10vsql_2dmbt4core7Segment5After(param0, param1, param2) {
  this._0 = param0;
  this._1 = param1;
  this._2 = param2;
}
_M0DTP311vicTop_2dcw10vsql_2dmbt4core7Segment5After.prototype.$tag = 8;
function _M0DTP311vicTop_2dcw10vsql_2dmbt4core7Segment10BlockStart(param0, param1, param2) {
  this._0 = param0;
  this._1 = param1;
  this._2 = param2;
}
_M0DTP311vicTop_2dcw10vsql_2dmbt4core7Segment10BlockStart.prototype.$tag = 9;
function _M0DTP311vicTop_2dcw10vsql_2dmbt4core7Segment8BlockEnd(param0, param1) {
  this._0 = param0;
  this._1 = param1;
}
_M0DTP311vicTop_2dcw10vsql_2dmbt4core7Segment8BlockEnd.prototype.$tag = 10;
function _M0DTP311vicTop_2dcw10vsql_2dmbt4core7Segment9Transform(param0, param1, param2) {
  this._0 = param0;
  this._1 = param1;
  this._2 = param2;
}
_M0DTP311vicTop_2dcw10vsql_2dmbt4core7Segment9Transform.prototype.$tag = 11;
function _M0DTP311vicTop_2dcw10vsql_2dmbt4core7Segment4Sink(param0, param1, param2) {
  this._0 = param0;
  this._1 = param1;
  this._2 = param2;
}
_M0DTP311vicTop_2dcw10vsql_2dmbt4core7Segment4Sink.prototype.$tag = 12;
function _M0DTP311vicTop_2dcw10vsql_2dmbt4core7Segment7Dialect(param0, param1, param2) {
  this._0 = param0;
  this._1 = param1;
  this._2 = param2;
}
_M0DTP311vicTop_2dcw10vsql_2dmbt4core7Segment7Dialect.prototype.$tag = 13;
function _M0DTP311vicTop_2dcw10vsql_2dmbt4core7Segment6Render(param0, param1, param2) {
  this._0 = param0;
  this._1 = param1;
  this._2 = param2;
}
_M0DTP311vicTop_2dcw10vsql_2dmbt4core7Segment6Render.prototype.$tag = 14;
function _M0TP311vicTop_2dcw10vsql_2dmbt4core6DocSeg(param0, param1, param2, param3, param4, param5, param6, param7, param8, param9, param10) {
  this.idx = param0;
  this.kind = param1;
  this.name = param2;
  this.line = param3;
  this.end_line = param4;
  this.stmts = param5;
  this.afters = param6;
  this.transforms = param7;
  this.sinks = param8;
  this.dialect = param9;
  this.render_decl = param10;
}
function _M0TPB5ArrayGRP311vicTop_2dcw10vsql_2dmbt4core6DocSegE(param0, param1) {
  this.buf = param0;
  this.len = param1;
}
function _M0TPB8MutLocalGRPB5ArrayGRP311vicTop_2dcw10vsql_2dmbt4core8AfterDepEE(param0) {
  this.val = param0;
}
function _M0TPB5ArrayGRP311vicTop_2dcw10vsql_2dmbt4core8AfterDepE(param0, param1) {
  this.buf = param0;
  this.len = param1;
}
function _M0TPB8MutLocalGRPB5ArrayGsEE(param0) {
  this.val = param0;
}
function _M0TPB8MutLocalGlE(param0) {
  this.val = param0;
}
function _M0DTPB6ResultGbRP311vicTop_2dcw10vsql_2dmbt4core9VsqlErrorE3Err(param0) {
  this._0 = param0;
}
_M0DTPB6ResultGbRP311vicTop_2dcw10vsql_2dmbt4core9VsqlErrorE3Err.prototype.$tag = 0;
function _M0DTPB6ResultGbRP311vicTop_2dcw10vsql_2dmbt4core9VsqlErrorE2Ok(param0) {
  this._0 = param0;
}
_M0DTPB6ResultGbRP311vicTop_2dcw10vsql_2dmbt4core9VsqlErrorE2Ok.prototype.$tag = 1;
function _M0TPB8MutLocalGRPB13StringBuilderE(param0) {
  this.val = param0;
}
function _M0TP311vicTop_2dcw10vsql_2dmbt4core8AfterDep(param0, param1, param2, param3) {
  this.file = param0;
  this.segs = param1;
  this.line = param2;
  this.raw = param3;
}
function _M0DTPB6ResultGRPB5ArrayGRP311vicTop_2dcw10vsql_2dmbt4core8AfterDepERP311vicTop_2dcw10vsql_2dmbt4core9VsqlErrorE3Err(param0) {
  this._0 = param0;
}
_M0DTPB6ResultGRPB5ArrayGRP311vicTop_2dcw10vsql_2dmbt4core8AfterDepERP311vicTop_2dcw10vsql_2dmbt4core9VsqlErrorE3Err.prototype.$tag = 0;
function _M0DTPB6ResultGRPB5ArrayGRP311vicTop_2dcw10vsql_2dmbt4core8AfterDepERP311vicTop_2dcw10vsql_2dmbt4core9VsqlErrorE2Ok(param0) {
  this._0 = param0;
}
_M0DTPB6ResultGRPB5ArrayGRP311vicTop_2dcw10vsql_2dmbt4core8AfterDepERP311vicTop_2dcw10vsql_2dmbt4core9VsqlErrorE2Ok.prototype.$tag = 1;
function _M0TP311vicTop_2dcw10vsql_2dmbt4core9CheckSpec(param0, param1, param2, param3, param4) {
  this.spec = param0;
  this.line = param1;
  this.mode = param2;
  this.opts = param3;
  this.codes = param4;
}
function _M0TPB5ArrayGUssEE(param0, param1) {
  this.buf = param0;
  this.len = param1;
}
function _M0DTPB6ResultGsRP311vicTop_2dcw10vsql_2dmbt4core9VsqlErrorE3Err(param0) {
  this._0 = param0;
}
_M0DTPB6ResultGsRP311vicTop_2dcw10vsql_2dmbt4core9VsqlErrorE3Err.prototype.$tag = 0;
function _M0DTPB6ResultGsRP311vicTop_2dcw10vsql_2dmbt4core9VsqlErrorE2Ok(param0) {
  this._0 = param0;
}
_M0DTPB6ResultGsRP311vicTop_2dcw10vsql_2dmbt4core9VsqlErrorE2Ok.prototype.$tag = 1;
function _M0TP311vicTop_2dcw10vsql_2dmbt4core8Document(param0, param1, param2, param3, param4, param5, param6, param7, param8, param9, param10, param11, param12, param13) {
  this.segments = param0;
  this.vars = param1;
  this.checks = param2;
  this.includes = param3;
  this.saves = param4;
  this.loops = param5;
  this.ends_with_newline = param6;
  this.afters = param7;
  this.doc_segs = param8;
  this.var_line_deprecated = param9;
  this.transforms = param10;
  this.sinks = param11;
  this.dialects = param12;
  this.render_decls = param13;
}
function _M0TP311vicTop_2dcw10vsql_2dmbt4core8LoopSpec(param0, param1, param2, param3, param4, param5, param6, param7, param8) {
  this.name = param0;
  this.start = param1;
  this.end = param2;
  this.line = param3;
  this.end_line = param4;
  this.parallel_work_id = param5;
  this.mode = param6;
  this.loop_var = param7;
  this.sep = param8;
}
function _M0TP311vicTop_2dcw10vsql_2dmbt4core8SaveSpec(param0, param1, param2, param3) {
  this.path = param0;
  this.line = param1;
  this.mode = param2;
  this.kind = param3;
}
function _M0TP311vicTop_2dcw10vsql_2dmbt4core8SinkSpec(param0, param1) {
  this.spec = param0;
  this.line = param1;
}
function _M0TP311vicTop_2dcw10vsql_2dmbt4core10SqlInclude(param0, param1) {
  this.path = param0;
  this.line = param1;
}
function _M0TP311vicTop_2dcw10vsql_2dmbt4core13TransformSpec(param0, param1) {
  this.spec = param0;
  this.line = param1;
}
function _M0TPB5ArrayGRP311vicTop_2dcw10vsql_2dmbt4core7SegmentE(param0, param1) {
  this.buf = param0;
  this.len = param1;
}
function _M0TPB5ArrayGUsRP311vicTop_2dcw10vsql_2dmbt4core6VarDefEE(param0, param1) {
  this.buf = param0;
  this.len = param1;
}
function _M0TPB5ArrayGRP311vicTop_2dcw10vsql_2dmbt4core9CheckSpecE(param0, param1) {
  this.buf = param0;
  this.len = param1;
}
function _M0TPB5ArrayGRP311vicTop_2dcw10vsql_2dmbt4core10SqlIncludeE(param0, param1) {
  this.buf = param0;
  this.len = param1;
}
function _M0TPB5ArrayGRP311vicTop_2dcw10vsql_2dmbt4core8SaveSpecE(param0, param1) {
  this.buf = param0;
  this.len = param1;
}
function _M0TPB5ArrayGRP311vicTop_2dcw10vsql_2dmbt4core8LoopSpecE(param0, param1) {
  this.buf = param0;
  this.len = param1;
}
function _M0TPB5ArrayGRP311vicTop_2dcw10vsql_2dmbt4core13TransformSpecE(param0, param1) {
  this.buf = param0;
  this.len = param1;
}
function _M0TPB5ArrayGRP311vicTop_2dcw10vsql_2dmbt4core8SinkSpecE(param0, param1) {
  this.buf = param0;
  this.len = param1;
}
function _M0TPB5ArrayGiE(param0, param1) {
  this.buf = param0;
  this.len = param1;
}
function _M0DTPB6ResultGRP311vicTop_2dcw10vsql_2dmbt4core8DocumentRP311vicTop_2dcw10vsql_2dmbt4core9VsqlErrorE3Err(param0) {
  this._0 = param0;
}
_M0DTPB6ResultGRP311vicTop_2dcw10vsql_2dmbt4core8DocumentRP311vicTop_2dcw10vsql_2dmbt4core9VsqlErrorE3Err.prototype.$tag = 0;
function _M0DTPB6ResultGRP311vicTop_2dcw10vsql_2dmbt4core8DocumentRP311vicTop_2dcw10vsql_2dmbt4core9VsqlErrorE2Ok(param0) {
  this._0 = param0;
}
_M0DTPB6ResultGRP311vicTop_2dcw10vsql_2dmbt4core8DocumentRP311vicTop_2dcw10vsql_2dmbt4core9VsqlErrorE2Ok.prototype.$tag = 1;
function _M0DTPB6ResultGRP311vicTop_2dcw10vsql_2dmbt4core8DateSpecRP311vicTop_2dcw10vsql_2dmbt4core13DateExprErrorE3Err(param0) {
  this._0 = param0;
}
_M0DTPB6ResultGRP311vicTop_2dcw10vsql_2dmbt4core8DateSpecRP311vicTop_2dcw10vsql_2dmbt4core13DateExprErrorE3Err.prototype.$tag = 0;
function _M0DTPB6ResultGRP311vicTop_2dcw10vsql_2dmbt4core8DateSpecRP311vicTop_2dcw10vsql_2dmbt4core13DateExprErrorE2Ok(param0) {
  this._0 = param0;
}
_M0DTPB6ResultGRP311vicTop_2dcw10vsql_2dmbt4core8DateSpecRP311vicTop_2dcw10vsql_2dmbt4core13DateExprErrorE2Ok.prototype.$tag = 1;
function _M0TPB5ArrayGURP311vicTop_2dcw10vsql_2dmbt4core8DateKindsEE(param0, param1) {
  this.buf = param0;
  this.len = param1;
}
function _M0TP311vicTop_2dcw10vsql_2dmbt4core8DateSpec(param0, param1, param2, param3, param4, param5) {
  this.kind = param0;
  this.std = param1;
  this.off = param2;
  this.wd = param3;
  this.begin_end = param4;
  this.list_dir = param5;
}
function _M0DTPB6ResultGUiiERP311vicTop_2dcw10vsql_2dmbt4core13DateExprErrorE3Err(param0) {
  this._0 = param0;
}
_M0DTPB6ResultGUiiERP311vicTop_2dcw10vsql_2dmbt4core13DateExprErrorE3Err.prototype.$tag = 0;
function _M0DTPB6ResultGUiiERP311vicTop_2dcw10vsql_2dmbt4core13DateExprErrorE2Ok(param0) {
  this._0 = param0;
}
_M0DTPB6ResultGUiiERP311vicTop_2dcw10vsql_2dmbt4core13DateExprErrorE2Ok.prototype.$tag = 1;
function _M0DTPB6ResultGsRP311vicTop_2dcw10vsql_2dmbt4core13DateExprErrorE3Err(param0) {
  this._0 = param0;
}
_M0DTPB6ResultGsRP311vicTop_2dcw10vsql_2dmbt4core13DateExprErrorE3Err.prototype.$tag = 0;
function _M0DTPB6ResultGsRP311vicTop_2dcw10vsql_2dmbt4core13DateExprErrorE2Ok(param0) {
  this._0 = param0;
}
_M0DTPB6ResultGsRP311vicTop_2dcw10vsql_2dmbt4core13DateExprErrorE2Ok.prototype.$tag = 1;
function _M0DTPB6ResultGUiiiERP311vicTop_2dcw10vsql_2dmbt4core13DateExprErrorE3Err(param0) {
  this._0 = param0;
}
_M0DTPB6ResultGUiiiERP311vicTop_2dcw10vsql_2dmbt4core13DateExprErrorE3Err.prototype.$tag = 0;
function _M0DTPB6ResultGUiiiERP311vicTop_2dcw10vsql_2dmbt4core13DateExprErrorE2Ok(param0) {
  this._0 = param0;
}
_M0DTPB6ResultGUiiiERP311vicTop_2dcw10vsql_2dmbt4core13DateExprErrorE2Ok.prototype.$tag = 1;
function _M0TPB8MutLocalGRPC16string10StringViewE(param0) {
  this.val = param0;
}
function _M0TP311vicTop_2dcw10vsql_2dmbt4core13PartitionSpec(param0, param1) {
  this.column = param0;
  this.value = param1;
}
function _M0TP311vicTop_2dcw10vsql_2dmbt4core8TableDep(param0, param1, param2) {
  this.kind = param0;
  this.table = param1;
  this.line = param2;
}
function _M0TP311vicTop_2dcw10vsql_2dmbt4core9CheckPlan(param0, param1, param2, param3, param4, param5, param6, param7) {
  this.rule = param0;
  this.target = param1;
  this.op = param2;
  this.expected = param3;
  this.spec = param4;
  this.line = param5;
  this.mode = param6;
  this.opts = param7;
}
function _M0TP311vicTop_2dcw10vsql_2dmbt4core4Stmt(param0, param1, param2, param3, param4) {
  this.text = param0;
  this.line = param1;
  this.deps = param2;
  this.partitions = param3;
  this.full_table_scan = param4;
}
function _M0TP311vicTop_2dcw10vsql_2dmbt4core11SegmentPlan(param0, param1, param2, param3) {
  this.key = param0;
  this.transforms = param1;
  this.sinks = param2;
  this.dialect = param3;
}
function _M0TP311vicTop_2dcw10vsql_2dmbt4core4Plan(param0, param1, param2, param3, param4, param5, param6, param7) {
  this.version = param0;
  this.template = param1;
  this.vars = param2;
  this.loops = param3;
  this.checks = param4;
  this.statements = param5;
  this.saves = param6;
  this.segments = param7;
}
function _M0TP311vicTop_2dcw10vsql_2dmbt7analyze7SqlLine(param0, param1) {
  this.line = param0;
  this.text = param1;
}
function _M0TPB5ArrayGRP311vicTop_2dcw10vsql_2dmbt7analyze7SqlLineE(param0, param1) {
  this.buf = param0;
  this.len = param1;
}
function _M0TP311vicTop_2dcw10vsql_2dmbt7analyze9StmtBlock(param0, param1, param2) {
  this.start_line = param0;
  this.end_line = param1;
  this.text = param2;
}
function _M0TPB5ArrayGRP311vicTop_2dcw10vsql_2dmbt7analyze9StmtBlockE(param0, param1) {
  this.buf = param0;
  this.len = param1;
}
function _M0TP311vicTop_2dcw10vsql_2dmbt7analyze7DepEdge(param0, param1, param2, param3) {
  this.stmt = param0;
  this.table = param1;
  this.kind = param2;
  this.line = param3;
}
function _M0TPB8MutLocalGkE(param0) {
  this.val = param0;
}
function _M0TPB5ArrayGUiiEE(param0, param1) {
  this.buf = param0;
  this.len = param1;
}
function _M0TPB5ArrayGbE(param0, param1) {
  this.buf = param0;
  this.len = param1;
}
function _M0TPB8MutLocalGRPB5ArrayGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepEdgeEE(param0) {
  this.val = param0;
}
function _M0TPB5ArrayGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepEdgeE(param0, param1) {
  this.buf = param0;
  this.len = param1;
}
function _M0TPB5ArrayGUsibEE(param0, param1) {
  this.buf = param0;
  this.len = param1;
}
function _M0TPB5ArrayGRP311vicTop_2dcw10vsql_2dmbt4core13PartitionSpecE(param0, param1) {
  this.buf = param0;
  this.len = param1;
}
function _M0TP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmt(param0, param1, param2, param3, param4, param5, param6) {
  this.start_line = param0;
  this.end_line = param1;
  this.reads = param2;
  this.writes = param3;
  this.partitions = param4;
  this.full_table_scan = param5;
  this.dynamic_reads = param6;
}
function _M0TP311vicTop_2dcw10vsql_2dmbt7analyze10DepsReport(param0, param1, param2) {
  this.statements = param0;
  this.nodes = param1;
  this.edges = param2;
}
function _M0TPB5ArrayGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(param0, param1) {
  this.buf = param0;
  this.len = param1;
}
function _M0TP311vicTop_2dcw10vsql_2dmbt7analyze11LintFinding(param0, param1, param2, param3) {
  this.code = param0;
  this.level = param1;
  this.line = param2;
  this.message = param3;
}
function _M0TPB5ArrayGRP311vicTop_2dcw10vsql_2dmbt7analyze11LintFindingE(param0, param1) {
  this.buf = param0;
  this.len = param1;
}
function _M0TPB5ArrayGRPB5ArrayGsEE(param0, param1) {
  this.buf = param0;
  this.len = param1;
}
function _M0TPB5ArrayGUsiEE(param0, param1) {
  this.buf = param0;
  this.len = param1;
}
function _M0TP311vicTop_2dcw10vsql_2dmbt7analyze10LintReport(param0, param1, param2) {
  this.findings = param0;
  this.errors = param1;
  this.warnings = param2;
}
function _M0DTPB6ResultGssE3Err(param0) {
  this._0 = param0;
}
_M0DTPB6ResultGssE3Err.prototype.$tag = 0;
function _M0DTPB6ResultGssE2Ok(param0) {
  this._0 = param0;
}
_M0DTPB6ResultGssE2Ok.prototype.$tag = 1;
function _M0TPB5ArrayGRP311vicTop_2dcw10vsql_2dmbt4core8TableDepE(param0, param1) {
  this.buf = param0;
  this.len = param1;
}
function _M0TPB5ArrayGRP311vicTop_2dcw10vsql_2dmbt4core9CheckPlanE(param0, param1) {
  this.buf = param0;
  this.len = param1;
}
function _M0TPB5ArrayGRP311vicTop_2dcw10vsql_2dmbt4core6VarDefE(param0, param1) {
  this.buf = param0;
  this.len = param1;
}
function _M0TPB5ArrayGRP311vicTop_2dcw10vsql_2dmbt4core4StmtE(param0, param1) {
  this.buf = param0;
  this.len = param1;
}
function _M0TPB5ArrayGRP311vicTop_2dcw10vsql_2dmbt4core11SegmentPlanE(param0, param1) {
  this.buf = param0;
  this.len = param1;
}
function _M0TPB9ArrayViewGUsRPC14json4JsonEE(param0, param1, param2) {
  this.buf = param0;
  this.start = param1;
  this.end = param2;
}
function _M0TPB5ArrayGUsRPC14json4JsonEE(param0, param1) {
  this.buf = param0;
  this.len = param1;
}
function _M0TPB5ArrayGRPC14json4JsonE(param0, param1) {
  this.buf = param0;
  this.len = param1;
}
function _M0TPB8MutLocalGRPB5ArrayGUssEEE(param0) {
  this.val = param0;
}
var _M0FP411vicTop_2dcw10vsql_2dmbt8adapters10playground7publish = (name, f) => { globalThis[name] = f };
function _M0DTPC16option6OptionGOsE4None() {}
_M0DTPC16option6OptionGOsE4None.prototype.$tag = 0;
var _M0DTPC16option6OptionGOsE4None__ = new _M0DTPC16option6OptionGOsE4None();
function _M0DTPC16option6OptionGOsE4Some(param0) {
  this._0 = param0;
}
_M0DTPC16option6OptionGOsE4Some.prototype.$tag = 1;
var _M0FP0104vicTop_2dcw_2fvsql_2dmbt_2fdialect_2fSparkDialect_24as_24_40vicTop_2dcw_2fvsql_2dmbt_2fdialect_2eDialect = { method_0: _M0IP311vicTop_2dcw10vsql_2dmbt7dialect12SparkDialectP311vicTop_2dcw10vsql_2dmbt7dialect7Dialect4name, method_1: _M0IP311vicTop_2dcw10vsql_2dmbt7dialect12SparkDialectP311vicTop_2dcw10vsql_2dmbt7dialect7Dialect13escape__ident, method_2: _M0IP311vicTop_2dcw10vsql_2dmbt7dialect12SparkDialectP311vicTop_2dcw10vsql_2dmbt7dialect7Dialect20transform__statement };
var _M0FP092moonbitlang_2fcore_2fbuiltin_2fStringBuilder_24as_24_40moonbitlang_2fcore_2fbuiltin_2eLogger = { method_0: _M0IPB13StringBuilderPB6Logger13write__string, method_1: _M0IP016_24default__implPB6Logger16write__substringGRPB13StringBuilderE, method_2: _M0IPB13StringBuilderPB6Logger11write__view, method_3: _M0IPB13StringBuilderPB6Logger11write__char, method_4: _M0IP016_24default__implPB6Logger28write__string__interpolationGRPB13StringBuilderE, method_5: _M0IP016_24default__implPB6Logger5writeGRPB13StringBuilderE };
var _M0FP0107vicTop_2dcw_2fvsql_2dmbt_2fdialect_2fPostgresDialect_24as_24_40vicTop_2dcw_2fvsql_2dmbt_2fdialect_2eDialect = { method_0: _M0IP311vicTop_2dcw10vsql_2dmbt7dialect15PostgresDialectP311vicTop_2dcw10vsql_2dmbt7dialect7Dialect4name, method_1: _M0IP311vicTop_2dcw10vsql_2dmbt7dialect15PostgresDialectP311vicTop_2dcw10vsql_2dmbt7dialect7Dialect13escape__ident, method_2: _M0IP311vicTop_2dcw10vsql_2dmbt7dialect15PostgresDialectP311vicTop_2dcw10vsql_2dmbt7dialect7Dialect20transform__statement };
var _M0FPB18double__max__value = $i64_reinterpret_f64(9218868437227405311n);
var _M0FPB18double__min__value = $i64_reinterpret_f64(18442240474082181119n);
var _M0MPB4Iter4nextN6constrS1062GUsRPC14json4JsonEE = 0;
var _M0MPB4Iter4nextN6constrS1063GUsRPC14json4JsonEE = 0;
var _M0MPB4Iter4nextN6constrS1078GcE = 0;
var _M0MPB4Iter4nextN6constrS1079GcE = 0;
var _M0MPB4Iter4IterN6constrS1093GUsRPC14json4JsonEE = 0;
var _M0MPB4Iter4IterN6constrS1105GcE = 0;
var _M0MPC16string10StringView4findN6constrS1277 = 0;
var _M0MPC16string6String4trimN6recordS1947 = new _M0TPC16string10StringView("\t\n\r ", 0, 4);
var _M0MPC16string10StringView11trim__startN6recordS1940 = new _M0TPC16string10StringView("\t\n\r ", 0, 4);
var _M0MPC16string10StringView4trimN6recordS1925 = new _M0TPC16string10StringView("\t\n\r ", 0, 4);
var _M0FPB4seed = _M0FPB12random__seed();
function _M0MPC15array5Array6bufferGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(self) {
  return self.buf;
}
function _M0MPC15array5Array6bufferGcE(self) {
  return self.buf;
}
function _M0MPC15array5Array6bufferGiE(self) {
  return self.buf;
}
function _M0MPC15array5Array6bufferGbE(self) {
  return self.buf;
}
function _M0MPC16string10StringView12unsafe__view(self, start, end) {
  return new _M0TPC16string10StringView(self.str, self.start + start | 0, self.start + end | 0);
}
function _M0FPB4rotl(x, r) {
  return x << r | (x >>> (32 - r | 0) | 0);
}
function _M0FPB13consume4__acc(acc, input) {
  return Math.imul(_M0FPB4rotl((acc >>> 0) + ((Math.imul(input, -1028477379) | 0) >>> 0) | 0, 17), 668265263) | 0;
}
function _M0MPB18UninitializedArray6lengthGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(self) {
  return self.length;
}
function _M0MPB18UninitializedArray6lengthGcE(self) {
  return self.length;
}
function _M0MPB18UninitializedArray6lengthGiE(self) {
  return self.length;
}
function _M0MPB18UninitializedArray6lengthGbE(self) {
  return self.length;
}
function _M0MPC15array10FixedArray12unsafe__blitGRPB17UnsafeMaybeUninitGRP311vicTop_2dcw10vsql_2dmbt4core6VarDefEE(dst, dst_offset, src, src_offset, len) {
  if (dst === src && dst_offset < src_offset) {
    let _tmp = 0;
    while (true) {
      const i = _tmp;
      if (i < len) {
        const _tmp$2 = dst_offset + i | 0;
        const _tmp$3 = src_offset + i | 0;
        if (_tmp$2 >>> 0 < dst.length) {
          dst[_tmp$2] = _tmp$3 >>> 0 < src.length ? src[_tmp$3] : $oob();
        } else {
          $oob();
        }
        _tmp = i + 1 | 0;
        continue;
      } else {
        return;
      }
    }
  } else {
    let _tmp = len - 1 | 0;
    let _tmp$2 = len > 0;
    while (true) {
      const i = _tmp;
      const _more = _tmp$2;
      if (_more) {
        const _tmp$3 = dst_offset + i | 0;
        const _tmp$4 = src_offset + i | 0;
        if (_tmp$3 >>> 0 < dst.length) {
          dst[_tmp$3] = _tmp$4 >>> 0 < src.length ? src[_tmp$4] : $oob();
        } else {
          $oob();
        }
        _tmp = i - 1 | 0;
        _tmp$2 = i > 0;
        continue;
      } else {
        return;
      }
    }
  }
}
function _M0MPC15array10FixedArray12unsafe__blitGRPB17UnsafeMaybeUninitGcEE(dst, dst_offset, src, src_offset, len) {
  if (dst === src && dst_offset < src_offset) {
    let _tmp = 0;
    while (true) {
      const i = _tmp;
      if (i < len) {
        const _tmp$2 = dst_offset + i | 0;
        const _tmp$3 = src_offset + i | 0;
        if (_tmp$2 >>> 0 < dst.length) {
          dst[_tmp$2] = _tmp$3 >>> 0 < src.length ? src[_tmp$3] : $oob();
        } else {
          $oob();
        }
        _tmp = i + 1 | 0;
        continue;
      } else {
        return;
      }
    }
  } else {
    let _tmp = len - 1 | 0;
    let _tmp$2 = len > 0;
    while (true) {
      const i = _tmp;
      const _more = _tmp$2;
      if (_more) {
        const _tmp$3 = dst_offset + i | 0;
        const _tmp$4 = src_offset + i | 0;
        if (_tmp$3 >>> 0 < dst.length) {
          dst[_tmp$3] = _tmp$4 >>> 0 < src.length ? src[_tmp$4] : $oob();
        } else {
          $oob();
        }
        _tmp = i - 1 | 0;
        _tmp$2 = i > 0;
        continue;
      } else {
        return;
      }
    }
  }
}
function _M0MPC15array10FixedArray12unsafe__blitGRPB17UnsafeMaybeUninitGiEE(dst, dst_offset, src, src_offset, len) {
  if (dst === src && dst_offset < src_offset) {
    let _tmp = 0;
    while (true) {
      const i = _tmp;
      if (i < len) {
        const _tmp$2 = dst_offset + i | 0;
        const _tmp$3 = src_offset + i | 0;
        if (_tmp$2 >>> 0 < dst.length) {
          dst[_tmp$2] = _tmp$3 >>> 0 < src.length ? src[_tmp$3] : $oob();
        } else {
          $oob();
        }
        _tmp = i + 1 | 0;
        continue;
      } else {
        return;
      }
    }
  } else {
    let _tmp = len - 1 | 0;
    let _tmp$2 = len > 0;
    while (true) {
      const i = _tmp;
      const _more = _tmp$2;
      if (_more) {
        const _tmp$3 = dst_offset + i | 0;
        const _tmp$4 = src_offset + i | 0;
        if (_tmp$3 >>> 0 < dst.length) {
          dst[_tmp$3] = _tmp$4 >>> 0 < src.length ? src[_tmp$4] : $oob();
        } else {
          $oob();
        }
        _tmp = i - 1 | 0;
        _tmp$2 = i > 0;
        continue;
      } else {
        return;
      }
    }
  }
}
function _M0MPC15array10FixedArray12unsafe__blitGRPB17UnsafeMaybeUninitGbEE(dst, dst_offset, src, src_offset, len) {
  if (dst === src && dst_offset < src_offset) {
    let _tmp = 0;
    while (true) {
      const i = _tmp;
      if (i < len) {
        const _tmp$2 = dst_offset + i | 0;
        const _tmp$3 = src_offset + i | 0;
        if (_tmp$2 >>> 0 < dst.length) {
          dst[_tmp$2] = _tmp$3 >>> 0 < src.length ? src[_tmp$3] : $oob();
        } else {
          $oob();
        }
        _tmp = i + 1 | 0;
        continue;
      } else {
        return;
      }
    }
  } else {
    let _tmp = len - 1 | 0;
    let _tmp$2 = len > 0;
    while (true) {
      const i = _tmp;
      const _more = _tmp$2;
      if (_more) {
        const _tmp$3 = dst_offset + i | 0;
        const _tmp$4 = src_offset + i | 0;
        if (_tmp$3 >>> 0 < dst.length) {
          dst[_tmp$3] = _tmp$4 >>> 0 < src.length ? src[_tmp$4] : $oob();
        } else {
          $oob();
        }
        _tmp = i - 1 | 0;
        _tmp$2 = i > 0;
        continue;
      } else {
        return;
      }
    }
  }
}
function _M0MPB18UninitializedArray12unsafe__blitGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(dst, dst_offset, src, src_offset, len) {
  _M0MPC15array10FixedArray12unsafe__blitGRPB17UnsafeMaybeUninitGRP311vicTop_2dcw10vsql_2dmbt4core6VarDefEE(dst, dst_offset, src, src_offset, len);
}
function _M0MPB18UninitializedArray12unsafe__blitGcE(dst, dst_offset, src, src_offset, len) {
  _M0MPC15array10FixedArray12unsafe__blitGRPB17UnsafeMaybeUninitGcEE(dst, dst_offset, src, src_offset, len);
}
function _M0MPB18UninitializedArray12unsafe__blitGiE(dst, dst_offset, src, src_offset, len) {
  _M0MPC15array10FixedArray12unsafe__blitGRPB17UnsafeMaybeUninitGiEE(dst, dst_offset, src, src_offset, len);
}
function _M0MPB18UninitializedArray12unsafe__blitGbE(dst, dst_offset, src, src_offset, len) {
  _M0MPC15array10FixedArray12unsafe__blitGRPB17UnsafeMaybeUninitGbEE(dst, dst_offset, src, src_offset, len);
}
function _M0MPB18UninitializedArray23unsafe__make__and__blitGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(src, allocate_len, src_offset, dst_offset, blit_len) {
  const dst = new Array(allocate_len);
  _M0MPB18UninitializedArray12unsafe__blitGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(dst, dst_offset, src, src_offset, blit_len);
  return dst;
}
function _M0MPB18UninitializedArray23unsafe__make__and__blitGcE(src, allocate_len, src_offset, dst_offset, blit_len) {
  const dst = new Array(allocate_len);
  _M0MPB18UninitializedArray12unsafe__blitGcE(dst, dst_offset, src, src_offset, blit_len);
  return dst;
}
function _M0MPB18UninitializedArray23unsafe__make__and__blitGiE(src, allocate_len, src_offset, dst_offset, blit_len) {
  const dst = new Array(allocate_len);
  _M0MPB18UninitializedArray12unsafe__blitGiE(dst, dst_offset, src, src_offset, blit_len);
  return dst;
}
function _M0MPB18UninitializedArray23unsafe__make__and__blitGbE(src, allocate_len, src_offset, dst_offset, blit_len) {
  const dst = new Array(allocate_len);
  _M0MPB18UninitializedArray12unsafe__blitGbE(dst, dst_offset, src, src_offset, blit_len);
  return dst;
}
function _M0FPB11range__fits(offset, len, length) {
  return offset >= 0 && offset <= (length - len | 0);
}
function _M0MPB13StringBuilder13write__objectGiE(self, obj) {
  _M0IP016_24default__implPB4Show6outputGiE(obj, { self: self, method_table: _M0FP092moonbitlang_2fcore_2fbuiltin_2fStringBuilder_24as_24_40moonbitlang_2fcore_2fbuiltin_2eLogger });
}
function _M0MPB13StringBuilder13write__objectGsE(self, obj) {
  _M0IP016_24default__implPB4Show6outputGsE(obj, { self: self, method_table: _M0FP092moonbitlang_2fcore_2fbuiltin_2fStringBuilder_24as_24_40moonbitlang_2fcore_2fbuiltin_2eLogger });
}
function _M0MPB13StringBuilder13write__objectGdE(self, obj) {
  _M0IP016_24default__implPB4Show6outputGdE(obj, { self: self, method_table: _M0FP092moonbitlang_2fcore_2fbuiltin_2fStringBuilder_24as_24_40moonbitlang_2fcore_2fbuiltin_2eLogger });
}
function _M0MPB18UninitializedArray23make__and__blit_2einnerGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(src, allocate_len, len, src_offset, dst_offset) {
  if (allocate_len >= 0 && (len >= 0 && (_M0FPB11range__fits(src_offset, len, _M0MPB18UninitializedArray6lengthGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(src)) && _M0FPB11range__fits(dst_offset, len, allocate_len)))) {
    return _M0MPB18UninitializedArray23unsafe__make__and__blitGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(src, allocate_len, src_offset, dst_offset, len);
  } else {
    const _string_builder = _M0MPB13StringBuilder21StringBuilder_2einner(8);
    _M0IPB13StringBuilderPB6Logger13write__string(_string_builder, "bounds check failed: allocate_len = ");
    _M0MPB13StringBuilder13write__objectGiE(_string_builder, allocate_len);
    _M0IPB13StringBuilderPB6Logger13write__string(_string_builder, ", src_offset = ");
    _M0MPB13StringBuilder13write__objectGiE(_string_builder, src_offset);
    _M0IPB13StringBuilderPB6Logger13write__string(_string_builder, ", dst_offset = ");
    _M0MPB13StringBuilder13write__objectGiE(_string_builder, dst_offset);
    _M0IPB13StringBuilderPB6Logger13write__string(_string_builder, ", len = ");
    _M0MPB13StringBuilder13write__objectGiE(_string_builder, len);
    _M0IPB13StringBuilderPB6Logger13write__string(_string_builder, ", src.length = ");
    _M0MPB13StringBuilder13write__objectGiE(_string_builder, _M0MPB18UninitializedArray6lengthGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(src));
    return $panic(_M0MPB13StringBuilder10to__string(_string_builder));
  }
}
function _M0MPB18UninitializedArray23make__and__blit_2einnerGcE(src, allocate_len, len, src_offset, dst_offset) {
  if (allocate_len >= 0 && (len >= 0 && (_M0FPB11range__fits(src_offset, len, _M0MPB18UninitializedArray6lengthGcE(src)) && _M0FPB11range__fits(dst_offset, len, allocate_len)))) {
    return _M0MPB18UninitializedArray23unsafe__make__and__blitGcE(src, allocate_len, src_offset, dst_offset, len);
  } else {
    const _string_builder = _M0MPB13StringBuilder21StringBuilder_2einner(8);
    _M0IPB13StringBuilderPB6Logger13write__string(_string_builder, "bounds check failed: allocate_len = ");
    _M0MPB13StringBuilder13write__objectGiE(_string_builder, allocate_len);
    _M0IPB13StringBuilderPB6Logger13write__string(_string_builder, ", src_offset = ");
    _M0MPB13StringBuilder13write__objectGiE(_string_builder, src_offset);
    _M0IPB13StringBuilderPB6Logger13write__string(_string_builder, ", dst_offset = ");
    _M0MPB13StringBuilder13write__objectGiE(_string_builder, dst_offset);
    _M0IPB13StringBuilderPB6Logger13write__string(_string_builder, ", len = ");
    _M0MPB13StringBuilder13write__objectGiE(_string_builder, len);
    _M0IPB13StringBuilderPB6Logger13write__string(_string_builder, ", src.length = ");
    _M0MPB13StringBuilder13write__objectGiE(_string_builder, _M0MPB18UninitializedArray6lengthGcE(src));
    return $panic(_M0MPB13StringBuilder10to__string(_string_builder));
  }
}
function _M0MPB18UninitializedArray23make__and__blit_2einnerGiE(src, allocate_len, len, src_offset, dst_offset) {
  if (allocate_len >= 0 && (len >= 0 && (_M0FPB11range__fits(src_offset, len, _M0MPB18UninitializedArray6lengthGiE(src)) && _M0FPB11range__fits(dst_offset, len, allocate_len)))) {
    return _M0MPB18UninitializedArray23unsafe__make__and__blitGiE(src, allocate_len, src_offset, dst_offset, len);
  } else {
    const _string_builder = _M0MPB13StringBuilder21StringBuilder_2einner(8);
    _M0IPB13StringBuilderPB6Logger13write__string(_string_builder, "bounds check failed: allocate_len = ");
    _M0MPB13StringBuilder13write__objectGiE(_string_builder, allocate_len);
    _M0IPB13StringBuilderPB6Logger13write__string(_string_builder, ", src_offset = ");
    _M0MPB13StringBuilder13write__objectGiE(_string_builder, src_offset);
    _M0IPB13StringBuilderPB6Logger13write__string(_string_builder, ", dst_offset = ");
    _M0MPB13StringBuilder13write__objectGiE(_string_builder, dst_offset);
    _M0IPB13StringBuilderPB6Logger13write__string(_string_builder, ", len = ");
    _M0MPB13StringBuilder13write__objectGiE(_string_builder, len);
    _M0IPB13StringBuilderPB6Logger13write__string(_string_builder, ", src.length = ");
    _M0MPB13StringBuilder13write__objectGiE(_string_builder, _M0MPB18UninitializedArray6lengthGiE(src));
    return $panic(_M0MPB13StringBuilder10to__string(_string_builder));
  }
}
function _M0MPB18UninitializedArray23make__and__blit_2einnerGbE(src, allocate_len, len, src_offset, dst_offset) {
  if (allocate_len >= 0 && (len >= 0 && (_M0FPB11range__fits(src_offset, len, _M0MPB18UninitializedArray6lengthGbE(src)) && _M0FPB11range__fits(dst_offset, len, allocate_len)))) {
    return _M0MPB18UninitializedArray23unsafe__make__and__blitGbE(src, allocate_len, src_offset, dst_offset, len);
  } else {
    const _string_builder = _M0MPB13StringBuilder21StringBuilder_2einner(8);
    _M0IPB13StringBuilderPB6Logger13write__string(_string_builder, "bounds check failed: allocate_len = ");
    _M0MPB13StringBuilder13write__objectGiE(_string_builder, allocate_len);
    _M0IPB13StringBuilderPB6Logger13write__string(_string_builder, ", src_offset = ");
    _M0MPB13StringBuilder13write__objectGiE(_string_builder, src_offset);
    _M0IPB13StringBuilderPB6Logger13write__string(_string_builder, ", dst_offset = ");
    _M0MPB13StringBuilder13write__objectGiE(_string_builder, dst_offset);
    _M0IPB13StringBuilderPB6Logger13write__string(_string_builder, ", len = ");
    _M0MPB13StringBuilder13write__objectGiE(_string_builder, len);
    _M0IPB13StringBuilderPB6Logger13write__string(_string_builder, ", src.length = ");
    _M0MPB13StringBuilder13write__objectGiE(_string_builder, _M0MPB18UninitializedArray6lengthGbE(src));
    return $panic(_M0MPB13StringBuilder10to__string(_string_builder));
  }
}
function _M0MPC13int3Int16unsafe__to__char(self) {
  return self;
}
function _M0MPC14byte4Byte8to__char(self) {
  return self;
}
function _M0MPB13StringBuilder21StringBuilder_2einner(capacity) {
  return capacity >= 0 ? new _M0TPB13StringBuilder("") : $panic("capacity must be non-negative");
}
function _M0MPB13StringBuilder10to__string(self) {
  return self.val;
}
function _M0IPB13StringBuilderPB6Logger11write__char(self, ch) {
  self.val = `${self.val}${String.fromCodePoint(ch)}`;
}
function _M0IPB13StringBuilderPB6Logger13write__string(self, str) {
  self.val = `${self.val}${str}`;
}
function _M0MPC16uint166UInt1622is__leading__surrogate(self) {
  return self >= 55296 && self <= 56319;
}
function _M0MPC16uint166UInt1623is__trailing__surrogate(self) {
  return self >= 56320 && self <= 57343;
}
function _M0MPC16string6String20char__length_2einner(self, start, end) {
  let end$2;
  if (end === undefined) {
    end$2 = self.length;
  } else {
    const _Some = end;
    end$2 = _Some;
  }
  if (start >= 0 && (start <= end$2 && end$2 <= self.length)) {
    let _tmp = start;
    let _tmp$2 = 0;
    while (true) {
      const utf16_index = _tmp;
      const char_count = _tmp$2;
      if (utf16_index < end$2) {
        const c1 = self.charCodeAt(utf16_index);
        if (_M0MPC16uint166UInt1622is__leading__surrogate(c1) && (utf16_index + 1 | 0) < end$2) {
          const c2 = self.charCodeAt(utf16_index + 1 | 0);
          if (_M0MPC16uint166UInt1623is__trailing__surrogate(c2)) {
            _tmp = utf16_index + 2 | 0;
            _tmp$2 = char_count + 1 | 0;
            continue;
          } else {
            $panic("invalid surrogate pair");
          }
        }
        _tmp = utf16_index + 1 | 0;
        _tmp$2 = char_count + 1 | 0;
        continue;
      } else {
        return char_count;
      }
    }
  } else {
    return $panic("invalid start or end index for String::codepoint_length");
  }
}
function _M0FPB32code__point__of__surrogate__pair(leading, trailing) {
  return (((Math.imul(leading - 55296 | 0, 1024) | 0) + trailing | 0) - 56320 | 0) + 65536 | 0;
}
function _M0MPC16uint166UInt1616unsafe__to__char(self) {
  return self;
}
function _M0MPC16string6String16unsafe__char__at(self, index) {
  const c1 = self.charCodeAt(index);
  if (_M0MPC16uint166UInt1622is__leading__surrogate(c1)) {
    const c2 = self.charCodeAt(index + 1 | 0);
    return _M0FPB32code__point__of__surrogate__pair(c1, c2);
  } else {
    return _M0MPC16uint166UInt1616unsafe__to__char(c1);
  }
}
function _M0IPC14byte4BytePB3Add3add(self, that) {
  return (self + that | 0) & 255;
}
function _M0IPC14byte4BytePB3Div3div(self, that) {
  if (that === 0) {
    $panic();
  }
  return (self / that | 0) & 255;
}
function _M0IPC14byte4BytePB3Mod3mod(self, that) {
  if (that === 0) {
    $panic();
  }
  return (self % that | 0) & 255;
}
function _M0IPC14byte4BytePB3Sub3sub(self, that) {
  return (self - that | 0) & 255;
}
function _M0MPC14byte4Byte7to__hexN14to__hex__digitS1011(i) {
  return i < 10 ? _M0MPC14byte4Byte8to__char(_M0IPC14byte4BytePB3Add3add(i, 48)) : _M0MPC14byte4Byte8to__char(_M0IPC14byte4BytePB3Sub3sub(_M0IPC14byte4BytePB3Add3add(i, 97), 10));
}
function _M0MPC14byte4Byte7to__hex(b) {
  const _self = _M0MPB13StringBuilder21StringBuilder_2einner(8);
  _M0IPB13StringBuilderPB6Logger11write__char(_self, _M0MPC14byte4Byte7to__hexN14to__hex__digitS1011(_M0IPC14byte4BytePB3Div3div(b, 16)));
  _M0IPB13StringBuilderPB6Logger11write__char(_self, _M0MPC14byte4Byte7to__hexN14to__hex__digitS1011(_M0IPC14byte4BytePB3Mod3mod(b, 16)));
  return _M0MPB13StringBuilder10to__string(_self);
}
function _M0MPC16string10StringView6length(self) {
  return self.end - self.start | 0;
}
function _M0MPC16string10StringView21clamped__view_2einner(self, start, end) {
  const len = self.end - self.start | 0;
  const str = self.str;
  const base = self.start;
  const lo = start <= 0 ? 0 : start >= len ? len : _M0MPC16uint166UInt1623is__trailing__surrogate(str.charCodeAt(base + start | 0)) && _M0MPC16uint166UInt1622is__leading__surrogate(str.charCodeAt((base + start | 0) - 1 | 0)) ? start + 1 | 0 : start;
  let hi;
  if (end === undefined) {
    hi = len;
  } else {
    const _Some = end;
    const _e = _Some;
    hi = _e <= 0 ? 0 : _e >= len ? len : _M0MPC16uint166UInt1623is__trailing__surrogate(str.charCodeAt(base + _e | 0)) && _M0MPC16uint166UInt1622is__leading__surrogate(str.charCodeAt((base + _e | 0) - 1 | 0)) ? _e - 1 | 0 : _e;
  }
  return lo >= hi ? new _M0TPC16string10StringView(str, base + lo | 0, base + lo | 0) : new _M0TPC16string10StringView(str, base + lo | 0, base + hi | 0);
}
function _M0MPC16uint166UInt168to__char(self) {
  _L: {
    if (self >= 0 && self <= 55295) {
      break _L;
    } else {
      if (self >= 57344) {
        break _L;
      } else {
        return -1;
      }
    }
  }
  return _M0MPC16uint166UInt1616unsafe__to__char(self);
}
function _M0MPC16uint166UInt168to__uint(self) {
  return self;
}
function _M0IPC15tuple6Tuple2PB2Eq5equalGiiE(self, other) {
  return self._0 === other._0 && self._1 === other._1;
}
function _M0IP016_24default__implPB2Eq10not__equalGsE(x, y) {
  return !(x === y);
}
function _M0IP016_24default__implPB2Eq10not__equalGOUiiEE(x, y) {
  return !_M0IPC16option6OptionPB2Eq5equalGUiiEE(x, y);
}
function _M0FPB14avalanche__acc(acc) {
  let acc$2 = acc;
  acc$2 = acc$2 ^ (acc$2 >>> 15 | 0);
  acc$2 = Math.imul(acc$2, -2048144777) | 0;
  acc$2 = acc$2 ^ (acc$2 >>> 13 | 0);
  acc$2 = Math.imul(acc$2, -1028477379) | 0;
  acc$2 = acc$2 ^ (acc$2 >>> 16 | 0);
  return acc$2;
}
function _M0FPB13finalize__acc(acc) {
  return _M0FPB14avalanche__acc(acc);
}
function _M0IP016_24default__implPB6Logger28write__string__interpolationGRPB13StringBuilderE(self, show) {
  show.method_table.method_0(show.self, { self: self, method_table: _M0FP092moonbitlang_2fcore_2fbuiltin_2fStringBuilder_24as_24_40moonbitlang_2fcore_2fbuiltin_2eLogger });
}
function _M0IP016_24default__implPB6Logger5writeGRPB13StringBuilderE(self, show) {
  show.method_table.method_0(show.self, { self: self, method_table: _M0FP092moonbitlang_2fcore_2fbuiltin_2fStringBuilder_24as_24_40moonbitlang_2fcore_2fbuiltin_2eLogger });
}
function _M0MPC16string6String21clamped__view_2einner(self, start, end) {
  const len = self.length;
  const lo = start <= 0 ? 0 : start >= len ? len : _M0MPC16uint166UInt1623is__trailing__surrogate(self.charCodeAt(start)) && _M0MPC16uint166UInt1622is__leading__surrogate(self.charCodeAt(start - 1 | 0)) ? start + 1 | 0 : start;
  let hi;
  if (end === undefined) {
    hi = len;
  } else {
    const _Some = end;
    const _e = _Some;
    hi = _e <= 0 ? 0 : _e >= len ? len : _M0MPC16uint166UInt1623is__trailing__surrogate(self.charCodeAt(_e)) && _M0MPC16uint166UInt1622is__leading__surrogate(self.charCodeAt(_e - 1 | 0)) ? _e - 1 | 0 : _e;
  }
  return lo >= hi ? new _M0TPC16string10StringView(self, lo, lo) : new _M0TPC16string10StringView(self, lo, hi);
}
function _M0IP016_24default__implPB6Logger16write__substringGRPB13StringBuilderE(self, value, start, len) {
  _M0IPB13StringBuilderPB6Logger11write__view(self, _M0MPC16string6String21clamped__view_2einner(value, start, start + len | 0));
}
function _M0MPC16string10StringView4data(self) {
  return self.str;
}
function _M0MPC16string10StringView13start__offset(self) {
  return self.start;
}
function _M0IP016_24default__implPB4Show6outputGiE(self, logger) {
  logger.method_table.method_0(logger.self, _M0IPC13int3IntPB4Show10to__string(self));
}
function _M0IP016_24default__implPB4Show6outputGsE(self, logger) {
  logger.method_table.method_0(logger.self, _M0IPC16string6StringPB4Show10to__string(self));
}
function _M0IP016_24default__implPB4Show6outputGdE(self, logger) {
  logger.method_table.method_0(logger.self, _M0IPC16double6DoublePB4Show10to__string(self));
}
function _M0MPB4Iter4nextGUsRPC14json4JsonEE(self) {
  const _func = self.f;
  const result = _func();
  const _bind = self.size_hint;
  if (result === undefined) {
    self.size_hint = _M0MPB4Iter4nextN6constrS1063GUsRPC14json4JsonEE;
  } else {
    if (_bind === undefined) {
    } else {
      const _Some = _bind;
      const _n = _Some;
      self.size_hint = _n > 0 ? _n - 1 | 0 : _M0MPB4Iter4nextN6constrS1062GUsRPC14json4JsonEE;
    }
  }
  return result;
}
function _M0MPB4Iter4nextGcE(self) {
  const _func = self.f;
  const result = _func();
  const _bind = self.size_hint;
  if (result === -1) {
    self.size_hint = _M0MPB4Iter4nextN6constrS1079GcE;
  } else {
    if (_bind === undefined) {
    } else {
      const _Some = _bind;
      const _n = _Some;
      self.size_hint = _n > 0 ? _n - 1 | 0 : _M0MPB4Iter4nextN6constrS1078GcE;
    }
  }
  return result;
}
function _M0MPC13int3Int18to__string_2einner(self, radix) {
  return _M0FPB19int__to__string__js(self, radix);
}
function _M0FPB22index__out__of__boundsGkE(len, index) {
  const _string_builder = _M0MPB13StringBuilder21StringBuilder_2einner(8);
  _M0IPB13StringBuilderPB6Logger13write__string(_string_builder, "index out of bounds: the len is from 0 to ");
  _M0MPB13StringBuilder13write__objectGiE(_string_builder, len);
  _M0IPB13StringBuilderPB6Logger13write__string(_string_builder, " but the index is ");
  _M0MPB13StringBuilder13write__objectGiE(_string_builder, index);
  return $panic(_M0MPB13StringBuilder10to__string(_string_builder));
}
function _M0MPC16string10StringView2at(self, index) {
  return index >= 0 && index < (self.end - self.start | 0) ? self.str.charCodeAt(self.start + index | 0) : _M0FPB22index__out__of__boundsGkE(self.end - self.start | 0, index);
}
function _M0MPB4Iter4IterGUsRPC14json4JsonEE(f, size_hint) {
  let size_hint$2;
  if (size_hint === undefined) {
    size_hint$2 = undefined;
  } else {
    const _Some = size_hint;
    const _n = _Some;
    size_hint$2 = _n > 0 ? _n : _M0MPB4Iter4IterN6constrS1093GUsRPC14json4JsonEE;
  }
  return new _M0TPB4IterGUsRPC14json4JsonEE(f, size_hint$2);
}
function _M0MPB4Iter4IterGcE(f, size_hint) {
  let size_hint$2;
  if (size_hint === undefined) {
    size_hint$2 = undefined;
  } else {
    const _Some = size_hint;
    const _n = _Some;
    size_hint$2 = _n > 0 ? _n : _M0MPB4Iter4IterN6constrS1105GcE;
  }
  return new _M0TPB4IterGcE(f, size_hint$2);
}
function _M0MPC16string10StringView12char__length(self) {
  return _M0MPC16string6String20char__length_2einner(self.str, self.start, self.end);
}
function _M0MPC16string10StringView9to__owned(self) {
  return self.str.substring(self.start, self.end);
}
function _M0MPC16string10StringView4iter(self) {
  const start = self.start;
  const end = self.end;
  const index = new _M0TPB8MutLocalGiE(start);
  return _M0MPB4Iter4IterGcE(() => {
    if (index.val < end) {
      const c1 = self.str.charCodeAt(index.val);
      if (_M0MPC16uint166UInt1622is__leading__surrogate(c1) && (index.val + 1 | 0) < self.end) {
        const c2 = self.str.charCodeAt(index.val + 1 | 0);
        if (_M0MPC16uint166UInt1623is__trailing__surrogate(c2)) {
          index.val = index.val + 2 | 0;
          return _M0FPB32code__point__of__surrogate__pair(c1, c2);
        }
      }
      index.val = index.val + 1 | 0;
      return _M0MPC16uint166UInt1616unsafe__to__char(c1);
    } else {
      return -1;
    }
  }, undefined);
}
function _M0MPC16string6String20unsafe__range__equal(self, start, other, other_start, len) {
  let _tmp = 0;
  while (true) {
    const i = _tmp;
    if (i < len) {
      if (self.charCodeAt(start + i | 0) === other.charCodeAt(other_start + i | 0)) {
      } else {
        return false;
      }
      _tmp = i + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  return true;
}
function _M0IPC16string10StringViewPB2Eq5equal(self, other) {
  const len = self.end - self.start | 0;
  if (len === (other.end - other.start | 0)) {
    if (self.str === other.str && self.start === other.start) {
      return true;
    }
    return _M0MPC16string6String20unsafe__range__equal(self.str, self.start, other.str, other.start, len);
  } else {
    return false;
  }
}
function _M0MPC16string6String11from__array(chars) {
  const buf = _M0MPB13StringBuilder21StringBuilder_2einner(Math.imul(chars.end - chars.start | 0, 4) | 0);
  const _bind = chars.end - chars.start | 0;
  let _tmp = 0;
  while (true) {
    const _ = _tmp;
    if (_ < _bind) {
      const c = chars.buf[chars.start + _ | 0];
      _M0IPB13StringBuilderPB6Logger11write__char(buf, c);
      _tmp = _ + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  return _M0MPB13StringBuilder10to__string(buf);
}
function _M0MPC16string6String19exact__view_2einner(self, start, end) {
  const len = self.length;
  let end$2;
  if (end === undefined) {
    end$2 = len;
  } else {
    const _Some = end;
    const _end = _Some;
    end$2 = _end;
  }
  if (start >= 0 && (start <= end$2 && end$2 <= len)) {
    if (start < len) {
      if (!_M0MPC16uint166UInt1623is__trailing__surrogate(self.charCodeAt(start))) {
      } else {
        $panic();
      }
    }
    if (end$2 < len) {
      if (!_M0MPC16uint166UInt1623is__trailing__surrogate(self.charCodeAt(end$2))) {
      } else {
        $panic();
      }
    }
    return new _M0TPC16string10StringView(self, start, end$2);
  } else {
    return $panic();
  }
}
function _M0MPC16string6String31offset__of__nth__char__backward(self, n, start_offset, end_offset) {
  let _tmp = end_offset;
  let _tmp$2 = 0;
  while (true) {
    const utf16_offset = _tmp;
    const char_count = _tmp$2;
    if ((utf16_offset - 1 | 0) >= start_offset && char_count < n) {
      const c = self.charCodeAt(utf16_offset - 1 | 0);
      if (_M0MPC16uint166UInt1623is__trailing__surrogate(c)) {
        _tmp = utf16_offset - 2 | 0;
        _tmp$2 = char_count + 1 | 0;
        continue;
      } else {
        _tmp = utf16_offset - 1 | 0;
        _tmp$2 = char_count + 1 | 0;
        continue;
      }
    } else {
      return char_count < n || utf16_offset < start_offset ? undefined : utf16_offset;
    }
  }
}
function _M0MPC16string6String30offset__of__nth__char__forward(self, n, start_offset, end_offset) {
  if (start_offset >= 0 && start_offset <= end_offset) {
    let _tmp = start_offset;
    let _tmp$2 = 0;
    while (true) {
      const utf16_offset = _tmp;
      const char_count = _tmp$2;
      if (utf16_offset < end_offset && char_count < n) {
        const c = self.charCodeAt(utf16_offset);
        if (_M0MPC16uint166UInt1622is__leading__surrogate(c)) {
          _tmp = utf16_offset + 2 | 0;
          _tmp$2 = char_count + 1 | 0;
          continue;
        } else {
          _tmp = utf16_offset + 1 | 0;
          _tmp$2 = char_count + 1 | 0;
          continue;
        }
      } else {
        return char_count < n || utf16_offset >= end_offset ? undefined : utf16_offset;
      }
    }
  } else {
    return $panic("Invalid start index");
  }
}
function _M0MPC16string6String29offset__of__nth__char_2einner(self, i, start, end) {
  let end$2;
  if (end === undefined) {
    end$2 = self.length;
  } else {
    const _Some = end;
    end$2 = _Some;
  }
  return i >= 0 ? _M0MPC16string6String30offset__of__nth__char__forward(self, i, start, end$2) : _M0MPC16string6String31offset__of__nth__char__backward(self, -i | 0, start, end$2);
}
function _M0IPB13StringBuilderPB6Logger11write__view(self, str) {
  self.val = `${self.val}${_M0MPC16string10StringView9to__owned(str)}`;
}
function _M0MPB13StringBuilder17write__stringview(self, view) {
  _M0IPB13StringBuilderPB6Logger11write__view(self, view);
}
function _M0FPB19kmp__failure__table(pattern) {
  const m = pattern.end - pattern.start | 0;
  const table = $make_array_len_and_init(m, 0);
  let k = 0;
  let _tmp = 1;
  while (true) {
    const i = _tmp;
    if (i < m) {
      const c = pattern.str.charCodeAt(pattern.start + i | 0);
      while (true) {
        if (k > 0 && c !== pattern.str.charCodeAt(pattern.start + k | 0)) {
          const _tmp$2 = k - 1 | 0;
          k = _tmp$2 >>> 0 < table.length ? table[_tmp$2] : $oob();
          continue;
        } else {
          break;
        }
      }
      if (c === pattern.str.charCodeAt(pattern.start + k | 0)) {
        k = k + 1 | 0;
      }
      if (i >>> 0 < table.length) {
        table[i] = k;
      } else {
        $oob();
      }
      _tmp = i + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  return table;
}
function _M0FPB24find__pattern__kmp__from(target, pattern, start) {
  const n = target.end - target.start | 0;
  const m = pattern.end - pattern.start | 0;
  const table = _M0FPB19kmp__failure__table(pattern);
  let k = 0;
  let _tmp = start;
  while (true) {
    const i = _tmp;
    if (i < n) {
      const c = target.str.charCodeAt(target.start + i | 0);
      while (true) {
        if (k > 0 && c !== pattern.str.charCodeAt(pattern.start + k | 0)) {
          const _tmp$2 = k - 1 | 0;
          k = _tmp$2 >>> 0 < table.length ? table[_tmp$2] : $oob();
          continue;
        } else {
          break;
        }
      }
      if (c === pattern.str.charCodeAt(pattern.start + k | 0)) {
        k = k + 1 | 0;
      }
      if (k === m) {
        return (i - m | 0) + 1 | 0;
      }
      _tmp = i + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  return undefined;
}
function _M0FPB36find__two__anchor__candidate__scalar(data, start, candidate_end, first, last_offset, last) {
  let _tmp = start;
  while (true) {
    const pos = _tmp;
    if (pos < candidate_end) {
      if (data.charCodeAt(pos) === first && data.charCodeAt(pos + last_offset | 0) === last) {
        return pos;
      }
      _tmp = pos + 1 | 0;
      continue;
    } else {
      return -1;
    }
  }
}
function _M0FPB42find__two__anchor__candidate__from__string(data, start, candidate_end, first, last_offset, last) {
  return _M0FPB36find__two__anchor__candidate__scalar(data, start, candidate_end, first, last_offset, last);
}
function _M0FPB21string__ranges__equal(left, left_start, right, right_start, length) {
  let _tmp = 0;
  while (true) {
    const i = _tmp;
    if (i < length) {
      if (left.charCodeAt(left_start + i | 0) !== right.charCodeAt(right_start + i | 0)) {
        return false;
      }
      _tmp = i + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  return true;
}
function _M0FPB29two__anchor__should__fallback(failures, scanned) {
  if (failures > 64) {
    return true;
  } else {
    if (8 === 0) {
      $panic();
    }
    return failures > (4 + (scanned / 8 | 0) | 0);
  }
}
function _M0FPB22find__by__two__anchors(target, pattern) {
  const target_len = target.end - target.start | 0;
  const pattern_len = pattern.end - pattern.start | 0;
  const target_start = _M0MPC16string10StringView13start__offset(target);
  const pattern_start = _M0MPC16string10StringView13start__offset(pattern);
  const last_offset = pattern_len - 1 | 0;
  const candidate_end = ((target_start + target_len | 0) - pattern_len | 0) + 1 | 0;
  const first = pattern.str.charCodeAt(pattern.start);
  const last = pattern.str.charCodeAt(pattern.start + last_offset | 0);
  const middle_len = last_offset - 1 | 0;
  let _tmp = target_start;
  let _tmp$2 = 0;
  while (true) {
    const pos = _tmp;
    const failures = _tmp$2;
    if (pos < candidate_end) {
      const found = _M0FPB42find__two__anchor__candidate__from__string(_M0MPC16string10StringView4data(target), pos, candidate_end, first, last_offset, last);
      if (found < 0) {
        return undefined;
      }
      if (_M0FPB21string__ranges__equal(_M0MPC16string10StringView4data(target), found + 1 | 0, _M0MPC16string10StringView4data(pattern), pattern_start + 1 | 0, middle_len)) {
        return found - target_start | 0;
      }
      const failures$2 = failures + 1 | 0;
      const scanned = found - target_start | 0;
      if (_M0FPB29two__anchor__should__fallback(failures$2, scanned)) {
        return _M0FPB24find__pattern__kmp__from(target, pattern, scanned + 1 | 0);
      }
      _tmp = found + 1 | 0;
      _tmp$2 = failures$2;
      continue;
    } else {
      return undefined;
    }
  }
}
function _M0FPB13find__pattern(target, pattern) {
  if ((pattern.end - pattern.start | 0) <= 250) {
    const target_start = _M0MPC16string10StringView13start__offset(target);
    const pattern_start = _M0MPC16string10StringView13start__offset(pattern);
    const found = _M0FPB13js__index__of(_M0MPC16string10StringView4data(target), target_start, target_start + (target.end - target.start | 0) | 0, _M0FPB13js__substring(_M0MPC16string10StringView4data(pattern), pattern_start, pattern_start + (pattern.end - pattern.start | 0) | 0));
    return found < 0 ? undefined : found - target_start | 0;
  } else {
    return _M0FPB22find__by__two__anchors(target, pattern);
  }
}
function _M0FPB24find__code__unit__scalar(data, start, end, code) {
  let _tmp = start;
  while (true) {
    const pos = _tmp;
    if (pos < end) {
      if (data.charCodeAt(pos) === code) {
        return pos;
      }
      _tmp = pos + 1 | 0;
      continue;
    } else {
      return -1;
    }
  }
}
function _M0FPB30find__code__unit__from__string(data, start, end, code) {
  return (end - start | 0) <= 8 ? _M0FPB24find__code__unit__scalar(data, start, end, code) : _M0FPB13js__index__of(data, start, end, _M0FPB22js__code__unit__string(code));
}
function _M0FPB28find__code__unit__from__view(target, start, end, code) {
  const target_start = _M0MPC16string10StringView13start__offset(target);
  const found = _M0FPB30find__code__unit__from__string(_M0MPC16string10StringView4data(target), target_start + start | 0, target_start + end | 0, code);
  return found < 0 ? -1 : found - target_start | 0;
}
function _M0MPC16string10StringView16find__code__unit(self, code) {
  const found = _M0FPB28find__code__unit__from__view(self, 0, self.end - self.start | 0, code);
  return found < 0 ? undefined : found;
}
function _M0MPC16string10StringView4find(self, str) {
  const pattern_len = str.end - str.start | 0;
  switch (pattern_len) {
    case 0: {
      return _M0MPC16string10StringView4findN6constrS1277;
    }
    case 1: {
      return _M0MPC16string10StringView16find__code__unit(self, str.str.charCodeAt(str.start));
    }
    default: {
      return pattern_len > (self.end - self.start | 0) ? undefined : _M0FPB13find__pattern(self, str);
    }
  }
}
function _M0MPC16string6String4find(self, str) {
  return _M0MPC16string10StringView4find(new _M0TPC16string10StringView(self, 0, self.length), str);
}
function _M0IPC16string6StringPB4Show10to__string(self) {
  return self;
}
function _M0MPC16string6String6repeat(self, n) {
  if (n < 0) {
    return $panic("negative repeat count");
  } else {
    if (n === 0) {
      return "";
    } else {
      if (n === 1) {
        return self;
      } else {
        const len = self.length;
        const total = Math.imul(len, n) | 0;
        let _tmp;
        if (len === 0) {
          _tmp = true;
        } else {
          if (n === 0) {
            $panic();
          }
          _tmp = (total / n | 0) === len;
        }
        if (_tmp) {
          const buf = _M0MPB13StringBuilder21StringBuilder_2einner(total);
          const str = _M0IPC16string6StringPB4Show10to__string(self);
          let _tmp$2 = 0;
          while (true) {
            const _ = _tmp$2;
            if (_ < n) {
              _M0IPB13StringBuilderPB6Logger13write__string(buf, str);
              _tmp$2 = _ + 1 | 0;
              continue;
            } else {
              break;
            }
          }
          return _M0MPB13StringBuilder10to__string(buf);
        } else {
          return $panic("repeat result too large");
        }
      }
    }
  }
}
function _M0MPC14char4Char10utf16__len(self) {
  const code = self;
  return code <= 65535 ? 1 : 2;
}
function _M0MPC16string10StringView8find__by(self, pred) {
  const _bind = self.str;
  const _bind$2 = self.start;
  const _bind$3 = self.end;
  let _tmp = _bind$2;
  let _tmp$2 = 0;
  while (true) {
    const _string_index = _tmp;
    const offset = _tmp$2;
    if (_string_index < _bind$3) {
      let _decoded_next_string_index;
      let _decoded_char;
      _L: {
        const _bind$4 = _bind.charCodeAt(_string_index);
        if (_bind$4 >= 55296 && _bind$4 <= 56319 && (_string_index + 1 | 0) < _bind$3) {
          const _bind$5 = _bind.charCodeAt(_string_index + 1 | 0);
          if (_bind$5 >= 56320 && _bind$5 <= 57343) {
            _decoded_next_string_index = _string_index + 2 | 0;
            _decoded_char = _M0MPC13int3Int16unsafe__to__char((((Math.imul(_bind$4 - 55296 | 0, 1024) | 0) + _bind$5 | 0) - 56320 | 0) + 65536 | 0);
            break _L;
          } else {
            _decoded_next_string_index = _string_index + 1 | 0;
            _decoded_char = _M0MPC13int3Int16unsafe__to__char(_bind$4);
            break _L;
          }
        } else {
          _decoded_next_string_index = _string_index + 1 | 0;
          _decoded_char = _M0MPC13int3Int16unsafe__to__char(_bind$4);
          break _L;
        }
      }
      if (pred(_decoded_char)) {
        return offset;
      }
      _tmp = _decoded_next_string_index;
      _tmp$2 = offset + _M0MPC14char4Char10utf16__len(_decoded_char) | 0;
      continue;
    } else {
      return undefined;
    }
  }
}
function _M0MPC16string6String8find__by(self, pred) {
  return _M0MPC16string10StringView8find__by(new _M0TPC16string10StringView(self, 0, self.length), pred);
}
function _M0MPC16string10StringView11has__suffix(self, str) {
  const self_len = self.end - self.start | 0;
  const str_len = str.end - str.start | 0;
  if (str_len <= self_len) {
    const start = self_len - str_len | 0;
    return str_len === 0 || self.str.charCodeAt(self.start + start | 0) === str.str.charCodeAt(str.start) ? _M0MPC16string6String20unsafe__range__equal(self.str, self.start + start | 0, str.str, str.start, str_len) : false;
  } else {
    return false;
  }
}
function _M0MPC16string6String11has__suffix(self, str) {
  return _M0MPC16string10StringView11has__suffix(new _M0TPC16string10StringView(self, 0, self.length), str);
}
function _M0MPC16string10StringView11has__prefix(self, str) {
  const str_len = str.end - str.start | 0;
  return str_len <= (self.end - self.start | 0) ? (str_len === 0 || self.str.charCodeAt(self.start) === str.str.charCodeAt(str.start) ? _M0MPC16string6String20unsafe__range__equal(self.str, self.start, str.str, str.start, str_len) : false) : false;
}
function _M0MPC16string6String11has__prefix(self, str) {
  return _M0MPC16string10StringView11has__prefix(new _M0TPC16string10StringView(self, 0, self.length), str);
}
function _M0MPC15array5Array13Array_2einnerGcE(capacity) {
  return capacity >= 0 ? (capacity === 0 ? new _M0TPB5ArrayGcE([], 0) : new _M0TPB5ArrayGcE(new Array(capacity), 0)) : $panic("capacity must be non-negative");
}
function _M0MPC15array5Array6lengthGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(self) {
  return self.len;
}
function _M0MPC15array5Array6lengthGcE(self) {
  return self.len;
}
function _M0MPC15array5Array6lengthGiE(self) {
  return self.len;
}
function _M0MPC15array5Array6lengthGbE(self) {
  return self.len;
}
function _M0FPB23array__growth__capacity(current, len, required) {
  if (required < len) {
    $panic("Array capacity overflow");
  }
  const start = current === 0 ? 8 : current;
  let _tmp = start;
  while (true) {
    const space = _tmp;
    if (space < required) {
      const next = Math.imul(space, 2) | 0;
      if (next <= space) {
        return required;
      }
      _tmp = next;
      continue;
    } else {
      return space;
    }
  }
}
function _M0MPC15array5Array8capacityGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(self) {
  return _M0MPC15array5Array6bufferGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(self).length;
}
function _M0MPC15array5Array8capacityGcE(self) {
  return _M0MPC15array5Array6bufferGcE(self).length;
}
function _M0MPC15array5Array8capacityGiE(self) {
  return _M0MPC15array5Array6bufferGiE(self).length;
}
function _M0MPC15array5Array8capacityGbE(self) {
  return _M0MPC15array5Array6bufferGbE(self).length;
}
function _M0MPC15array5Array14resize__bufferGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(self, new_capacity) {
  const old_buf = self.buf;
  self.buf = [];
  const len = self.len;
  const copy_len = len < new_capacity ? len : new_capacity;
  const new_buf = _M0MPB18UninitializedArray23make__and__blit_2einnerGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(old_buf, new_capacity, copy_len, 0, 0);
  self.buf = new_buf;
}
function _M0MPC15array5Array14resize__bufferGcE(self, new_capacity) {
  const old_buf = self.buf;
  self.buf = [];
  const len = self.len;
  const copy_len = len < new_capacity ? len : new_capacity;
  const new_buf = _M0MPB18UninitializedArray23make__and__blit_2einnerGcE(old_buf, new_capacity, copy_len, 0, 0);
  self.buf = new_buf;
}
function _M0MPC15array5Array14resize__bufferGiE(self, new_capacity) {
  const old_buf = self.buf;
  self.buf = [];
  const len = self.len;
  const copy_len = len < new_capacity ? len : new_capacity;
  const new_buf = _M0MPB18UninitializedArray23make__and__blit_2einnerGiE(old_buf, new_capacity, copy_len, 0, 0);
  self.buf = new_buf;
}
function _M0MPC15array5Array14resize__bufferGbE(self, new_capacity) {
  const old_buf = self.buf;
  self.buf = [];
  const len = self.len;
  const copy_len = len < new_capacity ? len : new_capacity;
  const new_buf = _M0MPB18UninitializedArray23make__and__blit_2einnerGbE(old_buf, new_capacity, copy_len, 0, 0);
  self.buf = new_buf;
}
function _M0MPC15array5Array7reallocGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(self, required) {
  const old_cap = _M0MPC15array5Array8capacityGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(self);
  const new_cap = _M0FPB23array__growth__capacity(old_cap, self.len, required);
  _M0MPC15array5Array14resize__bufferGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(self, new_cap);
}
function _M0MPC15array5Array7reallocGcE(self, required) {
  const old_cap = _M0MPC15array5Array8capacityGcE(self);
  const new_cap = _M0FPB23array__growth__capacity(old_cap, self.len, required);
  _M0MPC15array5Array14resize__bufferGcE(self, new_cap);
}
function _M0MPC15array5Array7reallocGiE(self, required) {
  const old_cap = _M0MPC15array5Array8capacityGiE(self);
  const new_cap = _M0FPB23array__growth__capacity(old_cap, self.len, required);
  _M0MPC15array5Array14resize__bufferGiE(self, new_cap);
}
function _M0MPC15array5Array7reallocGbE(self, required) {
  const old_cap = _M0MPC15array5Array8capacityGbE(self);
  const new_cap = _M0FPB23array__growth__capacity(old_cap, self.len, required);
  _M0MPC15array5Array14resize__bufferGbE(self, new_cap);
}
function _M0MPC15array5Array4pushGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(self, value) {
  if (self.len === _M0MPC15array5Array6bufferGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(self).length) {
    _M0MPC15array5Array7reallocGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(self, self.len + 1 | 0);
  }
  const length = self.len;
  self.buf[length] = value;
  self.len = length + 1 | 0;
}
function _M0MPC15array5Array4pushGcE(self, value) {
  if (self.len === _M0MPC15array5Array6bufferGcE(self).length) {
    _M0MPC15array5Array7reallocGcE(self, self.len + 1 | 0);
  }
  const length = self.len;
  self.buf[length] = value;
  self.len = length + 1 | 0;
}
function _M0MPC15array5Array4pushGiE(self, value) {
  if (self.len === _M0MPC15array5Array6bufferGiE(self).length) {
    _M0MPC15array5Array7reallocGiE(self, self.len + 1 | 0);
  }
  const length = self.len;
  self.buf[length] = value;
  self.len = length + 1 | 0;
}
function _M0MPC15array5Array4pushGbE(self, value) {
  if (self.len === _M0MPC15array5Array6bufferGbE(self).length) {
    _M0MPC15array5Array7reallocGbE(self, self.len + 1 | 0);
  }
  const length = self.len;
  self.buf[length] = value;
  self.len = length + 1 | 0;
}
function _M0FPB36string__contains__code__unit__scalar(str, start, end, code) {
  let _tmp = start;
  while (true) {
    const i = _tmp;
    if (i < end) {
      if (str.charCodeAt(i) === code) {
        return true;
      }
      _tmp = i + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  return false;
}
function _M0FPB28string__contains__code__unit(str, start, end, code) {
  return _M0FPB36string__contains__code__unit__scalar(str, start, end, code);
}
function _M0MPC16string10StringView20contains__code__unit(self, code) {
  return _M0FPB28string__contains__code__unit(self.str, self.start, self.end, code);
}
function _M0MPC16string10StringView8contains(self, str) {
  const _bind = str.end - str.start | 0;
  switch (_bind) {
    case 0: {
      return true;
    }
    case 1: {
      return _M0MPC16string10StringView20contains__code__unit(self, str.str.charCodeAt(str.start));
    }
    default: {
      const _bind$2 = _M0MPC16string10StringView4find(self, str);
      return !(_bind$2 === undefined);
    }
  }
}
function _M0MPC16string6String8contains(self, str) {
  return _M0MPC16string10StringView8contains(new _M0TPC16string10StringView(self, 0, self.length), str);
}
function _M0MPC14char4Char8to__uint(self) {
  return self;
}
function _M0FPB23build__ascii__char__set(chars) {
  let bits0 = 0;
  let bits1 = 0;
  let bits2 = 0;
  let bits3 = 0;
  const _bind = chars.str;
  const _bind$2 = chars.start;
  const _bind$3 = chars.end;
  let _tmp = _bind$2;
  while (true) {
    const _string_index = _tmp;
    if (_string_index < _bind$3) {
      let _decoded_next_string_index;
      let _decoded_char;
      _L: {
        const _bind$4 = _bind.charCodeAt(_string_index);
        if (_bind$4 >= 55296 && _bind$4 <= 56319 && (_string_index + 1 | 0) < _bind$3) {
          const _bind$5 = _bind.charCodeAt(_string_index + 1 | 0);
          if (_bind$5 >= 56320 && _bind$5 <= 57343) {
            _decoded_next_string_index = _string_index + 2 | 0;
            _decoded_char = _M0MPC13int3Int16unsafe__to__char((((Math.imul(_bind$4 - 55296 | 0, 1024) | 0) + _bind$5 | 0) - 56320 | 0) + 65536 | 0);
            break _L;
          } else {
            _decoded_next_string_index = _string_index + 1 | 0;
            _decoded_char = _M0MPC13int3Int16unsafe__to__char(_bind$4);
            break _L;
          }
        } else {
          _decoded_next_string_index = _string_index + 1 | 0;
          _decoded_char = _M0MPC13int3Int16unsafe__to__char(_bind$4);
          break _L;
        }
      }
      const code = _M0MPC14char4Char8to__uint(_decoded_char);
      if (code >>> 0 < 128 >>> 0) {
        const bit = 1 << (code & 31);
        const _bind$4 = code >>> 5 | 0;
        switch (_bind$4) {
          case 0: {
            bits0 = bits0 | bit;
            break;
          }
          case 1: {
            bits1 = bits1 | bit;
            break;
          }
          case 2: {
            bits2 = bits2 | bit;
            break;
          }
          default: {
            bits3 = bits3 | bit;
          }
        }
      } else {
        return undefined;
      }
      _tmp = _decoded_next_string_index;
      continue;
    } else {
      break;
    }
  }
  return { _0: bits0, _1: bits1, _2: bits2, _3: bits3 };
}
function _M0FPB26ascii__char__set__contains(bits0, bits1, bits2, bits3, code) {
  if (code >>> 0 < 128 >>> 0) {
    const bit = 1 << (code & 31);
    const _bind = code >>> 5 | 0;
    switch (_bind) {
      case 0: {
        return (bits0 & bit) !== 0;
      }
      case 1: {
        return (bits1 & bit) !== 0;
      }
      case 2: {
        return (bits2 & bit) !== 0;
      }
      default: {
        return (bits3 & bit) !== 0;
      }
    }
  } else {
    return false;
  }
}
function _M0FPB34string__trim__start__ascii__scalar(str, start, end, bits0, bits1, bits2, bits3) {
  let _tmp = start;
  while (true) {
    const pos = _tmp;
    if (pos < end && _M0FPB26ascii__char__set__contains(bits0, bits1, bits2, bits3, _M0MPC16uint166UInt168to__uint(str.charCodeAt(pos)))) {
      _tmp = pos + 1 | 0;
      continue;
    } else {
      return pos;
    }
  }
}
function _M0FPB32string__trim__end__ascii__scalar(str, start, end, bits0, bits1, bits2, bits3) {
  let _tmp = end;
  while (true) {
    const pos = _tmp;
    if (pos > start && _M0FPB26ascii__char__set__contains(bits0, bits1, bits2, bits3, _M0MPC16uint166UInt168to__uint(str.charCodeAt(pos - 1 | 0)))) {
      _tmp = pos - 1 | 0;
      continue;
    } else {
      return pos;
    }
  }
}
function _M0FPB26string__trim__start__ascii(str, start, end, _chars, bits0, bits1, bits2, bits3) {
  return _M0FPB34string__trim__start__ascii__scalar(str, start, end, bits0, bits1, bits2, bits3);
}
function _M0FPB24string__trim__end__ascii(str, start, end, _chars, bits0, bits1, bits2, bits3) {
  return _M0FPB32string__trim__end__ascii__scalar(str, start, end, bits0, bits1, bits2, bits3);
}
function _M0MPC16string10StringView14contains__char(self, c) {
  const len = self.end - self.start | 0;
  if (len > 0) {
    const c$2 = c;
    if (c$2 >= 0 && c$2 <= 65535) {
      return _M0MPC16string10StringView20contains__code__unit(self, c$2 & 65535);
    } else {
      if (c$2 < 0) {
        return false;
      } else {
        if (len >= 2) {
          const adj = c$2 - 65536 | 0;
          const high = 55296 + (adj >> 10) | 0;
          if (high <= 65535) {
            const high$2 = high & 65535;
            const low = (56320 + (adj & 1023) | 0) & 65535;
            let _tmp = 0;
            while (true) {
              const i = _tmp;
              if (i < (len - 1 | 0)) {
                if (self.str.charCodeAt(self.start + i | 0) === high$2) {
                  if (self.str.charCodeAt(self.start + (i + 1 | 0) | 0) === low) {
                    return true;
                  }
                  _tmp = i + 2 | 0;
                  continue;
                }
                _tmp = i + 1 | 0;
                continue;
              } else {
                break;
              }
            }
          } else {
            return false;
          }
        } else {
          return false;
        }
      }
    }
    return false;
  } else {
    return false;
  }
}
function _M0MPC16string10StringView24trim__start__with__chars(self, chars) {
  let _tmp = self;
  while (true) {
    const x = _tmp;
    if ((x.end - x.start | 0) === 0) {
      return x;
    } else {
      const _c = _M0MPC16string6String16unsafe__char__at(x.str, _M0MPC16string6String29offset__of__nth__char_2einner(x.str, 0, x.start, x.end));
      const _tmp$2 = x.str;
      const _bind = _M0MPC16string6String29offset__of__nth__char_2einner(x.str, 1, x.start, x.end);
      let _tmp$3;
      if (_bind === undefined) {
        _tmp$3 = x.end;
      } else {
        const _Some = _bind;
        _tmp$3 = _Some;
      }
      const _x = new _M0TPC16string10StringView(_tmp$2, _tmp$3, x.end);
      if (_M0MPC16string10StringView14contains__char(chars, _c)) {
        _tmp = _x;
        continue;
      } else {
        return x;
      }
    }
  }
}
function _M0MPC16string10StringView22trim__end__with__chars(self, chars) {
  let _tmp = self;
  while (true) {
    const x = _tmp;
    if ((x.end - x.start | 0) === 0) {
      return x;
    } else {
      const _c = _M0MPC16string6String16unsafe__char__at(x.str, _M0MPC16string6String29offset__of__nth__char_2einner(x.str, -1, x.start, x.end));
      const _x = new _M0TPC16string10StringView(x.str, x.start, _M0MPC16string6String29offset__of__nth__char_2einner(x.str, -1, x.start, x.end));
      if (_M0MPC16string10StringView14contains__char(chars, _c)) {
        _tmp = _x;
        continue;
      } else {
        return x;
      }
    }
  }
}
function _M0MPC16string10StringView12trim_2einner(self, chars) {
  const _bind = _M0FPB23build__ascii__char__set(chars);
  if (_bind === undefined) {
    return _M0MPC16string10StringView22trim__end__with__chars(_M0MPC16string10StringView24trim__start__with__chars(self, chars), chars);
  } else {
    const _Some = _bind;
    const _x = _Some;
    const _bits0 = _x._0;
    const _bits1 = _x._1;
    const _bits2 = _x._2;
    const _bits3 = _x._3;
    const start = _M0FPB26string__trim__start__ascii(self.str, self.start, self.end, chars, _bits0, _bits1, _bits2, _bits3);
    const end = _M0FPB24string__trim__end__ascii(self.str, start, self.end, chars, _bits0, _bits1, _bits2, _bits3);
    return new _M0TPC16string10StringView(self.str, start, end);
  }
}
function _M0MPC16string10StringView4trim(self, chars$46$opt) {
  let chars;
  if (chars$46$opt === undefined) {
    chars = _M0MPC16string10StringView4trimN6recordS1925;
  } else {
    const _Some = chars$46$opt;
    chars = _Some;
  }
  return _M0MPC16string10StringView12trim_2einner(self, chars);
}
function _M0MPC16string10StringView19trim__start_2einner(self, chars) {
  const _bind = _M0FPB23build__ascii__char__set(chars);
  if (_bind === undefined) {
    return _M0MPC16string10StringView24trim__start__with__chars(self, chars);
  } else {
    const _Some = _bind;
    const _x = _Some;
    const _bits0 = _x._0;
    const _bits1 = _x._1;
    const _bits2 = _x._2;
    const _bits3 = _x._3;
    const start = _M0FPB26string__trim__start__ascii(self.str, self.start, self.end, chars, _bits0, _bits1, _bits2, _bits3);
    return new _M0TPC16string10StringView(self.str, start, self.end);
  }
}
function _M0MPC16string10StringView11trim__start(self, chars$46$opt) {
  let chars;
  if (chars$46$opt === undefined) {
    chars = _M0MPC16string10StringView11trim__startN6recordS1940;
  } else {
    const _Some = chars$46$opt;
    chars = _Some;
  }
  return _M0MPC16string10StringView19trim__start_2einner(self, chars);
}
function _M0MPC16string6String12trim_2einner(self, chars) {
  return _M0MPC16string10StringView12trim_2einner(new _M0TPC16string10StringView(self, 0, self.length), chars);
}
function _M0MPC16string6String4trim(self, chars$46$opt) {
  let chars;
  if (chars$46$opt === undefined) {
    chars = _M0MPC16string6String4trimN6recordS1947;
  } else {
    const _Some = chars$46$opt;
    chars = _Some;
  }
  return _M0MPC16string6String12trim_2einner(self, chars);
}
function _M0MPC16string10StringView9is__empty(self) {
  return (self.end - self.start | 0) === 0;
}
function _M0MPC16string6String9is__empty(self) {
  return self === "";
}
function _M0MPB4Iter3mapGcRPC16string10StringViewE(self, f) {
  return new _M0TPB4IterGRPC16string10StringViewE(() => {
    const _bind = _M0MPB4Iter4nextGcE(self);
    if (_bind === -1) {
      return undefined;
    } else {
      const _Some = _bind;
      const _x = _Some;
      return f(_x);
    }
  }, self.size_hint);
}
function _M0IPC14char4CharPB4Show10to__string(self) {
  return String.fromCodePoint(self);
}
function _M0MPC16string10StringView5split(self, sep) {
  const sep_len = sep.end - sep.start | 0;
  if (sep_len === 0) {
    return _M0MPB4Iter3mapGcRPC16string10StringViewE(_M0MPC16string10StringView4iter(self), (c) => {
      const _bind = _M0IPC14char4CharPB4Show10to__string(c);
      return new _M0TPC16string10StringView(_bind, 0, _bind.length);
    });
  }
  const remaining = new _M0TPB8MutLocalGORPC16string10StringViewE(self);
  return _M0MPB4Iter4IterGUsRPC14json4JsonEE(() => {
    const _bind = remaining.val;
    if (_bind === undefined) {
      return undefined;
    } else {
      const _Some = _bind;
      const _view = _Some;
      const _bind$2 = _M0MPC16string10StringView4find(_view, sep);
      if (_bind$2 === undefined) {
        remaining.val = undefined;
        return _view;
      } else {
        const _Some$2 = _bind$2;
        const _end = _Some$2;
        remaining.val = _M0MPC16string10StringView12unsafe__view(_view, _end + sep_len | 0, _view.end - _view.start | 0);
        return _M0MPC16string10StringView12unsafe__view(_view, 0, _end);
      }
    }
  }, undefined);
}
function _M0MPC16string6String5split(self, sep) {
  return _M0MPC16string10StringView5split(new _M0TPC16string10StringView(self, 0, self.length), sep);
}
function _M0MPC16string6String12replace__all(self, old, new$$) {
  const len = self.length;
  const buf = _M0MPB13StringBuilder21StringBuilder_2einner(len);
  const old_len = old.end - old.start | 0;
  const new$2 = _M0MPC16string10StringView9to__owned(new$$);
  if (old_len === 0) {
    _M0IPB13StringBuilderPB6Logger13write__string(buf, new$2);
    const _bind = self.length;
    let _tmp = 0;
    while (true) {
      const _string_index = _tmp;
      if (_string_index < _bind) {
        let _decoded_next_string_index;
        let _decoded_char;
        _L: {
          const _bind$2 = self.charCodeAt(_string_index);
          if (_bind$2 >= 55296 && _bind$2 <= 56319 && (_string_index + 1 | 0) < _bind) {
            const _bind$3 = self.charCodeAt(_string_index + 1 | 0);
            if (_bind$3 >= 56320 && _bind$3 <= 57343) {
              _decoded_next_string_index = _string_index + 2 | 0;
              _decoded_char = _M0MPC13int3Int16unsafe__to__char((((Math.imul(_bind$2 - 55296 | 0, 1024) | 0) + _bind$3 | 0) - 56320 | 0) + 65536 | 0);
              break _L;
            } else {
              _decoded_next_string_index = _string_index + 1 | 0;
              _decoded_char = _M0MPC13int3Int16unsafe__to__char(_bind$2);
              break _L;
            }
          } else {
            _decoded_next_string_index = _string_index + 1 | 0;
            _decoded_char = _M0MPC13int3Int16unsafe__to__char(_bind$2);
            break _L;
          }
        }
        _M0IPB13StringBuilderPB6Logger11write__char(buf, _decoded_char);
        _M0IPB13StringBuilderPB6Logger13write__string(buf, new$2);
        _tmp = _decoded_next_string_index;
        continue;
      } else {
        break;
      }
    }
    return _M0MPB13StringBuilder10to__string(buf);
  } else {
    const first_end = _M0MPC16string6String4find(self, old);
    if (first_end === undefined) {
      return self;
    } else {
      const _Some = first_end;
      const _end = _Some;
      let _tmp = new _M0TPC16string10StringView(self, 0, self.length);
      let _tmp$2 = _end;
      while (true) {
        const view = _tmp;
        const end = _tmp$2;
        const seg = _M0MPC16string10StringView12unsafe__view(view, 0, end);
        _M0IP016_24default__implPB6Logger16write__substringGRPB13StringBuilderE(buf, _M0MPC16string10StringView4data(seg), _M0MPC16string10StringView13start__offset(seg), seg.end - seg.start | 0);
        _M0IPB13StringBuilderPB6Logger13write__string(buf, new$2);
        if ((end + old_len | 0) <= len) {
          const next_view = _M0MPC16string10StringView12unsafe__view(view, end + old_len | 0, view.end - view.start | 0);
          const _bind = _M0MPC16string10StringView4find(next_view, old);
          if (_bind === undefined) {
            _M0IP016_24default__implPB6Logger16write__substringGRPB13StringBuilderE(buf, _M0MPC16string10StringView4data(next_view), _M0MPC16string10StringView13start__offset(next_view), next_view.end - next_view.start | 0);
            break;
          } else {
            const _Some$2 = _bind;
            const _next_end = _Some$2;
            _tmp = next_view;
            _tmp$2 = _next_end;
            continue;
          }
        } else {
          break;
        }
      }
      return _M0MPB13StringBuilder10to__string(buf);
    }
  }
}
function _M0MPC14char4Char20is__ascii__uppercase(self) {
  return self >= 65 && self <= 90;
}
function _M0MPC16string10StringView9to__lower(self) {
  const _bind = _M0MPC16string10StringView8find__by(self, (c) => _M0MPC14char4Char20is__ascii__uppercase(c));
  if (_bind === undefined) {
    return self;
  } else {
    const _Some = _bind;
    const _idx = _Some;
    const buf = _M0MPB13StringBuilder21StringBuilder_2einner(self.end - self.start | 0);
    const head = _M0MPC16string10StringView12unsafe__view(self, 0, _idx);
    _M0IP016_24default__implPB6Logger16write__substringGRPB13StringBuilderE(buf, _M0MPC16string10StringView4data(head), _M0MPC16string10StringView13start__offset(head), head.end - head.start | 0);
    const _bind$2 = _M0MPC16string10StringView12unsafe__view(self, _idx, self.end - self.start | 0);
    const _bind$3 = _bind$2.str;
    const _bind$4 = _bind$2.start;
    const _bind$5 = _bind$2.end;
    let _tmp = _bind$4;
    while (true) {
      const _string_index = _tmp;
      if (_string_index < _bind$5) {
        let _decoded_next_string_index;
        let _decoded_char;
        _L: {
          const _bind$6 = _bind$3.charCodeAt(_string_index);
          if (_bind$6 >= 55296 && _bind$6 <= 56319 && (_string_index + 1 | 0) < _bind$5) {
            const _bind$7 = _bind$3.charCodeAt(_string_index + 1 | 0);
            if (_bind$7 >= 56320 && _bind$7 <= 57343) {
              _decoded_next_string_index = _string_index + 2 | 0;
              _decoded_char = _M0MPC13int3Int16unsafe__to__char((((Math.imul(_bind$6 - 55296 | 0, 1024) | 0) + _bind$7 | 0) - 56320 | 0) + 65536 | 0);
              break _L;
            } else {
              _decoded_next_string_index = _string_index + 1 | 0;
              _decoded_char = _M0MPC13int3Int16unsafe__to__char(_bind$6);
              break _L;
            }
          } else {
            _decoded_next_string_index = _string_index + 1 | 0;
            _decoded_char = _M0MPC13int3Int16unsafe__to__char(_bind$6);
            break _L;
          }
        }
        if (_M0MPC14char4Char20is__ascii__uppercase(_decoded_char)) {
          _M0IPB13StringBuilderPB6Logger11write__char(buf, _decoded_char + 32 | 0);
        } else {
          _M0IPB13StringBuilderPB6Logger11write__char(buf, _decoded_char);
        }
        _tmp = _decoded_next_string_index;
        continue;
      } else {
        break;
      }
    }
    const _bind$6 = _M0MPB13StringBuilder10to__string(buf);
    return new _M0TPC16string10StringView(_bind$6, 0, _bind$6.length);
  }
}
function _M0MPC16string6String9to__lower(self) {
  const _bind = _M0MPC16string6String8find__by(self, (c) => _M0MPC14char4Char20is__ascii__uppercase(c));
  if (_bind === undefined) {
    return self;
  } else {
    const _Some = _bind;
    const _idx = _Some;
    const buf = _M0MPB13StringBuilder21StringBuilder_2einner(self.length);
    const head = new _M0TPC16string10StringView(self, 0, _idx);
    _M0IP016_24default__implPB6Logger16write__substringGRPB13StringBuilderE(buf, _M0MPC16string10StringView4data(head), _M0MPC16string10StringView13start__offset(head), _idx);
    const _bind_end = self.length;
    let _tmp = _idx;
    while (true) {
      const _string_index = _tmp;
      if (_string_index < _bind_end) {
        let _decoded_next_string_index;
        let _decoded_char;
        _L: {
          const _bind$2 = self.charCodeAt(_string_index);
          if (_bind$2 >= 55296 && _bind$2 <= 56319 && (_string_index + 1 | 0) < _bind_end) {
            const _bind$3 = self.charCodeAt(_string_index + 1 | 0);
            if (_bind$3 >= 56320 && _bind$3 <= 57343) {
              _decoded_next_string_index = _string_index + 2 | 0;
              _decoded_char = _M0MPC13int3Int16unsafe__to__char((((Math.imul(_bind$2 - 55296 | 0, 1024) | 0) + _bind$3 | 0) - 56320 | 0) + 65536 | 0);
              break _L;
            } else {
              _decoded_next_string_index = _string_index + 1 | 0;
              _decoded_char = _M0MPC13int3Int16unsafe__to__char(_bind$2);
              break _L;
            }
          } else {
            _decoded_next_string_index = _string_index + 1 | 0;
            _decoded_char = _M0MPC13int3Int16unsafe__to__char(_bind$2);
            break _L;
          }
        }
        if (_M0MPC14char4Char20is__ascii__uppercase(_decoded_char)) {
          _M0IPB13StringBuilderPB6Logger11write__char(buf, _decoded_char + 32 | 0);
        } else {
          _M0IPB13StringBuilderPB6Logger11write__char(buf, _decoded_char);
        }
        _tmp = _decoded_next_string_index;
        continue;
      } else {
        break;
      }
    }
    return _M0MPB13StringBuilder10to__string(buf);
  }
}
function _M0MPC14char4Char20is__ascii__lowercase(self) {
  return self >= 97 && self <= 122;
}
function _M0MPC16string6String9to__upper(self) {
  const _bind = _M0MPC16string6String8find__by(self, (c) => _M0MPC14char4Char20is__ascii__lowercase(c));
  if (_bind === undefined) {
    return self;
  } else {
    const _Some = _bind;
    const _idx = _Some;
    const buf = _M0MPB13StringBuilder21StringBuilder_2einner(self.length);
    const head = new _M0TPC16string10StringView(self, 0, _idx);
    _M0IP016_24default__implPB6Logger16write__substringGRPB13StringBuilderE(buf, _M0MPC16string10StringView4data(head), _M0MPC16string10StringView13start__offset(head), _idx);
    const _bind_end = self.length;
    let _tmp = _idx;
    while (true) {
      const _string_index = _tmp;
      if (_string_index < _bind_end) {
        let _decoded_next_string_index;
        let _decoded_char;
        _L: {
          const _bind$2 = self.charCodeAt(_string_index);
          if (_bind$2 >= 55296 && _bind$2 <= 56319 && (_string_index + 1 | 0) < _bind_end) {
            const _bind$3 = self.charCodeAt(_string_index + 1 | 0);
            if (_bind$3 >= 56320 && _bind$3 <= 57343) {
              _decoded_next_string_index = _string_index + 2 | 0;
              _decoded_char = _M0MPC13int3Int16unsafe__to__char((((Math.imul(_bind$2 - 55296 | 0, 1024) | 0) + _bind$3 | 0) - 56320 | 0) + 65536 | 0);
              break _L;
            } else {
              _decoded_next_string_index = _string_index + 1 | 0;
              _decoded_char = _M0MPC13int3Int16unsafe__to__char(_bind$2);
              break _L;
            }
          } else {
            _decoded_next_string_index = _string_index + 1 | 0;
            _decoded_char = _M0MPC13int3Int16unsafe__to__char(_bind$2);
            break _L;
          }
        }
        if (_M0MPC14char4Char20is__ascii__lowercase(_decoded_char)) {
          _M0IPB13StringBuilderPB6Logger11write__char(buf, _decoded_char - 32 | 0);
        } else {
          _M0IPB13StringBuilderPB6Logger11write__char(buf, _decoded_char);
        }
        _tmp = _decoded_next_string_index;
        continue;
      } else {
        break;
      }
    }
    return _M0MPB13StringBuilder10to__string(buf);
  }
}
function _M0IPC16string6StringPB12ToStringView16to__string__view(self) {
  return new _M0TPC16string10StringView(self, 0, self.length);
}
function _M0FPB19join__string__viewsGsE(parts, separator) {
  if ((parts.end - parts.start | 0) === 0) {
    return "";
  } else {
    if ((parts.end - parts.start | 0) === 1) {
      const _one = parts.buf[parts.start];
      return _M0MPC16string10StringView9to__owned(_M0IPC16string6StringPB12ToStringView16to__string__view(_one));
    } else {
      const _first = parts.buf[parts.start];
      const _x_buf = parts.buf;
      const _x_start = 1 + parts.start | 0;
      const _x_end = parts.end;
      const separator$2 = _M0MPC16string10StringView9to__owned(separator);
      let result = _M0MPC16string10StringView9to__owned(_M0IPC16string6StringPB12ToStringView16to__string__view(_first));
      const _bind = _x_end - _x_start | 0;
      let _tmp = 0;
      while (true) {
        const _ = _tmp;
        if (_ < _bind) {
          const part = _x_buf[_x_start + _ | 0];
          result = `${result}${separator$2}`;
          result = `${result}${_M0MPC16string10StringView9to__owned(_M0IPC16string6StringPB12ToStringView16to__string__view(part))}`;
          _tmp = _ + 1 | 0;
          continue;
        } else {
          break;
        }
      }
      return result;
    }
  }
}
function _M0MPC16string6String9to__array(self) {
  const chars = _M0MPC15array5Array13Array_2einnerGcE(self.length);
  const _bind = self.length;
  let _tmp = 0;
  while (true) {
    const _string_index = _tmp;
    if (_string_index < _bind) {
      let _decoded_next_string_index;
      let _decoded_char;
      _L: {
        const _bind$2 = self.charCodeAt(_string_index);
        if (_bind$2 >= 55296 && _bind$2 <= 56319 && (_string_index + 1 | 0) < _bind) {
          const _bind$3 = self.charCodeAt(_string_index + 1 | 0);
          if (_bind$3 >= 56320 && _bind$3 <= 57343) {
            _decoded_next_string_index = _string_index + 2 | 0;
            _decoded_char = _M0MPC13int3Int16unsafe__to__char((((Math.imul(_bind$2 - 55296 | 0, 1024) | 0) + _bind$3 | 0) - 56320 | 0) + 65536 | 0);
            break _L;
          } else {
            _decoded_next_string_index = _string_index + 1 | 0;
            _decoded_char = _M0MPC13int3Int16unsafe__to__char(_bind$2);
            break _L;
          }
        } else {
          _decoded_next_string_index = _string_index + 1 | 0;
          _decoded_char = _M0MPC13int3Int16unsafe__to__char(_bind$2);
          break _L;
        }
      }
      _M0MPC15array5Array4pushGcE(chars, _decoded_char);
      _tmp = _decoded_next_string_index;
      continue;
    } else {
      break;
    }
  }
  return chars;
}
function _M0IPC13int3IntPB4Show10to__string(self) {
  return _M0MPC13int3Int18to__string_2einner(self, 10);
}
function _M0MPC15array9ArrayView4joinGsE(self, separator) {
  return _M0FPB19join__string__viewsGsE(self, separator);
}
function _M0IPC16option6OptionPB2Eq5equalGUiiEE(self, other) {
  if (self === undefined) {
    return other === undefined;
  } else {
    const _Some = self;
    const _x = _Some;
    if (other === undefined) {
      return false;
    } else {
      const _Some$2 = other;
      const _y = _Some$2;
      return _M0IPC15tuple6Tuple2PB2Eq5equalGiiE(_x, _y);
    }
  }
}
function _M0MPC16option6Option6unwrapGRPB5EntryGsRPC14json4JsonEE(self) {
  if (self === undefined) {
    return $panic();
  } else {
    const _Some = self;
    return _Some;
  }
}
function _M0MPC16option6Option10unwrap__orGcE(self, default$$) {
  if (self === -1) {
    return default$$;
  } else {
    const _Some = self;
    const _t = _Some;
    return _t;
  }
}
function _M0FPB21calc__grow__threshold(capacity) {
  if (16 === 0) {
    $panic();
  }
  const _tmp = Math.imul(capacity / 16 | 0, 13) | 0;
  if (16 === 0) {
    $panic();
  }
  if (16 === 0) {
    $panic();
  }
  return _tmp + ((Math.imul(capacity % 16 | 0, 13) | 0) / 16 | 0) | 0;
}
function _M0MPC13int3Int20next__power__of__two(self) {
  if (self >= 0) {
    if (self <= 1) {
      return 1;
    }
    if (self > 1073741824) {
      return 1073741824;
    }
    return (2147483647 >> (Math.clz32(self - 1 | 0) - 1 | 0)) + 1 | 0;
  } else {
    return $panic();
  }
}
function _M0FPB8new__mapGssE(capacity) {
  const capacity$2 = _M0MPC13int3Int20next__power__of__two(capacity);
  const _bind = capacity$2 - 1 | 0;
  const _bind$2 = _M0FPB21calc__grow__threshold(capacity$2);
  const _bind$3 = $make_array_len_and_init(capacity$2, undefined);
  const _bind$4 = undefined;
  return new _M0TPB3MapGssE(_bind$3, 0, capacity$2, _bind, _bind$2, _bind$4, -1);
}
function _M0FPB21capacity__for__length(length) {
  if (length <= _M0FPB21calc__grow__threshold(1073741824)) {
    let capacity = _M0MPC13int3Int20next__power__of__two(length);
    if (length > _M0FPB21calc__grow__threshold(capacity)) {
      capacity = Math.imul(capacity, 2) | 0;
    }
    return capacity;
  } else {
    return $panic("Map capacity overflow");
  }
}
function _M0MPC13int3Int3max(self, other) {
  return self > other ? self : other;
}
function _M0MPB3Map20add__entry__to__tailGsRPC14json4JsonE(self, idx, entry) {
  const _bind = self.tail;
  if (_bind === -1) {
    self.head = entry;
  } else {
    const _tmp = self.entries;
    _M0MPC16option6Option6unwrapGRPB5EntryGsRPC14json4JsonEE(_bind >>> 0 < _tmp.length ? _tmp[_bind] : $oob()).next = entry;
  }
  self.tail = idx;
  self.entries[idx] = entry;
  self.size = self.size + 1 | 0;
}
function _M0MPB3Map10set__entryGsRPC14json4JsonE(self, entry, new_idx) {
  const _bind = entry.next;
  if (_bind === undefined) {
    self.tail = new_idx;
  } else {
    const _Some = _bind;
    const _next = _Some;
    _next.prev = new_idx;
  }
  self.entries[new_idx] = entry;
}
function _M0MPB3Map10push__awayGsRPC14json4JsonE(self, idx, entry) {
  let _tmp = entry.psl + 1 | 0;
  let _tmp$2 = (idx + 1 | 0) & self.capacity_mask;
  let _tmp$3 = entry;
  while (true) {
    const psl = _tmp;
    const idx$2 = _tmp$2;
    const entry$2 = _tmp$3;
    const _bind = self.entries[idx$2];
    if (_bind === undefined) {
      entry$2.psl = psl;
      _M0MPB3Map10set__entryGsRPC14json4JsonE(self, entry$2, idx$2);
      return;
    } else {
      const _Some = _bind;
      const _curr_entry = _Some;
      if (psl > _curr_entry.psl) {
        entry$2.psl = psl;
        _M0MPB3Map10set__entryGsRPC14json4JsonE(self, entry$2, idx$2);
        _tmp = _curr_entry.psl + 1 | 0;
        _tmp$2 = (idx$2 + 1 | 0) & self.capacity_mask;
        _tmp$3 = _curr_entry;
        continue;
      } else {
        _tmp = psl + 1 | 0;
        _tmp$2 = (idx$2 + 1 | 0) & self.capacity_mask;
        continue;
      }
    }
  }
}
function _M0MPB3Map20rehash__place__entryGsRPC14json4JsonE(self, outer) {
  const hash = outer.hash;
  let _tmp = 0;
  let _tmp$2 = hash & self.capacity_mask;
  while (true) {
    const psl = _tmp;
    const idx = _tmp$2;
    const _bind = self.entries[idx];
    if (_bind === undefined) {
      outer.psl = psl;
      outer.prev = self.tail;
      _M0MPB3Map20add__entry__to__tailGsRPC14json4JsonE(self, idx, outer);
      return undefined;
    } else {
      const _Some = _bind;
      const _curr = _Some;
      if (psl > _curr.psl) {
        _M0MPB3Map10push__awayGsRPC14json4JsonE(self, idx, _curr);
        outer.psl = psl;
        outer.prev = self.tail;
        _M0MPB3Map20add__entry__to__tailGsRPC14json4JsonE(self, idx, outer);
        return undefined;
      } else {
        _tmp = psl + 1 | 0;
        _tmp$2 = (idx + 1 | 0) & self.capacity_mask;
        continue;
      }
    }
  }
}
function _M0MPB3Map4growGsRPC14json4JsonE(self) {
  const old_head = self.head;
  const new_capacity = self.capacity << 1;
  self.entries = $make_array_len_and_init(new_capacity, undefined);
  self.capacity = new_capacity;
  self.capacity_mask = new_capacity - 1 | 0;
  self.grow_at = _M0FPB21calc__grow__threshold(self.capacity);
  self.size = 0;
  self.head = undefined;
  self.tail = -1;
  let _tmp = old_head;
  while (true) {
    const x = _tmp;
    if (x === undefined) {
      return;
    } else {
      const _Some = x;
      const _e = _Some;
      const next_in_chain = _e.next;
      _e.next = undefined;
      _M0MPB3Map20rehash__place__entryGsRPC14json4JsonE(self, _e);
      _tmp = next_in_chain;
      continue;
    }
  }
}
function _M0MPB3Map15set__with__hashGsRPC14json4JsonE(self, key, value, hash) {
  let _tmp = 0;
  let _tmp$2 = hash & self.capacity_mask;
  while (true) {
    const psl = _tmp;
    const idx = _tmp$2;
    const _bind = self.entries[idx];
    if (_bind === undefined) {
      if (self.size >= self.grow_at) {
        _M0MPB3Map4growGsRPC14json4JsonE(self);
        _tmp = 0;
        _tmp$2 = hash & self.capacity_mask;
        continue;
      }
      const _bind$2 = self.tail;
      const _bind$3 = undefined;
      const entry = new _M0TPB5EntryGsRPC14json4JsonE(_bind$2, _bind$3, psl, hash, key, value);
      _M0MPB3Map20add__entry__to__tailGsRPC14json4JsonE(self, idx, entry);
      return undefined;
    } else {
      const _Some = _bind;
      const _curr_entry = _Some;
      if (_curr_entry.hash === hash && _curr_entry.key === key) {
        _curr_entry.value = value;
        return undefined;
      }
      if (psl > _curr_entry.psl) {
        if (self.size >= self.grow_at) {
          _M0MPB3Map4growGsRPC14json4JsonE(self);
          _tmp = 0;
          _tmp$2 = hash & self.capacity_mask;
          continue;
        }
        _M0MPB3Map10push__awayGsRPC14json4JsonE(self, idx, _curr_entry);
        const _bind$2 = self.tail;
        const _bind$3 = undefined;
        const entry = new _M0TPB5EntryGsRPC14json4JsonE(_bind$2, _bind$3, psl, hash, key, value);
        _M0MPB3Map20add__entry__to__tailGsRPC14json4JsonE(self, idx, entry);
        return undefined;
      }
      _tmp = psl + 1 | 0;
      _tmp$2 = (idx + 1 | 0) & self.capacity_mask;
      continue;
    }
  }
}
function _M0MPB3Map15set__with__hashGssE(self, key, value, hash) {
  let _tmp = 0;
  let _tmp$2 = hash & self.capacity_mask;
  while (true) {
    const psl = _tmp;
    const idx = _tmp$2;
    const _bind = self.entries[idx];
    if (_bind === undefined) {
      if (self.size >= self.grow_at) {
        _M0MPB3Map4growGsRPC14json4JsonE(self);
        _tmp = 0;
        _tmp$2 = hash & self.capacity_mask;
        continue;
      }
      const _bind$2 = self.tail;
      const _bind$3 = undefined;
      const entry = new _M0TPB5EntryGssE(_bind$2, _bind$3, psl, hash, key, value);
      _M0MPB3Map20add__entry__to__tailGsRPC14json4JsonE(self, idx, entry);
      return undefined;
    } else {
      const _Some = _bind;
      const _curr_entry = _Some;
      if (_curr_entry.hash === hash && _curr_entry.key === key) {
        _curr_entry.value = value;
        return undefined;
      }
      if (psl > _curr_entry.psl) {
        if (self.size >= self.grow_at) {
          _M0MPB3Map4growGsRPC14json4JsonE(self);
          _tmp = 0;
          _tmp$2 = hash & self.capacity_mask;
          continue;
        }
        _M0MPB3Map10push__awayGsRPC14json4JsonE(self, idx, _curr_entry);
        const _bind$2 = self.tail;
        const _bind$3 = undefined;
        const entry = new _M0TPB5EntryGssE(_bind$2, _bind$3, psl, hash, key, value);
        _M0MPB3Map20add__entry__to__tailGsRPC14json4JsonE(self, idx, entry);
        return undefined;
      }
      _tmp = psl + 1 | 0;
      _tmp$2 = (idx + 1 | 0) & self.capacity_mask;
      continue;
    }
  }
}
function _M0MPB3Map3setGsRPC14json4JsonE(self, key, value) {
  _M0MPB3Map15set__with__hashGsRPC14json4JsonE(self, key, value, _M0IPC16string6StringPB4Hash4hash(key));
}
function _M0MPB3Map3setGssE(self, key, value) {
  _M0MPB3Map15set__with__hashGssE(self, key, value, _M0IPC16string6StringPB4Hash4hash(key));
}
function _M0MPB3Map3MapGssE(arr, capacity) {
  const length = arr.end - arr.start | 0;
  let capacity$2;
  if (capacity === undefined) {
    capacity$2 = length === 0 ? 8 : _M0FPB21capacity__for__length(length);
  } else {
    const _Some = capacity;
    const _capacity = _Some;
    capacity$2 = _capacity >= 0 ? _M0FPB21capacity__for__length(_M0MPC13int3Int3max(_capacity, length)) : $panic("capacity must be non-negative");
  }
  const m = _M0FPB8new__mapGssE(capacity$2);
  const _bind = arr.end - arr.start | 0;
  let _tmp = 0;
  while (true) {
    const _ = _tmp;
    if (_ < _bind) {
      const e = arr.buf[arr.start + _ | 0];
      _M0MPB3Map3setGssE(m, e._0, e._1);
      _tmp = _ + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  return m;
}
function _M0MPB3Map3MapGsRPC14json4JsonE(arr, capacity) {
  const length = arr.end - arr.start | 0;
  let capacity$2;
  if (capacity === undefined) {
    capacity$2 = length === 0 ? 8 : _M0FPB21capacity__for__length(length);
  } else {
    const _Some = capacity;
    const _capacity = _Some;
    capacity$2 = _capacity >= 0 ? _M0FPB21capacity__for__length(_M0MPC13int3Int3max(_capacity, length)) : $panic("capacity must be non-negative");
  }
  const m = _M0FPB8new__mapGssE(capacity$2);
  const _bind = arr.end - arr.start | 0;
  let _tmp = 0;
  while (true) {
    const _ = _tmp;
    if (_ < _bind) {
      const e = arr.buf[arr.start + _ | 0];
      _M0MPB3Map3setGsRPC14json4JsonE(m, e._0, e._1);
      _tmp = _ + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  return m;
}
function _M0MPB3Map9is__emptyGsRPC14json4JsonE(self) {
  return self.size === 0;
}
function _M0MPB3Map4iterGsRPC14json4JsonE(self) {
  const curr_entry = new _M0TPB8MutLocalGORPB5EntryGsRPC14json4JsonEE(self.head);
  const len = self.size;
  const remaining = new _M0TPB8MutLocalGiE(len);
  return _M0MPB4Iter4IterGUsRPC14json4JsonEE(() => {
    _L: {
      if (remaining.val > 0) {
        const _bind = curr_entry.val;
        if (_bind === undefined) {
          break _L;
        } else {
          const _Some = _bind;
          const _x = _Some;
          const _key = _x.key;
          const _value = _x.value;
          const _next = _x.next;
          curr_entry.val = _next;
          remaining.val = remaining.val - 1 | 0;
          return { _0: _key, _1: _value };
        }
      } else {
        break _L;
      }
    }
    return undefined;
  }, len);
}
function _M0MPC15array5Array9is__emptyGRPC14json4JsonE(self) {
  return self.len === 0;
}
function _M0MPC13int3Int8to__char(self) {
  _L: {
    if (self >= 0 && self <= 55295) {
      break _L;
    } else {
      if (self >= 57344 && self <= 1114111) {
        break _L;
      } else {
        return -1;
      }
    }
  }
  return self;
}
function _M0IPC16string6StringPB4Hash4hash(self) {
  let acc = (_M0FPB4seed >>> 0) + (374761393 >>> 0) | 0;
  const _bind = self.length;
  let _tmp = 0;
  while (true) {
    const i = _tmp;
    if (i < _bind) {
      acc = (acc >>> 0) + (4 >>> 0) | 0;
      const v = self.charCodeAt(i);
      acc = _M0FPB13consume4__acc(acc, v);
      _tmp = i + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  return _M0FPB13finalize__acc(acc);
}
function _M0MPC16double6Double10is__finite(self) {
  return self >= _M0FPB18double__min__value && self <= _M0FPB18double__max__value;
}
function _M0IPC16double6DoublePB4Show10to__string(self) {
  return String(self);
}
function _M0MPC15array5Array2atGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(self, index) {
  const len = self.len;
  return index >= 0 && index < len ? _M0MPC15array5Array6bufferGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(self)[index] : $panic();
}
function _M0MPC15array5Array2atGcE(self, index) {
  const len = self.len;
  return index >= 0 && index < len ? _M0MPC15array5Array6bufferGcE(self)[index] : $panic();
}
function _M0MPC15array5Array2atGiE(self, index) {
  const len = self.len;
  return index >= 0 && index < len ? _M0MPC15array5Array6bufferGiE(self)[index] : $panic();
}
function _M0MPC15array5Array2atGbE(self, index) {
  const len = self.len;
  return index >= 0 && index < len ? _M0MPC15array5Array6bufferGbE(self)[index] : $panic();
}
function _M0MPC15array5Array19exact__view_2einnerGcE(self, start, end) {
  const len = self.len;
  let end$2;
  if (end === undefined) {
    end$2 = len;
  } else {
    const _Some = end;
    const _end = _Some;
    end$2 = _end;
  }
  return start >= 0 && (start <= end$2 && end$2 <= len) ? new _M0TPB9ArrayViewGcE(_M0MPC15array5Array6bufferGcE(self), start, end$2) : $panic("View index out of bounds");
}
function _M0MPC15array5Array3setGUssEE(self, index, value) {
  const len = self.len;
  if (index >= 0 && index < len) {
    _M0MPC15array5Array6bufferGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(self)[index] = value;
    return;
  } else {
    $panic();
    return;
  }
}
function _M0MPC15array5Array3setGiE(self, index, value) {
  const len = self.len;
  if (index >= 0 && index < len) {
    _M0MPC15array5Array6bufferGiE(self)[index] = value;
    return;
  } else {
    $panic();
    return;
  }
}
function _M0MPC15array5Array3popGiE(self) {
  const len = self.len;
  if (len === 0) {
    return undefined;
  } else {
    const index = len - 1 | 0;
    const v = self.buf[index];
    self.len = index;
    return v;
  }
}
function _M0MPC15array5Array3popGRPC14json10WriteFrameE(self) {
  const len = self.len;
  if (len === 0) {
    return undefined;
  } else {
    const index = len - 1 | 0;
    const v = self.buf[index];
    self.len = index;
    return v;
  }
}
function _M0MPC15array5Array3popGbE(self) {
  const len = self.len;
  if (len === 0) {
    return -1;
  } else {
    const index = len - 1 | 0;
    const v = self.buf[index];
    self.len = index;
    return v;
  }
}
function _M0IPC15array5ArrayPB2Eq5equalGsE(self, other) {
  const self_len = self.len;
  const other_len = other.len;
  if (self_len === other_len) {
    let _tmp = 0;
    while (true) {
      const i = _tmp;
      if (i < self_len) {
        if (self.buf[i] === other.buf[i]) {
        } else {
          return false;
        }
        _tmp = i + 1 | 0;
        continue;
      } else {
        return true;
      }
    }
  } else {
    return false;
  }
}
function _M0MPC15array5Array8containsGsE(self, value) {
  const _bind = self.len;
  const _bind$2 = self.buf;
  let _tmp = 0;
  while (true) {
    const _ = _tmp;
    if (_ < _bind) {
      const v = _bind$2[_];
      if (v === value) {
        return true;
      }
      _tmp = _ + 1 | 0;
      continue;
    } else {
      return false;
    }
  }
}
function _M0MPC15array5Array4joinGsE(self, separator) {
  return _M0MPC15array9ArrayView4joinGsE(new _M0TPB9ArrayViewGsE(self.buf, 0, self.len), separator);
}
function _M0MPC14json4Json5array(array) {
  return new _M0DTPC14json4Json5Array(array);
}
function _M0MPC14json4Json6object(object) {
  return new _M0DTPC14json4Json6Object(object);
}
function _M0MPC14json4Json6number(number, repr) {
  return new _M0DTPC14json4Json6Number(number, repr);
}
function _M0MPC14json4Json6string(string) {
  return new _M0DTPC14json4Json6String(string);
}
function _M0MPC14json4Json7boolean(boolean) {
  return boolean ? _M0DTPC14json4Json4True__ : _M0DTPC14json4Json5False__;
}
function _M0MPC14json4Json4JsonGdE(value) {
  return _M0IPC16double6DoublePC14json6ToJson8to__json(value);
}
function _M0IPC16double6DoublePC14json6ToJson8to__json(self) {
  return self !== self ? _M0MPC14json4Json6string("NaN") : self > $i64_reinterpret_f64(9218868437227405311n) ? _M0MPC14json4Json6string("Infinity") : self < $i64_reinterpret_f64(18442240474082181119n) ? _M0MPC14json4Json6string("-Infinity") : _M0MPC14json4Json6number(self, undefined);
}
function _M0FPC14json19needs__escape__unit(code, escape_slash) {
  return code === 34 || (code === 92 || (code < 32 || escape_slash && code === 47));
}
function _M0FPC14json21first__escape__scalar(str, escape_slash, start, end) {
  let _tmp = start;
  while (true) {
    const i = _tmp;
    if (i < end) {
      if (_M0FPC14json19needs__escape__unit(str.charCodeAt(i), escape_slash)) {
        return i;
      }
      _tmp = i + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  return end;
}
function _M0FPC14json13first__escape(str, escape_slash) {
  return _M0FPC14json21first__escape__scalar(str, escape_slash, 0, str.length);
}
function _M0FPC14json13write__escape(buf, code) {
  switch (code) {
    case 34: {
      _M0IPB13StringBuilderPB6Logger13write__string(buf, "\\\"");
      return;
    }
    case 92: {
      _M0IPB13StringBuilderPB6Logger13write__string(buf, "\\\\");
      return;
    }
    case 47: {
      _M0IPB13StringBuilderPB6Logger13write__string(buf, "\\/");
      return;
    }
    case 10: {
      _M0IPB13StringBuilderPB6Logger13write__string(buf, "\\n");
      return;
    }
    case 13: {
      _M0IPB13StringBuilderPB6Logger13write__string(buf, "\\r");
      return;
    }
    case 8: {
      _M0IPB13StringBuilderPB6Logger13write__string(buf, "\\b");
      return;
    }
    case 9: {
      _M0IPB13StringBuilderPB6Logger13write__string(buf, "\\t");
      return;
    }
    case 12: {
      _M0IPB13StringBuilderPB6Logger13write__string(buf, "\\f");
      return;
    }
    default: {
      _M0IPB13StringBuilderPB6Logger13write__string(buf, "\\u00");
      _M0MPB13StringBuilder13write__objectGsE(buf, _M0MPC14byte4Byte7to__hex(code & 255));
      return;
    }
  }
}
function _M0FPC14json14write__escaped(buf, str, escape_slash) {
  const first = _M0FPC14json13first__escape(str, escape_slash);
  if (first === str.length) {
    _M0IPB13StringBuilderPB6Logger13write__string(buf, str);
    return undefined;
  }
  let run_start = 0;
  const _bind = str.length;
  let _tmp = first;
  while (true) {
    const i = _tmp;
    if (i < _bind) {
      const code = str.charCodeAt(i);
      if (_M0FPC14json19needs__escape__unit(code, escape_slash)) {
        _M0IPB13StringBuilderPB6Logger11write__view(buf, _M0MPC16string6String19exact__view_2einner(str, run_start, i));
        _M0FPC14json13write__escape(buf, code);
        run_start = i + 1 | 0;
      }
      _tmp = i + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  _M0IPB13StringBuilderPB6Logger11write__view(buf, _M0MPC16string6String19exact__view_2einner(str, run_start, undefined));
}
function _M0FPC14json13write__indent(buf, cache, level, indent) {
  while (true) {
    if (cache.len <= level) {
      if (cache.len >= 1) {
        const _bind = cache.len - 1 | 0;
        const _last = cache.buf[_bind];
        _M0MPC15array5Array4pushGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(cache, `${_last}${_M0MPC16string6String6repeat(" ", indent)}`);
      } else {
        _M0MPC15array5Array4pushGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(cache, "\n");
      }
      continue;
    } else {
      break;
    }
  }
  if (level < 0 || level >= cache.len) {
    $panic();
  }
  _M0IPB13StringBuilderPB6Logger13write__string(buf, cache.buf[level]);
}
function _M0MPC14json4Json17stringify_2einner(self, escape_slash, indent, replacer) {
  const buf = _M0MPB13StringBuilder21StringBuilder_2einner(0);
  const indent_cache = new _M0TPB5ArrayGsE([], 0);
  const stack = new _M0TPB5ArrayGRPC14json10WriteFrameE([], 0);
  let depth = 0;
  let _tmp = self;
  _L: while (true) {
    const x = _tmp;
    if (x === undefined) {
      if (stack.len === 0) {
        break;
      } else {
        const _bind = stack.len - 1 | 0;
        const _x = stack.buf[_bind];
        if (_x.$tag === 0) {
          const _Array = _x;
          const _arr = _Array._0;
          const _i = _Array._1;
          if (_i < _arr.len) {
            if (_i < 0 || _i >= _arr.len) {
              $panic();
            }
            const element = _arr.buf[_i];
            _Array._1 = _i + 1 | 0;
            if (_i > 0) {
              _M0IPB13StringBuilderPB6Logger11write__char(buf, 44);
              if (indent > 0) {
                _M0FPC14json13write__indent(buf, indent_cache, depth, indent);
              }
            }
            _tmp = element;
            continue;
          } else {
            depth = depth - 1 | 0;
            _M0MPC15array5Array3popGRPC14json10WriteFrameE(stack);
            if (indent > 0) {
              _M0FPC14json13write__indent(buf, indent_cache, depth, indent);
            }
            _M0IPB13StringBuilderPB6Logger11write__char(buf, 93);
            _tmp = undefined;
            continue;
          }
        } else {
          const _Object = _x;
          const _iterator = _Object._0;
          const _first = _Object._1;
          const _bind$2 = _M0MPB4Iter4nextGUsRPC14json4JsonEE(_iterator);
          if (_bind$2 === undefined) {
            depth = depth - 1 | 0;
            _M0MPC15array5Array3popGRPC14json10WriteFrameE(stack);
            if (indent > 0 && !_first) {
              _M0FPC14json13write__indent(buf, indent_cache, depth, indent);
            }
            _M0IPB13StringBuilderPB6Logger11write__char(buf, 125);
            _tmp = undefined;
            continue;
          } else {
            const _Some = _bind$2;
            const _x$2 = _Some;
            const _k = _x$2._0;
            const _v = _x$2._1;
            let v2 = _v;
            if (replacer === undefined) {
            } else {
              const _Some$2 = replacer;
              const _replacer = _Some$2;
              const _func = _replacer.f;
              const _bind$3 = _func(_k, _v);
              if (_bind$3 === undefined) {
                _tmp = undefined;
                continue;
              } else {
                const _Some$3 = _bind$3;
                const _v$2 = _Some$3;
                v2 = _v$2;
              }
            }
            if (!_first) {
              _M0IPB13StringBuilderPB6Logger11write__char(buf, 44);
            }
            if (indent > 0) {
              _M0FPC14json13write__indent(buf, indent_cache, depth, indent);
            }
            _M0IPB13StringBuilderPB6Logger11write__char(buf, 34);
            _M0FPC14json14write__escaped(buf, _k, escape_slash);
            _M0IPB13StringBuilderPB6Logger13write__string(buf, "\":");
            if (indent > 0) {
              _M0IPB13StringBuilderPB6Logger11write__char(buf, 32);
            }
            _Object._1 = false;
            _tmp = v2;
            continue;
          }
        }
      }
    } else {
      const _Some = x;
      const _value = _Some;
      switch (_value.$tag) {
        case 6: {
          const _Object = _value;
          const _members = _Object._0;
          if (_M0MPB3Map9is__emptyGsRPC14json4JsonE(_members)) {
            _M0IPB13StringBuilderPB6Logger13write__string(buf, "{}");
          } else {
            depth = depth + 1 | 0;
            _M0IPB13StringBuilderPB6Logger11write__char(buf, 123);
            _M0MPC15array5Array4pushGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(stack, new _M0DTPC14json10WriteFrame6Object(_M0MPB3Map4iterGsRPC14json4JsonE(_members), true));
          }
          break;
        }
        case 5: {
          const _Array = _value;
          const _arr = _Array._0;
          if (_M0MPC15array5Array9is__emptyGRPC14json4JsonE(_arr)) {
            _M0IPB13StringBuilderPB6Logger13write__string(buf, "[]");
          } else {
            depth = depth + 1 | 0;
            _M0IPB13StringBuilderPB6Logger11write__char(buf, 91);
            if (indent > 0) {
              _M0FPC14json13write__indent(buf, indent_cache, depth, indent);
            }
            _M0MPC15array5Array4pushGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(stack, new _M0DTPC14json10WriteFrame5Array(_arr, 0));
          }
          break;
        }
        case 4: {
          const _String = _value;
          const _s = _String._0;
          _M0IPB13StringBuilderPB6Logger11write__char(buf, 34);
          _M0FPC14json14write__escaped(buf, _s, escape_slash);
          _M0IPB13StringBuilderPB6Logger11write__char(buf, 34);
          break;
        }
        case 3: {
          const _Number = _value;
          const _n = _Number._0;
          const _repr = _Number._1;
          if (_repr === undefined) {
            if (!_M0MPC16double6Double10is__finite(_n)) {
              _tmp = _M0MPC14json4Json4JsonGdE(_n);
              continue _L;
            } else {
              _M0MPB13StringBuilder13write__objectGdE(buf, _n);
            }
          } else {
            const _Some$2 = _repr;
            const _r = _Some$2;
            _M0IPB13StringBuilderPB6Logger13write__string(buf, _r);
          }
          break;
        }
        case 1: {
          _M0IPB13StringBuilderPB6Logger13write__string(buf, "true");
          break;
        }
        case 2: {
          _M0IPB13StringBuilderPB6Logger13write__string(buf, "false");
          break;
        }
        default: {
          _M0IPB13StringBuilderPB6Logger13write__string(buf, "null");
        }
      }
      _tmp = undefined;
      continue;
    }
  }
  return _M0MPB13StringBuilder10to__string(buf);
}
function _M0IP311vicTop_2dcw10vsql_2dmbt4core7DepKindPB2Eq5equal(_x_1376, _x_1377) {
  switch (_x_1376) {
    case 0: {
      if (_x_1377 === 0) {
        return true;
      } else {
        return false;
      }
    }
    case 1: {
      if (_x_1377 === 1) {
        return true;
      } else {
        return false;
      }
    }
    case 2: {
      if (_x_1377 === 2) {
        return true;
      } else {
        return false;
      }
    }
    case 3: {
      if (_x_1377 === 3) {
        return true;
      } else {
        return false;
      }
    }
    case 4: {
      if (_x_1377 === 4) {
        return true;
      } else {
        return false;
      }
    }
    case 5: {
      if (_x_1377 === 5) {
        return true;
      } else {
        return false;
      }
    }
    default: {
      if (_x_1377 === 6) {
        return true;
      } else {
        return false;
      }
    }
  }
}
function _M0FP311vicTop_2dcw10vsql_2dmbt4core9is__ident(s) {
  if (_M0MPC16string6String9is__empty(s)) {
    return false;
  }
  const n = s.length;
  const i = new _M0TPB8MutLocalGiE(0);
  while (true) {
    if (i.val < n) {
      const _tmp = i.val;
      const c = _tmp >>> 0 < s.length ? s.charCodeAt(_tmp) : $oob();
      const alpha = c >= 65 && c <= 90 || c >= 97 && c <= 122;
      const digit = c >= 48 && c <= 57;
      const ok = i.val === 0 ? alpha || c === 95 : alpha || (digit || c === 95);
      if (!ok) {
        return false;
      }
      i.val = i.val + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  return true;
}
function _M0FP311vicTop_2dcw10vsql_2dmbt4core16is__ident__chain(chain) {
  if (_M0MPC16string6String9is__empty(chain)) {
    return false;
  }
  const _it = _M0MPC16string6String5split(chain, new _M0TPC16string10StringView(".", 0, 1));
  while (true) {
    let part;
    _L: {
      const _bind = _M0MPB4Iter4nextGUsRPC14json4JsonEE(_it);
      if (_bind === undefined) {
        break;
      } else {
        const _Some = _bind;
        const _part = _Some;
        part = _part;
        break _L;
      }
    }
    if (!_M0FP311vicTop_2dcw10vsql_2dmbt4core9is__ident(_M0MPC16string10StringView9to__owned(_M0MPC16string10StringView4trim(part, undefined)))) {
      return false;
    }
    continue;
  }
  return true;
}
function _M0FP311vicTop_2dcw10vsql_2dmbt4core17split__ws__tokens(s) {
  const out = new _M0TPB5ArrayGsE([], 0);
  const n = s.length;
  const start = new _M0TPB8MutLocalGiE(0);
  const i = new _M0TPB8MutLocalGiE(0);
  while (true) {
    if (i.val < n) {
      let _tmp;
      const _tmp$2 = i.val;
      if ((_tmp$2 >>> 0 < s.length ? s.charCodeAt(_tmp$2) : $oob()) === 32) {
        _tmp = true;
      } else {
        const _tmp$3 = i.val;
        _tmp = (_tmp$3 >>> 0 < s.length ? s.charCodeAt(_tmp$3) : $oob()) === 9;
      }
      if (_tmp) {
        if (i.val > start.val) {
          _M0MPC15array5Array4pushGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(out, _M0MPC16string10StringView9to__owned(_M0MPC16string6String21clamped__view_2einner(s, start.val, i.val)));
        }
        start.val = i.val + 1 | 0;
      }
      i.val = i.val + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  if (n > start.val) {
    _M0MPC15array5Array4pushGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(out, _M0MPC16string10StringView9to__owned(_M0MPC16string6String21clamped__view_2einner(s, start.val, undefined)));
  }
  return out;
}
function _M0MP311vicTop_2dcw10vsql_2dmbt4core9VsqlError9VsqlError(code, line, message) {
  return new _M0TP311vicTop_2dcw10vsql_2dmbt4core9VsqlError(code, line, message);
}
function _M0FP311vicTop_2dcw10vsql_2dmbt4core22parse__transform__spec(spec, line) {
  if (_M0MPC16string6String11has__prefix(spec, new _M0TPC16string10StringView("py:", 0, 3))) {
    const body = _M0MPC16string10StringView9to__owned(_M0MPC16string10StringView4trim(_M0MPC16string6String21clamped__view_2einner(spec, 3, undefined), undefined));
    const dot = new _M0TPB8MutLocalGiE(-1);
    const i = new _M0TPB8MutLocalGiE(0);
    while (true) {
      if (i.val < body.length) {
        const _tmp = i.val;
        if ((_tmp >>> 0 < body.length ? body.charCodeAt(_tmp) : $oob()) === 46) {
          dot.val = i.val;
        }
        i.val = i.val + 1 | 0;
        continue;
      } else {
        break;
      }
    }
    if (dot.val < 0) {
      return new _M0DTPB6ResultGRP311vicTop_2dcw10vsql_2dmbt4core15TransformParsedRP311vicTop_2dcw10vsql_2dmbt4core9VsqlErrorE3Err(_M0MP311vicTop_2dcw10vsql_2dmbt4core9VsqlError9VsqlError("E_TRANSFORM_PARAM", line, `--@transform py form requires \`py:<module>.<func>\`: ${spec}`));
    }
    const mod_path = _M0MPC16string10StringView9to__owned(_M0MPC16string10StringView4trim(_M0MPC16string6String21clamped__view_2einner(body, 0, dot.val), undefined));
    const func = _M0MPC16string10StringView9to__owned(_M0MPC16string10StringView4trim(_M0MPC16string6String21clamped__view_2einner(body, dot.val + 1 | 0, undefined), undefined));
    if (!_M0FP311vicTop_2dcw10vsql_2dmbt4core16is__ident__chain(mod_path) || !_M0FP311vicTop_2dcw10vsql_2dmbt4core16is__ident__chain(func)) {
      return new _M0DTPB6ResultGRP311vicTop_2dcw10vsql_2dmbt4core15TransformParsedRP311vicTop_2dcw10vsql_2dmbt4core9VsqlErrorE3Err(_M0MP311vicTop_2dcw10vsql_2dmbt4core9VsqlError9VsqlError("E_TRANSFORM_PARAM", line, `--@transform py module/func must be identifier chains: ${spec}`));
    }
    return new _M0DTPB6ResultGRP311vicTop_2dcw10vsql_2dmbt4core15TransformParsedRP311vicTop_2dcw10vsql_2dmbt4core9VsqlErrorE2Ok(new _M0TP311vicTop_2dcw10vsql_2dmbt4core15TransformParsed("py", mod_path, func, "", "", ""));
  }
  const col = new _M0TPB8MutLocalGsE("");
  const dtype = new _M0TPB8MutLocalGsE("");
  const as_name = new _M0TPB8MutLocalGsE("");
  const _bind = _M0FP311vicTop_2dcw10vsql_2dmbt4core17split__ws__tokens(spec);
  const _bind$2 = _bind.len;
  const _bind$3 = _bind.buf;
  let _tmp = 0;
  while (true) {
    const _ = _tmp;
    if (_ < _bind$2) {
      const tok = _bind$3[_];
      _L: {
        const t = _M0MPC16string10StringView9to__owned(_M0MPC16string6String4trim(tok, undefined));
        if (_M0MPC16string6String9is__empty(t)) {
          break _L;
        }
        let p;
        _L$2: {
          const _bind$4 = _M0MPC16string6String4find(t, new _M0TPC16string10StringView("=", 0, 1));
          if (_bind$4 === undefined) {
            return new _M0DTPB6ResultGRP311vicTop_2dcw10vsql_2dmbt4core15TransformParsedRP311vicTop_2dcw10vsql_2dmbt4core9VsqlErrorE3Err(_M0MP311vicTop_2dcw10vsql_2dmbt4core9VsqlError9VsqlError("E_TRANSFORM_PARAM", line, `--@transform expects \`key=value\` tokens: ${t}`));
          } else {
            const _Some = _bind$4;
            const _p = _Some;
            p = _p;
            break _L$2;
          }
        }
        const key = _M0MPC16string10StringView9to__owned(_M0MPC16string10StringView4trim(_M0MPC16string6String21clamped__view_2einner(t, 0, p), undefined));
        const value = _M0MPC16string10StringView9to__owned(_M0MPC16string10StringView4trim(_M0MPC16string6String21clamped__view_2einner(t, p + 1 | 0, undefined), undefined));
        if (key === "col") {
          if (_M0MPC16string6String9is__empty(value)) {
            return new _M0DTPB6ResultGRP311vicTop_2dcw10vsql_2dmbt4core15TransformParsedRP311vicTop_2dcw10vsql_2dmbt4core9VsqlErrorE3Err(_M0MP311vicTop_2dcw10vsql_2dmbt4core9VsqlError9VsqlError("E_TRANSFORM_VALUE", line, "--@transform col requires a non-empty column name"));
          }
          col.val = value;
        } else {
          if (key === "type") {
            if (!_M0MPC16string6String9is__empty(dtype.val) || !_M0MPC16string6String9is__empty(as_name.val)) {
              return new _M0DTPB6ResultGRP311vicTop_2dcw10vsql_2dmbt4core15TransformParsedRP311vicTop_2dcw10vsql_2dmbt4core9VsqlErrorE3Err(_M0MP311vicTop_2dcw10vsql_2dmbt4core9VsqlError9VsqlError("E_TRANSFORM_PARAM", line, "--@transform `type` and `as` are mutually exclusive"));
            }
            if (_M0MPC16string6String9is__empty(value)) {
              return new _M0DTPB6ResultGRP311vicTop_2dcw10vsql_2dmbt4core15TransformParsedRP311vicTop_2dcw10vsql_2dmbt4core9VsqlErrorE3Err(_M0MP311vicTop_2dcw10vsql_2dmbt4core9VsqlError9VsqlError("E_TRANSFORM_VALUE", line, "--@transform type requires a non-empty dtype"));
            }
            dtype.val = value;
          } else {
            if (key === "as") {
              if (!_M0MPC16string6String9is__empty(dtype.val) || !_M0MPC16string6String9is__empty(as_name.val)) {
                return new _M0DTPB6ResultGRP311vicTop_2dcw10vsql_2dmbt4core15TransformParsedRP311vicTop_2dcw10vsql_2dmbt4core9VsqlErrorE3Err(_M0MP311vicTop_2dcw10vsql_2dmbt4core9VsqlError9VsqlError("E_TRANSFORM_PARAM", line, "--@transform `type` and `as` are mutually exclusive"));
              }
              if (_M0MPC16string6String9is__empty(value)) {
                return new _M0DTPB6ResultGRP311vicTop_2dcw10vsql_2dmbt4core15TransformParsedRP311vicTop_2dcw10vsql_2dmbt4core9VsqlErrorE3Err(_M0MP311vicTop_2dcw10vsql_2dmbt4core9VsqlError9VsqlError("E_TRANSFORM_VALUE", line, "--@transform as requires a non-empty name"));
              }
              as_name.val = value;
            } else {
              return new _M0DTPB6ResultGRP311vicTop_2dcw10vsql_2dmbt4core15TransformParsedRP311vicTop_2dcw10vsql_2dmbt4core9VsqlErrorE3Err(_M0MP311vicTop_2dcw10vsql_2dmbt4core9VsqlError9VsqlError("E_TRANSFORM_PARAM", line, `--@transform unknown key: ${key}`));
            }
          }
        }
        break _L;
      }
      _tmp = _ + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  if (_M0MPC16string6String9is__empty(col.val)) {
    return new _M0DTPB6ResultGRP311vicTop_2dcw10vsql_2dmbt4core15TransformParsedRP311vicTop_2dcw10vsql_2dmbt4core9VsqlErrorE3Err(_M0MP311vicTop_2dcw10vsql_2dmbt4core9VsqlError9VsqlError("E_TRANSFORM_VALUE", line, `--@transform col form requires \`col=<name>\`: ${spec}`));
  }
  return new _M0DTPB6ResultGRP311vicTop_2dcw10vsql_2dmbt4core15TransformParsedRP311vicTop_2dcw10vsql_2dmbt4core9VsqlErrorE2Ok(new _M0TP311vicTop_2dcw10vsql_2dmbt4core15TransformParsed("col", "", "", col.val, dtype.val, as_name.val));
}
function _M0FP311vicTop_2dcw10vsql_2dmbt4core10join__with(parts, sep) {
  const sb = _M0MPB13StringBuilder21StringBuilder_2einner(8);
  const i = new _M0TPB8MutLocalGiE(0);
  const _bind = parts.len;
  const _bind$2 = parts.buf;
  let _tmp = 0;
  while (true) {
    const _ = _tmp;
    if (_ < _bind) {
      const p = _bind$2[_];
      if (i.val > 0) {
        _M0IPB13StringBuilderPB6Logger13write__string(sb, sep);
      }
      _M0IPB13StringBuilderPB6Logger13write__string(sb, p);
      i.val = i.val + 1 | 0;
      _tmp = _ + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  return _M0MPB13StringBuilder10to__string(sb);
}
function _M0FP311vicTop_2dcw10vsql_2dmbt4core9split__by(s, sep) {
  const out = new _M0TPB5ArrayGsE([], 0);
  const sl = sep.length;
  if (sl === 0) {
    _M0MPC15array5Array4pushGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(out, s);
    return out;
  }
  const start = new _M0TPB8MutLocalGiE(0);
  const len = s.length;
  const i = new _M0TPB8MutLocalGiE(0);
  while (true) {
    if (i.val <= (len - sl | 0)) {
      if (_M0IPC16string10StringViewPB2Eq5equal(_M0MPC16string6String21clamped__view_2einner(s, i.val, i.val + sl | 0), new _M0TPC16string10StringView(sep, 0, sep.length))) {
        _M0MPC15array5Array4pushGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(out, _M0MPC16string10StringView9to__owned(_M0MPC16string6String21clamped__view_2einner(s, start.val, i.val)));
        start.val = i.val + sl | 0;
        i.val = i.val + sl | 0;
      } else {
        i.val = i.val + 1 | 0;
      }
      continue;
    } else {
      break;
    }
  }
  _M0MPC15array5Array4pushGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(out, _M0MPC16string10StringView9to__owned(_M0MPC16string6String21clamped__view_2einner(s, start.val, undefined)));
  return out;
}
function _M0FP311vicTop_2dcw10vsql_2dmbt4core15str__parse__int(s) {
  const len = s.length;
  if (len === 0) {
    return undefined;
  }
  const i = new _M0TPB8MutLocalGiE(0);
  const neg = new _M0TPB8MutLocalGbE(false);
  if ((0 >>> 0 < s.length ? s.charCodeAt(0) : $oob()) === 45) {
    neg.val = true;
    i.val = 1;
  }
  const val = new _M0TPB8MutLocalGiE(0);
  const has_digit = new _M0TPB8MutLocalGbE(false);
  const limit = 2147483647;
  while (true) {
    if (i.val < len) {
      const _tmp = i.val;
      const c = _tmp >>> 0 < s.length ? s.charCodeAt(_tmp) : $oob();
      if (c >= 48 && c <= 57) {
        const d = c - 48 | 0;
        const _tmp$2 = val.val;
        if (10 === 0) {
          $panic();
        }
        if (_tmp$2 > ((limit - d | 0) / 10 | 0)) {
          return undefined;
        }
        val.val = (Math.imul(val.val, 10) | 0) + d | 0;
        has_digit.val = true;
      } else {
        return undefined;
      }
      i.val = i.val + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  if (!has_digit.val) {
    return undefined;
  }
  return neg.val ? -val.val | 0 : val.val;
}
function _M0FP311vicTop_2dcw10vsql_2dmbt4core11trim__chars(chars, left, right) {
  const l = new _M0TPB8MutLocalGiE(0);
  const r = new _M0TPB8MutLocalGiE(_M0MPC15array5Array6lengthGcE(chars));
  if (left) {
    while (true) {
      if (l.val < r.val) {
        const c = _M0MPC15array5Array2atGcE(chars, l.val);
        if (c === 32 || (c === 9 || (c === 10 || c === 13))) {
          l.val = l.val + 1 | 0;
        } else {
          break;
        }
        continue;
      } else {
        break;
      }
    }
  }
  if (right) {
    while (true) {
      if (r.val > l.val) {
        const c = _M0MPC15array5Array2atGcE(chars, r.val - 1 | 0);
        if (c === 32 || (c === 9 || (c === 10 || c === 13))) {
          r.val = r.val - 1 | 0;
        } else {
          break;
        }
        continue;
      } else {
        break;
      }
    }
  }
  const out = new _M0TPB5ArrayGcE([], 0);
  const i = new _M0TPB8MutLocalGiE(l.val);
  while (true) {
    if (i.val < r.val) {
      _M0MPC15array5Array4pushGcE(out, _M0MPC15array5Array2atGcE(chars, i.val));
      i.val = i.val + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  return out;
}
function _M0FP311vicTop_2dcw10vsql_2dmbt4core15eval__str__func(name, args) {
  _L: {
    _L$2: {
      switch (name) {
        case "upper": {
          if (_M0MPC15array5Array6lengthGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(args) !== 1) {
            return new _M0DTPB6ResultGsRP311vicTop_2dcw10vsql_2dmbt4core12StrFuncErrorE3Err(new _M0DTP311vicTop_2dcw10vsql_2dmbt4core12StrFuncError8ArgCount(name, 1));
          }
          const r = _M0MPC16string6String9to__upper(_M0MPC15array5Array2atGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(args, 0));
          return new _M0DTPB6ResultGsRP311vicTop_2dcw10vsql_2dmbt4core12StrFuncErrorE2Ok(r);
        }
        case "lower": {
          if (_M0MPC15array5Array6lengthGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(args) !== 1) {
            return new _M0DTPB6ResultGsRP311vicTop_2dcw10vsql_2dmbt4core12StrFuncErrorE3Err(new _M0DTP311vicTop_2dcw10vsql_2dmbt4core12StrFuncError8ArgCount(name, 1));
          }
          const r$2 = _M0MPC16string6String9to__lower(_M0MPC15array5Array2atGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(args, 0));
          return new _M0DTPB6ResultGsRP311vicTop_2dcw10vsql_2dmbt4core12StrFuncErrorE2Ok(r$2);
        }
        case "trim": {
          if (_M0MPC15array5Array6lengthGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(args) !== 1) {
            return new _M0DTPB6ResultGsRP311vicTop_2dcw10vsql_2dmbt4core12StrFuncErrorE3Err(new _M0DTP311vicTop_2dcw10vsql_2dmbt4core12StrFuncError8ArgCount(name, 1));
          }
          const r$3 = _M0IPC16string6StringPB4Show10to__string(_M0MPC16string6String11from__array(_M0MPC15array5Array19exact__view_2einnerGcE(_M0FP311vicTop_2dcw10vsql_2dmbt4core11trim__chars(_M0MPC16string6String9to__array(_M0MPC15array5Array2atGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(args, 0)), true, true), 0, undefined)));
          return new _M0DTPB6ResultGsRP311vicTop_2dcw10vsql_2dmbt4core12StrFuncErrorE2Ok(r$3);
        }
        case "ltrim": {
          if (_M0MPC15array5Array6lengthGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(args) !== 1) {
            return new _M0DTPB6ResultGsRP311vicTop_2dcw10vsql_2dmbt4core12StrFuncErrorE3Err(new _M0DTP311vicTop_2dcw10vsql_2dmbt4core12StrFuncError8ArgCount(name, 1));
          }
          const r$4 = _M0IPC16string6StringPB4Show10to__string(_M0MPC16string6String11from__array(_M0MPC15array5Array19exact__view_2einnerGcE(_M0FP311vicTop_2dcw10vsql_2dmbt4core11trim__chars(_M0MPC16string6String9to__array(_M0MPC15array5Array2atGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(args, 0)), true, false), 0, undefined)));
          return new _M0DTPB6ResultGsRP311vicTop_2dcw10vsql_2dmbt4core12StrFuncErrorE2Ok(r$4);
        }
        case "rtrim": {
          if (_M0MPC15array5Array6lengthGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(args) !== 1) {
            return new _M0DTPB6ResultGsRP311vicTop_2dcw10vsql_2dmbt4core12StrFuncErrorE3Err(new _M0DTP311vicTop_2dcw10vsql_2dmbt4core12StrFuncError8ArgCount(name, 1));
          }
          const r$5 = _M0IPC16string6StringPB4Show10to__string(_M0MPC16string6String11from__array(_M0MPC15array5Array19exact__view_2einnerGcE(_M0FP311vicTop_2dcw10vsql_2dmbt4core11trim__chars(_M0MPC16string6String9to__array(_M0MPC15array5Array2atGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(args, 0)), false, true), 0, undefined)));
          return new _M0DTPB6ResultGsRP311vicTop_2dcw10vsql_2dmbt4core12StrFuncErrorE2Ok(r$5);
        }
        case "length": {
          if (_M0MPC15array5Array6lengthGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(args) !== 1) {
            return new _M0DTPB6ResultGsRP311vicTop_2dcw10vsql_2dmbt4core12StrFuncErrorE3Err(new _M0DTP311vicTop_2dcw10vsql_2dmbt4core12StrFuncError8ArgCount(name, 1));
          }
          const r$6 = _M0MPC13int3Int18to__string_2einner(_M0MPC16string6String20char__length_2einner(_M0MPC15array5Array2atGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(args, 0), 0, undefined), 10);
          return new _M0DTPB6ResultGsRP311vicTop_2dcw10vsql_2dmbt4core12StrFuncErrorE2Ok(r$6);
        }
        case "replace": {
          if (_M0MPC15array5Array6lengthGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(args) !== 3) {
            return new _M0DTPB6ResultGsRP311vicTop_2dcw10vsql_2dmbt4core12StrFuncErrorE3Err(new _M0DTP311vicTop_2dcw10vsql_2dmbt4core12StrFuncError8ArgCount(name, 3));
          }
          const _tmp = _M0MPC15array5Array2atGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(args, 0);
          const _bind = _M0MPC15array5Array2atGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(args, 1);
          const _tmp$2 = new _M0TPC16string10StringView(_bind, 0, _bind.length);
          const _bind$2 = _M0MPC15array5Array2atGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(args, 2);
          const r$7 = _M0MPC16string6String12replace__all(_tmp, _tmp$2, new _M0TPC16string10StringView(_bind$2, 0, _bind$2.length));
          return new _M0DTPB6ResultGsRP311vicTop_2dcw10vsql_2dmbt4core12StrFuncErrorE2Ok(r$7);
        }
        case "split": {
          if (_M0MPC15array5Array6lengthGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(args) !== 2) {
            return new _M0DTPB6ResultGsRP311vicTop_2dcw10vsql_2dmbt4core12StrFuncErrorE3Err(new _M0DTP311vicTop_2dcw10vsql_2dmbt4core12StrFuncError8ArgCount(name, 2));
          }
          if (_M0MPC16string6String9is__empty(_M0MPC15array5Array2atGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(args, 1))) {
            return new _M0DTPB6ResultGsRP311vicTop_2dcw10vsql_2dmbt4core12StrFuncErrorE3Err(new _M0DTP311vicTop_2dcw10vsql_2dmbt4core12StrFuncError6BadArg("split", "separator must not be empty"));
          }
          const parts = _M0FP311vicTop_2dcw10vsql_2dmbt4core9split__by(_M0MPC15array5Array2atGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(args, 0), _M0MPC15array5Array2atGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(args, 1));
          const r$8 = _M0FP311vicTop_2dcw10vsql_2dmbt4core10join__with(parts, ",");
          return new _M0DTPB6ResultGsRP311vicTop_2dcw10vsql_2dmbt4core12StrFuncErrorE2Ok(r$8);
        }
        case "concat": {
          if (_M0MPC15array5Array6lengthGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(args) < 1) {
            return new _M0DTPB6ResultGsRP311vicTop_2dcw10vsql_2dmbt4core12StrFuncErrorE3Err(new _M0DTP311vicTop_2dcw10vsql_2dmbt4core12StrFuncError8ArgCount(name, 1));
          }
          const sb = _M0MPB13StringBuilder21StringBuilder_2einner(8);
          const _bind$3 = args.len;
          const _bind$4 = args.buf;
          let _tmp$3 = 0;
          while (true) {
            const _ = _tmp$3;
            if (_ < _bind$3) {
              const a = _bind$4[_];
              _M0IPB13StringBuilderPB6Logger13write__string(sb, a);
              _tmp$3 = _ + 1 | 0;
              continue;
            } else {
              break;
            }
          }
          const r$9 = _M0MPB13StringBuilder10to__string(sb);
          return new _M0DTPB6ResultGsRP311vicTop_2dcw10vsql_2dmbt4core12StrFuncErrorE2Ok(r$9);
        }
        case "format": {
          break _L$2;
        }
        case "sprintf": {
          break _L$2;
        }
        case "join": {
          if (_M0MPC15array5Array6lengthGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(args) !== 2) {
            return new _M0DTPB6ResultGsRP311vicTop_2dcw10vsql_2dmbt4core12StrFuncErrorE3Err(new _M0DTP311vicTop_2dcw10vsql_2dmbt4core12StrFuncError8ArgCount(name, 2));
          }
          const parts$2 = _M0FP311vicTop_2dcw10vsql_2dmbt4core9split__by(_M0MPC15array5Array2atGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(args, 0), ",");
          const r$10 = _M0FP311vicTop_2dcw10vsql_2dmbt4core10join__with(parts$2, _M0MPC15array5Array2atGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(args, 1));
          return new _M0DTPB6ResultGsRP311vicTop_2dcw10vsql_2dmbt4core12StrFuncErrorE2Ok(r$10);
        }
        case "pad": {
          break _L;
        }
        case "pad_left": {
          break _L;
        }
        case "pad_right": {
          if (_M0MPC15array5Array6lengthGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(args) !== 2) {
            return new _M0DTPB6ResultGsRP311vicTop_2dcw10vsql_2dmbt4core12StrFuncErrorE3Err(new _M0DTP311vicTop_2dcw10vsql_2dmbt4core12StrFuncError8ArgCount(name, 2));
          }
          const pw = _M0FP311vicTop_2dcw10vsql_2dmbt4core15str__parse__int(_M0MPC15array5Array2atGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(args, 1));
          let w;
          if (pw === undefined) {
            return new _M0DTPB6ResultGsRP311vicTop_2dcw10vsql_2dmbt4core12StrFuncErrorE3Err(new _M0DTP311vicTop_2dcw10vsql_2dmbt4core12StrFuncError6BadArg(name, "width must be an integer"));
          } else {
            const _Some = pw;
            const _v = _Some;
            w = _v;
          }
          if (w > 1000000) {
            return new _M0DTPB6ResultGsRP311vicTop_2dcw10vsql_2dmbt4core12StrFuncErrorE3Err(new _M0DTP311vicTop_2dcw10vsql_2dmbt4core12StrFuncError6BadArg(name, "width exceeds the 1000000-character output limit"));
          }
          const s = _M0MPC15array5Array2atGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(args, 0);
          const sl = _M0MPC16string6String20char__length_2einner(s, 0, undefined);
          if (sl >= w) {
            return new _M0DTPB6ResultGsRP311vicTop_2dcw10vsql_2dmbt4core12StrFuncErrorE2Ok(s);
          } else {
            const fill = w - sl | 0;
            const sb$2 = _M0MPB13StringBuilder21StringBuilder_2einner(8);
            _M0IPB13StringBuilderPB6Logger13write__string(sb$2, s);
            const i = new _M0TPB8MutLocalGiE(0);
            while (true) {
              if (i.val < fill) {
                _M0IPB13StringBuilderPB6Logger11write__char(sb$2, 48);
                i.val = i.val + 1 | 0;
                continue;
              } else {
                break;
              }
            }
            const r$11 = _M0MPB13StringBuilder10to__string(sb$2);
            return new _M0DTPB6ResultGsRP311vicTop_2dcw10vsql_2dmbt4core12StrFuncErrorE2Ok(r$11);
          }
        }
        case "repeat": {
          if (_M0MPC15array5Array6lengthGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(args) !== 2) {
            return new _M0DTPB6ResultGsRP311vicTop_2dcw10vsql_2dmbt4core12StrFuncErrorE3Err(new _M0DTP311vicTop_2dcw10vsql_2dmbt4core12StrFuncError8ArgCount(name, 2));
          }
          const pn = _M0FP311vicTop_2dcw10vsql_2dmbt4core15str__parse__int(_M0MPC15array5Array2atGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(args, 1));
          let n;
          if (pn === undefined) {
            return new _M0DTPB6ResultGsRP311vicTop_2dcw10vsql_2dmbt4core12StrFuncErrorE3Err(new _M0DTP311vicTop_2dcw10vsql_2dmbt4core12StrFuncError6BadArg(name, "count must be an integer"));
          } else {
            const _Some = pn;
            const _v = _Some;
            n = _v;
          }
          const s$2 = _M0MPC15array5Array2atGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(args, 0);
          if (n > 0 && BigInt.asIntN(64, BigInt.asUintN(64, BigInt.asUintN(64, BigInt(_M0MPC16string6String20char__length_2einner(s$2, 0, undefined))) * BigInt.asUintN(64, BigInt(n)))) > BigInt.asIntN(64, 1000000n)) {
            return new _M0DTPB6ResultGsRP311vicTop_2dcw10vsql_2dmbt4core12StrFuncErrorE3Err(new _M0DTP311vicTop_2dcw10vsql_2dmbt4core12StrFuncError6BadArg(name, "repeated length exceeds the 1000000-character output limit"));
          }
          const sb$2 = _M0MPB13StringBuilder21StringBuilder_2einner(8);
          const i = new _M0TPB8MutLocalGiE(0);
          while (true) {
            if (i.val < n) {
              _M0IPB13StringBuilderPB6Logger13write__string(sb$2, s$2);
              i.val = i.val + 1 | 0;
              continue;
            } else {
              break;
            }
          }
          const r$11 = _M0MPB13StringBuilder10to__string(sb$2);
          return new _M0DTPB6ResultGsRP311vicTop_2dcw10vsql_2dmbt4core12StrFuncErrorE2Ok(r$11);
        }
        case "substr": {
          if (_M0MPC15array5Array6lengthGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(args) < 2) {
            return new _M0DTPB6ResultGsRP311vicTop_2dcw10vsql_2dmbt4core12StrFuncErrorE3Err(new _M0DTP311vicTop_2dcw10vsql_2dmbt4core12StrFuncError8ArgCount(name, 2));
          }
          const s$3 = _M0MPC15array5Array2atGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(args, 0);
          const cps = _M0MPC16string6String9to__array(s$3);
          const sl$2 = _M0MPC15array5Array6lengthGcE(cps);
          const ps = _M0FP311vicTop_2dcw10vsql_2dmbt4core15str__parse__int(_M0MPC15array5Array2atGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(args, 1));
          let start;
          if (ps === undefined) {
            return new _M0DTPB6ResultGsRP311vicTop_2dcw10vsql_2dmbt4core12StrFuncErrorE3Err(new _M0DTP311vicTop_2dcw10vsql_2dmbt4core12StrFuncError6BadArg(name, "start must be an integer"));
          } else {
            const _Some = ps;
            const _v = _Some;
            start = _v;
          }
          let n$2;
          if (_M0MPC15array5Array6lengthGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(args) > 2) {
            const _bind$5 = _M0FP311vicTop_2dcw10vsql_2dmbt4core15str__parse__int(_M0MPC15array5Array2atGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(args, 2));
            if (_bind$5 === undefined) {
              return new _M0DTPB6ResultGsRP311vicTop_2dcw10vsql_2dmbt4core12StrFuncErrorE3Err(new _M0DTP311vicTop_2dcw10vsql_2dmbt4core12StrFuncError6BadArg(name, "length must be an integer"));
            } else {
              const _Some = _bind$5;
              const _v = _Some;
              if (_v >= 0) {
                n$2 = _v;
              } else {
                return new _M0DTPB6ResultGsRP311vicTop_2dcw10vsql_2dmbt4core12StrFuncErrorE3Err(new _M0DTP311vicTop_2dcw10vsql_2dmbt4core12StrFuncError6BadArg(name, "length must be non-negative"));
              }
            }
          } else {
            n$2 = -1;
          }
          const st = start < 0 ? sl$2 + start | 0 : start;
          if (st < 0 || st > sl$2) {
            const r$12 = "";
            return new _M0DTPB6ResultGsRP311vicTop_2dcw10vsql_2dmbt4core12StrFuncErrorE2Ok(r$12);
          }
          const n$3 = n$2 < 0 ? sl$2 - st | 0 : n$2;
          const remaining = sl$2 - st | 0;
          const n$4 = n$3 > remaining ? remaining : n$3;
          const en = st + n$4 | 0;
          const sb$3 = _M0MPB13StringBuilder21StringBuilder_2einner(8);
          const k = new _M0TPB8MutLocalGiE(st);
          while (true) {
            if (k.val < en) {
              _M0IPB13StringBuilderPB6Logger11write__char(sb$3, _M0MPC15array5Array2atGcE(cps, k.val));
              k.val = k.val + 1 | 0;
              continue;
            } else {
              break;
            }
          }
          const r$12 = _M0MPB13StringBuilder10to__string(sb$3);
          return new _M0DTPB6ResultGsRP311vicTop_2dcw10vsql_2dmbt4core12StrFuncErrorE2Ok(r$12);
        }
        case "contains": {
          if (_M0MPC15array5Array6lengthGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(args) !== 2) {
            return new _M0DTPB6ResultGsRP311vicTop_2dcw10vsql_2dmbt4core12StrFuncErrorE3Err(new _M0DTP311vicTop_2dcw10vsql_2dmbt4core12StrFuncError8ArgCount(name, 2));
          }
          let r$13;
          const _tmp$4 = _M0MPC15array5Array2atGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(args, 0);
          const _bind$5 = _M0MPC15array5Array2atGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(args, 1);
          if (_M0MPC16string6String8contains(_tmp$4, new _M0TPC16string10StringView(_bind$5, 0, _bind$5.length))) {
            r$13 = "true";
          } else {
            r$13 = "false";
          }
          return new _M0DTPB6ResultGsRP311vicTop_2dcw10vsql_2dmbt4core12StrFuncErrorE2Ok(r$13);
        }
        case "startswith": {
          if (_M0MPC15array5Array6lengthGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(args) !== 2) {
            return new _M0DTPB6ResultGsRP311vicTop_2dcw10vsql_2dmbt4core12StrFuncErrorE3Err(new _M0DTP311vicTop_2dcw10vsql_2dmbt4core12StrFuncError8ArgCount(name, 2));
          }
          const s$4 = _M0MPC15array5Array2atGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(args, 0);
          const p = _M0MPC15array5Array2atGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(args, 1);
          const r$14 = s$4.length >= p.length && _M0IPC16string10StringViewPB2Eq5equal(_M0MPC16string6String21clamped__view_2einner(s$4, 0, p.length), new _M0TPC16string10StringView(p, 0, p.length)) ? "true" : "false";
          return new _M0DTPB6ResultGsRP311vicTop_2dcw10vsql_2dmbt4core12StrFuncErrorE2Ok(r$14);
        }
        case "endswith": {
          if (_M0MPC15array5Array6lengthGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(args) !== 2) {
            return new _M0DTPB6ResultGsRP311vicTop_2dcw10vsql_2dmbt4core12StrFuncErrorE3Err(new _M0DTP311vicTop_2dcw10vsql_2dmbt4core12StrFuncError8ArgCount(name, 2));
          }
          const s$5 = _M0MPC15array5Array2atGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(args, 0);
          const p$2 = _M0MPC15array5Array2atGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(args, 1);
          const sl$3 = s$5.length;
          const pl = p$2.length;
          const r$15 = sl$3 >= pl && _M0IPC16string10StringViewPB2Eq5equal(_M0MPC16string6String21clamped__view_2einner(s$5, sl$3 - pl | 0, undefined), new _M0TPC16string10StringView(p$2, 0, p$2.length)) ? "true" : "false";
          return new _M0DTPB6ResultGsRP311vicTop_2dcw10vsql_2dmbt4core12StrFuncErrorE2Ok(r$15);
        }
        case "indexof": {
          if (_M0MPC15array5Array6lengthGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(args) !== 2) {
            return new _M0DTPB6ResultGsRP311vicTop_2dcw10vsql_2dmbt4core12StrFuncErrorE3Err(new _M0DTP311vicTop_2dcw10vsql_2dmbt4core12StrFuncError8ArgCount(name, 2));
          }
          const _tmp$5 = _M0MPC15array5Array2atGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(args, 0);
          const _bind$6 = _M0MPC15array5Array2atGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(args, 1);
          const idx = _M0MPC16string6String4find(_tmp$5, new _M0TPC16string10StringView(_bind$6, 0, _bind$6.length));
          let r$16;
          let v;
          _L$3: {
            _L$4: {
              if (idx === undefined) {
                r$16 = "-1";
              } else {
                const _Some = idx;
                const _v = _Some;
                v = _v;
                break _L$4;
              }
              break _L$3;
            }
            r$16 = _M0MPC13int3Int18to__string_2einner(_M0MPC16string10StringView12char__length(_M0MPC16string6String21clamped__view_2einner(_M0MPC15array5Array2atGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(args, 0), 0, v)), 10);
          }
          return new _M0DTPB6ResultGsRP311vicTop_2dcw10vsql_2dmbt4core12StrFuncErrorE2Ok(r$16);
        }
        case "count": {
          if (_M0MPC15array5Array6lengthGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(args) !== 2) {
            return new _M0DTPB6ResultGsRP311vicTop_2dcw10vsql_2dmbt4core12StrFuncErrorE3Err(new _M0DTP311vicTop_2dcw10vsql_2dmbt4core12StrFuncError8ArgCount(name, 2));
          }
          const s$6 = _M0MPC15array5Array2atGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(args, 0);
          const sub = _M0MPC15array5Array2atGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(args, 1);
          const sl$4 = sub.length;
          const cnt = new _M0TPB8MutLocalGiE(0);
          if (sl$4 > 0) {
            const len = s$6.length;
            const i$2 = new _M0TPB8MutLocalGiE(0);
            while (true) {
              if (i$2.val <= (len - sl$4 | 0)) {
                if (_M0IPC16string10StringViewPB2Eq5equal(_M0MPC16string6String21clamped__view_2einner(s$6, i$2.val, i$2.val + sl$4 | 0), new _M0TPC16string10StringView(sub, 0, sub.length))) {
                  cnt.val = cnt.val + 1 | 0;
                  i$2.val = i$2.val + sl$4 | 0;
                } else {
                  i$2.val = i$2.val + 1 | 0;
                }
                continue;
              } else {
                break;
              }
            }
          }
          const r$17 = _M0MPC13int3Int18to__string_2einner(cnt.val, 10);
          return new _M0DTPB6ResultGsRP311vicTop_2dcw10vsql_2dmbt4core12StrFuncErrorE2Ok(r$17);
        }
        default: {
          return new _M0DTPB6ResultGsRP311vicTop_2dcw10vsql_2dmbt4core12StrFuncErrorE3Err(new _M0DTP311vicTop_2dcw10vsql_2dmbt4core12StrFuncError11UnknownFunc(name));
        }
      }
    }
    if (_M0MPC15array5Array6lengthGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(args) < 1) {
      return new _M0DTPB6ResultGsRP311vicTop_2dcw10vsql_2dmbt4core12StrFuncErrorE3Err(new _M0DTP311vicTop_2dcw10vsql_2dmbt4core12StrFuncError8ArgCount(name, 1));
    }
    const tmpl = _M0MPC15array5Array2atGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(args, 0);
    const sb = _M0MPB13StringBuilder21StringBuilder_2einner(8);
    const i = new _M0TPB8MutLocalGiE(0);
    const seg = new _M0TPB8MutLocalGiE(0);
    const len = tmpl.length;
    while (true) {
      if (i.val < len) {
        const _tmp = i.val;
        const c = _tmp >>> 0 < tmpl.length ? tmpl.charCodeAt(_tmp) : $oob();
        if (c === 123) {
          if (i.val > seg.val) {
            _M0MPB13StringBuilder17write__stringview(sb, _M0MPC16string6String21clamped__view_2einner(tmpl, seg.val, i.val));
          }
          const j = new _M0TPB8MutLocalGiE(i.val + 1 | 0);
          while (true) {
            let _tmp$2;
            if (j.val < len) {
              const _tmp$3 = j.val;
              _tmp$2 = (_tmp$3 >>> 0 < tmpl.length ? tmpl.charCodeAt(_tmp$3) : $oob()) !== 125;
            } else {
              _tmp$2 = false;
            }
            if (_tmp$2) {
              j.val = j.val + 1 | 0;
              continue;
            } else {
              break;
            }
          }
          if (j.val < len) {
            const idx_str = _M0MPC16string10StringView9to__owned(_M0MPC16string6String21clamped__view_2einner(tmpl, i.val + 1 | 0, j.val));
            const idx = _M0FP311vicTop_2dcw10vsql_2dmbt4core15str__parse__int(idx_str);
            _L$3: {
              _L$4: {
                let k;
                _L$5: {
                  if (idx === undefined) {
                    break _L$4;
                  } else {
                    const _Some = idx;
                    const _k = _Some;
                    if (_k >= 0 && _k < (_M0MPC15array5Array6lengthGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(args) - 1 | 0)) {
                      k = _k;
                      break _L$5;
                    } else {
                      break _L$4;
                    }
                  }
                }
                _M0IPB13StringBuilderPB6Logger13write__string(sb, _M0MPC15array5Array2atGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(args, k + 1 | 0));
                break _L$3;
              }
              _M0IPB13StringBuilderPB6Logger13write__string(sb, `{${idx_str}}`);
            }
            i.val = j.val + 1 | 0;
            seg.val = i.val;
          } else {
            _M0MPB13StringBuilder17write__stringview(sb, _M0MPC16string6String21clamped__view_2einner(tmpl, i.val, undefined));
            i.val = len;
            seg.val = len;
          }
        } else {
          i.val = i.val + 1 | 0;
        }
        continue;
      } else {
        break;
      }
    }
    if (seg.val < len) {
      _M0MPB13StringBuilder17write__stringview(sb, _M0MPC16string6String21clamped__view_2einner(tmpl, seg.val, undefined));
    }
    const r = _M0MPB13StringBuilder10to__string(sb);
    return new _M0DTPB6ResultGsRP311vicTop_2dcw10vsql_2dmbt4core12StrFuncErrorE2Ok(r);
  }
  if (_M0MPC15array5Array6lengthGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(args) !== 2) {
    return new _M0DTPB6ResultGsRP311vicTop_2dcw10vsql_2dmbt4core12StrFuncErrorE3Err(new _M0DTP311vicTop_2dcw10vsql_2dmbt4core12StrFuncError8ArgCount(name, 2));
  }
  const pw = _M0FP311vicTop_2dcw10vsql_2dmbt4core15str__parse__int(_M0MPC15array5Array2atGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(args, 1));
  let w;
  if (pw === undefined) {
    return new _M0DTPB6ResultGsRP311vicTop_2dcw10vsql_2dmbt4core12StrFuncErrorE3Err(new _M0DTP311vicTop_2dcw10vsql_2dmbt4core12StrFuncError6BadArg(name, "width must be an integer"));
  } else {
    const _Some = pw;
    const _v = _Some;
    w = _v;
  }
  if (w > 1000000) {
    return new _M0DTPB6ResultGsRP311vicTop_2dcw10vsql_2dmbt4core12StrFuncErrorE3Err(new _M0DTP311vicTop_2dcw10vsql_2dmbt4core12StrFuncError6BadArg(name, "width exceeds the 1000000-character output limit"));
  }
  const s = _M0MPC15array5Array2atGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(args, 0);
  const sl = _M0MPC16string6String20char__length_2einner(s, 0, undefined);
  if (sl >= w) {
    return new _M0DTPB6ResultGsRP311vicTop_2dcw10vsql_2dmbt4core12StrFuncErrorE2Ok(s);
  } else {
    const fill = w - sl | 0;
    const sb = _M0MPB13StringBuilder21StringBuilder_2einner(8);
    const i = new _M0TPB8MutLocalGiE(0);
    while (true) {
      if (i.val < fill) {
        _M0IPB13StringBuilderPB6Logger11write__char(sb, 48);
        i.val = i.val + 1 | 0;
        continue;
      } else {
        break;
      }
    }
    _M0IPB13StringBuilderPB6Logger13write__string(sb, s);
    const r = _M0MPB13StringBuilder10to__string(sb);
    return new _M0DTPB6ResultGsRP311vicTop_2dcw10vsql_2dmbt4core12StrFuncErrorE2Ok(r);
  }
}
function _M0FP311vicTop_2dcw10vsql_2dmbt4core18split__top__commas(s) {
  const out = new _M0TPB5ArrayGsE([], 0);
  const len = s.length;
  const start = new _M0TPB8MutLocalGiE(0);
  const depth = new _M0TPB8MutLocalGiE(0);
  const in_quote = new _M0TPB8MutLocalGbE(false);
  const i = new _M0TPB8MutLocalGiE(0);
  while (true) {
    if (i.val < len) {
      const _tmp = i.val;
      const c = _tmp >>> 0 < s.length ? s.charCodeAt(_tmp) : $oob();
      if (in_quote.val) {
        if (c === 39) {
          in_quote.val = false;
        }
      } else {
        if (c === 39) {
          in_quote.val = true;
        } else {
          if (c === 40) {
            depth.val = depth.val + 1 | 0;
          } else {
            if (c === 41) {
              depth.val = depth.val - 1 | 0;
            } else {
              if (c === 44 && depth.val === 0) {
                _M0MPC15array5Array4pushGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(out, _M0MPC16string10StringView9to__owned(_M0MPC16string10StringView4trim(_M0MPC16string6String21clamped__view_2einner(s, start.val, i.val), undefined)));
                start.val = i.val + 1 | 0;
              }
            }
          }
        }
      }
      i.val = i.val + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  _M0MPC15array5Array4pushGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(out, _M0MPC16string10StringView9to__owned(_M0MPC16string10StringView4trim(_M0MPC16string6String21clamped__view_2einner(s, start.val, undefined), undefined)));
  return out;
}
function _M0FP311vicTop_2dcw10vsql_2dmbt4core9find__var(vars, name) {
  const _bind = vars.len;
  const _bind$2 = vars.buf;
  let _tmp = 0;
  while (true) {
    const _ = _tmp;
    if (_ < _bind) {
      const _foreach_element = _bind$2[_];
      let n;
      let def;
      _L: {
        const _n = _foreach_element._0;
        const _def = _foreach_element._1;
        n = _n;
        def = _def;
        break _L;
      }
      if (n === name) {
        return def;
      }
      _tmp = _ + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  return undefined;
}
function _M0FP311vicTop_2dcw10vsql_2dmbt4core23eval__str__func__nested(name, raw_args, vars, depth) {
  const resolved = new _M0TPB5ArrayGsE([], 0);
  const _bind = raw_args.len;
  const _bind$2 = raw_args.buf;
  let _tmp = 0;
  while (true) {
    const _ = _tmp;
    if (_ < _bind) {
      const ra = _bind$2[_];
      const t = _M0MPC16string10StringView9to__owned(_M0MPC16string6String4trim(ra, undefined));
      let quoted;
      if (t.length >= 2) {
        let _tmp$2;
        if ((0 >>> 0 < t.length ? t.charCodeAt(0) : $oob()) === 39) {
          const _tmp$3 = t.length - 1 | 0;
          _tmp$2 = (_tmp$3 >>> 0 < t.length ? t.charCodeAt(_tmp$3) : $oob()) === 39;
        } else {
          _tmp$2 = false;
        }
        quoted = _tmp$2;
      } else {
        quoted = false;
      }
      if (quoted) {
        _M0MPC15array5Array4pushGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(resolved, _M0MPC16string10StringView9to__owned(_M0MPC16string6String21clamped__view_2einner(t, 1, t.length - 1 | 0)));
      } else {
        let _tmp$2;
        if (t.length >= 3) {
          let _tmp$3;
          const _tmp$4 = t.length - 1 | 0;
          if ((_tmp$4 >>> 0 < t.length ? t.charCodeAt(_tmp$4) : $oob()) === 41) {
            _tmp$3 = _M0MPC16string6String8contains(t, new _M0TPC16string10StringView("(", 0, 1));
          } else {
            _tmp$3 = false;
          }
          _tmp$2 = _tmp$3;
        } else {
          _tmp$2 = false;
        }
        if (_tmp$2) {
          let e;
          _L: {
            _L$2: {
              let v;
              _L$3: {
                const _bind$3 = _M0FP311vicTop_2dcw10vsql_2dmbt4core29eval__str__func__expr_2einner(t, vars, depth + 1 | 0);
                if (_bind$3.$tag === 1) {
                  const _Ok = _bind$3;
                  const _v = _Ok._0;
                  v = _v;
                  break _L$3;
                } else {
                  const _Err = _bind$3;
                  const _e = _Err._0;
                  e = _e;
                  break _L$2;
                }
              }
              _M0MPC15array5Array4pushGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(resolved, v);
              break _L;
            }
            return new _M0DTPB6ResultGsRP311vicTop_2dcw10vsql_2dmbt4core12StrFuncErrorE3Err(e);
          }
        } else {
          _L: {
            _L$2: {
              if (_M0FP311vicTop_2dcw10vsql_2dmbt4core9is__ident(t)) {
                let def;
                _L$3: {
                  const _bind$3 = _M0FP311vicTop_2dcw10vsql_2dmbt4core9find__var(vars, t);
                  if (_bind$3 === undefined) {
                    break _L$2;
                  } else {
                    const _Some = _bind$3;
                    const _def = _Some;
                    def = _def;
                    break _L$3;
                  }
                }
                _M0MPC15array5Array4pushGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(resolved, _M0FP311vicTop_2dcw10vsql_2dmbt4core19resolve__var__value(def, vars, depth + 1 | 0));
              } else {
                break _L$2;
              }
              break _L;
            }
            _M0MPC15array5Array4pushGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(resolved, t);
          }
        }
      }
      _tmp = _ + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  return _M0FP311vicTop_2dcw10vsql_2dmbt4core15eval__str__func(name, resolved);
}
function _M0FP311vicTop_2dcw10vsql_2dmbt4core29eval__str__func__expr_2einner(expr, vars, depth) {
  const e = _M0MPC16string10StringView9to__owned(_M0MPC16string6String4trim(expr, undefined));
  const len = e.length;
  let _tmp;
  if (len < 2) {
    _tmp = true;
  } else {
    const _tmp$2 = len - 1 | 0;
    _tmp = (_tmp$2 >>> 0 < e.length ? e.charCodeAt(_tmp$2) : $oob()) !== 41;
  }
  if (_tmp) {
    return new _M0DTPB6ResultGsRP311vicTop_2dcw10vsql_2dmbt4core12StrFuncErrorE3Err(new _M0DTP311vicTop_2dcw10vsql_2dmbt4core12StrFuncError6BadArg("expr", `not a function call: ${e}`));
  }
  const p = new _M0TPB8MutLocalGiE(-1);
  const in_quote = new _M0TPB8MutLocalGbE(false);
  const k = new _M0TPB8MutLocalGiE(0);
  while (true) {
    if (k.val < len) {
      const _tmp$2 = k.val;
      const c = _tmp$2 >>> 0 < e.length ? e.charCodeAt(_tmp$2) : $oob();
      if (in_quote.val) {
        if (c === 39) {
          in_quote.val = false;
        }
      } else {
        if (c === 39) {
          in_quote.val = true;
        } else {
          if (c === 40) {
            p.val = k.val;
            break;
          }
        }
      }
      k.val = k.val + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  if (p.val < 0) {
    return new _M0DTPB6ResultGsRP311vicTop_2dcw10vsql_2dmbt4core12StrFuncErrorE3Err(new _M0DTP311vicTop_2dcw10vsql_2dmbt4core12StrFuncError6BadArg("expr", `unbalanced parens: ${e}`));
  }
  const name = _M0MPC16string10StringView9to__owned(_M0MPC16string10StringView4trim(_M0MPC16string6String21clamped__view_2einner(e, 0, p.val), undefined));
  const args_str = _M0MPC16string10StringView9to__owned(_M0MPC16string6String21clamped__view_2einner(e, p.val + 1 | 0, len - 1 | 0));
  const args = _M0MPC16string10StringView9is__empty(_M0MPC16string6String4trim(args_str, undefined)) ? new _M0TPB5ArrayGsE([], 0) : _M0FP311vicTop_2dcw10vsql_2dmbt4core18split__top__commas(args_str);
  return _M0FP311vicTop_2dcw10vsql_2dmbt4core23eval__str__func__nested(name, args, vars, depth);
}
function _M0FP311vicTop_2dcw10vsql_2dmbt4core19resolve__var__value(def, vars, depth) {
  if (depth > 5) {
    return _M0IPC16string6StringPB4Show10to__string(def.value);
  }
  if (def.kind === "expr" && (_M0MPC16string6String8contains(def.value, new _M0TPC16string10StringView("(", 0, 1)) && _M0IPC16string10StringViewPB2Eq5equal(_M0MPC16string6String21clamped__view_2einner(def.value, def.value.length - 1 | 0, undefined), new _M0TPC16string10StringView(")", 0, 1)))) {
    const _bind = _M0FP311vicTop_2dcw10vsql_2dmbt4core29eval__str__func__expr_2einner(def.value, vars, depth + 1 | 0);
    if (_bind.$tag === 1) {
      const _Ok = _bind;
      const _v = _Ok._0;
      return _v;
    } else {
      return _M0IPC16string6StringPB4Show10to__string(def.value);
    }
  } else {
    return _M0IPC16string6StringPB4Show10to__string(def.value);
  }
}
function _M0FP311vicTop_2dcw10vsql_2dmbt4core20is__sql__ident__char(c) {
  const v = c;
  return v === 95 || (v >= 65 && v <= 90 || (v >= 97 && v <= 122 || v >= 48 && v <= 57));
}
function _M0FP311vicTop_2dcw10vsql_2dmbt4core19dollar__quote__open(s, i) {
  const n = _M0MPC16string10StringView6length(s);
  if (i >= n || _M0MPC16string10StringView2at(s, i) !== 36) {
    return undefined;
  }
  const j = new _M0TPB8MutLocalGiE(i + 1 | 0);
  if (j.val < n && _M0MPC16string10StringView2at(s, j.val) === 36) {
    return "$$";
  }
  if (j.val >= n) {
    return undefined;
  }
  const c0 = _M0MPC16string10StringView2at(s, j.val);
  const start_ok = c0 >= 65 && c0 <= 90 || (c0 >= 97 && c0 <= 122 || c0 === 95);
  if (!start_ok) {
    return undefined;
  }
  while (true) {
    if (j.val < n && _M0FP311vicTop_2dcw10vsql_2dmbt4core20is__sql__ident__char(_M0MPC16string10StringView2at(s, j.val))) {
      j.val = j.val + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  if (j.val >= n || _M0MPC16string10StringView2at(s, j.val) !== 36) {
    return undefined;
  }
  return _M0MPC16string10StringView9to__owned(_M0MPC16string10StringView21clamped__view_2einner(s, i, j.val + 1 | 0));
}
function _M0FP311vicTop_2dcw10vsql_2dmbt4core18dollar__quote__end(s, i) {
  let tag;
  _L: {
    const _bind = _M0FP311vicTop_2dcw10vsql_2dmbt4core19dollar__quote__open(s, i);
    if (_bind === undefined) {
      return undefined;
    } else {
      const _Some = _bind;
      const _tag = _Some;
      tag = _tag;
      break _L;
    }
  }
  const n = _M0MPC16string10StringView6length(s);
  const dlen = tag.length;
  const k = new _M0TPB8MutLocalGiE(i + dlen | 0);
  while (true) {
    if ((k.val + dlen | 0) <= n) {
      const m = new _M0TPB8MutLocalGiE(0);
      const same = new _M0TPB8MutLocalGbE(true);
      while (true) {
        if (m.val < dlen) {
          if (_M0MPC16string10StringView2at(s, k.val + m.val | 0) !== _M0MPC16string10StringView2at(s, i + m.val | 0)) {
            same.val = false;
            break;
          }
          m.val = m.val + 1 | 0;
          continue;
        } else {
          break;
        }
      }
      if (same.val) {
        return k.val + dlen | 0;
      }
      k.val = k.val + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  return undefined;
}
function _M0MP311vicTop_2dcw10vsql_2dmbt4core12SqlScanState7initial() {
  return new _M0TP311vicTop_2dcw10vsql_2dmbt4core12SqlScanState(0, false, false, false, false, "");
}
function _M0MP311vicTop_2dcw10vsql_2dmbt4core12SqlScanState14at__top__level(self) {
  return self.depth === 0 && (!self.squote && (!self.dquote && (!self.backtick && (!self.block && _M0MPC16string6String9is__empty(self.dollar_tag)))));
}
function _M0MP311vicTop_2dcw10vsql_2dmbt4core12SqlScanState16in__data__region(self) {
  return self.squote || (self.dquote || (self.backtick || (self.block || !_M0MPC16string6String9is__empty(self.dollar_tag))));
}
function _M0FP311vicTop_2dcw10vsql_2dmbt4core15scan__sql__line(line, st) {
  const sb = _M0MPB13StringBuilder21StringBuilder_2einner(8);
  const depth = new _M0TPB8MutLocalGiE(st.depth);
  const sq = new _M0TPB8MutLocalGbE(st.squote);
  const dq = new _M0TPB8MutLocalGbE(st.dquote);
  const bq = new _M0TPB8MutLocalGbE(st.backtick);
  const bc = new _M0TPB8MutLocalGbE(st.block);
  const dtag = new _M0TPB8MutLocalGsE(st.dollar_tag);
  const n = line.length;
  const i = new _M0TPB8MutLocalGiE(0);
  const seg = new _M0TPB8MutLocalGiE(0);
  if (!_M0MPC16string6String9is__empty(dtag.val)) {
    let p;
    _L: {
      _L$2: {
        const _bind = dtag.val;
        const _bind$2 = _M0MPC16string6String4find(line, new _M0TPC16string10StringView(_bind, 0, _bind.length));
        if (_bind$2 === undefined) {
          i.val = n;
          seg.val = n;
        } else {
          const _Some = _bind$2;
          const _p = _Some;
          p = _p;
          break _L$2;
        }
        break _L;
      }
      i.val = p + dtag.val.length | 0;
      seg.val = i.val;
      dtag.val = "";
    }
  }
  while (true) {
    if (i.val < n) {
      if (bc.val) {
        let _tmp;
        const _tmp$2 = i.val;
        if ((_tmp$2 >>> 0 < line.length ? line.charCodeAt(_tmp$2) : $oob()) === 42) {
          let _tmp$3;
          if ((i.val + 1 | 0) < n) {
            const _tmp$4 = i.val + 1 | 0;
            _tmp$3 = (_tmp$4 >>> 0 < line.length ? line.charCodeAt(_tmp$4) : $oob()) === 47;
          } else {
            _tmp$3 = false;
          }
          _tmp = _tmp$3;
        } else {
          _tmp = false;
        }
        if (_tmp) {
          bc.val = false;
          i.val = i.val + 2 | 0;
          seg.val = i.val;
          continue;
        }
        i.val = i.val + 1 | 0;
        continue;
      }
      const _tmp = i.val;
      const c = _tmp >>> 0 < line.length ? line.charCodeAt(_tmp) : $oob();
      if (sq.val) {
        if (c === 39) {
          sq.val = false;
        }
      } else {
        if (dq.val) {
          if (c === 34) {
            dq.val = false;
          }
        } else {
          if (bq.val) {
            if (c === 96) {
              bq.val = false;
            }
          } else {
            if (c === 39) {
              sq.val = true;
            } else {
              if (c === 34) {
                dq.val = true;
              } else {
                if (c === 96) {
                  bq.val = true;
                } else {
                  if (c === 36) {
                    let tag;
                    _L: {
                      _L$2: {
                        const _bind = _M0FP311vicTop_2dcw10vsql_2dmbt4core19dollar__quote__open(new _M0TPC16string10StringView(line, 0, line.length), i.val);
                        if (_bind === undefined) {
                        } else {
                          const _Some = _bind;
                          const _tag = _Some;
                          tag = _tag;
                          break _L$2;
                        }
                        break _L;
                      }
                      const after = i.val + tag.length | 0;
                      const rest = _M0MPC16string10StringView9to__owned(_M0MPC16string6String21clamped__view_2einner(line, after, n));
                      let rel;
                      _L$3: {
                        const _bind = _M0MPC16string6String4find(rest, new _M0TPC16string10StringView(tag, 0, tag.length));
                        if (_bind === undefined) {
                          _M0MPB13StringBuilder17write__stringview(sb, _M0MPC16string6String21clamped__view_2einner(line, seg.val, i.val));
                          dtag.val = tag;
                          i.val = n;
                          seg.val = n;
                          continue;
                        } else {
                          const _Some = _bind;
                          const _rel = _Some;
                          rel = _rel;
                          break _L$3;
                        }
                      }
                      _M0MPB13StringBuilder17write__stringview(sb, _M0MPC16string6String21clamped__view_2einner(line, seg.val, i.val));
                      i.val = (after + rel | 0) + tag.length | 0;
                      seg.val = i.val;
                      continue;
                    }
                  } else {
                    let _tmp$2;
                    if (c === 45) {
                      let _tmp$3;
                      if ((i.val + 1 | 0) < n) {
                        const _tmp$4 = i.val + 1 | 0;
                        _tmp$3 = (_tmp$4 >>> 0 < line.length ? line.charCodeAt(_tmp$4) : $oob()) === 45;
                      } else {
                        _tmp$3 = false;
                      }
                      _tmp$2 = _tmp$3;
                    } else {
                      _tmp$2 = false;
                    }
                    if (_tmp$2) {
                      _M0MPB13StringBuilder17write__stringview(sb, _M0MPC16string6String21clamped__view_2einner(line, seg.val, i.val));
                      seg.val = n;
                      i.val = n;
                      continue;
                    } else {
                      let _tmp$3;
                      if (c === 47) {
                        let _tmp$4;
                        if ((i.val + 1 | 0) < n) {
                          const _tmp$5 = i.val + 1 | 0;
                          _tmp$4 = (_tmp$5 >>> 0 < line.length ? line.charCodeAt(_tmp$5) : $oob()) === 42;
                        } else {
                          _tmp$4 = false;
                        }
                        _tmp$3 = _tmp$4;
                      } else {
                        _tmp$3 = false;
                      }
                      if (_tmp$3) {
                        _M0MPB13StringBuilder17write__stringview(sb, _M0MPC16string6String21clamped__view_2einner(line, seg.val, i.val));
                        bc.val = true;
                        i.val = i.val + 2 | 0;
                        seg.val = i.val;
                        continue;
                      } else {
                        if (c === 40) {
                          depth.val = depth.val + 1 | 0;
                        } else {
                          if (c === 41) {
                            depth.val = depth.val - 1 | 0;
                          }
                        }
                      }
                    }
                  }
                }
              }
            }
          }
        }
      }
      i.val = i.val + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  if (!bc.val && seg.val < n) {
    _M0MPB13StringBuilder17write__stringview(sb, _M0MPC16string6String21clamped__view_2einner(line, seg.val, n));
  }
  return { _0: _M0MPB13StringBuilder10to__string(sb), _1: new _M0TP311vicTop_2dcw10vsql_2dmbt4core12SqlScanState(depth.val, sq.val, dq.val, bq.val, bc.val, dtag.val) };
}
function _M0FP311vicTop_2dcw10vsql_2dmbt4core19count__stmt__blocks(lines) {
  const st = new _M0TPB8MutLocalGRP311vicTop_2dcw10vsql_2dmbt4core12SqlScanStateE(_M0MP311vicTop_2dcw10vsql_2dmbt4core12SqlScanState7initial());
  const count = new _M0TPB8MutLocalGiE(0);
  const buf_len = new _M0TPB8MutLocalGiE(0);
  const started = new _M0TPB8MutLocalGbE(false);
  const _bind = lines.len;
  const _bind$2 = lines.buf;
  let _tmp = 0;
  while (true) {
    const _ = _tmp;
    if (_ < _bind) {
      const l = _bind$2[_];
      let code;
      let next;
      _L: {
        const _bind$3 = _M0FP311vicTop_2dcw10vsql_2dmbt4core15scan__sql__line(l, st.val);
        const _code = _bind$3._0;
        const _next = _bind$3._1;
        code = _code;
        next = _next;
        break _L;
      }
      st.val = next;
      const is_blank = _M0MPC16string10StringView9is__empty(_M0MPC16string6String4trim(l, undefined));
      if (!is_blank) {
        started.val = true;
      }
      buf_len.val = buf_len.val + 1 | 0;
      const boundary = _M0MP311vicTop_2dcw10vsql_2dmbt4core12SqlScanState14at__top__level(st.val) && (_M0MPC16string10StringView11has__suffix(_M0MPC16string6String4trim(code, undefined), new _M0TPC16string10StringView(";", 0, 1)) || is_blank && (started.val && buf_len.val > 1));
      if (boundary) {
        count.val = count.val + 1 | 0;
        buf_len.val = 0;
        started.val = false;
      }
      _tmp = _ + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  if (buf_len.val > 0 && started.val) {
    count.val = count.val + 1 | 0;
  }
  return count.val;
}
function _M0FP311vicTop_2dcw10vsql_2dmbt4core17split__statements(text) {
  const raw = new _M0TPB5ArrayGsE([], 0);
  const n = text.length;
  const start = new _M0TPB8MutLocalGiE(0);
  const in_str = new _M0TPB8MutLocalGbE(false);
  const in_ident = new _M0TPB8MutLocalGbE(false);
  const in_backtick = new _M0TPB8MutLocalGbE(false);
  const in_block = new _M0TPB8MutLocalGbE(false);
  const i = new _M0TPB8MutLocalGiE(0);
  while (true) {
    if (i.val < n) {
      const _tmp = i.val;
      const c = _tmp >>> 0 < text.length ? text.charCodeAt(_tmp) : $oob();
      if (in_block.val) {
        let _tmp$2;
        if (c === 42) {
          let _tmp$3;
          if ((i.val + 1 | 0) < n) {
            const _tmp$4 = i.val + 1 | 0;
            _tmp$3 = (_tmp$4 >>> 0 < text.length ? text.charCodeAt(_tmp$4) : $oob()) === 47;
          } else {
            _tmp$3 = false;
          }
          _tmp$2 = _tmp$3;
        } else {
          _tmp$2 = false;
        }
        if (_tmp$2) {
          in_block.val = false;
          i.val = i.val + 2 | 0;
          continue;
        }
      } else {
        if (in_ident.val) {
          if (c === 34) {
            let _tmp$2;
            if ((i.val + 1 | 0) < n) {
              const _tmp$3 = i.val + 1 | 0;
              _tmp$2 = (_tmp$3 >>> 0 < text.length ? text.charCodeAt(_tmp$3) : $oob()) === 34;
            } else {
              _tmp$2 = false;
            }
            if (_tmp$2) {
              i.val = i.val + 2 | 0;
              continue;
            }
            in_ident.val = false;
          }
        } else {
          if (in_str.val) {
            if (c === 39) {
              let _tmp$2;
              if ((i.val + 1 | 0) < n) {
                const _tmp$3 = i.val + 1 | 0;
                _tmp$2 = (_tmp$3 >>> 0 < text.length ? text.charCodeAt(_tmp$3) : $oob()) === 39;
              } else {
                _tmp$2 = false;
              }
              if (_tmp$2) {
                i.val = i.val + 2 | 0;
                continue;
              }
              in_str.val = false;
            }
          } else {
            if (in_backtick.val) {
              if (c === 96) {
                in_backtick.val = false;
              }
            } else {
              if (c === 39) {
                in_str.val = true;
              } else {
                if (c === 34) {
                  in_ident.val = true;
                } else {
                  if (c === 96) {
                    in_backtick.val = true;
                  } else {
                    if (c === 36) {
                      let end;
                      _L: {
                        _L$2: {
                          const _bind = _M0FP311vicTop_2dcw10vsql_2dmbt4core18dollar__quote__end(new _M0TPC16string10StringView(text, 0, text.length), i.val);
                          if (_bind === undefined) {
                          } else {
                            const _Some = _bind;
                            const _end = _Some;
                            end = _end;
                            break _L$2;
                          }
                          break _L;
                        }
                        i.val = end;
                        continue;
                      }
                    } else {
                      let _tmp$2;
                      if (c === 47) {
                        let _tmp$3;
                        if ((i.val + 1 | 0) < n) {
                          const _tmp$4 = i.val + 1 | 0;
                          _tmp$3 = (_tmp$4 >>> 0 < text.length ? text.charCodeAt(_tmp$4) : $oob()) === 42;
                        } else {
                          _tmp$3 = false;
                        }
                        _tmp$2 = _tmp$3;
                      } else {
                        _tmp$2 = false;
                      }
                      if (_tmp$2) {
                        in_block.val = true;
                        i.val = i.val + 2 | 0;
                        continue;
                      } else {
                        let _tmp$3;
                        if (c === 45) {
                          let _tmp$4;
                          if ((i.val + 1 | 0) < n) {
                            const _tmp$5 = i.val + 1 | 0;
                            _tmp$4 = (_tmp$5 >>> 0 < text.length ? text.charCodeAt(_tmp$5) : $oob()) === 45;
                          } else {
                            _tmp$4 = false;
                          }
                          _tmp$3 = _tmp$4;
                        } else {
                          _tmp$3 = false;
                        }
                        if (_tmp$3) {
                          while (true) {
                            let _tmp$4;
                            if (i.val < n) {
                              const _tmp$5 = i.val;
                              _tmp$4 = (_tmp$5 >>> 0 < text.length ? text.charCodeAt(_tmp$5) : $oob()) !== 10;
                            } else {
                              _tmp$4 = false;
                            }
                            if (_tmp$4) {
                              i.val = i.val + 1 | 0;
                              continue;
                            } else {
                              break;
                            }
                          }
                          continue;
                        } else {
                          if (c === 59) {
                            _M0MPC15array5Array4pushGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(raw, _M0MPC16string10StringView9to__owned(_M0MPC16string6String21clamped__view_2einner(text, start.val, i.val + 1 | 0)));
                            start.val = i.val + 1 | 0;
                          }
                        }
                      }
                    }
                  }
                }
              }
            }
          }
        }
      }
      i.val = i.val + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  if (start.val < n) {
    _M0MPC15array5Array4pushGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(raw, _M0MPC16string10StringView9to__owned(_M0MPC16string6String21clamped__view_2einner(text, start.val, n)));
  }
  const res = new _M0TPB5ArrayGsE([], 0);
  const _bind = raw.len;
  const _bind$2 = raw.buf;
  let _tmp = 0;
  while (true) {
    const _ = _tmp;
    if (_ < _bind) {
      const s = _bind$2[_];
      const t = _M0MPC16string10StringView9to__owned(_M0MPC16string6String4trim(s, undefined));
      const body = new _M0TPB8MutLocalGsE(t);
      while (true) {
        if (_M0MPC16string6String11has__suffix(body.val, new _M0TPC16string10StringView(";", 0, 1))) {
          body.val = _M0MPC16string10StringView9to__owned(_M0MPC16string6String21clamped__view_2einner(body.val, 0, body.val.length - 1 | 0));
          continue;
        } else {
          break;
        }
      }
      if (!_M0MPC16string6String9is__empty(_M0MPC16string10StringView9to__owned(_M0MPC16string6String4trim(body.val, undefined)))) {
        _M0MPC15array5Array4pushGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(res, t);
      }
      _tmp = _ + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  return res;
}
function _M0FP311vicTop_2dcw10vsql_2dmbt4core16split__first__ws(s) {
  const n = s.length;
  const i = new _M0TPB8MutLocalGiE(0);
  while (true) {
    if (i.val < n) {
      let _tmp;
      const _tmp$2 = i.val;
      if ((_tmp$2 >>> 0 < s.length ? s.charCodeAt(_tmp$2) : $oob()) === 32) {
        _tmp = true;
      } else {
        const _tmp$3 = i.val;
        _tmp = (_tmp$3 >>> 0 < s.length ? s.charCodeAt(_tmp$3) : $oob()) === 9;
      }
      if (_tmp) {
        return { _0: _M0MPC16string10StringView9to__owned(_M0MPC16string6String21clamped__view_2einner(s, 0, i.val)), _1: _M0MPC16string10StringView9to__owned(_M0MPC16string10StringView4trim(_M0MPC16string6String21clamped__view_2einner(s, i.val + 1 | 0, undefined), undefined)) };
      }
      i.val = i.val + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  return { _0: s, _1: "" };
}
function _M0FP311vicTop_2dcw10vsql_2dmbt4core17parse__sink__spec(spec, line) {
  let p;
  _L: {
    const _bind = _M0MPC16string6String4find(spec, new _M0TPC16string10StringView(":", 0, 1));
    if (_bind === undefined) {
      return new _M0DTPB6ResultGRP311vicTop_2dcw10vsql_2dmbt4core10SinkParsedRP311vicTop_2dcw10vsql_2dmbt4core9VsqlErrorE3Err(_M0MP311vicTop_2dcw10vsql_2dmbt4core9VsqlError9VsqlError("E_SINK_UNKNOWN", line, `--@sink requires \`endpoint:target\`: ${spec}`));
    } else {
      const _Some = _bind;
      const _p = _Some;
      p = _p;
      break _L;
    }
  }
  const endpoint = _M0MPC16string10StringView9to__owned(_M0MPC16string10StringView9to__lower(_M0MPC16string10StringView4trim(_M0MPC16string6String21clamped__view_2einner(spec, 0, p), undefined)));
  const rest = _M0MPC16string10StringView9to__owned(_M0MPC16string10StringView4trim(_M0MPC16string6String21clamped__view_2einner(spec, p + 1 | 0, undefined), undefined));
  if (_M0MPC16string6String9is__empty(endpoint)) {
    return new _M0DTPB6ResultGRP311vicTop_2dcw10vsql_2dmbt4core10SinkParsedRP311vicTop_2dcw10vsql_2dmbt4core9VsqlErrorE3Err(_M0MP311vicTop_2dcw10vsql_2dmbt4core9VsqlError9VsqlError("E_SINK_UNKNOWN", line, `--@sink requires \`endpoint:target\`: ${spec}`));
  }
  if (_M0MPC16string6String9is__empty(rest)) {
    return new _M0DTPB6ResultGRP311vicTop_2dcw10vsql_2dmbt4core10SinkParsedRP311vicTop_2dcw10vsql_2dmbt4core9VsqlErrorE3Err(_M0MP311vicTop_2dcw10vsql_2dmbt4core9VsqlError9VsqlError("E_SINK_UNKNOWN", line, `--@sink requires a non-empty target: ${spec}`));
  }
  const target = new _M0TPB8MutLocalGsE(rest);
  const params = new _M0TPB8MutLocalGsE("");
  let head;
  let tail;
  _L$2: {
    const _bind = _M0FP311vicTop_2dcw10vsql_2dmbt4core16split__first__ws(rest);
    const _head = _bind._0;
    const _tail = _bind._1;
    head = _head;
    tail = _tail;
    break _L$2;
  }
  if (_M0IP016_24default__implPB2Eq10not__equalGsE(tail, "")) {
    target.val = _M0MPC16string10StringView9to__owned(_M0MPC16string6String4trim(head, undefined));
    params.val = tail;
  }
  const mode = new _M0TPB8MutLocalGsE("");
  const algo = new _M0TPB8MutLocalGsE("");
  const name = new _M0TPB8MutLocalGsE("");
  const _bind = [];
  const extras = _M0MPB3Map3MapGssE(new _M0TPB9ArrayViewGUssEE(_bind, 0, 0), undefined);
  const _bind$2 = _M0FP311vicTop_2dcw10vsql_2dmbt4core17split__ws__tokens(params.val);
  const _bind$3 = _bind$2.len;
  const _bind$4 = _bind$2.buf;
  let _tmp = 0;
  while (true) {
    const _ = _tmp;
    if (_ < _bind$3) {
      const tok = _bind$4[_];
      _L$3: {
        const t = _M0MPC16string10StringView9to__owned(_M0MPC16string6String4trim(tok, undefined));
        if (_M0MPC16string6String9is__empty(t)) {
          break _L$3;
        }
        let p$2;
        _L$4: {
          _L$5: {
            const _bind$5 = _M0MPC16string6String4find(t, new _M0TPC16string10StringView("=", 0, 1));
            if (_bind$5 === undefined) {
              _M0MPB3Map3setGssE(extras, t, "");
            } else {
              const _Some = _bind$5;
              const _p = _Some;
              p$2 = _p;
              break _L$5;
            }
            break _L$4;
          }
          const key = _M0MPC16string10StringView9to__owned(_M0MPC16string10StringView4trim(_M0MPC16string6String21clamped__view_2einner(t, 0, p$2), undefined));
          const value = _M0MPC16string10StringView9to__owned(_M0MPC16string10StringView4trim(_M0MPC16string6String21clamped__view_2einner(t, p$2 + 1 | 0, undefined), undefined));
          if (key === "mode") {
            if (!(value === "overwrite" || value === "append")) {
              return new _M0DTPB6ResultGRP311vicTop_2dcw10vsql_2dmbt4core10SinkParsedRP311vicTop_2dcw10vsql_2dmbt4core9VsqlErrorE3Err(_M0MP311vicTop_2dcw10vsql_2dmbt4core9VsqlError9VsqlError("E_SINK_MODE", line, `--@sink mode must be overwrite|append: ${value}`));
            }
            mode.val = value;
          } else {
            if (key === "algo") {
              if (!(value === "lzma" || (value === "gzip" || value === "bz2"))) {
                return new _M0DTPB6ResultGRP311vicTop_2dcw10vsql_2dmbt4core10SinkParsedRP311vicTop_2dcw10vsql_2dmbt4core9VsqlErrorE3Err(_M0MP311vicTop_2dcw10vsql_2dmbt4core9VsqlError9VsqlError("E_SINK_MODE", line, `--@sink algo must be lzma|gzip|bz2: ${value}`));
              }
              algo.val = value;
            } else {
              if (key === "name") {
                if (_M0MPC16string6String9is__empty(value)) {
                  return new _M0DTPB6ResultGRP311vicTop_2dcw10vsql_2dmbt4core10SinkParsedRP311vicTop_2dcw10vsql_2dmbt4core9VsqlErrorE3Err(_M0MP311vicTop_2dcw10vsql_2dmbt4core9VsqlError9VsqlError("E_SINK_UNKNOWN", line, "--@sink name requires a non-empty value"));
                }
                name.val = value;
              } else {
                _M0MPB3Map3setGssE(extras, key, value);
              }
            }
          }
        }
        break _L$3;
      }
      _tmp = _ + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  if ((endpoint === "hive" || endpoint === "pg") && (!_M0MPC16string6String9is__empty(algo.val) || !_M0MPC16string6String9is__empty(name.val))) {
    return new _M0DTPB6ResultGRP311vicTop_2dcw10vsql_2dmbt4core10SinkParsedRP311vicTop_2dcw10vsql_2dmbt4core9VsqlErrorE3Err(_M0MP311vicTop_2dcw10vsql_2dmbt4core9VsqlError9VsqlError("E_SINK_UNKNOWN", line, `--@sink ${endpoint} takes only mode=overwrite|append`));
  }
  if (endpoint === "mail" && !_M0MPC16string6String9is__empty(mode.val)) {
    return new _M0DTPB6ResultGRP311vicTop_2dcw10vsql_2dmbt4core10SinkParsedRP311vicTop_2dcw10vsql_2dmbt4core9VsqlErrorE3Err(_M0MP311vicTop_2dcw10vsql_2dmbt4core9VsqlError9VsqlError("E_SINK_UNKNOWN", line, "--@sink mail takes only algo=/name= parameters"));
  }
  if (endpoint === "parquet" && (!_M0MPC16string6String9is__empty(mode.val) || (!_M0MPC16string6String9is__empty(algo.val) || !_M0MPC16string6String9is__empty(name.val)))) {
    return new _M0DTPB6ResultGRP311vicTop_2dcw10vsql_2dmbt4core10SinkParsedRP311vicTop_2dcw10vsql_2dmbt4core9VsqlErrorE3Err(_M0MP311vicTop_2dcw10vsql_2dmbt4core9VsqlError9VsqlError("E_SINK_UNKNOWN", line, "--@sink parquet takes a bare path, no parameters"));
  }
  if (endpoint === "mail" && _M0MPC16string6String9is__empty(name.val)) {
    return new _M0DTPB6ResultGRP311vicTop_2dcw10vsql_2dmbt4core10SinkParsedRP311vicTop_2dcw10vsql_2dmbt4core9VsqlErrorE3Err(_M0MP311vicTop_2dcw10vsql_2dmbt4core9VsqlError9VsqlError("E_SINK_UNKNOWN", line, "--@sink mail requires name=<file.csv>"));
  }
  return new _M0DTPB6ResultGRP311vicTop_2dcw10vsql_2dmbt4core10SinkParsedRP311vicTop_2dcw10vsql_2dmbt4core9VsqlErrorE2Ok(new _M0TP311vicTop_2dcw10vsql_2dmbt4core10SinkParsed(endpoint, target.val, mode.val, algo.val, name.val, extras));
}
function _M0FP311vicTop_2dcw10vsql_2dmbt4core18split__once__space(s) {
  let p;
  _L: {
    const _bind = _M0MPC16string6String4find(s, new _M0TPC16string10StringView(" ", 0, 1));
    if (_bind === undefined) {
      return { _0: s, _1: "" };
    } else {
      const _Some = _bind;
      const _p = _Some;
      p = _p;
      break _L;
    }
  }
  return { _0: _M0MPC16string10StringView9to__owned(_M0MPC16string6String21clamped__view_2einner(s, 0, p)), _1: _M0MPC16string10StringView9to__owned(_M0MPC16string10StringView4trim(_M0MPC16string6String21clamped__view_2einner(s, p + 1 | 0, undefined), undefined)) };
}
function _M0FP311vicTop_2dcw10vsql_2dmbt4core17parse__var__entry(t, line_no) {
  const lt = _M0MPC16string6String4find(t, new _M0TPC16string10StringView("<-", 0, 2));
  const lf = _M0MPC16string6String4find(t, new _M0TPC16string10StringView("<~", 0, 2));
  let op;
  let a;
  let b;
  _L: {
    _L$2: {
      if (lt === undefined) {
        if (lf === undefined) {
          return new _M0DTPB6ResultGUsssssERP311vicTop_2dcw10vsql_2dmbt4core9VsqlErrorE3Err(_M0MP311vicTop_2dcw10vsql_2dmbt4core9VsqlError9VsqlError("E_VAR_ENTRY", line_no, `--@var entry must be \`NAME <- 'value'\` / \`NAME <- expr\` / \`NAME <~ 'path'\`: ${t}`));
        } else {
          op = "<~";
        }
      } else {
        const _Some = lt;
        const _a = _Some;
        if (lf === undefined) {
          op = "<-";
        } else {
          const _Some$2 = lf;
          const _b = _Some$2;
          a = _a;
          b = _b;
          break _L$2;
        }
      }
      break _L;
    }
    op = a < b ? "<-" : "<~";
  }
  let name0;
  let value0;
  _L$2: {
    if (op === "<-") {
      let p;
      _L$3: {
        const _bind = _M0MPC16string6String4find(t, new _M0TPC16string10StringView("<-", 0, 2));
        if (_bind === undefined) {
          name0 = new _M0TPC16string10StringView(t, 0, t.length);
          value0 = new _M0TPC16string10StringView("", 0, 0);
          break _L$2;
        } else {
          const _Some = _bind;
          const _p = _Some;
          p = _p;
          break _L$3;
        }
      }
      name0 = _M0MPC16string6String21clamped__view_2einner(t, 0, p);
      value0 = _M0MPC16string6String21clamped__view_2einner(t, p + 2 | 0, undefined);
      break _L$2;
    } else {
      let p;
      _L$3: {
        const _bind = _M0MPC16string6String4find(t, new _M0TPC16string10StringView("<~", 0, 2));
        if (_bind === undefined) {
          name0 = new _M0TPC16string10StringView(t, 0, t.length);
          value0 = new _M0TPC16string10StringView("", 0, 0);
          break _L$2;
        } else {
          const _Some = _bind;
          const _p = _Some;
          p = _p;
          break _L$3;
        }
      }
      name0 = _M0MPC16string6String21clamped__view_2einner(t, 0, p);
      value0 = _M0MPC16string6String21clamped__view_2einner(t, p + 2 | 0, undefined);
      break _L$2;
    }
  }
  const name = _M0MPC16string10StringView9to__owned(_M0MPC16string10StringView4trim(name0, undefined));
  if (_M0MPC16string6String9is__empty(name) || !_M0FP311vicTop_2dcw10vsql_2dmbt4core9is__ident(name)) {
    return new _M0DTPB6ResultGUsssssERP311vicTop_2dcw10vsql_2dmbt4core9VsqlErrorE3Err(_M0MP311vicTop_2dcw10vsql_2dmbt4core9VsqlError9VsqlError("E_VAR_NAME", line_no, `invalid variable name: ${name}`));
  }
  const run = new _M0TPB8MutLocalGbE(false);
  const dialect = new _M0TPB8MutLocalGsE("");
  const raw = new _M0TPB8MutLocalGsE(_M0MPC16string10StringView9to__owned(_M0MPC16string10StringView4trim(value0, undefined)));
  if (_M0MPC16string6String11has__prefix(raw.val, new _M0TPC16string10StringView("@run", 0, 4))) {
    run.val = true;
    const after = new _M0TPB8MutLocalGsE(_M0MPC16string10StringView9to__owned(_M0MPC16string10StringView4trim(_M0MPC16string6String21clamped__view_2einner(raw.val, 4, undefined), undefined)));
    const suffixes = new _M0TPB5ArrayGsE(["_sqlite", "_pg", "_mysql", "_oracle", "_spark"], 5);
    const matched = new _M0TPB8MutLocalGsE("");
    const _bind = suffixes.len;
    const _bind$2 = suffixes.buf;
    let _tmp = 0;
    while (true) {
      const _ = _tmp;
      if (_ < _bind) {
        const suf = _bind$2[_];
        if (_M0MPC16string6String11has__prefix(after.val, new _M0TPC16string10StringView(suf, 0, suf.length))) {
          matched.val = suf;
        }
        _tmp = _ + 1 | 0;
        continue;
      } else {
        break;
      }
    }
    if (_M0IP016_24default__implPB2Eq10not__equalGsE(matched.val, "")) {
      dialect.val = _M0MPC16string10StringView9to__owned(_M0MPC16string6String21clamped__view_2einner(matched.val, 1, matched.val.length));
      after.val = _M0MPC16string10StringView9to__owned(_M0MPC16string10StringView4trim(_M0MPC16string6String21clamped__view_2einner(after.val, matched.val.length, undefined), undefined));
    } else {
      if (_M0IP016_24default__implPB2Eq10not__equalGsE(after.val, "") && !_M0MPC16string6String11has__prefix(after.val, new _M0TPC16string10StringView("'", 0, 1))) {
        let token;
        let head;
        let _rest;
        _L$3: {
          const _bind$3 = _M0FP311vicTop_2dcw10vsql_2dmbt4core18split__once__space(after.val);
          const _head = _bind$3._0;
          const __rest = _bind$3._1;
          head = _head;
          _rest = __rest;
          break _L$3;
        }
        token = head;
        return new _M0DTPB6ResultGUsssssERP311vicTop_2dcw10vsql_2dmbt4core9VsqlErrorE3Err(_M0MP311vicTop_2dcw10vsql_2dmbt4core9VsqlError9VsqlError("E_RUN_DIALECT", line_no, `--@run suffix is not a known dialect (sqlite|pg|mysql|oracle|spark): ${token}`));
      }
    }
    raw.val = after.val;
  }
  if (_M0MPC16string6String9is__empty(raw.val)) {
    return new _M0DTPB6ResultGUsssssERP311vicTop_2dcw10vsql_2dmbt4core9VsqlErrorE3Err(_M0MP311vicTop_2dcw10vsql_2dmbt4core9VsqlError9VsqlError("E_VAR_ENTRY", line_no, `missing value for variable ${name}`));
  }
  if (run.val && _M0MPC16string6String11has__prefix(raw.val, new _M0TPC16string10StringView("\"", 0, 1))) {
    return new _M0DTPB6ResultGUsssssERP311vicTop_2dcw10vsql_2dmbt4core9VsqlErrorE3Err(_M0MP311vicTop_2dcw10vsql_2dmbt4core9VsqlError9VsqlError("E_VAR_ENTRY", line_no, `--@run SQL must be single-quoted ('SELECT ...'); a double-quoted value keeps the quote characters in the bound value: ${raw.val}`));
  }
  let quoted;
  if (raw.val.length >= 2) {
    let _tmp;
    const _tmp$2 = raw.val;
    if ((0 >>> 0 < _tmp$2.length ? _tmp$2.charCodeAt(0) : $oob()) === 39) {
      const _tmp$3 = raw.val;
      const _tmp$4 = raw.val.length - 1 | 0;
      _tmp = (_tmp$4 >>> 0 < _tmp$3.length ? _tmp$3.charCodeAt(_tmp$4) : $oob()) === 39;
    } else {
      _tmp = false;
    }
    quoted = _tmp;
  } else {
    quoted = false;
  }
  const value = quoted ? _M0MPC16string10StringView9to__owned(_M0MPC16string6String21clamped__view_2einner(raw.val, 1, raw.val.length - 1 | 0)) : raw.val;
  const run_form = op === "<~" ? "file" : "sql";
  const kind = run.val ? "run" : op === "<~" ? "file" : quoted ? "str" : "expr";
  return new _M0DTPB6ResultGUsssssERP311vicTop_2dcw10vsql_2dmbt4core9VsqlErrorE2Ok({ _0: name, _1: value, _2: kind, _3: dialect.val, _4: run_form });
}
function _M0FP311vicTop_2dcw10vsql_2dmbt4core12split__semis(s) {
  const out = new _M0TPB5ArrayGsE([], 0);
  const len = s.length;
  const start = new _M0TPB8MutLocalGiE(0);
  const in_quote = new _M0TPB8MutLocalGbE(false);
  const i = new _M0TPB8MutLocalGiE(0);
  while (true) {
    if (i.val < len) {
      const _tmp = i.val;
      const c = _tmp >>> 0 < s.length ? s.charCodeAt(_tmp) : $oob();
      if (in_quote.val) {
        if (c === 39) {
          in_quote.val = false;
        }
      } else {
        if (c === 39) {
          in_quote.val = true;
        } else {
          if (c === 59) {
            _M0MPC15array5Array4pushGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(out, _M0MPC16string10StringView9to__owned(_M0MPC16string6String21clamped__view_2einner(s, start.val, i.val)));
            start.val = i.val + 1 | 0;
          }
        }
      }
      i.val = i.val + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  _M0MPC15array5Array4pushGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(out, _M0MPC16string10StringView9to__owned(_M0MPC16string6String21clamped__view_2einner(s, start.val, undefined)));
  return out;
}
function _M0MP311vicTop_2dcw10vsql_2dmbt4core6VarDef10with__kind(name, value, line, kind, dialect, run_form) {
  return new _M0TP311vicTop_2dcw10vsql_2dmbt4core6VarDef(name, value, line, kind, dialect, run_form);
}
function _M0FP311vicTop_2dcw10vsql_2dmbt4core19apply__var__entries(body, line_no, vars, segments) {
  const _bind = _M0FP311vicTop_2dcw10vsql_2dmbt4core12split__semis(body);
  const _bind$2 = _bind.len;
  const _bind$3 = _bind.buf;
  let _tmp = 0;
  while (true) {
    const _ = _tmp;
    if (_ < _bind$2) {
      const part = _bind$3[_];
      _L: {
        const t = _M0MPC16string10StringView9to__owned(_M0MPC16string6String4trim(part, undefined));
        if (_M0MPC16string6String9is__empty(t)) {
          break _L;
        }
        let dialect;
        let value;
        let name;
        let kind;
        let run_form;
        _L$2: {
          let e;
          _L$3: {
            const _bind$4 = _M0FP311vicTop_2dcw10vsql_2dmbt4core17parse__var__entry(t, line_no);
            if (_bind$4.$tag === 0) {
              const _Err = _bind$4;
              const _e = _Err._0;
              e = _e;
              break _L$3;
            } else {
              const _Ok = _bind$4;
              const _x = _Ok._0;
              const _name = _x._0;
              const _value = _x._1;
              const _kind = _x._2;
              const _dialect = _x._3;
              const _run_form = _x._4;
              dialect = _dialect;
              value = _value;
              name = _name;
              kind = _kind;
              run_form = _run_form;
              break _L$2;
            }
          }
          return new _M0DTPB6ResultGuRP311vicTop_2dcw10vsql_2dmbt4core9VsqlErrorE3Err(e);
        }
        let prev;
        _L$3: {
          _L$4: {
            const _bind$4 = _M0FP311vicTop_2dcw10vsql_2dmbt4core9find__var(vars, name);
            if (_bind$4 === undefined) {
            } else {
              const _Some = _bind$4;
              const _prev = _Some;
              prev = _prev;
              break _L$4;
            }
            break _L$3;
          }
          return new _M0DTPB6ResultGuRP311vicTop_2dcw10vsql_2dmbt4core9VsqlErrorE3Err(_M0MP311vicTop_2dcw10vsql_2dmbt4core9VsqlError9VsqlError("E_VAR_REDEFINE", line_no, `variable ${name} redefined (first defined at line ${_M0MPC13int3Int18to__string_2einner(prev.line, 10)})`));
        }
        _M0MPC15array5Array4pushGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(vars, { _0: name, _1: _M0MP311vicTop_2dcw10vsql_2dmbt4core6VarDef10with__kind(name, value, line_no, kind, dialect, run_form) });
        _M0MPC15array5Array4pushGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(segments, new _M0DTP311vicTop_2dcw10vsql_2dmbt4core7Segment3Var(name, value, line_no, t));
        break _L;
      }
      _tmp = _ + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  return new _M0DTPB6ResultGuRP311vicTop_2dcw10vsql_2dmbt4core9VsqlErrorE2Ok(undefined);
}
function _M0FP311vicTop_2dcw10vsql_2dmbt4core12ascii__lower(s) {
  const sb = _M0MPB13StringBuilder21StringBuilder_2einner(8);
  const _bind = s.length;
  let _tmp = 0;
  while (true) {
    const _string_index = _tmp;
    if (_string_index < _bind) {
      let _decoded_next_string_index;
      let _decoded_char;
      _L: {
        const _bind$2 = s.charCodeAt(_string_index);
        if (_bind$2 >= 55296 && _bind$2 <= 56319 && (_string_index + 1 | 0) < _bind) {
          const _bind$3 = s.charCodeAt(_string_index + 1 | 0);
          if (_bind$3 >= 56320 && _bind$3 <= 57343) {
            _decoded_next_string_index = _string_index + 2 | 0;
            _decoded_char = _M0MPC13int3Int16unsafe__to__char((((Math.imul(_bind$2 - 55296 | 0, 1024) | 0) + _bind$3 | 0) - 56320 | 0) + 65536 | 0);
            break _L;
          } else {
            _decoded_next_string_index = _string_index + 1 | 0;
            _decoded_char = _M0MPC13int3Int16unsafe__to__char(_bind$2);
            break _L;
          }
        } else {
          _decoded_next_string_index = _string_index + 1 | 0;
          _decoded_char = _M0MPC13int3Int16unsafe__to__char(_bind$2);
          break _L;
        }
      }
      const _next_string_index = _decoded_next_string_index;
      const ch = _decoded_char;
      const code = ch;
      if (code >= 65 && code <= 90) {
        _M0IPB13StringBuilderPB6Logger11write__char(sb, _M0MPC16option6Option10unwrap__orGcE(_M0MPC13int3Int8to__char(code + 32 | 0), ch));
      } else {
        _M0IPB13StringBuilderPB6Logger11write__char(sb, ch);
      }
      _tmp = _next_string_index;
      continue;
    } else {
      break;
    }
  }
  return _M0MPB13StringBuilder10to__string(sb);
}
function _M0FP311vicTop_2dcw10vsql_2dmbt4core22block__modifier__error(segs) {
  const pend_code = new _M0TPB8MutLocalGsE("");
  const pend_line = new _M0TPB8MutLocalGiE(0);
  const body_has_text = new _M0TPB8MutLocalGbE(false);
  const i = new _M0TPB8MutLocalGiE(0);
  while (true) {
    if (i.val < _M0MPC15array5Array6lengthGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(segs)) {
      const s = _M0MPC15array5Array2atGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(segs, i.val);
      let t;
      let _ln;
      _L: {
        _L$2: {
          if (s.$tag === 7) {
            const _Raw = s;
            const _t = _Raw._0;
            const __ln = _Raw._1;
            t = _t;
            _ln = __ln;
            break _L$2;
          }
          break _L;
        }
        if (!_M0MPC16string10StringView9is__empty(_M0MPC16string6String4trim(t, undefined))) {
          body_has_text.val = true;
        }
        i.val = i.val + 1 | 0;
        continue;
      }
      if (body_has_text.val) {
        pend_code.val = "";
        pend_line.val = 0;
        body_has_text.val = false;
      }
      let line;
      let _raw;
      _L$2: {
        _L$3: {
          let line$2;
          let _raw$2;
          _L$4: {
            _L$5: {
              let line$3;
              let _raw$3;
              _L$6: {
                _L$7: {
                  let _ln$2;
                  let _st;
                  let _n;
                  let _en;
                  let _raw$4;
                  _L$8: {
                    _L$9: {
                      let line$4;
                      let _name;
                      let _raw$5;
                      _L$10: {
                        _L$11: {
                          switch (s.$tag) {
                            case 9: {
                              const _BlockStart = s;
                              const __name = _BlockStart._0;
                              const _line = _BlockStart._1;
                              const __raw = _BlockStart._2;
                              line$4 = _line;
                              _name = __name;
                              _raw$5 = __raw;
                              break _L$11;
                            }
                            case 5: {
                              const _LoopStart = s;
                              const __n = _LoopStart._0;
                              const __st = _LoopStart._1;
                              const __en = _LoopStart._2;
                              const __ln = _LoopStart._3;
                              const __raw$2 = _LoopStart._4;
                              _ln$2 = __ln;
                              _st = __st;
                              _n = __n;
                              _en = __en;
                              _raw$4 = __raw$2;
                              break _L$9;
                            }
                            case 11: {
                              const _Transform = s;
                              const _line$2 = _Transform._1;
                              const __raw$3 = _Transform._2;
                              line$3 = _line$2;
                              _raw$3 = __raw$3;
                              break _L$7;
                            }
                            case 12: {
                              const _Sink = s;
                              const _line$3 = _Sink._1;
                              const __raw$4 = _Sink._2;
                              line$2 = _line$3;
                              _raw$2 = __raw$4;
                              break _L$5;
                            }
                            case 13: {
                              const _Dialect = s;
                              const _line$4 = _Dialect._1;
                              const __raw$5 = _Dialect._2;
                              line = _line$4;
                              _raw = __raw$5;
                              break _L$3;
                            }
                          }
                          break _L$10;
                        }
                        if (_M0IP016_24default__implPB2Eq10not__equalGsE(pend_code.val, "")) {
                          const whose = pend_code.val === "E_SINK_BLOCK" ? "--@sink" : pend_code.val === "E_TRANSFORM_BLOCK" ? "--@transform" : "--@dialect";
                          return new _M0DTPB6ResultGuRP311vicTop_2dcw10vsql_2dmbt4core9VsqlErrorE3Err(_M0MP311vicTop_2dcw10vsql_2dmbt4core9VsqlError9VsqlError(pend_code.val, line$4, `${whose} (line ${_M0MPC13int3Int18to__string_2einner(pend_line.val, 10)}) does not support --@block (multi-statement segment): attach it to a single statement`));
                        }
                      }
                      break _L$8;
                    }
                    pend_code.val = "";
                    pend_line.val = 0;
                  }
                  break _L$6;
                }
                if (pend_code.val === "") {
                  pend_code.val = "E_TRANSFORM_BLOCK";
                  pend_line.val = line$3;
                }
              }
              break _L$4;
            }
            if (pend_code.val === "") {
              pend_code.val = "E_SINK_BLOCK";
              pend_line.val = line$2;
            }
          }
          break _L$2;
        }
        if (pend_code.val === "") {
          pend_code.val = "E_DIALECT_BLOCK";
          pend_line.val = line;
        }
      }
      i.val = i.val + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  return new _M0DTPB6ResultGuRP311vicTop_2dcw10vsql_2dmbt4core9VsqlErrorE2Ok(undefined);
}
function _M0FP311vicTop_2dcw10vsql_2dmbt4core11check__spec(tag, rest) {
  const r = _M0MPC16string10StringView9to__owned(_M0MPC16string6String4trim(rest, undefined));
  switch (tag) {
    case "--@check": {
      return r;
    }
    case "--@depgate": {
      return _M0MPC16string6String9is__empty(r) ? "dep" : `dep ${r}`;
    }
    case "--@resgate": {
      return _M0MPC16string6String9is__empty(r) ? "result" : `result ${r}`;
    }
    default: {
      return r;
    }
  }
}
function _M0FP311vicTop_2dcw10vsql_2dmbt4core18find__close__paren(s, from) {
  const n = _M0MPC16string10StringView6length(s);
  const i = new _M0TPB8MutLocalGiE(from);
  const in_squote = new _M0TPB8MutLocalGbE(false);
  while (true) {
    if (i.val < n) {
      const c = _M0MPC16string10StringView2at(s, i.val);
      if (in_squote.val) {
        if (c === 39) {
          if ((i.val + 1 | 0) < n && _M0MPC16string10StringView2at(s, i.val + 1 | 0) === 39) {
            i.val = i.val + 2 | 0;
            continue;
          }
          in_squote.val = false;
        }
      } else {
        if (c === 39) {
          in_squote.val = true;
        } else {
          if (c === 41) {
            return i.val;
          }
        }
      }
      i.val = i.val + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  return -1;
}
function _M0FP311vicTop_2dcw10vsql_2dmbt4core20find__unquoted__char(s, ch) {
  const n = s.length;
  const in_squote = new _M0TPB8MutLocalGbE(false);
  const i = new _M0TPB8MutLocalGiE(0);
  while (true) {
    if (i.val < n) {
      const _tmp = i.val;
      const c = _tmp >>> 0 < s.length ? s.charCodeAt(_tmp) : $oob();
      if (in_squote.val) {
        if (c === 39) {
          let _tmp$2;
          if ((i.val + 1 | 0) < n) {
            const _tmp$3 = i.val + 1 | 0;
            _tmp$2 = (_tmp$3 >>> 0 < s.length ? s.charCodeAt(_tmp$3) : $oob()) === 39;
          } else {
            _tmp$2 = false;
          }
          if (_tmp$2) {
            i.val = i.val + 2 | 0;
            continue;
          }
          in_squote.val = false;
        }
      } else {
        if (c === 39) {
          in_squote.val = true;
        } else {
          if (c === ch) {
            return i.val;
          }
        }
      }
      i.val = i.val + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  return -1;
}
function _M0FP311vicTop_2dcw10vsql_2dmbt4core17count__top__semis(lines) {
  const n = new _M0TPB8MutLocalGiE(0);
  const sq = new _M0TPB8MutLocalGbE(false);
  const dq = new _M0TPB8MutLocalGbE(false);
  const bq = new _M0TPB8MutLocalGbE(false);
  const blk = new _M0TPB8MutLocalGbE(false);
  const dtag = new _M0TPB8MutLocalGsE("");
  const _bind = lines.len;
  const _bind$2 = lines.buf;
  let _tmp = 0;
  while (true) {
    const _ = _tmp;
    if (_ < _bind) {
      const l = _bind$2[_];
      const lc = new _M0TPB8MutLocalGbE(false);
      const len = l.length;
      const i = new _M0TPB8MutLocalGiE(0);
      while (true) {
        if (i.val < len) {
          const _tmp$2 = i.val;
          const c = _tmp$2 >>> 0 < l.length ? l.charCodeAt(_tmp$2) : $oob();
          if (_M0IP016_24default__implPB2Eq10not__equalGsE(dtag.val, "")) {
            let p;
            _L: {
              _L$2: {
                const _bind$3 = dtag.val;
                const _bind$4 = _M0MPC16string6String4find(l, new _M0TPC16string10StringView(_bind$3, 0, _bind$3.length));
                if (_bind$4 === undefined) {
                  i.val = len;
                } else {
                  const _Some = _bind$4;
                  const _p = _Some;
                  p = _p;
                  break _L$2;
                }
                break _L;
              }
              i.val = p + dtag.val.length | 0;
              dtag.val = "";
            }
            continue;
          }
          if (lc.val) {
            i.val = len;
            continue;
          }
          if (blk.val) {
            let _tmp$3;
            if (c === 42) {
              let _tmp$4;
              if ((i.val + 1 | 0) < len) {
                const _tmp$5 = i.val + 1 | 0;
                _tmp$4 = (_tmp$5 >>> 0 < l.length ? l.charCodeAt(_tmp$5) : $oob()) === 47;
              } else {
                _tmp$4 = false;
              }
              _tmp$3 = _tmp$4;
            } else {
              _tmp$3 = false;
            }
            if (_tmp$3) {
              blk.val = false;
              i.val = i.val + 2 | 0;
            } else {
              i.val = i.val + 1 | 0;
            }
            continue;
          }
          if (sq.val) {
            if (c === 39) {
              let _tmp$3;
              if ((i.val + 1 | 0) < len) {
                const _tmp$4 = i.val + 1 | 0;
                _tmp$3 = (_tmp$4 >>> 0 < l.length ? l.charCodeAt(_tmp$4) : $oob()) === 39;
              } else {
                _tmp$3 = false;
              }
              if (_tmp$3) {
                i.val = i.val + 2 | 0;
                continue;
              }
              sq.val = false;
            }
            i.val = i.val + 1 | 0;
            continue;
          }
          if (dq.val) {
            if (c === 34) {
              dq.val = false;
            }
            i.val = i.val + 1 | 0;
            continue;
          }
          if (bq.val) {
            if (c === 96) {
              bq.val = false;
            }
            i.val = i.val + 1 | 0;
            continue;
          }
          let _tmp$3;
          if (c === 45) {
            let _tmp$4;
            if ((i.val + 1 | 0) < len) {
              const _tmp$5 = i.val + 1 | 0;
              _tmp$4 = (_tmp$5 >>> 0 < l.length ? l.charCodeAt(_tmp$5) : $oob()) === 45;
            } else {
              _tmp$4 = false;
            }
            _tmp$3 = _tmp$4;
          } else {
            _tmp$3 = false;
          }
          if (_tmp$3) {
            lc.val = true;
            i.val = len;
            continue;
          }
          let _tmp$4;
          if (c === 47) {
            let _tmp$5;
            if ((i.val + 1 | 0) < len) {
              const _tmp$6 = i.val + 1 | 0;
              _tmp$5 = (_tmp$6 >>> 0 < l.length ? l.charCodeAt(_tmp$6) : $oob()) === 42;
            } else {
              _tmp$5 = false;
            }
            _tmp$4 = _tmp$5;
          } else {
            _tmp$4 = false;
          }
          if (_tmp$4) {
            blk.val = true;
            i.val = i.val + 2 | 0;
            continue;
          }
          if (c === 39) {
            sq.val = true;
            i.val = i.val + 1 | 0;
            continue;
          }
          if (c === 34) {
            dq.val = true;
            i.val = i.val + 1 | 0;
            continue;
          }
          if (c === 96) {
            bq.val = true;
            i.val = i.val + 1 | 0;
            continue;
          }
          if (c === 36) {
            let tag;
            _L: {
              _L$2: {
                const _bind$3 = _M0FP311vicTop_2dcw10vsql_2dmbt4core19dollar__quote__open(new _M0TPC16string10StringView(l, 0, l.length), i.val);
                if (_bind$3 === undefined) {
                } else {
                  const _Some = _bind$3;
                  const _tag = _Some;
                  tag = _tag;
                  break _L$2;
                }
                break _L;
              }
              const after = i.val + tag.length | 0;
              let rel;
              _L$3: {
                _L$4: {
                  const _bind$3 = _M0MPC16string6String4find(_M0MPC16string10StringView9to__owned(_M0MPC16string6String21clamped__view_2einner(l, after, len)), new _M0TPC16string10StringView(tag, 0, tag.length));
                  if (_bind$3 === undefined) {
                    dtag.val = tag;
                    i.val = len;
                  } else {
                    const _Some = _bind$3;
                    const _rel = _Some;
                    rel = _rel;
                    break _L$4;
                  }
                  break _L$3;
                }
                i.val = (after + rel | 0) + tag.length | 0;
              }
              continue;
            }
          }
          if (c === 59) {
            n.val = n.val + 1 | 0;
          }
          i.val = i.val + 1 | 0;
          continue;
        } else {
          break;
        }
      }
      _tmp = _ + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  return n.val;
}
function _M0MP311vicTop_2dcw10vsql_2dmbt4core6DocSeg6DocSeg(idx, kind, name, line, end_line, stmts, afters, transforms, sinks, dialect, render_decl) {
  return new _M0TP311vicTop_2dcw10vsql_2dmbt4core6DocSeg(idx, kind, name, line, end_line, stmts, afters, transforms, sinks, dialect, render_decl);
}
function _M0FP311vicTop_2dcw10vsql_2dmbt4core15group__segments(segs, afters) {
  const out = new _M0TPB5ArrayGRP311vicTop_2dcw10vsql_2dmbt4core6DocSegE([], 0);
  const pending = new _M0TPB8MutLocalGRPB5ArrayGRP311vicTop_2dcw10vsql_2dmbt4core8AfterDepEE(new _M0TPB5ArrayGRP311vicTop_2dcw10vsql_2dmbt4core8AfterDepE([], 0));
  const pending_t = new _M0TPB8MutLocalGRPB5ArrayGsEE(new _M0TPB5ArrayGsE([], 0));
  const pending_s = new _M0TPB8MutLocalGRPB5ArrayGsEE(new _M0TPB5ArrayGsE([], 0));
  const pending_d = new _M0TPB8MutLocalGRPB5ArrayGsEE(new _M0TPB5ArrayGsE([], 0));
  const pending_r = new _M0TPB8MutLocalGRPB5ArrayGsEE(new _M0TPB5ArrayGsE([], 0));
  const first_dialect = (arr) => _M0MPC15array5Array6lengthGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(arr) > 0 ? _M0MPC15array5Array2atGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(arr, 0) : "";
  const first_render = (arr) => _M0MPC15array5Array6lengthGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(arr) > 0 ? _M0MPC15array5Array2atGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(arr, 0) : "";
  const body = new _M0TPB8MutLocalGRPB5ArrayGsEE(new _M0TPB5ArrayGsE([], 0));
  const body_line = new _M0TPB8MutLocalGiE(0);
  const body_end = new _M0TPB8MutLocalGiE(0);
  const body_has_text = new _M0TPB8MutLocalGbE(false);
  const pending_name = new _M0TPB8MutLocalGsE("");
  const i = new _M0TPB8MutLocalGiE(0);
  while (true) {
    if (i.val < _M0MPC15array5Array6lengthGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(segs)) {
      const s = _M0MPC15array5Array2atGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(segs, i.val);
      let kind;
      switch (s.$tag) {
        case 7: {
          kind = 0;
          break;
        }
        case 8: {
          kind = 1;
          break;
        }
        case 5: {
          kind = 2;
          break;
        }
        case 9: {
          kind = 3;
          break;
        }
        default: {
          kind = 4;
        }
      }
      if (kind === 0) {
        let t;
        let line;
        _L: {
          _L$2: {
            if (s.$tag === 7) {
              const _Raw = s;
              const _t = _Raw._0;
              const _line = _Raw._1;
              t = _t;
              line = _line;
              break _L$2;
            }
            break _L;
          }
          if (_M0MPC15array5Array6lengthGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(body.val) === 0) {
            body_line.val = line;
          }
          if (!_M0MPC16string10StringView9is__empty(_M0MPC16string6String4trim(t, undefined))) {
            body_has_text.val = true;
          }
          _M0MPC15array5Array4pushGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(body.val, t);
          body_end.val = line;
        }
        i.val = i.val + 1 | 0;
        continue;
      }
      if (body_has_text.val) {
        _M0MPC15array5Array4pushGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(out, _M0MP311vicTop_2dcw10vsql_2dmbt4core6DocSeg6DocSeg(_M0MPC15array5Array6lengthGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(out) + 1 | 0, "sql", pending_name.val, body_line.val, body_end.val, _M0FP311vicTop_2dcw10vsql_2dmbt4core19count__stmt__blocks(body.val), pending.val, pending_t.val, pending_s.val, first_dialect(pending_d.val), first_render(pending_r.val)));
        pending.val = new _M0TPB5ArrayGRP311vicTop_2dcw10vsql_2dmbt4core8AfterDepE([], 0);
        pending_name.val = "";
        pending_t.val = new _M0TPB5ArrayGsE([], 0);
        pending_s.val = new _M0TPB5ArrayGsE([], 0);
        pending_d.val = new _M0TPB5ArrayGsE([], 0);
        pending_r.val = new _M0TPB5ArrayGsE([], 0);
      }
      if (_M0MPC15array5Array6lengthGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(body.val) > 0) {
        body.val = new _M0TPB5ArrayGsE([], 0);
        body_has_text.val = false;
      }
      let line;
      let _st;
      let name;
      let _en;
      let _raw;
      _L: {
        _L$2: {
          let line$2;
          let name$2;
          let _braw;
          _L$3: {
            _L$4: {
              let _line;
              let decl;
              let _raw$2;
              _L$5: {
                _L$6: {
                  let _line$2;
                  let name$3;
                  let _raw$3;
                  _L$7: {
                    _L$8: {
                      let _line$3;
                      let spec;
                      let _raw$4;
                      _L$9: {
                        _L$10: {
                          let _line$4;
                          let spec$2;
                          let _raw$5;
                          _L$11: {
                            _L$12: {
                              let _sline;
                              let path;
                              let _sraw;
                              _L$13: {
                                _L$14: {
                                  let line$3;
                                  _L$15: {
                                    _L$16: {
                                      switch (s.$tag) {
                                        case 8: {
                                          const _After = s;
                                          const _line$5 = _After._1;
                                          line$3 = _line$5;
                                          break _L$16;
                                        }
                                        case 2: {
                                          const _Sql = s;
                                          const _path = _Sql._0;
                                          const __sline = _Sql._1;
                                          const __sraw = _Sql._2;
                                          _sline = __sline;
                                          path = _path;
                                          _sraw = __sraw;
                                          break _L$14;
                                        }
                                        case 11: {
                                          const _Transform = s;
                                          const _spec = _Transform._0;
                                          const __line = _Transform._1;
                                          const __raw = _Transform._2;
                                          _line$4 = __line;
                                          spec$2 = _spec;
                                          _raw$5 = __raw;
                                          break _L$12;
                                        }
                                        case 12: {
                                          const _Sink = s;
                                          const _spec$2 = _Sink._0;
                                          const __line$2 = _Sink._1;
                                          const __raw$2 = _Sink._2;
                                          _line$3 = __line$2;
                                          spec = _spec$2;
                                          _raw$4 = __raw$2;
                                          break _L$10;
                                        }
                                        case 13: {
                                          const _Dialect = s;
                                          const _name = _Dialect._0;
                                          const __line$3 = _Dialect._1;
                                          const __raw$3 = _Dialect._2;
                                          _line$2 = __line$3;
                                          name$3 = _name;
                                          _raw$3 = __raw$3;
                                          break _L$8;
                                        }
                                        case 14: {
                                          const _Render = s;
                                          const _decl = _Render._0;
                                          const __line$4 = _Render._1;
                                          const __raw$4 = _Render._2;
                                          _line = __line$4;
                                          decl = _decl;
                                          _raw$2 = __raw$4;
                                          break _L$6;
                                        }
                                        case 9: {
                                          const _BlockStart = s;
                                          const _name$2 = _BlockStart._0;
                                          const _line$6 = _BlockStart._1;
                                          const __braw = _BlockStart._2;
                                          line$2 = _line$6;
                                          name$2 = _name$2;
                                          _braw = __braw;
                                          break _L$4;
                                        }
                                        case 5: {
                                          const _LoopStart = s;
                                          const _name$3 = _LoopStart._0;
                                          const __st = _LoopStart._1;
                                          const __en = _LoopStart._2;
                                          const _line$7 = _LoopStart._3;
                                          const __raw$5 = _LoopStart._4;
                                          line = _line$7;
                                          _st = __st;
                                          name = _name$3;
                                          _en = __en;
                                          _raw = __raw$5;
                                          break _L$2;
                                        }
                                      }
                                      break _L$15;
                                    }
                                    const _bind = afters.len;
                                    const _bind$2 = afters.buf;
                                    let _tmp = 0;
                                    while (true) {
                                      const _ = _tmp;
                                      if (_ < _bind) {
                                        const a = _bind$2[_];
                                        if (a.line === line$3) {
                                          const dup = new _M0TPB8MutLocalGbE(false);
                                          const _bind$3 = pending.val;
                                          const _bind$4 = _bind$3.len;
                                          const _bind$5 = _bind$3.buf;
                                          let _tmp$2 = 0;
                                          while (true) {
                                            const _$2 = _tmp$2;
                                            if (_$2 < _bind$4) {
                                              const p = _bind$5[_$2];
                                              if (p.file === a.file && _M0IPC15array5ArrayPB2Eq5equalGsE(p.segs, a.segs)) {
                                                dup.val = true;
                                              }
                                              _tmp$2 = _$2 + 1 | 0;
                                              continue;
                                            } else {
                                              break;
                                            }
                                          }
                                          if (!dup.val) {
                                            _M0MPC15array5Array4pushGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(pending.val, a);
                                          }
                                        }
                                        _tmp = _ + 1 | 0;
                                        continue;
                                      } else {
                                        break;
                                      }
                                    }
                                  }
                                  break _L$13;
                                }
                                pending_name.val = path;
                              }
                              break _L$11;
                            }
                            _M0MPC15array5Array4pushGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(pending_t.val, spec$2);
                          }
                          break _L$9;
                        }
                        _M0MPC15array5Array4pushGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(pending_s.val, spec);
                      }
                      break _L$7;
                    }
                    _M0MPC15array5Array4pushGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(pending_d.val, name$3);
                  }
                  break _L$5;
                }
                _M0MPC15array5Array4pushGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(pending_r.val, decl);
              }
              break _L$3;
            }
            const body$2 = new _M0TPB5ArrayGsE([], 0);
            const j = new _M0TPB8MutLocalGiE(i.val + 1 | 0);
            const end_line = new _M0TPB8MutLocalGiE(line$2);
            const next_i = new _M0TPB8MutLocalGiE(_M0MPC15array5Array6lengthGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(segs));
            while (true) {
              if (j.val < _M0MPC15array5Array6lengthGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(segs)) {
                let t;
                let _ln;
                _L$5: {
                  _L$6: {
                    let _r;
                    let ln;
                    _L$7: {
                      _L$8: {
                        const _bind = _M0MPC15array5Array2atGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(segs, j.val);
                        switch (_bind.$tag) {
                          case 10: {
                            const _BlockEnd = _bind;
                            const __r = _BlockEnd._0;
                            const _ln$2 = _BlockEnd._1;
                            _r = __r;
                            ln = _ln$2;
                            break _L$8;
                          }
                          case 7: {
                            const _Raw = _bind;
                            const _t = _Raw._0;
                            const __ln = _Raw._1;
                            t = _t;
                            _ln = __ln;
                            break _L$6;
                          }
                        }
                        break _L$7;
                      }
                      end_line.val = ln;
                      next_i.val = j.val + 1 | 0;
                      j.val = _M0MPC15array5Array6lengthGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(segs);
                    }
                    break _L$5;
                  }
                  _M0MPC15array5Array4pushGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(body$2, t);
                }
                j.val = j.val + 1 | 0;
                continue;
              } else {
                break;
              }
            }
            _M0MPC15array5Array4pushGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(out, _M0MP311vicTop_2dcw10vsql_2dmbt4core6DocSeg6DocSeg(_M0MPC15array5Array6lengthGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(out) + 1 | 0, "block", name$2, line$2, end_line.val, _M0FP311vicTop_2dcw10vsql_2dmbt4core17count__top__semis(body$2), pending.val, pending_t.val, pending_s.val, first_dialect(pending_d.val), first_render(pending_r.val)));
            pending.val = new _M0TPB5ArrayGRP311vicTop_2dcw10vsql_2dmbt4core8AfterDepE([], 0);
            pending_t.val = new _M0TPB5ArrayGsE([], 0);
            pending_s.val = new _M0TPB5ArrayGsE([], 0);
            pending_d.val = new _M0TPB5ArrayGsE([], 0);
            pending_r.val = new _M0TPB5ArrayGsE([], 0);
            pending_name.val = "";
            i.val = next_i.val;
            continue;
          }
          break _L;
        }
        const j = new _M0TPB8MutLocalGiE(i.val + 1 | 0);
        const depth = new _M0TPB8MutLocalGiE(0);
        const end_line = new _M0TPB8MutLocalGiE(line);
        const next_i = new _M0TPB8MutLocalGiE(_M0MPC15array5Array6lengthGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(segs));
        while (true) {
          if (j.val < _M0MPC15array5Array6lengthGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(segs)) {
            let _line;
            let decl;
            let _raw$2;
            _L$3: {
              _L$4: {
                let _line$2;
                let name$2;
                let _raw$3;
                _L$5: {
                  _L$6: {
                    let _line$3;
                    let spec;
                    let _raw$4;
                    _L$7: {
                      _L$8: {
                        let _line$4;
                        let spec$2;
                        let _raw$5;
                        _L$9: {
                          _L$10: {
                            let _l;
                            let ln;
                            _L$11: {
                              _L$12: {
                                const _bind = _M0MPC15array5Array2atGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(segs, j.val);
                                switch (_bind.$tag) {
                                  case 5: {
                                    depth.val = depth.val + 1 | 0;
                                    break;
                                  }
                                  case 6: {
                                    const _LoopEnd = _bind;
                                    const __l = _LoopEnd._0;
                                    const _ln = _LoopEnd._1;
                                    _l = __l;
                                    ln = _ln;
                                    break _L$12;
                                  }
                                  case 12: {
                                    const _Sink = _bind;
                                    const _spec = _Sink._0;
                                    const __line = _Sink._1;
                                    const __raw = _Sink._2;
                                    _line$4 = __line;
                                    spec$2 = _spec;
                                    _raw$5 = __raw;
                                    break _L$10;
                                  }
                                  case 11: {
                                    const _Transform = _bind;
                                    const _spec$2 = _Transform._0;
                                    const __line$2 = _Transform._1;
                                    const __raw$2 = _Transform._2;
                                    _line$3 = __line$2;
                                    spec = _spec$2;
                                    _raw$4 = __raw$2;
                                    break _L$8;
                                  }
                                  case 13: {
                                    const _Dialect = _bind;
                                    const _name = _Dialect._0;
                                    const __line$3 = _Dialect._1;
                                    const __raw$3 = _Dialect._2;
                                    _line$2 = __line$3;
                                    name$2 = _name;
                                    _raw$3 = __raw$3;
                                    break _L$6;
                                  }
                                  case 14: {
                                    const _Render = _bind;
                                    const _decl = _Render._0;
                                    const __line$4 = _Render._1;
                                    const __raw$4 = _Render._2;
                                    _line = __line$4;
                                    decl = _decl;
                                    _raw$2 = __raw$4;
                                    break _L$4;
                                  }
                                }
                                break _L$11;
                              }
                              if (depth.val === 0) {
                                end_line.val = ln;
                                next_i.val = j.val + 1 | 0;
                                j.val = _M0MPC15array5Array6lengthGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(segs);
                              } else {
                                depth.val = depth.val - 1 | 0;
                              }
                            }
                            break _L$9;
                          }
                          _M0MPC15array5Array4pushGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(pending_s.val, spec$2);
                        }
                        break _L$7;
                      }
                      _M0MPC15array5Array4pushGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(pending_t.val, spec);
                    }
                    break _L$5;
                  }
                  _M0MPC15array5Array4pushGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(pending_d.val, name$2);
                }
                break _L$3;
              }
              _M0MPC15array5Array4pushGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(pending_r.val, decl);
            }
            j.val = j.val + 1 | 0;
            continue;
          } else {
            break;
          }
        }
        _M0MPC15array5Array4pushGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(out, _M0MP311vicTop_2dcw10vsql_2dmbt4core6DocSeg6DocSeg(_M0MPC15array5Array6lengthGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(out) + 1 | 0, "loop", name, line, end_line.val, 1, pending.val, pending_t.val, pending_s.val, first_dialect(pending_d.val), first_render(pending_r.val)));
        pending.val = new _M0TPB5ArrayGRP311vicTop_2dcw10vsql_2dmbt4core8AfterDepE([], 0);
        pending_t.val = new _M0TPB5ArrayGsE([], 0);
        pending_s.val = new _M0TPB5ArrayGsE([], 0);
        pending_d.val = new _M0TPB5ArrayGsE([], 0);
        pending_r.val = new _M0TPB5ArrayGsE([], 0);
        pending_name.val = "";
        i.val = next_i.val;
        continue;
      }
      i.val = i.val + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  if (body_has_text.val) {
    _M0MPC15array5Array4pushGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(out, _M0MP311vicTop_2dcw10vsql_2dmbt4core6DocSeg6DocSeg(_M0MPC15array5Array6lengthGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(out) + 1 | 0, "sql", pending_name.val, body_line.val, body_end.val, _M0FP311vicTop_2dcw10vsql_2dmbt4core19count__stmt__blocks(body.val), pending.val, pending_t.val, pending_s.val, first_dialect(pending_d.val), first_render(pending_r.val)));
  }
  return out;
}
function _M0FP311vicTop_2dcw10vsql_2dmbt4core22has__non__var__segment(segs) {
  const _bind = segs.len;
  const _bind$2 = segs.buf;
  let _tmp = 0;
  while (true) {
    const _ = _tmp;
    if (_ < _bind) {
      const s = _bind$2[_];
      let text;
      _L: {
        _L$2: {
          switch (s.$tag) {
            case 0: {
              break;
            }
            case 7: {
              const _Raw = s;
              const _text = _Raw._0;
              text = _text;
              break _L$2;
            }
            case 8: {
              break;
            }
            default: {
              return true;
            }
          }
          break _L;
        }
        const t = _M0MPC16string10StringView9to__owned(_M0MPC16string6String4trim(text, undefined));
        if (_M0MPC16string6String9is__empty(t) || _M0MPC16string6String11has__prefix(t, new _M0TPC16string10StringView("--", 0, 2))) {
        } else {
          return true;
        }
      }
      _tmp = _ + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  return false;
}
function _M0FP311vicTop_2dcw10vsql_2dmbt4core14is__annotation(trimmed, tag) {
  if (!_M0MPC16string6String11has__prefix(trimmed, new _M0TPC16string10StringView(tag, 0, tag.length))) {
    return false;
  }
  const rest = _M0MPC16string6String21clamped__view_2einner(trimmed, tag.length, undefined);
  return _M0MPC16string10StringView9is__empty(rest) || (_M0MPC16string10StringView11has__prefix(rest, new _M0TPC16string10StringView(" ", 0, 1)) || _M0MPC16string10StringView11has__prefix(rest, new _M0TPC16string10StringView("\t", 0, 1)));
}
function _M0FP311vicTop_2dcw10vsql_2dmbt4core21is__valid__save__mode(m) {
  return m === "overwrite" || (m === "append" || (m === "ignore" || m === "error"));
}
function _M0FP311vicTop_2dcw10vsql_2dmbt4core24is__loop__bound__literal(s) {
  const n = s.length;
  if (n === 0) {
    return false;
  }
  const i = new _M0TPB8MutLocalGiE(0);
  if ((0 >>> 0 < s.length ? s.charCodeAt(0) : $oob()) === 45) {
    if (n === 1) {
      return false;
    }
    i.val = 1;
  }
  while (true) {
    if (i.val < n) {
      const _tmp = i.val;
      const c = _tmp >>> 0 < s.length ? s.charCodeAt(_tmp) : $oob();
      if (c < 48 || c > 57) {
        return false;
      }
      i.val = i.val + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  return true;
}
function _M0FP311vicTop_2dcw10vsql_2dmbt4core18parse__loop__bound(s) {
  if (!_M0FP311vicTop_2dcw10vsql_2dmbt4core24is__loop__bound__literal(s)) {
    return undefined;
  }
  const i = new _M0TPB8MutLocalGiE(0);
  const neg = new _M0TPB8MutLocalGbE(false);
  if ((0 >>> 0 < s.length ? s.charCodeAt(0) : $oob()) === 45) {
    neg.val = true;
    i.val = 1;
  }
  if ((s.length - i.val | 0) > 18) {
    return undefined;
  }
  const v = new _M0TPB8MutLocalGlE(0n);
  while (true) {
    if (i.val < s.length) {
      const _tmp = BigInt.asUintN(64, v.val * 10n);
      const _tmp$2 = i.val;
      v.val = BigInt.asUintN(64, _tmp + BigInt.asUintN(64, BigInt((_tmp$2 >>> 0 < s.length ? s.charCodeAt(_tmp$2) : $oob()) - 48 | 0)));
      i.val = i.val + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  return neg.val ? BigInt.asUintN(64, -v.val) : v.val;
}
function _M0FP311vicTop_2dcw10vsql_2dmbt4core21loop__instance__count(start, end) {
  _L: {
    let s;
    let e;
    _L$2: {
      const _bind = _M0FP311vicTop_2dcw10vsql_2dmbt4core18parse__loop__bound(start);
      const _bind$2 = _M0FP311vicTop_2dcw10vsql_2dmbt4core18parse__loop__bound(end);
      if (_bind === undefined) {
        break _L;
      } else {
        const _Some = _bind;
        const _s = _Some;
        if (_bind$2 === undefined) {
          break _L;
        } else {
          const _Some$2 = _bind$2;
          const _e = _Some$2;
          s = _s;
          e = _e;
          break _L$2;
        }
      }
    }
    return BigInt.asUintN(64, BigInt.asUintN(64, e - s) + 1n);
  }
  return undefined;
}
function _M0FP311vicTop_2dcw10vsql_2dmbt4core15parse__int__lit(s) {
  if (_M0MPC16string6String9is__empty(s)) {
    return undefined;
  }
  const n = new _M0TPB8MutLocalGiE(0);
  const i = new _M0TPB8MutLocalGiE(0);
  const limit = 2147483647;
  while (true) {
    if (i.val < s.length) {
      const _tmp = i.val;
      const c = _tmp >>> 0 < s.length ? s.charCodeAt(_tmp) : $oob();
      if (c < 48 || c > 57) {
        return undefined;
      }
      const d = c - 48 | 0;
      const _tmp$2 = n.val;
      if (10 === 0) {
        $panic();
      }
      if (_tmp$2 > ((limit - d | 0) / 10 | 0)) {
        return undefined;
      }
      n.val = (Math.imul(n.val, 10) | 0) + d | 0;
      i.val = i.val + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  return n.val;
}
function _M0FP311vicTop_2dcw10vsql_2dmbt4core10loop__mode(start, end) {
  const _bind = _M0FP311vicTop_2dcw10vsql_2dmbt4core15parse__int__lit(start);
  let fits_int32;
  if (_bind === undefined) {
    fits_int32 = false;
  } else {
    const _bind$2 = _M0FP311vicTop_2dcw10vsql_2dmbt4core15parse__int__lit(end);
    fits_int32 = !(_bind$2 === undefined);
  }
  let c;
  _L: {
    const _bind$2 = _M0FP311vicTop_2dcw10vsql_2dmbt4core21loop__instance__count(start, end);
    if (_bind$2 === undefined) {
      return "dynamic";
    } else {
      const _Some = _bind$2;
      const _c = _Some;
      c = _c;
      break _L;
    }
  }
  return fits_int32 && BigInt.asIntN(64, c) <= BigInt.asIntN(64, 100n) ? "static" : "dynamic";
}
function _M0FP311vicTop_2dcw10vsql_2dmbt4core17normalize__source(text) {
  const stripped = _M0MPC16string6String11has__prefix(text, new _M0TPC16string10StringView("﻿", 0, 1)) ? _M0MPC16string10StringView9to__owned(_M0MPC16string6String21clamped__view_2einner(text, 1, undefined)) : text;
  const sb = _M0MPB13StringBuilder21StringBuilder_2einner(8);
  const first = new _M0TPB8MutLocalGbE(true);
  const _it = _M0MPC16string6String5split(stripped, new _M0TPC16string10StringView("\n", 0, 1));
  while (true) {
    let part;
    _L: {
      const _bind = _M0MPB4Iter4nextGUsRPC14json4JsonEE(_it);
      if (_bind === undefined) {
        break;
      } else {
        const _Some = _bind;
        const _part = _Some;
        part = _part;
        break _L;
      }
    }
    if (!first.val) {
      _M0IPB13StringBuilderPB6Logger13write__string(sb, "\n");
    }
    first.val = false;
    if (_M0MPC16string10StringView11has__suffix(part, new _M0TPC16string10StringView("\r", 0, 1))) {
      _M0MPB13StringBuilder17write__stringview(sb, _M0MPC16string10StringView21clamped__view_2einner(part, 0, _M0MPC16string10StringView6length(part) - 1 | 0));
    } else {
      _M0MPB13StringBuilder17write__stringview(sb, part);
    }
    continue;
  }
  return _M0MPB13StringBuilder10to__string(sb);
}
function _M0FP311vicTop_2dcw10vsql_2dmbt4core12is__seq__num(s) {
  if (_M0MPC16string6String9is__empty(s) || (0 >>> 0 < s.length ? s.charCodeAt(0) : $oob()) === 48 && s.length > 1) {
    return false;
  }
  let _tmp = 0;
  while (true) {
    const i = _tmp;
    if (i < s.length) {
      if ((i >>> 0 < s.length ? s.charCodeAt(i) : $oob()) < 48 || (i >>> 0 < s.length ? s.charCodeAt(i) : $oob()) > 57) {
        return false;
      }
      _tmp = i + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  return _M0IP016_24default__implPB2Eq10not__equalGsE(s, "0");
}
function _M0FP311vicTop_2dcw10vsql_2dmbt4core15check__seg__ref(item, line_no, t) {
  if (_M0MPC16string6String9is__empty(item)) {
    return new _M0DTPB6ResultGbRP311vicTop_2dcw10vsql_2dmbt4core9VsqlErrorE3Err(_M0MP311vicTop_2dcw10vsql_2dmbt4core9VsqlError9VsqlError("E_AFTER_SYNTAX", line_no, `--@after has an empty segment ref: ${t}`));
  }
  const _bind = _M0MPC16string6String4find(item, new _M0TPC16string10StringView(" ", 0, 1));
  let has_bad;
  if (_bind === undefined) {
    const _bind$2 = _M0MPC16string6String4find(item, new _M0TPC16string10StringView("[", 0, 1));
    if (_bind$2 === undefined) {
      const _bind$3 = _M0MPC16string6String4find(item, new _M0TPC16string10StringView("]", 0, 1));
      if (_bind$3 === undefined) {
        const _bind$4 = _M0MPC16string6String4find(item, new _M0TPC16string10StringView("#", 0, 1));
        has_bad = !(_bind$4 === undefined);
      } else {
        has_bad = true;
      }
    } else {
      has_bad = true;
    }
  } else {
    has_bad = true;
  }
  if (has_bad) {
    return new _M0DTPB6ResultGbRP311vicTop_2dcw10vsql_2dmbt4core9VsqlErrorE3Err(_M0MP311vicTop_2dcw10vsql_2dmbt4core9VsqlError9VsqlError("E_AFTER_SYNTAX", line_no, `--@after segment ref is malformed: ${item}`));
  }
  if ((0 >>> 0 < item.length ? item.charCodeAt(0) : $oob()) === 45 || (0 >>> 0 < item.length ? item.charCodeAt(0) : $oob()) === 43) {
    return new _M0DTPB6ResultGbRP311vicTop_2dcw10vsql_2dmbt4core9VsqlErrorE3Err(_M0MP311vicTop_2dcw10vsql_2dmbt4core9VsqlError9VsqlError("E_AFTER_SEG", line_no, `--@after segment number must be >= 1 (sign not allowed): ${item}`));
  }
  const starts_digit = (0 >>> 0 < item.length ? item.charCodeAt(0) : $oob()) >= 48 && (0 >>> 0 < item.length ? item.charCodeAt(0) : $oob()) <= 57;
  if (starts_digit) {
    if (_M0FP311vicTop_2dcw10vsql_2dmbt4core12is__seq__num(item)) {
      return new _M0DTPB6ResultGbRP311vicTop_2dcw10vsql_2dmbt4core9VsqlErrorE2Ok(true);
    }
    return new _M0DTPB6ResultGbRP311vicTop_2dcw10vsql_2dmbt4core9VsqlErrorE3Err(_M0MP311vicTop_2dcw10vsql_2dmbt4core9VsqlError9VsqlError("E_AFTER_SEG", line_no, `--@after segment number must be >= 1 and have no leading zero: ${item}`));
  }
  return new _M0DTPB6ResultGbRP311vicTop_2dcw10vsql_2dmbt4core9VsqlErrorE2Ok(false);
}
function _M0FP311vicTop_2dcw10vsql_2dmbt4core12split__comma(s) {
  const out = new _M0TPB5ArrayGsE([], 0);
  const sb = new _M0TPB8MutLocalGRPB13StringBuilderE(_M0MPB13StringBuilder21StringBuilder_2einner(8));
  const depth = new _M0TPB8MutLocalGiE(0);
  const seg = new _M0TPB8MutLocalGiE(0);
  const n = s.length;
  const i = new _M0TPB8MutLocalGiE(0);
  while (true) {
    if (i.val < n) {
      const _tmp = i.val;
      const c = _tmp >>> 0 < s.length ? s.charCodeAt(_tmp) : $oob();
      if (c === 91) {
        depth.val = depth.val + 1 | 0;
      } else {
        if (c === 93) {
          if (depth.val > 0) {
            depth.val = depth.val - 1 | 0;
          }
        } else {
          if (c === 44 && depth.val === 0) {
            if (i.val > seg.val) {
              _M0MPB13StringBuilder17write__stringview(sb.val, _M0MPC16string6String21clamped__view_2einner(s, seg.val, i.val));
            }
            _M0MPC15array5Array4pushGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(out, _M0MPB13StringBuilder10to__string(sb.val));
            sb.val = _M0MPB13StringBuilder21StringBuilder_2einner(8);
            seg.val = i.val + 1 | 0;
          }
        }
      }
      i.val = i.val + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  if (n > seg.val) {
    _M0MPB13StringBuilder17write__stringview(sb.val, _M0MPC16string6String21clamped__view_2einner(s, seg.val, undefined));
  }
  _M0MPC15array5Array4pushGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(out, _M0MPB13StringBuilder10to__string(sb.val));
  return out;
}
function _M0MP311vicTop_2dcw10vsql_2dmbt4core8AfterDep8AfterDep(file, segs, line, raw) {
  return new _M0TP311vicTop_2dcw10vsql_2dmbt4core8AfterDep(file, segs, line, raw);
}
function _M0FP311vicTop_2dcw10vsql_2dmbt4core12parse__after(rest, line_no, raw) {
  const out = new _M0TPB5ArrayGRP311vicTop_2dcw10vsql_2dmbt4core8AfterDepE([], 0);
  if (_M0MPC16string6String9is__empty(rest)) {
    return new _M0DTPB6ResultGRPB5ArrayGRP311vicTop_2dcw10vsql_2dmbt4core8AfterDepERP311vicTop_2dcw10vsql_2dmbt4core9VsqlErrorE3Err(_M0MP311vicTop_2dcw10vsql_2dmbt4core9VsqlError9VsqlError("E_AFTER_SYNTAX", line_no, "--@after requires a target"));
  }
  const _bind = _M0FP311vicTop_2dcw10vsql_2dmbt4core12split__comma(rest);
  const _bind$2 = _bind.len;
  const _bind$3 = _bind.buf;
  let _tmp = 0;
  while (true) {
    const _ = _tmp;
    if (_ < _bind$2) {
      const t0 = _bind$3[_];
      const t = _M0MPC16string10StringView9to__owned(_M0MPC16string6String4trim(t0, undefined));
      if (_M0MPC16string6String9is__empty(t)) {
        return new _M0DTPB6ResultGRPB5ArrayGRP311vicTop_2dcw10vsql_2dmbt4core8AfterDepERP311vicTop_2dcw10vsql_2dmbt4core9VsqlErrorE3Err(_M0MP311vicTop_2dcw10vsql_2dmbt4core9VsqlError9VsqlError("E_AFTER_SYNTAX", line_no, "--@after has an empty target"));
      }
      const hash = _M0MPC16string6String4find(t, new _M0TPC16string10StringView("#", 0, 1));
      let file;
      let seg_ref;
      _L: {
        let p;
        _L$2: {
          if (hash === undefined) {
            file = t;
            seg_ref = "";
            break _L;
          } else {
            const _Some = hash;
            const _p = _Some;
            p = _p;
            break _L$2;
          }
        }
        file = _M0MPC16string10StringView9to__owned(_M0MPC16string10StringView4trim(_M0MPC16string6String21clamped__view_2einner(t, 0, p), undefined));
        seg_ref = _M0MPC16string10StringView9to__owned(_M0MPC16string10StringView4trim(_M0MPC16string6String21clamped__view_2einner(t, p + 1 | 0, undefined), undefined));
        break _L;
      }
      if (_M0MPC16string6String9is__empty(file)) {
        return new _M0DTPB6ResultGRPB5ArrayGRP311vicTop_2dcw10vsql_2dmbt4core8AfterDepERP311vicTop_2dcw10vsql_2dmbt4core9VsqlErrorE3Err(_M0MP311vicTop_2dcw10vsql_2dmbt4core9VsqlError9VsqlError("E_AFTER_SYNTAX", line_no, `--@after target needs a file: ${t}`));
      }
      if ((0 >>> 0 < file.length ? file.charCodeAt(0) : $oob()) === 47 || ((0 >>> 0 < file.length ? file.charCodeAt(0) : $oob()) === 92 || file.length > 1 && (1 >>> 0 < file.length ? file.charCodeAt(1) : $oob()) === 58)) {
        return new _M0DTPB6ResultGRPB5ArrayGRP311vicTop_2dcw10vsql_2dmbt4core8AfterDepERP311vicTop_2dcw10vsql_2dmbt4core9VsqlErrorE3Err(_M0MP311vicTop_2dcw10vsql_2dmbt4core9VsqlError9VsqlError("E_AFTER_OUTSIDE", line_no, `--@after target must be project-relative: ${file}`));
      }
      const _bind$4 = _M0MPC16string6String4find(file, new _M0TPC16string10StringView(" ", 0, 1));
      if (_bind$4 === undefined) {
      } else {
        return new _M0DTPB6ResultGRPB5ArrayGRP311vicTop_2dcw10vsql_2dmbt4core8AfterDepERP311vicTop_2dcw10vsql_2dmbt4core9VsqlErrorE3Err(_M0MP311vicTop_2dcw10vsql_2dmbt4core9VsqlError9VsqlError("E_AFTER_SYNTAX", line_no, `--@after file must not contain a space: ${t}`));
      }
      const segs = new _M0TPB5ArrayGsE([], 0);
      if (hash === undefined) {
      } else {
        if (_M0MPC16string6String9is__empty(seg_ref)) {
          return new _M0DTPB6ResultGRPB5ArrayGRP311vicTop_2dcw10vsql_2dmbt4core8AfterDepERP311vicTop_2dcw10vsql_2dmbt4core9VsqlErrorE3Err(_M0MP311vicTop_2dcw10vsql_2dmbt4core9VsqlError9VsqlError("E_AFTER_SYNTAX", line_no, `--@after \`#\` needs a segment ref: ${t}`));
        }
        if ((0 >>> 0 < seg_ref.length ? seg_ref.charCodeAt(0) : $oob()) === 91) {
          if (!_M0MPC16string6String11has__suffix(seg_ref, new _M0TPC16string10StringView("]", 0, 1))) {
            return new _M0DTPB6ResultGRPB5ArrayGRP311vicTop_2dcw10vsql_2dmbt4core8AfterDepERP311vicTop_2dcw10vsql_2dmbt4core9VsqlErrorE3Err(_M0MP311vicTop_2dcw10vsql_2dmbt4core9VsqlError9VsqlError("E_AFTER_SYNTAX", line_no, `--@after segment list must end with \`]\`: ${t}`));
          }
          const inner = _M0MPC16string10StringView9to__owned(_M0MPC16string6String21clamped__view_2einner(seg_ref, 1, seg_ref.length - 1 | 0));
          const _bind$5 = _M0FP311vicTop_2dcw10vsql_2dmbt4core12split__comma(inner);
          const _bind$6 = _bind$5.len;
          const _bind$7 = _bind$5.buf;
          let _tmp$2 = 0;
          while (true) {
            const _$2 = _tmp$2;
            if (_$2 < _bind$6) {
              const item = _bind$7[_$2];
              const it = _M0MPC16string10StringView9to__owned(_M0MPC16string6String4trim(item, undefined));
              let e;
              _L$2: {
                _L$3: {
                  const _bind$8 = _M0FP311vicTop_2dcw10vsql_2dmbt4core15check__seg__ref(it, line_no, t);
                  if (_bind$8.$tag === 0) {
                    const _Err = _bind$8;
                    const _e = _Err._0;
                    e = _e;
                    break _L$3;
                  } else {
                    _M0MPC15array5Array4pushGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(segs, it);
                  }
                  break _L$2;
                }
                return new _M0DTPB6ResultGRPB5ArrayGRP311vicTop_2dcw10vsql_2dmbt4core8AfterDepERP311vicTop_2dcw10vsql_2dmbt4core9VsqlErrorE3Err(e);
              }
              _tmp$2 = _$2 + 1 | 0;
              continue;
            } else {
              break;
            }
          }
        } else {
          let e;
          _L$2: {
            _L$3: {
              const _bind$5 = _M0FP311vicTop_2dcw10vsql_2dmbt4core15check__seg__ref(seg_ref, line_no, t);
              if (_bind$5.$tag === 0) {
                const _Err = _bind$5;
                const _e = _Err._0;
                e = _e;
                break _L$3;
              } else {
                _M0MPC15array5Array4pushGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(segs, seg_ref);
              }
              break _L$2;
            }
            return new _M0DTPB6ResultGRPB5ArrayGRP311vicTop_2dcw10vsql_2dmbt4core8AfterDepERP311vicTop_2dcw10vsql_2dmbt4core9VsqlErrorE3Err(e);
          }
        }
      }
      _M0MPC15array5Array4pushGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(out, _M0MP311vicTop_2dcw10vsql_2dmbt4core8AfterDep8AfterDep(file, segs, line_no, raw));
      _tmp = _ + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  return new _M0DTPB6ResultGRPB5ArrayGRP311vicTop_2dcw10vsql_2dmbt4core8AfterDepERP311vicTop_2dcw10vsql_2dmbt4core9VsqlErrorE2Ok(out);
}
function _M0FP311vicTop_2dcw10vsql_2dmbt4core21has__prefix__ci__word(s, word) {
  const m = word.length;
  if (s.length < m) {
    return false;
  }
  if (_M0IP016_24default__implPB2Eq10not__equalGsE(_M0MPC16string6String9to__lower(_M0MPC16string10StringView9to__owned(_M0MPC16string6String21clamped__view_2einner(s, 0, m))), word)) {
    return false;
  }
  if (m === s.length) {
    return true;
  }
  const c = m >>> 0 < s.length ? s.charCodeAt(m) : $oob();
  const is_ident = c >= 65 && c <= 90 || (c >= 97 && c <= 122 || (c >= 48 && c <= 57 || c === 95));
  return !is_ident;
}
function _M0FP311vicTop_2dcw10vsql_2dmbt4core14is__known__key(k) {
  const keys = new _M0TPB5ArrayGsE(["need", "wait", "expect", "min", "max", "result", "skip", "meta", "rule", "tb", "table", "part", "fixed", "metric", "col", "op", "thr", "predict", "growth"], 19);
  return _M0MPC15array5Array8containsGsE(keys, k);
}
function _M0FP311vicTop_2dcw10vsql_2dmbt4core15is__nonneg__int(s) {
  if (_M0MPC16string6String9is__empty(s)) {
    return false;
  }
  const n = s.length;
  const i = new _M0TPB8MutLocalGiE(0);
  while (true) {
    if (i.val < n) {
      const _tmp = i.val;
      const c = _tmp >>> 0 < s.length ? s.charCodeAt(_tmp) : $oob();
      if (c < 48 || c > 57) {
        return false;
      }
      i.val = i.val + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  return true;
}
function _M0FP311vicTop_2dcw10vsql_2dmbt4core11parse__wait(s) {
  const lp = _M0MPC16string6String4find(s, new _M0TPC16string10StringView("(", 0, 1));
  let p;
  _L: {
    if (lp === undefined) {
      return { _0: "", _1: new _M0TPB5ArrayGsE([], 0), _2: s };
    } else {
      const _Some = lp;
      const _p = _Some;
      p = _p;
      break _L;
    }
  }
  let rp;
  _L$2: {
    const _bind = _M0MPC16string6String4find(s, new _M0TPC16string10StringView(")", 0, 1));
    if (_bind === undefined) {
      return { _0: "", _1: new _M0TPB5ArrayGsE(["E_CHECK_PARAM"], 1), _2: s };
    } else {
      const _Some = _bind;
      const _rp = _Some;
      rp = _rp;
      break _L$2;
    }
  }
  if (rp <= p) {
    return { _0: "", _1: new _M0TPB5ArrayGsE(["E_CHECK_PARAM"], 1), _2: s };
  } else {
    const inner = _M0MPC16string6String21clamped__view_2einner(s, p + 1 | 0, rp);
    const codes = new _M0TPB5ArrayGsE([], 0);
    const _it = _M0MPC16string10StringView5split(inner, new _M0TPC16string10StringView(",", 0, 1));
    while (true) {
      let pair;
      _L$3: {
        const _bind = _M0MPB4Iter4nextGUsRPC14json4JsonEE(_it);
        if (_bind === undefined) {
          break;
        } else {
          const _Some = _bind;
          const _pair = _Some;
          pair = _pair;
          break _L$3;
        }
      }
      const kv = _M0MPC16string10StringView9to__owned(_M0MPC16string10StringView4trim(pair, undefined));
      if (_M0MPC16string6String9is__empty(kv)) {
        continue;
      }
      const eq = _M0MPC16string6String4find(kv, new _M0TPC16string10StringView("=", 0, 1));
      let pos;
      _L$4: {
        _L$5: {
          if (eq === undefined) {
            _M0MPC15array5Array4pushGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(codes, "E_CHECK_PARAM");
          } else {
            const _Some = eq;
            const _pos = _Some;
            pos = _pos;
            break _L$5;
          }
          break _L$4;
        }
        if (pos === 0) {
          _M0MPC15array5Array4pushGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(codes, "E_CHECK_PARAM");
        } else {
          const k = _M0MPC16string10StringView9to__owned(_M0MPC16string10StringView4trim(_M0MPC16string6String21clamped__view_2einner(kv, 0, pos), undefined));
          const v = _M0MPC16string10StringView9to__owned(_M0MPC16string10StringView4trim(_M0MPC16string6String21clamped__view_2einner(kv, pos + 1 | 0, undefined), undefined));
          if ((k === "interval" || k === "timeout") && !_M0FP311vicTop_2dcw10vsql_2dmbt4core15is__nonneg__int(v)) {
            _M0MPC15array5Array4pushGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(codes, "E_CHECK_INT");
          }
        }
      }
      continue;
    }
    const parts = new _M0TPB5ArrayGsE([], 0);
    const _it$2 = _M0MPC16string10StringView5split(inner, new _M0TPC16string10StringView(",", 0, 1));
    while (true) {
      let pair;
      _L$3: {
        const _bind = _M0MPB4Iter4nextGUsRPC14json4JsonEE(_it$2);
        if (_bind === undefined) {
          break;
        } else {
          const _Some = _bind;
          const _pair = _Some;
          pair = _pair;
          break _L$3;
        }
      }
      const kv = _M0MPC16string10StringView9to__owned(_M0MPC16string10StringView4trim(pair, undefined));
      if (!_M0MPC16string6String9is__empty(kv)) {
        _M0MPC15array5Array4pushGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(parts, kv);
      }
      continue;
    }
    return { _0: _M0MPC15array5Array4joinGsE(parts, new _M0TPC16string10StringView(",", 0, 1)), _1: codes, _2: _M0MPC16string10StringView9to__owned(_M0MPC16string10StringView4trim(_M0MPC16string6String21clamped__view_2einner(s, rp + 1 | 0, undefined), undefined)) };
  }
}
function _M0FP311vicTop_2dcw10vsql_2dmbt4core12split__words(s) {
  const out = new _M0TPB5ArrayGsE([], 0);
  const n = s.length;
  const start = new _M0TPB8MutLocalGiE(0);
  const i = new _M0TPB8MutLocalGiE(0);
  while (true) {
    if (i.val < n) {
      const _tmp = i.val;
      const c = _tmp >>> 0 < s.length ? s.charCodeAt(_tmp) : $oob();
      if (c === 32 || (c === 9 || (c === 10 || c === 13))) {
        if (i.val > start.val) {
          _M0MPC15array5Array4pushGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(out, _M0MPC16string10StringView9to__owned(_M0MPC16string6String21clamped__view_2einner(s, start.val, i.val)));
        }
        start.val = i.val + 1 | 0;
      }
      i.val = i.val + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  if (n > start.val) {
    _M0MPC15array5Array4pushGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(out, _M0MPC16string10StringView9to__owned(_M0MPC16string6String21clamped__view_2einner(s, start.val, undefined)));
  }
  return out;
}
function _M0MP311vicTop_2dcw10vsql_2dmbt4core9CheckSpec10with__mode(spec, line, mode, opts, codes) {
  return new _M0TP311vicTop_2dcw10vsql_2dmbt4core9CheckSpec(spec, line, mode, opts, codes);
}
function _M0FP311vicTop_2dcw10vsql_2dmbt4core18parse__check__spec(spec, line) {
  const s0 = _M0MPC16string10StringView9to__owned(_M0MPC16string6String4trim(spec, undefined));
  const s = new _M0TPB8MutLocalGsE(s0);
  const mode = new _M0TPB8MutLocalGsE("dep");
  const words = _M0FP311vicTop_2dcw10vsql_2dmbt4core12split__words(s0);
  if (_M0MPC15array5Array6lengthGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(words) > 0) {
    const head = _M0MPC16string6String9to__lower(_M0MPC15array5Array2atGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(words, 0));
    if (head === "result" || (head === "resgate" || head === "res")) {
      mode.val = "result";
      s.val = _M0MPC16string10StringView9to__owned(_M0MPC16string10StringView4trim(_M0MPC16string6String21clamped__view_2einner(s.val, head.length, undefined), undefined));
    } else {
      if (head === "dep" || head === "depgate") {
        mode.val = "dep";
        s.val = _M0MPC16string10StringView9to__owned(_M0MPC16string10StringView4trim(_M0MPC16string6String21clamped__view_2einner(s.val, head.length, undefined), undefined));
      } else {
        if (_M0FP311vicTop_2dcw10vsql_2dmbt4core21has__prefix__ci__word(s0, "assert")) {
          mode.val = "assert";
          s.val = _M0MPC16string10StringView9to__owned(_M0MPC16string10StringView4trim(_M0MPC16string6String21clamped__view_2einner(s0, 6, undefined), undefined));
        } else {
          const _bind = _M0MPC16string6String4find(_M0MPC15array5Array2atGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(words, 0), new _M0TPC16string10StringView("=", 0, 1));
          if (_bind === undefined) {
            if (head === "skip") {
            } else {
              if (_M0FP311vicTop_2dcw10vsql_2dmbt4core21has__prefix__ci__word(s0, "wait")) {
              } else {
                return _M0MP311vicTop_2dcw10vsql_2dmbt4core9CheckSpec10with__mode(s0, line, "legacy", new _M0TPB5ArrayGUssEE([], 0), new _M0TPB5ArrayGsE([], 0));
              }
            }
          }
        }
      }
    }
  }
  const codes = new _M0TPB5ArrayGsE([], 0);
  const wait_val = new _M0TPB8MutLocalGsE("");
  if (_M0FP311vicTop_2dcw10vsql_2dmbt4core21has__prefix__ci__word(s.val, "wait")) {
    let w_codes;
    let w;
    let rest;
    _L: {
      const _bind = _M0FP311vicTop_2dcw10vsql_2dmbt4core11parse__wait(s.val);
      const _w = _bind._0;
      const _w_codes = _bind._1;
      const _rest = _bind._2;
      w_codes = _w_codes;
      w = _w;
      rest = _rest;
      break _L;
    }
    wait_val.val = w;
    const _bind = w_codes.len;
    const _bind$2 = w_codes.buf;
    let _tmp = 0;
    while (true) {
      const _ = _tmp;
      if (_ < _bind) {
        const c = _bind$2[_];
        _M0MPC15array5Array4pushGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(codes, c);
        _tmp = _ + 1 | 0;
        continue;
      } else {
        break;
      }
    }
    s.val = rest;
  }
  const skip = new _M0TPB8MutLocalGbE(false);
  const need = new _M0TPB8MutLocalGsE("");
  const need_present = new _M0TPB8MutLocalGbE(false);
  const growth = new _M0TPB8MutLocalGsE("");
  const growth_present = new _M0TPB8MutLocalGbE(false);
  const expect = new _M0TPB8MutLocalGsE("");
  const expect_present = new _M0TPB8MutLocalGbE(false);
  const min = new _M0TPB8MutLocalGsE("");
  const min_present = new _M0TPB8MutLocalGbE(false);
  const max = new _M0TPB8MutLocalGsE("");
  const max_present = new _M0TPB8MutLocalGbE(false);
  const result = new _M0TPB8MutLocalGsE("");
  const result_present = new _M0TPB8MutLocalGbE(false);
  const rule = new _M0TPB8MutLocalGsE("");
  const rule_present = new _M0TPB8MutLocalGbE(false);
  const tb = new _M0TPB8MutLocalGsE("");
  const tb_present = new _M0TPB8MutLocalGbE(false);
  const part = new _M0TPB8MutLocalGsE("");
  const part_present = new _M0TPB8MutLocalGbE(false);
  const fixed = new _M0TPB8MutLocalGsE("");
  const fixed_present = new _M0TPB8MutLocalGbE(false);
  const metric = new _M0TPB8MutLocalGsE("");
  const metric_present = new _M0TPB8MutLocalGbE(false);
  const col = new _M0TPB8MutLocalGsE("");
  const col_present = new _M0TPB8MutLocalGbE(false);
  const op = new _M0TPB8MutLocalGsE("");
  const op_present = new _M0TPB8MutLocalGbE(false);
  const thr = new _M0TPB8MutLocalGsE("");
  const thr_present = new _M0TPB8MutLocalGbE(false);
  const predict = new _M0TPB8MutLocalGsE("");
  const predict_present = new _M0TPB8MutLocalGbE(false);
  const _bind = _M0FP311vicTop_2dcw10vsql_2dmbt4core12split__words(s.val);
  const _bind$2 = _bind.len;
  const _bind$3 = _bind.buf;
  let _tmp = 0;
  while (true) {
    const _ = _tmp;
    if (_ < _bind$2) {
      const tok = _bind$3[_];
      if (tok === "skip") {
        skip.val = true;
      } else {
        const eq = _M0MPC16string6String4find(tok, new _M0TPC16string10StringView("=", 0, 1));
        let pos;
        _L: {
          _L$2: {
            if (eq === undefined) {
              _M0MPC15array5Array4pushGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(codes, "E_CHECK_PARAM");
            } else {
              const _Some = eq;
              const _pos = _Some;
              pos = _pos;
              break _L$2;
            }
            break _L;
          }
          if (pos === 0) {
            _M0MPC15array5Array4pushGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(codes, "E_CHECK_PARAM");
          } else {
            const k = _M0MPC16string10StringView9to__owned(_M0MPC16string10StringView4trim(_M0MPC16string6String21clamped__view_2einner(tok, 0, pos), undefined));
            const v = _M0MPC16string10StringView9to__owned(_M0MPC16string10StringView4trim(_M0MPC16string6String21clamped__view_2einner(tok, pos + 1 | 0, undefined), undefined));
            if (!_M0FP311vicTop_2dcw10vsql_2dmbt4core14is__known__key(k)) {
              _M0MPC15array5Array4pushGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(codes, "E_CHECK_PARAM");
            }
            if (k === "need") {
              need.val = v;
              need_present.val = true;
            } else {
              if (k === "growth") {
                if (v === "") {
                  _M0MPC15array5Array4pushGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(codes, "E_CHECK_PARAM");
                } else {
                  growth.val = v;
                  growth_present.val = true;
                }
              } else {
                if (k === "expect") {
                  expect.val = v;
                  expect_present.val = true;
                } else {
                  if (k === "min") {
                    min.val = v;
                    min_present.val = true;
                    if (!_M0FP311vicTop_2dcw10vsql_2dmbt4core15is__nonneg__int(v)) {
                      _M0MPC15array5Array4pushGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(codes, "E_CHECK_INT");
                    }
                  } else {
                    if (k === "max") {
                      max.val = v;
                      max_present.val = true;
                      if (!_M0FP311vicTop_2dcw10vsql_2dmbt4core15is__nonneg__int(v)) {
                        _M0MPC15array5Array4pushGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(codes, "E_CHECK_INT");
                      }
                    } else {
                      if (k === "result") {
                        result.val = v;
                        result_present.val = true;
                      } else {
                        if (k === "rule") {
                          rule.val = v;
                          rule_present.val = true;
                        } else {
                          if (k === "tb" || k === "table") {
                            tb.val = v;
                            tb_present.val = true;
                          } else {
                            if (k === "part") {
                              part.val = v;
                              part_present.val = true;
                            } else {
                              if (k === "fixed") {
                                fixed.val = v;
                                fixed_present.val = true;
                              } else {
                                if (k === "metric") {
                                  metric.val = v;
                                  metric_present.val = true;
                                } else {
                                  if (k === "col") {
                                    col.val = v;
                                    col_present.val = true;
                                  } else {
                                    if (k === "op") {
                                      op.val = v;
                                      op_present.val = true;
                                    } else {
                                      if (k === "thr") {
                                        thr.val = v;
                                        thr_present.val = true;
                                      } else {
                                        if (k === "predict") {
                                          predict.val = v;
                                          predict_present.val = true;
                                        }
                                      }
                                    }
                                  }
                                }
                              }
                            }
                          }
                        }
                      }
                    }
                  }
                }
              }
            }
          }
        }
      }
      _tmp = _ + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  if ((rule_present.val || tb_present.val) && mode.val === "assert") {
    _M0MPC15array5Array4pushGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(codes, "E_CHECK_CONFLICT");
  }
  if ((rule_present.val || tb_present.val) && mode.val === "result") {
    _M0MPC15array5Array4pushGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(codes, "E_CHECK_CONFLICT");
  }
  if ((rule_present.val || tb_present.val) && _M0IP016_24default__implPB2Eq10not__equalGsE(wait_val.val, "")) {
    _M0MPC15array5Array4pushGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(codes, "E_CHECK_CONFLICT");
  }
  if (skip.val && (mode.val === "assert" || (mode.val === "result" || expect_present.val))) {
    _M0MPC15array5Array4pushGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(codes, "E_CHECK_CONFLICT");
  }
  if ((mode.val === "assert" || mode.val === "result") && _M0IP016_24default__implPB2Eq10not__equalGsE(wait_val.val, "")) {
    _M0MPC15array5Array4pushGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(codes, "E_CHECK_CONFLICT");
  }
  const opts = new _M0TPB5ArrayGUssEE([], 0);
  if (need_present.val) {
    _M0MPC15array5Array4pushGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(opts, { _0: "need", _1: need.val });
  }
  if (growth_present.val) {
    _M0MPC15array5Array4pushGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(opts, { _0: "growth", _1: growth.val });
  }
  if (_M0IP016_24default__implPB2Eq10not__equalGsE(wait_val.val, "")) {
    _M0MPC15array5Array4pushGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(opts, { _0: "wait", _1: wait_val.val });
  }
  if (expect_present.val) {
    _M0MPC15array5Array4pushGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(opts, { _0: "expect", _1: expect.val });
  }
  if (min_present.val) {
    _M0MPC15array5Array4pushGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(opts, { _0: "min", _1: min.val });
  }
  if (max_present.val) {
    _M0MPC15array5Array4pushGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(opts, { _0: "max", _1: max.val });
  }
  if (result_present.val) {
    _M0MPC15array5Array4pushGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(opts, { _0: "result", _1: result.val });
  }
  if (skip.val) {
    _M0MPC15array5Array4pushGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(opts, { _0: "skip", _1: "1" });
  }
  if (rule_present.val) {
    _M0MPC15array5Array4pushGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(opts, { _0: "rule", _1: rule.val });
  }
  if (tb_present.val) {
    _M0MPC15array5Array4pushGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(opts, { _0: "tb", _1: tb.val });
  }
  if (part_present.val) {
    _M0MPC15array5Array4pushGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(opts, { _0: "part", _1: part.val });
  }
  if (fixed_present.val) {
    _M0MPC15array5Array4pushGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(opts, { _0: "fixed", _1: fixed.val });
  }
  if (metric_present.val) {
    _M0MPC15array5Array4pushGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(opts, { _0: "metric", _1: metric.val });
  }
  if (col_present.val) {
    _M0MPC15array5Array4pushGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(opts, { _0: "col", _1: col.val });
  }
  if (op_present.val) {
    _M0MPC15array5Array4pushGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(opts, { _0: "op", _1: op.val });
  }
  if (thr_present.val) {
    _M0MPC15array5Array4pushGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(opts, { _0: "thr", _1: thr.val });
  }
  if (predict_present.val) {
    _M0MPC15array5Array4pushGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(opts, { _0: "predict", _1: predict.val });
  }
  return _M0MP311vicTop_2dcw10vsql_2dmbt4core9CheckSpec10with__mode(spec, line, mode.val, opts, codes);
}
function _M0FP311vicTop_2dcw10vsql_2dmbt4core16split__once__str(s, sep) {
  let p;
  _L: {
    const _bind = _M0MPC16string6String4find(s, new _M0TPC16string10StringView(sep, 0, sep.length));
    if (_bind === undefined) {
      return { _0: s, _1: "" };
    } else {
      const _Some = _bind;
      const _p = _Some;
      p = _p;
      break _L;
    }
  }
  return { _0: _M0MPC16string10StringView9to__owned(_M0MPC16string6String21clamped__view_2einner(s, 0, p)), _1: _M0MPC16string10StringView9to__owned(_M0MPC16string6String21clamped__view_2einner(s, p + sep.length | 0, undefined)) };
}
function _M0FP311vicTop_2dcw10vsql_2dmbt4core24parse__loop__tail__param(tail, line_no) {
  const t = new _M0TPB8MutLocalGsE(_M0MPC16string10StringView9to__owned(_M0MPC16string6String4trim(tail, undefined)));
  if (t.val === "") {
    return new _M0DTPB6ResultGsRP311vicTop_2dcw10vsql_2dmbt4core9VsqlErrorE2Ok("");
  }
  if (_M0MPC16string6String11has__prefix(t.val, new _M0TPC16string10StringView("[", 0, 1)) && _M0MPC16string6String11has__suffix(t.val, new _M0TPC16string10StringView("]", 0, 1))) {
    t.val = _M0MPC16string10StringView9to__owned(_M0MPC16string10StringView4trim(_M0MPC16string6String21clamped__view_2einner(t.val, 1, t.val.length - 1 | 0), undefined));
  }
  let key;
  let value;
  _L: {
    const _bind = _M0FP311vicTop_2dcw10vsql_2dmbt4core16split__once__str(t.val, "=");
    const _key = _bind._0;
    const _value = _bind._1;
    key = _key;
    value = _value;
    break _L;
  }
  const k = _M0MPC16string10StringView9to__owned(_M0MPC16string6String4trim(key, undefined));
  if (_M0IP016_24default__implPB2Eq10not__equalGsE(k, "parallel_work_id")) {
    return new _M0DTPB6ResultGsRP311vicTop_2dcw10vsql_2dmbt4core9VsqlErrorE3Err(_M0MP311vicTop_2dcw10vsql_2dmbt4core9VsqlError9VsqlError("E_LOOP_PARAM", line_no, `unknown loop parameter: ${k}`));
  }
  const v = _M0MPC16string10StringView9to__owned(_M0MPC16string6String4trim(value, undefined));
  if (v.length >= 2 && (_M0MPC16string6String11has__prefix(v, new _M0TPC16string10StringView("\"", 0, 1)) && _M0MPC16string6String11has__suffix(v, new _M0TPC16string10StringView("\"", 0, 1)))) {
    return new _M0DTPB6ResultGsRP311vicTop_2dcw10vsql_2dmbt4core9VsqlErrorE2Ok(_M0MPC16string10StringView9to__owned(_M0MPC16string6String21clamped__view_2einner(v, 1, v.length - 1 | 0)));
  }
  if (v === "" || (_M0MPC16string6String8contains(v, new _M0TPC16string10StringView(" ", 0, 1)) || (_M0MPC16string6String8contains(v, new _M0TPC16string10StringView("\t", 0, 1)) || _M0MPC16string6String8contains(v, new _M0TPC16string10StringView("\"", 0, 1))))) {
    return new _M0DTPB6ResultGsRP311vicTop_2dcw10vsql_2dmbt4core9VsqlErrorE3Err(_M0MP311vicTop_2dcw10vsql_2dmbt4core9VsqlError9VsqlError("E_LOOP_PARAM", line_no, `unknown loop parameter tail: ${t.val}`));
  }
  return new _M0DTPB6ResultGsRP311vicTop_2dcw10vsql_2dmbt4core9VsqlErrorE2Ok(v);
}
function _M0FP311vicTop_2dcw10vsql_2dmbt4core28split__trailing__mode__token(path) {
  const n = path.length;
  const in_quote = new _M0TPB8MutLocalGbE(false);
  const last_ws = new _M0TPB8MutLocalGiE(-1);
  const i = new _M0TPB8MutLocalGiE(0);
  while (true) {
    if (i.val < n) {
      const _tmp = i.val;
      const c = _tmp >>> 0 < path.length ? path.charCodeAt(_tmp) : $oob();
      if (c === 39) {
        in_quote.val = !in_quote.val;
      } else {
        if (!in_quote.val && (c === 32 || c === 9)) {
          last_ws.val = i.val;
        }
      }
      i.val = i.val + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  if (last_ws.val < 0) {
    return undefined;
  }
  const tail = _M0MPC16string10StringView9to__owned(_M0MPC16string10StringView4trim(_M0MPC16string6String21clamped__view_2einner(path, last_ws.val + 1 | 0, undefined), undefined));
  if (!_M0MPC16string6String11has__prefix(tail, new _M0TPC16string10StringView("mode=", 0, 5))) {
    return undefined;
  }
  return { _0: _M0MPC16string10StringView9to__owned(_M0MPC16string10StringView4trim(_M0MPC16string6String21clamped__view_2einner(path, 0, last_ws.val), undefined)), _1: _M0MPC16string10StringView9to__owned(_M0MPC16string10StringView4trim(_M0MPC16string6String21clamped__view_2einner(tail, 5, undefined), undefined)) };
}
function _M0FP311vicTop_2dcw10vsql_2dmbt4core15unquote__single(s) {
  if (!_M0MPC16string6String8contains(s, new _M0TPC16string10StringView("''", 0, 2))) {
    return s;
  }
  const sb = _M0MPB13StringBuilder21StringBuilder_2einner(8);
  const n = s.length;
  const i = new _M0TPB8MutLocalGiE(0);
  const seg = new _M0TPB8MutLocalGiE(0);
  while (true) {
    if (i.val < n) {
      let _tmp;
      const _tmp$2 = i.val;
      if ((_tmp$2 >>> 0 < s.length ? s.charCodeAt(_tmp$2) : $oob()) === 39) {
        let _tmp$3;
        if ((i.val + 1 | 0) < n) {
          const _tmp$4 = i.val + 1 | 0;
          _tmp$3 = (_tmp$4 >>> 0 < s.length ? s.charCodeAt(_tmp$4) : $oob()) === 39;
        } else {
          _tmp$3 = false;
        }
        _tmp = _tmp$3;
      } else {
        _tmp = false;
      }
      if (_tmp) {
        if (i.val > seg.val) {
          _M0MPB13StringBuilder17write__stringview(sb, _M0MPC16string6String21clamped__view_2einner(s, seg.val, i.val));
        }
        _M0IPB13StringBuilderPB6Logger13write__string(sb, "'");
        i.val = i.val + 2 | 0;
        seg.val = i.val;
        continue;
      }
      i.val = i.val + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  if (n > seg.val) {
    _M0MPB13StringBuilder17write__stringview(sb, _M0MPC16string6String21clamped__view_2einner(s, seg.val, undefined));
  }
  return _M0MPB13StringBuilder10to__string(sb);
}
function _M0MP311vicTop_2dcw10vsql_2dmbt4core8Document8Document(segments, vars, checks, includes, saves, loops, ends_with_newline, afters, doc_segs, var_line_deprecated, transforms, sinks, dialects, render_decls) {
  return new _M0TP311vicTop_2dcw10vsql_2dmbt4core8Document(segments, vars, checks, includes, saves, loops, ends_with_newline, afters, doc_segs, var_line_deprecated, transforms, sinks, dialects, render_decls);
}
function _M0MP311vicTop_2dcw10vsql_2dmbt4core8LoopSpec8LoopSpec(name, start, end, line, end_line, parallel_work_id, mode, loop_var, sep) {
  return new _M0TP311vicTop_2dcw10vsql_2dmbt4core8LoopSpec(name, start, end, line, end_line, parallel_work_id, mode, loop_var, sep);
}
function _M0MP311vicTop_2dcw10vsql_2dmbt4core8SaveSpec8SaveSpec(path, line, mode, kind) {
  return new _M0TP311vicTop_2dcw10vsql_2dmbt4core8SaveSpec(path, line, mode, kind);
}
function _M0MP311vicTop_2dcw10vsql_2dmbt4core8SinkSpec8SinkSpec(spec, line) {
  return new _M0TP311vicTop_2dcw10vsql_2dmbt4core8SinkSpec(spec, line);
}
function _M0MP311vicTop_2dcw10vsql_2dmbt4core10SqlInclude10SqlInclude(path, line) {
  return new _M0TP311vicTop_2dcw10vsql_2dmbt4core10SqlInclude(path, line);
}
function _M0MP311vicTop_2dcw10vsql_2dmbt4core13TransformSpec13TransformSpec(spec, line) {
  return new _M0TP311vicTop_2dcw10vsql_2dmbt4core13TransformSpec(spec, line);
}
function _M0MP311vicTop_2dcw10vsql_2dmbt4core6VarDef6VarDef(name, value, line) {
  return new _M0TP311vicTop_2dcw10vsql_2dmbt4core6VarDef(name, value, line, "str", "", "");
}
function _M0FP311vicTop_2dcw10vsql_2dmbt4core4scan(text) {
  const text$2 = _M0FP311vicTop_2dcw10vsql_2dmbt4core17normalize__source(text);
  const ends_nl = _M0MPC16string6String11has__suffix(text$2, new _M0TPC16string10StringView("\n", 0, 1));
  const lines = new _M0TPB8MutLocalGRPB5ArrayGsEE(new _M0TPB5ArrayGsE([], 0));
  const _it = _M0MPC16string6String5split(text$2, new _M0TPC16string10StringView("\n", 0, 1));
  while (true) {
    let v;
    _L: {
      const _bind = _M0MPB4Iter4nextGUsRPC14json4JsonEE(_it);
      if (_bind === undefined) {
        break;
      } else {
        const _Some = _bind;
        const _v = _Some;
        v = _v;
        break _L;
      }
    }
    _M0MPC15array5Array4pushGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(lines.val, _M0MPC16string10StringView9to__owned(v));
    continue;
  }
  if (ends_nl && (_M0MPC15array5Array6lengthGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(lines.val) > 0 && _M0MPC16string6String9is__empty(_M0MPC15array5Array2atGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(lines.val, _M0MPC15array5Array6lengthGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(lines.val) - 1 | 0)))) {
    const dropped = new _M0TPB5ArrayGsE([], 0);
    const k = new _M0TPB8MutLocalGiE(0);
    while (true) {
      if (k.val < (_M0MPC15array5Array6lengthGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(lines.val) - 1 | 0)) {
        _M0MPC15array5Array4pushGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(dropped, _M0MPC15array5Array2atGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(lines.val, k.val));
        k.val = k.val + 1 | 0;
        continue;
      } else {
        break;
      }
    }
    lines.val = dropped;
  }
  const segments = new _M0TPB5ArrayGRP311vicTop_2dcw10vsql_2dmbt4core7SegmentE([], 0);
  const vars = new _M0TPB5ArrayGUsRP311vicTop_2dcw10vsql_2dmbt4core6VarDefEE([], 0);
  const checks = new _M0TPB5ArrayGRP311vicTop_2dcw10vsql_2dmbt4core9CheckSpecE([], 0);
  const includes = new _M0TPB5ArrayGRP311vicTop_2dcw10vsql_2dmbt4core10SqlIncludeE([], 0);
  const saves = new _M0TPB5ArrayGRP311vicTop_2dcw10vsql_2dmbt4core8SaveSpecE([], 0);
  const loops = new _M0TPB5ArrayGRP311vicTop_2dcw10vsql_2dmbt4core8LoopSpecE([], 0);
  const afters = new _M0TPB5ArrayGRP311vicTop_2dcw10vsql_2dmbt4core8AfterDepE([], 0);
  const transforms = new _M0TPB5ArrayGRP311vicTop_2dcw10vsql_2dmbt4core13TransformSpecE([], 0);
  const sinks = new _M0TPB5ArrayGRP311vicTop_2dcw10vsql_2dmbt4core8SinkSpecE([], 0);
  const dialects = new _M0TPB5ArrayGsE([], 0);
  const renders = new _M0TPB5ArrayGsE([], 0);
  const var_line_deprecated = new _M0TPB5ArrayGiE([], 0);
  const block_open = new _M0TPB8MutLocalGbE(false);
  const block_line = new _M0TPB8MutLocalGiE(0);
  const var_block_seen = new _M0TPB8MutLocalGbE(false);
  const skip_until = new _M0TPB8MutLocalGiE(0);
  const i = new _M0TPB8MutLocalGiE(0);
  const open_stack = new _M0TPB5ArrayGiE([], 0);
  const _bind = lines.val;
  const _bind$2 = _bind.len;
  const _bind$3 = _bind.buf;
  let _tmp = 0;
  while (true) {
    const _ = _tmp;
    if (_ < _bind$2) {
      const line = _bind$3[_];
      _L: {
        const line_no = i.val + 1 | 0;
        if (line_no <= skip_until.val) {
          i.val = i.val + 1 | 0;
          break _L;
        }
        const trimmed = _M0MPC16string10StringView9to__owned(_M0MPC16string6String4trim(line, undefined));
        if (_M0FP311vicTop_2dcw10vsql_2dmbt4core14is__annotation(trimmed, "--@block")) {
          const rest = _M0MPC16string10StringView9to__owned(_M0MPC16string10StringView4trim(_M0MPC16string6String21clamped__view_2einner(trimmed, 8, undefined), undefined));
          let brace;
          _L$2: {
            const _bind$4 = _M0MPC16string6String4find(rest, new _M0TPC16string10StringView("{", 0, 1));
            if (_bind$4 === undefined) {
              return new _M0DTPB6ResultGRP311vicTop_2dcw10vsql_2dmbt4core8DocumentRP311vicTop_2dcw10vsql_2dmbt4core9VsqlErrorE3Err(_M0MP311vicTop_2dcw10vsql_2dmbt4core9VsqlError9VsqlError("E_BLOCK_SYNTAX", line_no, "--@block requires `<name> { ... --}`"));
            } else {
              const _Some = _bind$4;
              const _brace = _Some;
              brace = _brace;
              break _L$2;
            }
          }
          const name = _M0MPC16string10StringView9to__owned(_M0MPC16string10StringView4trim(_M0MPC16string6String21clamped__view_2einner(rest, 0, brace), undefined));
          if (_M0MPC16string6String9is__empty(name)) {
            return new _M0DTPB6ResultGRP311vicTop_2dcw10vsql_2dmbt4core8DocumentRP311vicTop_2dcw10vsql_2dmbt4core9VsqlErrorE3Err(_M0MP311vicTop_2dcw10vsql_2dmbt4core9VsqlError9VsqlError("E_BLOCK_NAME", line_no, "--@block requires a name"));
          }
          if (!_M0FP311vicTop_2dcw10vsql_2dmbt4core9is__ident(name)) {
            return new _M0DTPB6ResultGRP311vicTop_2dcw10vsql_2dmbt4core8DocumentRP311vicTop_2dcw10vsql_2dmbt4core9VsqlErrorE3Err(_M0MP311vicTop_2dcw10vsql_2dmbt4core9VsqlError9VsqlError("E_BLOCK_NAME", line_no, `invalid block name: ${name}`));
          }
          if (block_open.val) {
            return new _M0DTPB6ResultGRP311vicTop_2dcw10vsql_2dmbt4core8DocumentRP311vicTop_2dcw10vsql_2dmbt4core9VsqlErrorE3Err(_M0MP311vicTop_2dcw10vsql_2dmbt4core9VsqlError9VsqlError("E_BLOCK_NESTED", line_no, `--@block cannot nest (previous block opened at line ${_M0MPC13int3Int18to__string_2einner(block_line.val, 10)})`));
          }
          if (_M0MPC15array5Array6lengthGiE(open_stack) > 0) {
            return new _M0DTPB6ResultGRP311vicTop_2dcw10vsql_2dmbt4core8DocumentRP311vicTop_2dcw10vsql_2dmbt4core9VsqlErrorE3Err(_M0MP311vicTop_2dcw10vsql_2dmbt4core9VsqlError9VsqlError("E_BLOCK_IN_LOOP", line_no, "--@block is not allowed inside a loop body"));
          }
          if (_M0MPC16string6String11has__suffix(trimmed, new _M0TPC16string10StringView("--}", 0, 3))) {
            const body = _M0MPC16string10StringView9to__owned(_M0MPC16string10StringView4trim(_M0MPC16string6String21clamped__view_2einner(rest, brace + 1 | 0, rest.length - 3 | 0), undefined));
            let header;
            let p;
            _L$3: {
              _L$4: {
                const _bind$4 = _M0MPC16string6String4find(line, new _M0TPC16string10StringView("{", 0, 1));
                if (_bind$4 === undefined) {
                  header = _M0MPC16string10StringView9to__owned(_M0MPC16string6String21clamped__view_2einner(trimmed, 0, (8 + brace | 0) + 1 | 0));
                } else {
                  const _Some = _bind$4;
                  const _p = _Some;
                  p = _p;
                  break _L$4;
                }
                break _L$3;
              }
              header = _M0MPC16string10StringView9to__owned(_M0MPC16string6String21clamped__view_2einner(line, 0, p + 1 | 0));
            }
            _M0MPC15array5Array4pushGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(segments, new _M0DTP311vicTop_2dcw10vsql_2dmbt4core7Segment10BlockStart(name, line_no, header));
            if (!_M0MPC16string6String9is__empty(body)) {
              _M0MPC15array5Array4pushGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(segments, new _M0DTP311vicTop_2dcw10vsql_2dmbt4core7Segment3Raw(body, line_no));
            }
            _M0MPC15array5Array4pushGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(segments, new _M0DTP311vicTop_2dcw10vsql_2dmbt4core7Segment8BlockEnd("--}", line_no));
          } else {
            _M0MPC15array5Array4pushGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(segments, new _M0DTP311vicTop_2dcw10vsql_2dmbt4core7Segment10BlockStart(name, line_no, line));
            block_open.val = true;
            block_line.val = line_no;
          }
        } else {
          if (_M0FP311vicTop_2dcw10vsql_2dmbt4core14is__annotation(trimmed, "--@loop") || _M0MPC16string6String11has__prefix(trimmed, new _M0TPC16string10StringView("--@loop(", 0, 8))) {
            if (block_open.val) {
              return new _M0DTPB6ResultGRP311vicTop_2dcw10vsql_2dmbt4core8DocumentRP311vicTop_2dcw10vsql_2dmbt4core9VsqlErrorE3Err(_M0MP311vicTop_2dcw10vsql_2dmbt4core9VsqlError9VsqlError("E_BLOCK_LOOP", line_no, `--@loop is not allowed inside --@block (opened at line ${_M0MPC13int3Int18to__string_2einner(block_line.val, 10)})`));
            }
            const inline_body = new _M0TPB8MutLocalGsE("");
            const header = new _M0TPB8MutLocalGsE(trimmed);
            if (_M0MPC16string6String11has__suffix(trimmed, new _M0TPC16string10StringView("--}", 0, 3))) {
              const bp = _M0FP311vicTop_2dcw10vsql_2dmbt4core20find__unquoted__char(trimmed, 123);
              if (bp >= 0) {
                inline_body.val = _M0MPC16string10StringView9to__owned(_M0MPC16string10StringView4trim(_M0MPC16string6String21clamped__view_2einner(trimmed, bp + 1 | 0, trimmed.length - 3 | 0), undefined));
                header.val = _M0MPC16string10StringView9to__owned(_M0MPC16string6String21clamped__view_2einner(trimmed, 0, bp + 1 | 0));
              }
            }
            const inline_loop = header.val.length < trimmed.length;
            const rest_raw = _M0MPC16string10StringView9to__owned(_M0MPC16string10StringView4trim(_M0MPC16string6String21clamped__view_2einner(header.val, 7, undefined), undefined));
            const rest = _M0MPC16string6String11has__suffix(rest_raw, new _M0TPC16string10StringView("{", 0, 1)) ? _M0MPC16string10StringView9to__owned(_M0MPC16string10StringView4trim(_M0MPC16string6String21clamped__view_2einner(rest_raw, 0, rest_raw.length - 1 | 0), undefined)) : rest_raw;
            if (_M0MPC16string6String8contains(rest, new _M0TPC16string10StringView("(", 0, 1))) {
              let p;
              const _bind$4 = _M0MPC16string6String4find(rest, new _M0TPC16string10StringView("(", 0, 1));
              if (_bind$4 === undefined) {
                return new _M0DTPB6ResultGRP311vicTop_2dcw10vsql_2dmbt4core8DocumentRP311vicTop_2dcw10vsql_2dmbt4core9VsqlErrorE3Err(_M0MP311vicTop_2dcw10vsql_2dmbt4core9VsqlError9VsqlError("E_LOOP_SYNTAX", line_no, "loop syntax: `--@loop <name>(<var>[, '<sep>'])` or `--@loop <name> in <start>..<end>`"));
              } else {
                const _Some = _bind$4;
                const _p = _Some;
                p = _p;
              }
              const name = _M0MPC16string10StringView9to__owned(_M0MPC16string10StringView4trim(_M0MPC16string6String21clamped__view_2einner(rest, 0, p), undefined));
              const after = _M0MPC16string6String21clamped__view_2einner(rest, p + 1 | 0, undefined);
              const close = _M0FP311vicTop_2dcw10vsql_2dmbt4core18find__close__paren(after, 0);
              if (close < 0) {
                return new _M0DTPB6ResultGRP311vicTop_2dcw10vsql_2dmbt4core8DocumentRP311vicTop_2dcw10vsql_2dmbt4core9VsqlErrorE3Err(_M0MP311vicTop_2dcw10vsql_2dmbt4core9VsqlError9VsqlError("E_LOOP_SYNTAX", line_no, "loop syntax: `--@loop <name>(<var>[, '<sep>'])` or `--@loop <name> in <start>..<end>`"));
              }
              const inner = _M0MPC16string10StringView9to__owned(_M0MPC16string10StringView21clamped__view_2einner(after, 0, close));
              const tail = _M0MPC16string10StringView9to__owned(_M0MPC16string10StringView4trim(_M0MPC16string10StringView21clamped__view_2einner(after, close + 1 | 0, undefined), undefined));
              let var_part;
              let sep_part;
              _L$2: {
                const _bind$5 = _M0FP311vicTop_2dcw10vsql_2dmbt4core16split__once__str(inner, ",");
                const _var_part = _bind$5._0;
                const _sep_part = _bind$5._1;
                var_part = _var_part;
                sep_part = _sep_part;
                break _L$2;
              }
              const var_name = _M0MPC16string10StringView9to__owned(_M0MPC16string6String4trim(var_part, undefined));
              if (!_M0FP311vicTop_2dcw10vsql_2dmbt4core9is__ident(var_name)) {
                return new _M0DTPB6ResultGRP311vicTop_2dcw10vsql_2dmbt4core8DocumentRP311vicTop_2dcw10vsql_2dmbt4core9VsqlErrorE3Err(_M0MP311vicTop_2dcw10vsql_2dmbt4core9VsqlError9VsqlError("E_LOOP_NAME", line_no, `invalid loop variable: ${var_name}`));
              }
              const sep = new _M0TPB8MutLocalGsE(",");
              const sp = _M0MPC16string10StringView9to__owned(_M0MPC16string6String4trim(sep_part, undefined));
              if (_M0IP016_24default__implPB2Eq10not__equalGsE(sp, "")) {
                if (sp.length >= 2 && (_M0MPC16string6String11has__prefix(sp, new _M0TPC16string10StringView("'", 0, 1)) && _M0MPC16string6String11has__suffix(sp, new _M0TPC16string10StringView("'", 0, 1)))) {
                  sep.val = _M0FP311vicTop_2dcw10vsql_2dmbt4core15unquote__single(_M0MPC16string10StringView9to__owned(_M0MPC16string6String21clamped__view_2einner(sp, 1, sp.length - 1 | 0)));
                } else {
                  return new _M0DTPB6ResultGRP311vicTop_2dcw10vsql_2dmbt4core8DocumentRP311vicTop_2dcw10vsql_2dmbt4core9VsqlErrorE3Err(_M0MP311vicTop_2dcw10vsql_2dmbt4core9VsqlError9VsqlError("E_LOOP_SYNTAX", line_no, "loop separator must be quoted: '<sep>'"));
                }
              }
              const pwid = new _M0TPB8MutLocalGsE("");
              if (_M0IP016_24default__implPB2Eq10not__equalGsE(tail, "")) {
                let _tmp$2;
                let e;
                _L$3: {
                  _L$4: {
                    const _bind$5 = _M0FP311vicTop_2dcw10vsql_2dmbt4core24parse__loop__tail__param(tail, line_no);
                    if (_bind$5.$tag === 1) {
                      const _Ok = _bind$5;
                      const _v = _Ok._0;
                      _tmp$2 = _v;
                    } else {
                      const _Err = _bind$5;
                      const _e = _Err._0;
                      e = _e;
                      break _L$4;
                    }
                    break _L$3;
                  }
                  return new _M0DTPB6ResultGRP311vicTop_2dcw10vsql_2dmbt4core8DocumentRP311vicTop_2dcw10vsql_2dmbt4core9VsqlErrorE3Err(e);
                }
                pwid.val = _tmp$2;
              }
              const final_name = _M0MPC16string6String9is__empty(name) ? `loop${_M0MPC13int3Int18to__string_2einner(_M0MPC15array5Array6lengthGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(loops) + 1 | 0, 10)}` : name;
              if (!_M0FP311vicTop_2dcw10vsql_2dmbt4core9is__ident(final_name)) {
                return new _M0DTPB6ResultGRP311vicTop_2dcw10vsql_2dmbt4core8DocumentRP311vicTop_2dcw10vsql_2dmbt4core9VsqlErrorE3Err(_M0MP311vicTop_2dcw10vsql_2dmbt4core9VsqlError9VsqlError("E_LOOP_NAME", line_no, `invalid loop name: ${final_name}`));
              }
              if (_M0MPC15array5Array6lengthGiE(open_stack) > 0) {
                return new _M0DTPB6ResultGRP311vicTop_2dcw10vsql_2dmbt4core8DocumentRP311vicTop_2dcw10vsql_2dmbt4core9VsqlErrorE3Err(_M0MP311vicTop_2dcw10vsql_2dmbt4core9VsqlError9VsqlError("E_LOOP_NESTED", line_no, `--@loop cannot nest (previous loop opened at line ${_M0MPC13int3Int18to__string_2einner(_M0MPC15array5Array2atGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(loops, _M0MPC15array5Array2atGiE(open_stack, _M0MPC15array5Array6lengthGiE(open_stack) - 1 | 0)).line, 10)})`));
              }
              if (!inline_loop) {
                _M0MPC15array5Array4pushGiE(open_stack, _M0MPC15array5Array6lengthGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(loops));
              }
              _M0MPC15array5Array4pushGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(loops, _M0MP311vicTop_2dcw10vsql_2dmbt4core8LoopSpec8LoopSpec(final_name, "", "", line_no, inline_loop ? line_no : -1, pwid.val, "dynamic", var_name, sep.val));
              if (inline_loop) {
                _M0MPC15array5Array4pushGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(segments, new _M0DTP311vicTop_2dcw10vsql_2dmbt4core7Segment9LoopStart(final_name, "", "", line_no, header.val));
                if (!_M0MPC16string6String9is__empty(inline_body.val)) {
                  _M0MPC15array5Array4pushGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(segments, new _M0DTP311vicTop_2dcw10vsql_2dmbt4core7Segment3Raw(inline_body.val, line_no));
                }
                _M0MPC15array5Array4pushGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(segments, new _M0DTP311vicTop_2dcw10vsql_2dmbt4core7Segment7LoopEnd("--}", line_no));
              } else {
                _M0MPC15array5Array4pushGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(segments, new _M0DTP311vicTop_2dcw10vsql_2dmbt4core7Segment9LoopStart(final_name, "", "", line_no, line));
              }
            } else {
              let name;
              let range_full;
              _L$2: {
                const _bind$4 = _M0FP311vicTop_2dcw10vsql_2dmbt4core16split__once__str(rest, " in ");
                const _name = _bind$4._0;
                const _range_full = _bind$4._1;
                name = _name;
                range_full = _range_full;
                break _L$2;
              }
              const pwid = new _M0TPB8MutLocalGsE("");
              let range;
              let params;
              _L$3: {
                const _bind$4 = _M0FP311vicTop_2dcw10vsql_2dmbt4core16split__first__ws(range_full);
                const _range = _bind$4._0;
                const _params = _bind$4._1;
                range = _range;
                params = _params;
                break _L$3;
              }
              const pt = _M0MPC16string10StringView9to__owned(_M0MPC16string6String4trim(params, undefined));
              if (_M0IP016_24default__implPB2Eq10not__equalGsE(pt, "")) {
                let _tmp$2;
                let e;
                _L$4: {
                  _L$5: {
                    const _bind$4 = _M0FP311vicTop_2dcw10vsql_2dmbt4core24parse__loop__tail__param(pt, line_no);
                    if (_bind$4.$tag === 1) {
                      const _Ok = _bind$4;
                      const _v = _Ok._0;
                      _tmp$2 = _v;
                    } else {
                      const _Err = _bind$4;
                      const _e = _Err._0;
                      e = _e;
                      break _L$5;
                    }
                    break _L$4;
                  }
                  return new _M0DTPB6ResultGRP311vicTop_2dcw10vsql_2dmbt4core8DocumentRP311vicTop_2dcw10vsql_2dmbt4core9VsqlErrorE3Err(e);
                }
                pwid.val = _tmp$2;
              }
              let start;
              let end;
              _L$4: {
                const _bind$4 = _M0FP311vicTop_2dcw10vsql_2dmbt4core16split__once__str(range, "..");
                const _start = _bind$4._0;
                const _end = _bind$4._1;
                start = _start;
                end = _end;
                break _L$4;
              }
              if (_M0MPC16string6String9is__empty(name) || _M0MPC16string6String9is__empty(range)) {
                return new _M0DTPB6ResultGRP311vicTop_2dcw10vsql_2dmbt4core8DocumentRP311vicTop_2dcw10vsql_2dmbt4core9VsqlErrorE3Err(_M0MP311vicTop_2dcw10vsql_2dmbt4core9VsqlError9VsqlError("E_LOOP_SYNTAX", line_no, "loop syntax: `--@loop <name>(<var>[, '<sep>'])` or `--@loop <name> in <start>..<end>`"));
              }
              if (!_M0FP311vicTop_2dcw10vsql_2dmbt4core9is__ident(name)) {
                return new _M0DTPB6ResultGRP311vicTop_2dcw10vsql_2dmbt4core8DocumentRP311vicTop_2dcw10vsql_2dmbt4core9VsqlErrorE3Err(_M0MP311vicTop_2dcw10vsql_2dmbt4core9VsqlError9VsqlError("E_LOOP_NAME", line_no, `invalid loop name: ${name}`));
              }
              if (_M0MPC16string6String9is__empty(start) || _M0MPC16string6String9is__empty(end)) {
                return new _M0DTPB6ResultGRP311vicTop_2dcw10vsql_2dmbt4core8DocumentRP311vicTop_2dcw10vsql_2dmbt4core9VsqlErrorE3Err(_M0MP311vicTop_2dcw10vsql_2dmbt4core9VsqlError9VsqlError("E_LOOP_RANGE", line_no, `loop range must be \`<start>..<end>\`: ${range}`));
              }
              if (_M0MPC15array5Array6lengthGiE(open_stack) > 0) {
                return new _M0DTPB6ResultGRP311vicTop_2dcw10vsql_2dmbt4core8DocumentRP311vicTop_2dcw10vsql_2dmbt4core9VsqlErrorE3Err(_M0MP311vicTop_2dcw10vsql_2dmbt4core9VsqlError9VsqlError("E_LOOP_NESTED", line_no, `--@loop cannot nest (previous loop opened at line ${_M0MPC13int3Int18to__string_2einner(_M0MPC15array5Array2atGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(loops, _M0MPC15array5Array2atGiE(open_stack, _M0MPC15array5Array6lengthGiE(open_stack) - 1 | 0)).line, 10)})`));
              }
              if (!inline_loop) {
                _M0MPC15array5Array4pushGiE(open_stack, _M0MPC15array5Array6lengthGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(loops));
              }
              _M0MPC15array5Array4pushGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(loops, _M0MP311vicTop_2dcw10vsql_2dmbt4core8LoopSpec8LoopSpec(name, start, end, line_no, inline_loop ? line_no : -1, pwid.val, _M0FP311vicTop_2dcw10vsql_2dmbt4core10loop__mode(start, end), "", ""));
              if (inline_loop) {
                _M0MPC15array5Array4pushGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(segments, new _M0DTP311vicTop_2dcw10vsql_2dmbt4core7Segment9LoopStart(name, start, end, line_no, header.val));
                if (!_M0MPC16string6String9is__empty(inline_body.val)) {
                  _M0MPC15array5Array4pushGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(segments, new _M0DTP311vicTop_2dcw10vsql_2dmbt4core7Segment3Raw(inline_body.val, line_no));
                }
                _M0MPC15array5Array4pushGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(segments, new _M0DTP311vicTop_2dcw10vsql_2dmbt4core7Segment7LoopEnd("--}", line_no));
              } else {
                _M0MPC15array5Array4pushGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(segments, new _M0DTP311vicTop_2dcw10vsql_2dmbt4core7Segment9LoopStart(name, start, end, line_no, line));
              }
            }
          } else {
            if (_M0FP311vicTop_2dcw10vsql_2dmbt4core14is__annotation(trimmed, "--@endloop")) {
              if (_M0MPC15array5Array6lengthGiE(open_stack) > 0) {
                const idx = _M0MPC15array5Array2atGiE(open_stack, _M0MPC15array5Array6lengthGiE(open_stack) - 1 | 0);
                _M0MPC15array5Array3popGiE(open_stack);
                const l = _M0MPC15array5Array2atGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(loops, idx);
                _M0MPC15array5Array3setGUssEE(loops, idx, _M0MP311vicTop_2dcw10vsql_2dmbt4core8LoopSpec8LoopSpec(l.name, l.start, l.end, l.line, line_no, l.parallel_work_id, l.mode, l.loop_var, l.sep));
              }
              _M0MPC15array5Array4pushGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(segments, new _M0DTP311vicTop_2dcw10vsql_2dmbt4core7Segment7LoopEnd(line, line_no));
            } else {
              if (_M0FP311vicTop_2dcw10vsql_2dmbt4core14is__annotation(trimmed, "--@var")) {
                const rest = _M0MPC16string10StringView9to__owned(_M0MPC16string10StringView4trim(_M0MPC16string6String21clamped__view_2einner(trimmed, 6, undefined), undefined));
                if (_M0MPC16string6String11has__prefix(rest, new _M0TPC16string10StringView("{", 0, 1))) {
                  if (_M0FP311vicTop_2dcw10vsql_2dmbt4core22has__non__var__segment(segments)) {
                    return new _M0DTPB6ResultGRP311vicTop_2dcw10vsql_2dmbt4core8DocumentRP311vicTop_2dcw10vsql_2dmbt4core9VsqlErrorE3Err(_M0MP311vicTop_2dcw10vsql_2dmbt4core9VsqlError9VsqlError("E_VAR_POS", line_no, "--@var block must appear before any SQL / annotation"));
                  }
                  if (var_block_seen.val) {
                    return new _M0DTPB6ResultGRP311vicTop_2dcw10vsql_2dmbt4core8DocumentRP311vicTop_2dcw10vsql_2dmbt4core9VsqlErrorE3Err(_M0MP311vicTop_2dcw10vsql_2dmbt4core9VsqlError9VsqlError("E_VAR_DUP", line_no, "at most one --@var block per file"));
                  }
                  var_block_seen.val = true;
                  const j = new _M0TPB8MutLocalGiE(i.val + 1 | 0);
                  const closed = new _M0TPB8MutLocalGbE(false);
                  if (_M0MPC16string6String11has__suffix(trimmed, new _M0TPC16string10StringView("--}", 0, 3))) {
                    const brace = _M0MPC16string6String4find(rest, new _M0TPC16string10StringView("{", 0, 1));
                    let b;
                    _L$2: {
                      _L$3: {
                        if (brace === undefined) {
                        } else {
                          const _Some = brace;
                          const _b = _Some;
                          b = _b;
                          break _L$3;
                        }
                        break _L$2;
                      }
                      const body = _M0MPC16string10StringView9to__owned(_M0MPC16string10StringView4trim(_M0MPC16string6String21clamped__view_2einner(rest, b + 1 | 0, rest.length - 3 | 0), undefined));
                      let e;
                      _L$4: {
                        _L$5: {
                          const _bind$4 = _M0FP311vicTop_2dcw10vsql_2dmbt4core19apply__var__entries(body, line_no, vars, segments);
                          if (_bind$4.$tag === 0) {
                            const _Err = _bind$4;
                            const _e = _Err._0;
                            e = _e;
                            break _L$5;
                          }
                          break _L$4;
                        }
                        return new _M0DTPB6ResultGRP311vicTop_2dcw10vsql_2dmbt4core8DocumentRP311vicTop_2dcw10vsql_2dmbt4core9VsqlErrorE3Err(e);
                      }
                    }
                    closed.val = true;
                  } else {
                    let b;
                    _L$2: {
                      _L$3: {
                        const _bind$4 = _M0MPC16string6String4find(rest, new _M0TPC16string10StringView("{", 0, 1));
                        if (_bind$4 === undefined) {
                        } else {
                          const _Some = _bind$4;
                          const _b = _Some;
                          b = _b;
                          break _L$3;
                        }
                        break _L$2;
                      }
                      const head = _M0MPC16string10StringView9to__owned(_M0MPC16string10StringView4trim(_M0MPC16string6String21clamped__view_2einner(rest, b + 1 | 0, rest.length), undefined));
                      if (!_M0MPC16string6String9is__empty(head)) {
                        let e;
                        _L$4: {
                          _L$5: {
                            const _bind$4 = _M0FP311vicTop_2dcw10vsql_2dmbt4core19apply__var__entries(head, line_no, vars, segments);
                            if (_bind$4.$tag === 0) {
                              const _Err = _bind$4;
                              const _e = _Err._0;
                              e = _e;
                              break _L$5;
                            }
                            break _L$4;
                          }
                          return new _M0DTPB6ResultGRP311vicTop_2dcw10vsql_2dmbt4core8DocumentRP311vicTop_2dcw10vsql_2dmbt4core9VsqlErrorE3Err(e);
                        }
                      }
                    }
                    while (true) {
                      if (j.val < _M0MPC15array5Array6lengthGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(lines.val)) {
                        const raw_j = _M0MPC15array5Array2atGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(lines.val, j.val);
                        const t = _M0MPC16string10StringView9to__owned(_M0MPC16string6String4trim(raw_j, undefined));
                        const ln_j = j.val + 1 | 0;
                        if (_M0MPC16string6String11has__suffix(t, new _M0TPC16string10StringView("--}", 0, 3))) {
                          const body = _M0MPC16string10StringView9to__owned(_M0MPC16string10StringView4trim(_M0MPC16string6String21clamped__view_2einner(t, 0, t.length - 3 | 0), undefined));
                          if (!_M0MPC16string6String9is__empty(body)) {
                            let e;
                            _L$3: {
                              _L$4: {
                                const _bind$4 = _M0FP311vicTop_2dcw10vsql_2dmbt4core19apply__var__entries(body, ln_j, vars, segments);
                                if (_bind$4.$tag === 0) {
                                  const _Err = _bind$4;
                                  const _e = _Err._0;
                                  e = _e;
                                  break _L$4;
                                }
                                break _L$3;
                              }
                              return new _M0DTPB6ResultGRP311vicTop_2dcw10vsql_2dmbt4core8DocumentRP311vicTop_2dcw10vsql_2dmbt4core9VsqlErrorE3Err(e);
                            }
                          }
                          closed.val = true;
                          j.val = j.val + 1 | 0;
                          break;
                        }
                        if (!_M0MPC16string6String9is__empty(t)) {
                          let e;
                          _L$3: {
                            _L$4: {
                              const _bind$4 = _M0FP311vicTop_2dcw10vsql_2dmbt4core19apply__var__entries(t, ln_j, vars, segments);
                              if (_bind$4.$tag === 0) {
                                const _Err = _bind$4;
                                const _e = _Err._0;
                                e = _e;
                                break _L$4;
                              }
                              break _L$3;
                            }
                            return new _M0DTPB6ResultGRP311vicTop_2dcw10vsql_2dmbt4core8DocumentRP311vicTop_2dcw10vsql_2dmbt4core9VsqlErrorE3Err(e);
                          }
                        }
                        j.val = j.val + 1 | 0;
                        continue;
                      } else {
                        break;
                      }
                    }
                  }
                  if (!closed.val) {
                    return new _M0DTPB6ResultGRP311vicTop_2dcw10vsql_2dmbt4core8DocumentRP311vicTop_2dcw10vsql_2dmbt4core9VsqlErrorE3Err(_M0MP311vicTop_2dcw10vsql_2dmbt4core9VsqlError9VsqlError("E_VAR_BLOCK_UNCLOSED", line_no, "--@var { is never closed with `--}`"));
                  }
                  skip_until.val = j.val;
                } else {
                  const rest_t = _M0MPC16string10StringView9to__owned(_M0MPC16string6String4trim(rest, undefined));
                  if (_M0MPC16string6String8contains(rest_t, new _M0TPC16string10StringView("<-", 0, 2)) || _M0MPC16string6String8contains(rest_t, new _M0TPC16string10StringView("<~", 0, 2))) {
                    return new _M0DTPB6ResultGRP311vicTop_2dcw10vsql_2dmbt4core8DocumentRP311vicTop_2dcw10vsql_2dmbt4core9VsqlErrorE3Err(_M0MP311vicTop_2dcw10vsql_2dmbt4core9VsqlError9VsqlError("E_VAR_ENTRY", line_no, `line-form \`--@var\` does not support \`<-\`/\`<~\` binding; use block form \`--@var { NAME <- expr --}\`: ${rest}`));
                  }
                  let name;
                  let value;
                  _L$2: {
                    const _bind$4 = _M0FP311vicTop_2dcw10vsql_2dmbt4core18split__once__space(rest);
                    const _name = _bind$4._0;
                    const _value = _bind$4._1;
                    name = _name;
                    value = _value;
                    break _L$2;
                  }
                  if (_M0MPC16string6String9is__empty(name) || _M0MPC16string6String9is__empty(value)) {
                    return new _M0DTPB6ResultGRP311vicTop_2dcw10vsql_2dmbt4core8DocumentRP311vicTop_2dcw10vsql_2dmbt4core9VsqlErrorE3Err(_M0MP311vicTop_2dcw10vsql_2dmbt4core9VsqlError9VsqlError("E_VAR_MISSING", line_no, "--@var requires `name` and `value`"));
                  }
                  if (!_M0FP311vicTop_2dcw10vsql_2dmbt4core9is__ident(name)) {
                    return new _M0DTPB6ResultGRP311vicTop_2dcw10vsql_2dmbt4core8DocumentRP311vicTop_2dcw10vsql_2dmbt4core9VsqlErrorE3Err(_M0MP311vicTop_2dcw10vsql_2dmbt4core9VsqlError9VsqlError("E_VAR_NAME", line_no, `invalid variable name: ${name}`));
                  }
                  let prev;
                  _L$3: {
                    _L$4: {
                      const _bind$4 = _M0FP311vicTop_2dcw10vsql_2dmbt4core9find__var(vars, name);
                      if (_bind$4 === undefined) {
                      } else {
                        const _Some = _bind$4;
                        const _prev = _Some;
                        prev = _prev;
                        break _L$4;
                      }
                      break _L$3;
                    }
                    return new _M0DTPB6ResultGRP311vicTop_2dcw10vsql_2dmbt4core8DocumentRP311vicTop_2dcw10vsql_2dmbt4core9VsqlErrorE3Err(_M0MP311vicTop_2dcw10vsql_2dmbt4core9VsqlError9VsqlError("E_VAR_REDEFINE", line_no, `variable ${name} redefined (first defined at line ${_M0MPC13int3Int18to__string_2einner(prev.line, 10)})`));
                  }
                  _M0MPC15array5Array4pushGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(vars, { _0: name, _1: _M0MP311vicTop_2dcw10vsql_2dmbt4core6VarDef6VarDef(name, value, line_no) });
                  _M0MPC15array5Array4pushGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(segments, new _M0DTP311vicTop_2dcw10vsql_2dmbt4core7Segment3Var(name, value, line_no, line));
                  _M0MPC15array5Array4pushGiE(var_line_deprecated, line_no);
                }
              } else {
                if (_M0FP311vicTop_2dcw10vsql_2dmbt4core14is__annotation(trimmed, "--@check") || (_M0FP311vicTop_2dcw10vsql_2dmbt4core14is__annotation(trimmed, "--@depgate") || _M0FP311vicTop_2dcw10vsql_2dmbt4core14is__annotation(trimmed, "--@resgate"))) {
                  const tag = _M0FP311vicTop_2dcw10vsql_2dmbt4core14is__annotation(trimmed, "--@depgate") ? "--@depgate" : _M0FP311vicTop_2dcw10vsql_2dmbt4core14is__annotation(trimmed, "--@resgate") ? "--@resgate" : "--@check";
                  const len = tag.length;
                  const rest = _M0MPC16string10StringView9to__owned(_M0MPC16string10StringView4trim(_M0MPC16string6String21clamped__view_2einner(trimmed, len, undefined), undefined));
                  const spec = _M0FP311vicTop_2dcw10vsql_2dmbt4core11check__spec(tag, rest);
                  const parsed = _M0FP311vicTop_2dcw10vsql_2dmbt4core18parse__check__spec(spec, line_no);
                  _M0MPC15array5Array4pushGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(checks, parsed);
                  _M0MPC15array5Array4pushGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(segments, new _M0DTP311vicTop_2dcw10vsql_2dmbt4core7Segment5Check(spec, line_no, line));
                } else {
                  if (_M0FP311vicTop_2dcw10vsql_2dmbt4core14is__annotation(trimmed, "--@after")) {
                    const rest = _M0MPC16string10StringView9to__owned(_M0MPC16string10StringView4trim(_M0MPC16string6String21clamped__view_2einner(trimmed, 8, undefined), undefined));
                    let deps;
                    _L$2: {
                      let e;
                      _L$3: {
                        const _bind$4 = _M0FP311vicTop_2dcw10vsql_2dmbt4core12parse__after(rest, line_no, line);
                        if (_bind$4.$tag === 0) {
                          const _Err = _bind$4;
                          const _e = _Err._0;
                          e = _e;
                          break _L$3;
                        } else {
                          const _Ok = _bind$4;
                          const _deps = _Ok._0;
                          deps = _deps;
                          break _L$2;
                        }
                      }
                      return new _M0DTPB6ResultGRP311vicTop_2dcw10vsql_2dmbt4core8DocumentRP311vicTop_2dcw10vsql_2dmbt4core9VsqlErrorE3Err(e);
                    }
                    const _bind$4 = deps.len;
                    const _bind$5 = deps.buf;
                    let _tmp$2 = 0;
                    while (true) {
                      const _$2 = _tmp$2;
                      if (_$2 < _bind$4) {
                        const d = _bind$5[_$2];
                        _M0MPC15array5Array4pushGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(afters, d);
                        _tmp$2 = _$2 + 1 | 0;
                        continue;
                      } else {
                        break;
                      }
                    }
                    _M0MPC15array5Array4pushGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(segments, new _M0DTP311vicTop_2dcw10vsql_2dmbt4core7Segment5After(rest, line_no, line));
                  } else {
                    if (_M0FP311vicTop_2dcw10vsql_2dmbt4core14is__annotation(trimmed, "--@sql")) {
                      const name = _M0MPC16string10StringView9to__owned(_M0MPC16string10StringView4trim(_M0MPC16string6String21clamped__view_2einner(trimmed, 6, undefined), undefined));
                      if (_M0MPC16string6String9is__empty(name)) {
                        return new _M0DTPB6ResultGRP311vicTop_2dcw10vsql_2dmbt4core8DocumentRP311vicTop_2dcw10vsql_2dmbt4core9VsqlErrorE3Err(_M0MP311vicTop_2dcw10vsql_2dmbt4core9VsqlError9VsqlError("E_SQL_EMPTY", line_no, "--@sql requires a name"));
                      }
                      if (!_M0FP311vicTop_2dcw10vsql_2dmbt4core9is__ident(name)) {
                        return new _M0DTPB6ResultGRP311vicTop_2dcw10vsql_2dmbt4core8DocumentRP311vicTop_2dcw10vsql_2dmbt4core9VsqlErrorE3Err(_M0MP311vicTop_2dcw10vsql_2dmbt4core9VsqlError9VsqlError("E_SQL_NAME", line_no, `invalid @sql segment name: ${name}`));
                      }
                      _M0MPC15array5Array4pushGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(segments, new _M0DTP311vicTop_2dcw10vsql_2dmbt4core7Segment3Sql(name, line_no, line));
                    } else {
                      if (_M0FP311vicTop_2dcw10vsql_2dmbt4core14is__annotation(trimmed, "--@include")) {
                        const path = _M0MPC16string10StringView9to__owned(_M0MPC16string10StringView4trim(_M0MPC16string6String21clamped__view_2einner(trimmed, 10, undefined), undefined));
                        if (_M0MPC16string6String9is__empty(path)) {
                          return new _M0DTPB6ResultGRP311vicTop_2dcw10vsql_2dmbt4core8DocumentRP311vicTop_2dcw10vsql_2dmbt4core9VsqlErrorE3Err(_M0MP311vicTop_2dcw10vsql_2dmbt4core9VsqlError9VsqlError("E_INCLUDE_EMPTY", line_no, "--@include requires a path"));
                        }
                        _M0MPC15array5Array4pushGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(includes, _M0MP311vicTop_2dcw10vsql_2dmbt4core10SqlInclude10SqlInclude(path, line_no));
                        _M0MPC15array5Array4pushGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(segments, new _M0DTP311vicTop_2dcw10vsql_2dmbt4core7Segment7Include(path, line_no, line));
                      } else {
                        if (_M0FP311vicTop_2dcw10vsql_2dmbt4core14is__annotation(trimmed, "--@save")) {
                          const path = _M0MPC16string10StringView9to__owned(_M0MPC16string10StringView4trim(_M0MPC16string6String21clamped__view_2einner(trimmed, 7, undefined), undefined));
                          if (_M0MPC16string6String9is__empty(path)) {
                            return new _M0DTPB6ResultGRP311vicTop_2dcw10vsql_2dmbt4core8DocumentRP311vicTop_2dcw10vsql_2dmbt4core9VsqlErrorE3Err(_M0MP311vicTop_2dcw10vsql_2dmbt4core9VsqlError9VsqlError("E_SAVE_EMPTY", line_no, "--@save requires a path"));
                          }
                          const save_mode = new _M0TPB8MutLocalGsE("overwrite");
                          const bare_path = new _M0TPB8MutLocalGsE(path);
                          let head;
                          let mv;
                          _L$2: {
                            _L$3: {
                              const _bind$4 = _M0FP311vicTop_2dcw10vsql_2dmbt4core28split__trailing__mode__token(path);
                              if (_bind$4 === undefined) {
                              } else {
                                const _Some = _bind$4;
                                const _x = _Some;
                                const _head = _x._0;
                                const _mv = _x._1;
                                head = _head;
                                mv = _mv;
                                break _L$3;
                              }
                              break _L$2;
                            }
                            if (!_M0FP311vicTop_2dcw10vsql_2dmbt4core21is__valid__save__mode(mv)) {
                              return new _M0DTPB6ResultGRP311vicTop_2dcw10vsql_2dmbt4core8DocumentRP311vicTop_2dcw10vsql_2dmbt4core9VsqlErrorE3Err(_M0MP311vicTop_2dcw10vsql_2dmbt4core9VsqlError9VsqlError("E_SAVE_MODE", line_no, `--@save mode must be overwrite/append/ignore/error (got: ${mv})`));
                            }
                            save_mode.val = mv;
                            bare_path.val = head;
                            if (_M0MPC16string6String9is__empty(bare_path.val)) {
                              return new _M0DTPB6ResultGRP311vicTop_2dcw10vsql_2dmbt4core8DocumentRP311vicTop_2dcw10vsql_2dmbt4core9VsqlErrorE3Err(_M0MP311vicTop_2dcw10vsql_2dmbt4core9VsqlError9VsqlError("E_SAVE_EMPTY", line_no, "--@save requires a path"));
                            }
                          }
                          const store = new _M0TPB8MutLocalGsE(bare_path.val);
                          const save_kind = new _M0TPB8MutLocalGsE("file");
                          if (_M0MPC16string6String11has__prefix(bare_path.val, new _M0TPC16string10StringView("dir:", 0, 4))) {
                            const d = _M0MPC16string10StringView9to__owned(_M0MPC16string10StringView4trim(_M0MPC16string6String21clamped__view_2einner(bare_path.val, 4, undefined), undefined));
                            if (!(d.length >= 2 && (_M0MPC16string6String11has__prefix(d, new _M0TPC16string10StringView("'", 0, 1)) && _M0MPC16string6String11has__suffix(d, new _M0TPC16string10StringView("'", 0, 1))))) {
                              return new _M0DTPB6ResultGRP311vicTop_2dcw10vsql_2dmbt4core8DocumentRP311vicTop_2dcw10vsql_2dmbt4core9VsqlErrorE3Err(_M0MP311vicTop_2dcw10vsql_2dmbt4core9VsqlError9VsqlError("E_SAVE_SYNTAX", line_no, "save dir form must be quoted: dir:'<dir>'"));
                            }
                            store.val = _M0MPC16string10StringView9to__owned(_M0MPC16string6String21clamped__view_2einner(d, 1, d.length - 1 | 0));
                            if (_M0MPC16string10StringView9is__empty(_M0MPC16string6String4trim(store.val, undefined))) {
                              return new _M0DTPB6ResultGRP311vicTop_2dcw10vsql_2dmbt4core8DocumentRP311vicTop_2dcw10vsql_2dmbt4core9VsqlErrorE3Err(_M0MP311vicTop_2dcw10vsql_2dmbt4core9VsqlError9VsqlError("E_SAVE_EMPTY", line_no, "--@save requires a path"));
                            }
                            save_kind.val = "dir";
                          } else {
                            if (bare_path.val.length >= 2 && (_M0MPC16string6String11has__prefix(bare_path.val, new _M0TPC16string10StringView("'", 0, 1)) && _M0MPC16string6String11has__suffix(bare_path.val, new _M0TPC16string10StringView("'", 0, 1)))) {
                              store.val = _M0MPC16string10StringView9to__owned(_M0MPC16string6String21clamped__view_2einner(bare_path.val, 1, bare_path.val.length - 1 | 0));
                            }
                          }
                          _M0MPC15array5Array4pushGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(saves, _M0MP311vicTop_2dcw10vsql_2dmbt4core8SaveSpec8SaveSpec(store.val, line_no, save_mode.val, save_kind.val));
                          _M0MPC15array5Array4pushGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(segments, new _M0DTP311vicTop_2dcw10vsql_2dmbt4core7Segment4Save(store.val, line_no, line));
                        } else {
                          if (_M0FP311vicTop_2dcw10vsql_2dmbt4core14is__annotation(trimmed, "--@transform")) {
                            const rest = _M0MPC16string10StringView9to__owned(_M0MPC16string10StringView4trim(_M0MPC16string6String21clamped__view_2einner(trimmed, 12, undefined), undefined));
                            if (_M0MPC16string6String9is__empty(rest)) {
                              return new _M0DTPB6ResultGRP311vicTop_2dcw10vsql_2dmbt4core8DocumentRP311vicTop_2dcw10vsql_2dmbt4core9VsqlErrorE3Err(_M0MP311vicTop_2dcw10vsql_2dmbt4core9VsqlError9VsqlError("E_TRANSFORM_EMPTY", line_no, "--@transform requires a spec"));
                            }
                            _M0MPC15array5Array4pushGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(transforms, _M0MP311vicTop_2dcw10vsql_2dmbt4core13TransformSpec13TransformSpec(rest, line_no));
                            _M0MPC15array5Array4pushGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(segments, new _M0DTP311vicTop_2dcw10vsql_2dmbt4core7Segment9Transform(rest, line_no, line));
                          } else {
                            if (_M0FP311vicTop_2dcw10vsql_2dmbt4core14is__annotation(trimmed, "--@sink")) {
                              const rest = _M0MPC16string10StringView9to__owned(_M0MPC16string10StringView4trim(_M0MPC16string6String21clamped__view_2einner(trimmed, 7, undefined), undefined));
                              if (_M0MPC16string6String9is__empty(rest)) {
                                return new _M0DTPB6ResultGRP311vicTop_2dcw10vsql_2dmbt4core8DocumentRP311vicTop_2dcw10vsql_2dmbt4core9VsqlErrorE3Err(_M0MP311vicTop_2dcw10vsql_2dmbt4core9VsqlError9VsqlError("E_SINK_EMPTY", line_no, "--@sink requires a spec"));
                              }
                              _M0MPC15array5Array4pushGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(sinks, _M0MP311vicTop_2dcw10vsql_2dmbt4core8SinkSpec8SinkSpec(rest, line_no));
                              _M0MPC15array5Array4pushGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(segments, new _M0DTP311vicTop_2dcw10vsql_2dmbt4core7Segment4Sink(rest, line_no, line));
                            } else {
                              if (_M0FP311vicTop_2dcw10vsql_2dmbt4core14is__annotation(trimmed, "--@dialect")) {
                                const rest = _M0MPC16string10StringView9to__owned(_M0MPC16string10StringView4trim(_M0MPC16string6String21clamped__view_2einner(trimmed, 10, undefined), undefined));
                                if (_M0MPC16string6String9is__empty(rest) || !_M0FP311vicTop_2dcw10vsql_2dmbt4core9is__ident(rest)) {
                                  return new _M0DTPB6ResultGRP311vicTop_2dcw10vsql_2dmbt4core8DocumentRP311vicTop_2dcw10vsql_2dmbt4core9VsqlErrorE3Err(_M0MP311vicTop_2dcw10vsql_2dmbt4core9VsqlError9VsqlError("E_DIALECT_SYNTAX", line_no, `--@dialect requires a single dialect name: ${rest}`));
                                }
                                _M0MPC15array5Array4pushGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(dialects, rest);
                                _M0MPC15array5Array4pushGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(segments, new _M0DTP311vicTop_2dcw10vsql_2dmbt4core7Segment7Dialect(rest, line_no, line));
                              } else {
                                if (_M0FP311vicTop_2dcw10vsql_2dmbt4core14is__annotation(trimmed, "--@render")) {
                                  const rd = _M0MPC16string10StringView9to__owned(_M0MPC16string10StringView4trim(_M0MPC16string6String21clamped__view_2einner(trimmed, 9, undefined), undefined));
                                  const low = _M0FP311vicTop_2dcw10vsql_2dmbt4core12ascii__lower(rd);
                                  let decl;
                                  if (low === "auto") {
                                    decl = "auto";
                                  } else {
                                    if (low === "none") {
                                      decl = "none";
                                    } else {
                                      if (_M0MPC16string6String11has__prefix(low, new _M0TPC16string10StringView("vars=", 0, 5))) {
                                        const parts = _M0MPC16string10StringView5split(_M0MPC16string6String21clamped__view_2einner(low, "vars=".length, undefined), new _M0TPC16string10StringView(",", 0, 1));
                                        const names = _M0MPB13StringBuilder21StringBuilder_2einner(8);
                                        const first = new _M0TPB8MutLocalGbE(true);
                                        const ok = new _M0TPB8MutLocalGbE(true);
                                        const _it$2 = parts;
                                        while (true) {
                                          let p;
                                          _L$2: {
                                            const _bind$4 = _M0MPB4Iter4nextGUsRPC14json4JsonEE(_it$2);
                                            if (_bind$4 === undefined) {
                                              break;
                                            } else {
                                              const _Some = _bind$4;
                                              const _p = _Some;
                                              p = _p;
                                              break _L$2;
                                            }
                                          }
                                          const x = _M0MPC16string10StringView9to__owned(_M0MPC16string10StringView4trim(p, undefined));
                                          if (!_M0FP311vicTop_2dcw10vsql_2dmbt4core9is__ident(x)) {
                                            ok.val = false;
                                            break;
                                          }
                                          if (!first.val) {
                                            _M0IPB13StringBuilderPB6Logger11write__char(names, 44);
                                          }
                                          _M0IPB13StringBuilderPB6Logger13write__string(names, x);
                                          first.val = false;
                                          continue;
                                        }
                                        if (!ok.val) {
                                          return new _M0DTPB6ResultGRP311vicTop_2dcw10vsql_2dmbt4core8DocumentRP311vicTop_2dcw10vsql_2dmbt4core9VsqlErrorE3Err(_M0MP311vicTop_2dcw10vsql_2dmbt4core9VsqlError9VsqlError("E_RENDER_SYNTAX", line_no, `--@render 只支持 auto | none | vars=a,b：${rd}`));
                                        }
                                        decl = `vars=${_M0MPB13StringBuilder10to__string(names)}`;
                                      } else {
                                        return new _M0DTPB6ResultGRP311vicTop_2dcw10vsql_2dmbt4core8DocumentRP311vicTop_2dcw10vsql_2dmbt4core9VsqlErrorE3Err(_M0MP311vicTop_2dcw10vsql_2dmbt4core9VsqlError9VsqlError("E_RENDER_SYNTAX", line_no, `--@render 只支持 auto | none | vars=a,b：${rd}`));
                                      }
                                    }
                                  }
                                  if (_M0MPC15array5Array6lengthGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(segments) > 0) {
                                    const _bind$4 = _M0MPC15array5Array2atGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(segments, _M0MPC15array5Array6lengthGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(segments) - 1 | 0);
                                    if (_bind$4.$tag === 14) {
                                      return new _M0DTPB6ResultGRP311vicTop_2dcw10vsql_2dmbt4core8DocumentRP311vicTop_2dcw10vsql_2dmbt4core9VsqlErrorE3Err(_M0MP311vicTop_2dcw10vsql_2dmbt4core9VsqlError9VsqlError("E_RENDER_SYNTAX", line_no, "同一段重复 --@render"));
                                    }
                                  }
                                  _M0MPC15array5Array4pushGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(renders, decl);
                                  _M0MPC15array5Array4pushGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(segments, new _M0DTP311vicTop_2dcw10vsql_2dmbt4core7Segment6Render(decl, line_no, line));
                                } else {
                                  if (_M0MPC16string6String11has__suffix(trimmed, new _M0TPC16string10StringView("--}", 0, 3))) {
                                    const body = _M0MPC16string10StringView9to__owned(_M0MPC16string10StringView4trim(_M0MPC16string6String21clamped__view_2einner(trimmed, 0, trimmed.length - 3 | 0), undefined));
                                    const has_body = !_M0MPC16string6String9is__empty(body);
                                    if (has_body) {
                                      _M0MPC15array5Array4pushGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(segments, new _M0DTP311vicTop_2dcw10vsql_2dmbt4core7Segment3Raw(body, line_no));
                                    }
                                    const term_raw = has_body ? "--}" : line;
                                    if (block_open.val) {
                                      _M0MPC15array5Array4pushGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(segments, new _M0DTP311vicTop_2dcw10vsql_2dmbt4core7Segment8BlockEnd(term_raw, line_no));
                                      block_open.val = false;
                                    } else {
                                      if (_M0MPC15array5Array6lengthGiE(open_stack) > 0) {
                                        const idx = _M0MPC15array5Array2atGiE(open_stack, _M0MPC15array5Array6lengthGiE(open_stack) - 1 | 0);
                                        _M0MPC15array5Array3popGiE(open_stack);
                                        const l = _M0MPC15array5Array2atGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(loops, idx);
                                        _M0MPC15array5Array3setGUssEE(loops, idx, _M0MP311vicTop_2dcw10vsql_2dmbt4core8LoopSpec8LoopSpec(l.name, l.start, l.end, l.line, line_no, l.parallel_work_id, l.mode, l.loop_var, l.sep));
                                        _M0MPC15array5Array4pushGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(segments, new _M0DTP311vicTop_2dcw10vsql_2dmbt4core7Segment7LoopEnd(term_raw, line_no));
                                      } else {
                                        return new _M0DTPB6ResultGRP311vicTop_2dcw10vsql_2dmbt4core8DocumentRP311vicTop_2dcw10vsql_2dmbt4core9VsqlErrorE3Err(_M0MP311vicTop_2dcw10vsql_2dmbt4core9VsqlError9VsqlError("E_BLOCK_UNMATCHED", line_no, "--} has no matching --@block / --@loop"));
                                      }
                                    }
                                  } else {
                                    _M0MPC15array5Array4pushGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(segments, new _M0DTP311vicTop_2dcw10vsql_2dmbt4core7Segment3Raw(line, line_no));
                                  }
                                }
                              }
                            }
                          }
                        }
                      }
                    }
                  }
                }
              }
            }
          }
        }
        i.val = i.val + 1 | 0;
        break _L;
      }
      _tmp = _ + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  if (block_open.val) {
    return new _M0DTPB6ResultGRP311vicTop_2dcw10vsql_2dmbt4core8DocumentRP311vicTop_2dcw10vsql_2dmbt4core9VsqlErrorE3Err(_M0MP311vicTop_2dcw10vsql_2dmbt4core9VsqlError9VsqlError("E_BLOCK_UNCLOSED", block_line.val, "--@block opened here is never closed with `--}`"));
  }
  let e;
  _L: {
    _L$2: {
      const _bind$4 = _M0FP311vicTop_2dcw10vsql_2dmbt4core22block__modifier__error(segments);
      if (_bind$4.$tag === 0) {
        const _Err = _bind$4;
        const _e = _Err._0;
        e = _e;
        break _L$2;
      }
      break _L;
    }
    return new _M0DTPB6ResultGRP311vicTop_2dcw10vsql_2dmbt4core8DocumentRP311vicTop_2dcw10vsql_2dmbt4core9VsqlErrorE3Err(e);
  }
  const doc_segs = _M0FP311vicTop_2dcw10vsql_2dmbt4core15group__segments(segments, afters);
  return new _M0DTPB6ResultGRP311vicTop_2dcw10vsql_2dmbt4core8DocumentRP311vicTop_2dcw10vsql_2dmbt4core9VsqlErrorE2Ok(_M0MP311vicTop_2dcw10vsql_2dmbt4core8Document8Document(segments, vars, checks, includes, saves, loops, ends_nl, afters, doc_segs, var_line_deprecated, transforms, sinks, dialects, renders));
}
function _M0FP311vicTop_2dcw10vsql_2dmbt4core20find__closing__brace(text, start) {
  const n = text.length;
  const i = new _M0TPB8MutLocalGiE(start);
  while (true) {
    if (i.val < n) {
      const _tmp = i.val;
      if ((_tmp >>> 0 < text.length ? text.charCodeAt(_tmp) : $oob()) === 125) {
        return i.val;
      }
      i.val = i.val + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  return -1;
}
function _M0FP311vicTop_2dcw10vsql_2dmbt4core19parse__int__checked(s) {
  if (_M0MPC16string6String9is__empty(s)) {
    return undefined;
  }
  const n = new _M0TPB8MutLocalGiE(0);
  const i = new _M0TPB8MutLocalGiE(0);
  const limit = 2147483647;
  while (true) {
    if (i.val < s.length) {
      const _tmp = i.val;
      const c = _tmp >>> 0 < s.length ? s.charCodeAt(_tmp) : $oob();
      if (c < 48 || c > 57) {
        return undefined;
      }
      const d = c - 48 | 0;
      const _tmp$2 = n.val;
      if (10 === 0) {
        $panic();
      }
      if (_tmp$2 > ((limit - d | 0) / 10 | 0)) {
        return undefined;
      }
      n.val = (Math.imul(n.val, 10) | 0) + d | 0;
      i.val = i.val + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  return n.val;
}
function _M0FP311vicTop_2dcw10vsql_2dmbt4core9take__int(s) {
  const n = s.length;
  const i = new _M0TPB8MutLocalGiE(0);
  while (true) {
    let _tmp;
    if (i.val < n) {
      let _tmp$2;
      const _tmp$3 = i.val;
      if ((_tmp$3 >>> 0 < s.length ? s.charCodeAt(_tmp$3) : $oob()) >= 48) {
        const _tmp$4 = i.val;
        _tmp$2 = (_tmp$4 >>> 0 < s.length ? s.charCodeAt(_tmp$4) : $oob()) <= 57;
      } else {
        _tmp$2 = false;
      }
      _tmp = _tmp$2;
    } else {
      _tmp = false;
    }
    if (_tmp) {
      i.val = i.val + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  if (i.val === 0) {
    return { _0: 0, _1: s };
  } else {
    let v;
    _L: {
      const _bind = _M0FP311vicTop_2dcw10vsql_2dmbt4core19parse__int__checked(_M0MPC16string10StringView9to__owned(_M0MPC16string6String21clamped__view_2einner(s, 0, i.val)));
      if (_bind === undefined) {
        return { _0: 0, _1: s };
      } else {
        const _Some = _bind;
        const _v = _Some;
        v = _v;
        break _L;
      }
    }
    return { _0: v, _1: _M0MPC16string10StringView9to__owned(_M0MPC16string6String21clamped__view_2einner(s, i.val, undefined)) };
  }
}
function _M0FP311vicTop_2dcw10vsql_2dmbt4core9take__amp(s) {
  return _M0MPC16string6String11has__prefix(s, new _M0TPC16string10StringView("&", 0, 1)) ? _M0FP311vicTop_2dcw10vsql_2dmbt4core9take__int(_M0MPC16string10StringView9to__owned(_M0MPC16string6String21clamped__view_2einner(s, 1, undefined))) : { _0: -1, _1: s };
}
function _M0FP311vicTop_2dcw10vsql_2dmbt4core16take__begin__end(s) {
  return _M0MPC16string6String11has__prefix(s, new _M0TPC16string10StringView("_begin", 0, 6)) ? { _0: 1, _1: _M0MPC16string10StringView9to__owned(_M0MPC16string6String21clamped__view_2einner(s, 6, undefined)) } : _M0MPC16string6String11has__prefix(s, new _M0TPC16string10StringView("_end", 0, 4)) ? { _0: -1, _1: _M0MPC16string10StringView9to__owned(_M0MPC16string6String21clamped__view_2einner(s, 4, undefined)) } : { _0: 0, _1: s };
}
function _M0FP311vicTop_2dcw10vsql_2dmbt4core12take__signed(s) {
  const i = new _M0TPB8MutLocalGiE(0);
  const n = s.length;
  let _tmp;
  if (i.val < n) {
    let _tmp$2;
    const _tmp$3 = i.val;
    if ((_tmp$3 >>> 0 < s.length ? s.charCodeAt(_tmp$3) : $oob()) === 43) {
      _tmp$2 = true;
    } else {
      const _tmp$4 = i.val;
      _tmp$2 = (_tmp$4 >>> 0 < s.length ? s.charCodeAt(_tmp$4) : $oob()) === 45;
    }
    _tmp = _tmp$2;
  } else {
    _tmp = false;
  }
  if (_tmp) {
    i.val = i.val + 1 | 0;
    const start = i.val;
    while (true) {
      let _tmp$2;
      if (i.val < n) {
        let _tmp$3;
        const _tmp$4 = i.val;
        if ((_tmp$4 >>> 0 < s.length ? s.charCodeAt(_tmp$4) : $oob()) >= 48) {
          const _tmp$5 = i.val;
          _tmp$3 = (_tmp$5 >>> 0 < s.length ? s.charCodeAt(_tmp$5) : $oob()) <= 57;
        } else {
          _tmp$3 = false;
        }
        _tmp$2 = _tmp$3;
      } else {
        _tmp$2 = false;
      }
      if (_tmp$2) {
        i.val = i.val + 1 | 0;
        continue;
      } else {
        break;
      }
    }
    if (i.val === start) {
      return { _0: false, _1: 0, _2: s };
    }
    let v;
    const _bind = _M0FP311vicTop_2dcw10vsql_2dmbt4core19parse__int__checked(_M0MPC16string10StringView9to__owned(_M0MPC16string6String21clamped__view_2einner(s, start, i.val)));
    if (_bind === undefined) {
      return { _0: false, _1: 0, _2: s };
    } else {
      const _Some = _bind;
      const _n = _Some;
      v = _n;
    }
    return { _0: true, _1: (0 >>> 0 < s.length ? s.charCodeAt(0) : $oob()) === 45 ? -v | 0 : v, _2: _M0MPC16string10StringView9to__owned(_M0MPC16string6String21clamped__view_2einner(s, i.val, undefined)) };
  } else {
    return { _0: false, _1: 0, _2: s };
  }
}
function _M0FP311vicTop_2dcw10vsql_2dmbt4core9take__std(s) {
  return _M0MPC16string6String11has__prefix(s, new _M0TPC16string10StringView("_std", 0, 4)) ? { _0: true, _1: _M0MPC16string10StringView9to__owned(_M0MPC16string6String21clamped__view_2einner(s, 4, undefined)) } : { _0: false, _1: s };
}
function _M0FP311vicTop_2dcw10vsql_2dmbt4core17parse__date__expr(expr) {
  const bad = new _M0DTPB6ResultGRP311vicTop_2dcw10vsql_2dmbt4core8DateSpecRP311vicTop_2dcw10vsql_2dmbt4core13DateExprErrorE3Err(1);
  if (!_M0MPC16string6String11has__prefix(expr, new _M0TPC16string10StringView("run_", 0, 4))) {
    return bad;
  }
  const rest = _M0MPC16string10StringView9to__owned(_M0MPC16string6String21clamped__view_2einner(expr, 4, undefined));
  const _bind = new _M0TPB5ArrayGURP311vicTop_2dcw10vsql_2dmbt4core8DateKindsEE([{ _0: 8, _1: "days" }, { _0: 9, _1: "weeks" }, { _0: 10, _1: "months" }], 3);
  const _bind$2 = _bind.len;
  const _bind$3 = _bind.buf;
  let _tmp = 0;
  while (true) {
    const _ = _tmp;
    if (_ < _bind$2) {
      const pair = _bind$3[_];
      let k;
      let name;
      _L: {
        const _k = pair._0;
        const _name = pair._1;
        k = _k;
        name = _name;
        break _L;
      }
      if (_M0MPC16string6String11has__prefix(rest, new _M0TPC16string10StringView(name, 0, name.length))) {
        const after = _M0MPC16string10StringView9to__owned(_M0MPC16string6String21clamped__view_2einner(rest, name.length, undefined));
        let std;
        let after$2;
        _L$2: {
          const _bind$4 = _M0FP311vicTop_2dcw10vsql_2dmbt4core9take__std(after);
          const _std = _bind$4._0;
          const _after = _bind$4._1;
          std = _std;
          after$2 = _after;
          break _L$2;
        }
        if (_M0MPC16string6String9is__empty(after$2)) {
          return bad;
        }
        let dir;
        let after$3;
        _L$3: {
          if ((0 >>> 0 < after$2.length ? after$2.charCodeAt(0) : $oob()) === 62) {
            dir = 1;
            after$3 = _M0MPC16string10StringView9to__owned(_M0MPC16string6String21clamped__view_2einner(after$2, 1, undefined));
            break _L$3;
          } else {
            if ((0 >>> 0 < after$2.length ? after$2.charCodeAt(0) : $oob()) === 60) {
              dir = -1;
              after$3 = _M0MPC16string10StringView9to__owned(_M0MPC16string6String21clamped__view_2einner(after$2, 1, undefined));
              break _L$3;
            } else {
              return bad;
            }
          }
        }
        if (_M0MPC16string6String9is__empty(after$3)) {
          return bad;
        }
        let count;
        let after$4;
        _L$4: {
          const _bind$4 = _M0FP311vicTop_2dcw10vsql_2dmbt4core9take__int(after$3);
          const _count = _bind$4._0;
          const _after = _bind$4._1;
          count = _count;
          after$4 = _after;
          break _L$4;
        }
        let wd;
        let after$5;
        _L$5: {
          const _bind$4 = _M0FP311vicTop_2dcw10vsql_2dmbt4core9take__amp(after$4);
          const _wd = _bind$4._0;
          const _after = _bind$4._1;
          wd = _wd;
          after$5 = _after;
          break _L$5;
        }
        if (!_M0MPC16string6String9is__empty(after$5) || count === 0) {
          return bad;
        }
        if (k === 9) {
          if (wd !== -1) {
            _L$6: {
              _L$7: {
                if (wd < 1) {
                  break _L$7;
                } else {
                  if (wd > 7) {
                    break _L$7;
                  }
                }
                break _L$6;
              }
              return bad;
            }
          }
        }
        if (k === 10) {
          if (wd !== -1) {
            _L$6: {
              _L$7: {
                if (wd < 1) {
                  break _L$7;
                } else {
                  if (wd > 31) {
                    break _L$7;
                  }
                }
                break _L$6;
              }
              return bad;
            }
          }
        }
        return new _M0DTPB6ResultGRP311vicTop_2dcw10vsql_2dmbt4core8DateSpecRP311vicTop_2dcw10vsql_2dmbt4core13DateExprErrorE2Ok(new _M0TP311vicTop_2dcw10vsql_2dmbt4core8DateSpec(k, std, count, wd, 0, dir));
      }
      _tmp = _ + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  const _bind$4 = new _M0TPB5ArrayGURP311vicTop_2dcw10vsql_2dmbt4core8DateKindsEE([{ _0: 1, _1: "day" }, { _0: 0, _1: "date" }, { _0: 2, _1: "week" }, { _0: 3, _1: "month" }], 4);
  const _bind$5 = _bind$4.len;
  const _bind$6 = _bind$4.buf;
  let _tmp$2 = 0;
  while (true) {
    const _ = _tmp$2;
    if (_ < _bind$5) {
      const pair = _bind$6[_];
      let k;
      let name;
      _L: {
        const _k = pair._0;
        const _name = pair._1;
        k = _k;
        name = _name;
        break _L;
      }
      if (_M0MPC16string6String11has__prefix(rest, new _M0TPC16string10StringView(name, 0, name.length))) {
        const after = _M0MPC16string10StringView9to__owned(_M0MPC16string6String21clamped__view_2einner(rest, name.length, undefined));
        let be;
        let after$2;
        _L$2: {
          const _bind$7 = _M0FP311vicTop_2dcw10vsql_2dmbt4core16take__begin__end(after);
          const _be = _bind$7._0;
          const _after = _bind$7._1;
          be = _be;
          after$2 = _after;
          break _L$2;
        }
        let std;
        let after$3;
        _L$3: {
          const _bind$7 = _M0FP311vicTop_2dcw10vsql_2dmbt4core9take__std(after$2);
          const _std = _bind$7._0;
          const _after = _bind$7._1;
          std = _std;
          after$3 = _after;
          break _L$3;
        }
        let off;
        let has_off;
        let after$4;
        _L$4: {
          const _bind$7 = _M0MPC16string6String9is__empty(after$3) ? { _0: false, _1: 0, _2: after$3 } : _M0FP311vicTop_2dcw10vsql_2dmbt4core12take__signed(after$3);
          const _has_off = _bind$7._0;
          const _off = _bind$7._1;
          const _after = _bind$7._2;
          off = _off;
          has_off = _has_off;
          after$4 = _after;
          break _L$4;
        }
        let wd;
        let after$5;
        _L$5: {
          const _bind$7 = _M0FP311vicTop_2dcw10vsql_2dmbt4core9take__amp(after$4);
          const _wd = _bind$7._0;
          const _after = _bind$7._1;
          wd = _wd;
          after$5 = _after;
          break _L$5;
        }
        if (!_M0MPC16string6String9is__empty(after$5)) {
          return bad;
        }
        if (k === 2) {
          if (wd !== -1) {
            _L$6: {
              _L$7: {
                if (wd < 1) {
                  break _L$7;
                } else {
                  if (wd > 7) {
                    break _L$7;
                  }
                }
                break _L$6;
              }
              return bad;
            }
          }
        }
        if (k === 3) {
          if (wd !== -1) {
            _L$6: {
              _L$7: {
                if (wd < 1) {
                  break _L$7;
                } else {
                  if (wd > 31) {
                    break _L$7;
                  }
                }
                break _L$6;
              }
              return bad;
            }
          }
        }
        let _tmp$3;
        if (!has_off) {
          let _tmp$4;
          if (be === 0) {
            let _tmp$5;
            if (wd === -1) {
              let _tmp$6;
              if (k === 0) {
                _tmp$6 = true;
              } else {
                _tmp$6 = false;
              }
              _tmp$5 = !_tmp$6;
            } else {
              _tmp$5 = false;
            }
            _tmp$4 = _tmp$5;
          } else {
            _tmp$4 = false;
          }
          _tmp$3 = _tmp$4;
        } else {
          _tmp$3 = false;
        }
        if (_tmp$3) {
          _L$6: {
            _L$7: {
              if (k === 2) {
                break _L$7;
              } else {
                if (k === 3) {
                  break _L$7;
                }
              }
              break _L$6;
            }
            return bad;
          }
        }
        _L$6: {
          _L$7: {
            if (k === 0) {
              break _L$7;
            } else {
              if (k === 1) {
                break _L$7;
              }
            }
            break _L$6;
          }
          _L$8: {
            _L$9: {
              if (be !== 0) {
                break _L$9;
              } else {
                if (wd !== -1) {
                  break _L$9;
                }
              }
              break _L$8;
            }
            return bad;
          }
        }
        let kind2;
        switch (k) {
          case 2: {
            switch (be) {
              case 1: {
                kind2 = 4;
                break;
              }
              case -1: {
                kind2 = 5;
                break;
              }
              default: {
                kind2 = k;
              }
            }
            break;
          }
          case 3: {
            switch (be) {
              case 1: {
                kind2 = 6;
                break;
              }
              case -1: {
                kind2 = 7;
                break;
              }
              default: {
                kind2 = k;
              }
            }
            break;
          }
          default: {
            kind2 = k;
          }
        }
        return new _M0DTPB6ResultGRP311vicTop_2dcw10vsql_2dmbt4core8DateSpecRP311vicTop_2dcw10vsql_2dmbt4core13DateExprErrorE2Ok(new _M0TP311vicTop_2dcw10vsql_2dmbt4core8DateSpec(kind2, std, off, wd, be, 0));
      }
      _tmp$2 = _ + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  return bad;
}
function _M0FP311vicTop_2dcw10vsql_2dmbt4core14is__date__expr(expr) {
  const _bind = _M0FP311vicTop_2dcw10vsql_2dmbt4core17parse__date__expr(expr);
  if (_bind.$tag === 1) {
    return true;
  } else {
    return false;
  }
}
function _M0FP311vicTop_2dcw10vsql_2dmbt4core15is__ident__char(code) {
  const c = code;
  return c === 95 || (c >= 65 && c <= 90 || (c >= 97 && c <= 122 || c >= 48 && c <= 57));
}
function _M0FP311vicTop_2dcw10vsql_2dmbt4core13contains__str(arr, v) {
  const _bind = arr.len;
  const _bind$2 = arr.buf;
  let _tmp = 0;
  while (true) {
    const _ = _tmp;
    if (_ < _bind) {
      const x = _bind$2[_];
      if (x === v) {
        return true;
      }
      _tmp = _ + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  return false;
}
function _M0FP311vicTop_2dcw10vsql_2dmbt4core9push__ref(refs, seen, expr) {
  if (_M0FP311vicTop_2dcw10vsql_2dmbt4core13contains__str(seen, expr)) {
    return undefined;
  }
  _M0MPC15array5Array4pushGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(seen, expr);
  _M0MPC15array5Array4pushGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(refs, expr);
}
function _M0FP311vicTop_2dcw10vsql_2dmbt4core11slice__text(text, start, end) {
  return _M0MPC16string10StringView9to__owned(_M0MPC16string6String21clamped__view_2einner(text, start, end));
}
function _M0FP311vicTop_2dcw10vsql_2dmbt4core13render__sites(text) {
  const refs = new _M0TPB5ArrayGsE([], 0);
  const seen = new _M0TPB5ArrayGsE([], 0);
  const n = text.length;
  const i = new _M0TPB8MutLocalGiE(0);
  while (true) {
    if (i.val < n) {
      const _tmp = i.val;
      const ch = _tmp >>> 0 < text.length ? text.charCodeAt(_tmp) : $oob();
      if (ch === 36) {
        let _tmp$2;
        if ((i.val + 1 | 0) < n) {
          const _tmp$3 = i.val + 1 | 0;
          _tmp$2 = (_tmp$3 >>> 0 < text.length ? text.charCodeAt(_tmp$3) : $oob()) === 36;
        } else {
          _tmp$2 = false;
        }
        if (_tmp$2) {
          i.val = i.val + 2 | 0;
          let _tmp$3;
          if (i.val < n) {
            const _tmp$4 = i.val;
            _tmp$3 = (_tmp$4 >>> 0 < text.length ? text.charCodeAt(_tmp$4) : $oob()) === 123;
          } else {
            _tmp$3 = false;
          }
          if (_tmp$3) {
            while (true) {
              let _tmp$4;
              if (i.val < n) {
                const _tmp$5 = i.val;
                _tmp$4 = (_tmp$5 >>> 0 < text.length ? text.charCodeAt(_tmp$5) : $oob()) !== 125;
              } else {
                _tmp$4 = false;
              }
              if (_tmp$4) {
                i.val = i.val + 1 | 0;
                continue;
              } else {
                break;
              }
            }
            i.val = i.val + 1 | 0;
          }
          continue;
        }
        let _tmp$3;
        if ((i.val + 1 | 0) < n) {
          const _tmp$4 = i.val + 1 | 0;
          _tmp$3 = (_tmp$4 >>> 0 < text.length ? text.charCodeAt(_tmp$4) : $oob()) === 123;
        } else {
          _tmp$3 = false;
        }
        if (_tmp$3) {
          const end = _M0FP311vicTop_2dcw10vsql_2dmbt4core20find__closing__brace(text, i.val + 1 | 0);
          if (end < 0) {
            i.val = i.val + 1 | 0;
            continue;
          }
          _M0FP311vicTop_2dcw10vsql_2dmbt4core9push__ref(refs, seen, _M0FP311vicTop_2dcw10vsql_2dmbt4core11slice__text(text, i.val + 2 | 0, end));
          i.val = end + 1 | 0;
          continue;
        }
        const end = new _M0TPB8MutLocalGiE(i.val + 1 | 0);
        while (true) {
          let _tmp$4;
          if (end.val < n) {
            const _tmp$5 = end.val;
            _tmp$4 = _M0FP311vicTop_2dcw10vsql_2dmbt4core15is__ident__char(_tmp$5 >>> 0 < text.length ? text.charCodeAt(_tmp$5) : $oob());
          } else {
            _tmp$4 = false;
          }
          if (_tmp$4) {
            end.val = end.val + 1 | 0;
            continue;
          } else {
            break;
          }
        }
        if (end.val > (i.val + 1 | 0)) {
          i.val = end.val;
          continue;
        }
        i.val = i.val + 1 | 0;
        continue;
      }
      if (ch === 123) {
        const end = _M0FP311vicTop_2dcw10vsql_2dmbt4core20find__closing__brace(text, i.val);
        if (end < 0) {
          i.val = i.val + 1 | 0;
          continue;
        }
        const inner = _M0FP311vicTop_2dcw10vsql_2dmbt4core11slice__text(text, i.val + 1 | 0, end);
        const t = _M0MPC16string10StringView9to__owned(_M0MPC16string6String4trim(inner, undefined));
        if (_M0FP311vicTop_2dcw10vsql_2dmbt4core14is__date__expr(t)) {
          _M0FP311vicTop_2dcw10vsql_2dmbt4core9push__ref(refs, seen, t);
        }
        i.val = end + 1 | 0;
        continue;
      }
      i.val = i.val + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  return refs;
}
function _M0FP311vicTop_2dcw10vsql_2dmbt4core10join__refs(refs) {
  const sb = _M0MPB13StringBuilder21StringBuilder_2einner(8);
  const first = new _M0TPB8MutLocalGbE(true);
  const _bind = refs.len;
  const _bind$2 = refs.buf;
  let _tmp = 0;
  while (true) {
    const _ = _tmp;
    if (_ < _bind) {
      const r = _bind$2[_];
      if (!first.val) {
        _M0IPB13StringBuilderPB6Logger11write__char(sb, 44);
      }
      _M0IPB13StringBuilderPB6Logger13write__string(sb, r);
      first.val = false;
      _tmp = _ + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  return _M0MPB13StringBuilder10to__string(sb);
}
function _M0FP311vicTop_2dcw10vsql_2dmbt4core26check__render__declaration(decl, refs) {
  if (decl === "auto") {
    return new _M0DTPB6ResultGuRP311vicTop_2dcw10vsql_2dmbt4core9VsqlErrorE2Ok(undefined);
  }
  if (decl === "none") {
    if (_M0MPC15array5Array6lengthGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(refs) > 0) {
      return new _M0DTPB6ResultGuRP311vicTop_2dcw10vsql_2dmbt4core9VsqlErrorE3Err(_M0MP311vicTop_2dcw10vsql_2dmbt4core9VsqlError9VsqlError("E_RENDER_GUARD", 0, `--@render none 但段内存在渲染引用：${_M0FP311vicTop_2dcw10vsql_2dmbt4core10join__refs(refs)}`));
    }
    return new _M0DTPB6ResultGuRP311vicTop_2dcw10vsql_2dmbt4core9VsqlErrorE2Ok(undefined);
  }
  if (_M0MPC16string6String11has__prefix(decl, new _M0TPC16string10StringView("vars=", 0, 5))) {
    const declared = new _M0TPB5ArrayGsE([], 0);
    const _it = _M0MPC16string10StringView5split(_M0MPC16string6String21clamped__view_2einner(decl, "vars=".length, undefined), new _M0TPC16string10StringView(",", 0, 1));
    while (true) {
      let x;
      _L: {
        const _bind = _M0MPB4Iter4nextGUsRPC14json4JsonEE(_it);
        if (_bind === undefined) {
          break;
        } else {
          const _Some = _bind;
          const _x = _Some;
          x = _x;
          break _L;
        }
      }
      const x$2 = _M0MPC16string10StringView9to__owned(_M0MPC16string10StringView4trim(x, undefined));
      if (_M0IP016_24default__implPB2Eq10not__equalGsE(x$2, "")) {
        _M0MPC15array5Array4pushGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(declared, x$2);
      }
      continue;
    }
    const missing = new _M0TPB5ArrayGsE([], 0);
    const _bind = refs.len;
    const _bind$2 = refs.buf;
    let _tmp = 0;
    while (true) {
      const _ = _tmp;
      if (_ < _bind) {
        const r = _bind$2[_];
        if (!_M0FP311vicTop_2dcw10vsql_2dmbt4core13contains__str(declared, r)) {
          _M0MPC15array5Array4pushGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(missing, r);
        }
        _tmp = _ + 1 | 0;
        continue;
      } else {
        break;
      }
    }
    const extra = new _M0TPB5ArrayGsE([], 0);
    const _bind$3 = declared.len;
    const _bind$4 = declared.buf;
    let _tmp$2 = 0;
    while (true) {
      const _ = _tmp$2;
      if (_ < _bind$3) {
        const d = _bind$4[_];
        if (!_M0FP311vicTop_2dcw10vsql_2dmbt4core13contains__str(refs, d)) {
          _M0MPC15array5Array4pushGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(extra, d);
        }
        _tmp$2 = _ + 1 | 0;
        continue;
      } else {
        break;
      }
    }
    if (_M0MPC15array5Array6lengthGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(missing) > 0 || _M0MPC15array5Array6lengthGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(extra) > 0) {
      const msg = _M0MPB13StringBuilder21StringBuilder_2einner(8);
      _M0IPB13StringBuilderPB6Logger13write__string(msg, "--@render vars 与实际不一致：");
      const first = new _M0TPB8MutLocalGbE(true);
      if (_M0MPC15array5Array6lengthGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(missing) > 0) {
        _M0IPB13StringBuilderPB6Logger13write__string(msg, "未声明的实际引用=");
        _M0IPB13StringBuilderPB6Logger13write__string(msg, _M0FP311vicTop_2dcw10vsql_2dmbt4core10join__refs(missing));
        first.val = false;
      }
      if (_M0MPC15array5Array6lengthGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(extra) > 0) {
        if (!first.val) {
          _M0IPB13StringBuilderPB6Logger13write__string(msg, "；");
        }
        _M0IPB13StringBuilderPB6Logger13write__string(msg, "声明了但未出现=");
        _M0IPB13StringBuilderPB6Logger13write__string(msg, _M0FP311vicTop_2dcw10vsql_2dmbt4core10join__refs(extra));
      }
      return new _M0DTPB6ResultGuRP311vicTop_2dcw10vsql_2dmbt4core9VsqlErrorE3Err(_M0MP311vicTop_2dcw10vsql_2dmbt4core9VsqlError9VsqlError("E_RENDER_GUARD", 0, _M0MPB13StringBuilder10to__string(msg)));
    }
    return new _M0DTPB6ResultGuRP311vicTop_2dcw10vsql_2dmbt4core9VsqlErrorE2Ok(undefined);
  }
  return new _M0DTPB6ResultGuRP311vicTop_2dcw10vsql_2dmbt4core9VsqlErrorE3Err(_M0MP311vicTop_2dcw10vsql_2dmbt4core9VsqlError9VsqlError("E_RENDER_GUARD", 0, `非法 --@render 声明：${decl}`));
}
function _M0FP311vicTop_2dcw10vsql_2dmbt4core20collect__refs__range(doc, start_line, end_line) {
  const refs = new _M0TPB5ArrayGsE([], 0);
  const _bind = doc.segments;
  const _bind$2 = _bind.len;
  const _bind$3 = _bind.buf;
  let _tmp = 0;
  while (true) {
    const _ = _tmp;
    if (_ < _bind$2) {
      const seg = _bind$3[_];
      let text;
      let line;
      _L: {
        _L$2: {
          if (seg.$tag === 7) {
            const _Raw = seg;
            const _text = _Raw._0;
            const _line = _Raw._1;
            text = _text;
            line = _line;
            break _L$2;
          }
          break _L;
        }
        if (line >= start_line && line <= end_line) {
          const _bind$4 = _M0FP311vicTop_2dcw10vsql_2dmbt4core13render__sites(text);
          const _bind$5 = _bind$4.len;
          const _bind$6 = _bind$4.buf;
          let _tmp$2 = 0;
          while (true) {
            const _$2 = _tmp$2;
            if (_$2 < _bind$5) {
              const r = _bind$6[_$2];
              if (!_M0FP311vicTop_2dcw10vsql_2dmbt4core13contains__str(refs, r)) {
                _M0MPC15array5Array4pushGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(refs, r);
              }
              _tmp$2 = _$2 + 1 | 0;
              continue;
            } else {
              break;
            }
          }
        }
      }
      _tmp = _ + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  return refs;
}
function _M0FP311vicTop_2dcw10vsql_2dmbt4core8join__by(parts, sep) {
  const sb = _M0MPB13StringBuilder21StringBuilder_2einner(8);
  const first = new _M0TPB8MutLocalGbE(true);
  const _bind = parts.len;
  const _bind$2 = parts.buf;
  let _tmp = 0;
  while (true) {
    const _ = _tmp;
    if (_ < _bind) {
      const p = _bind$2[_];
      if (!first.val) {
        _M0MPB13StringBuilder17write__stringview(sb, new _M0TPC16string10StringView(sep, 0, sep.length));
      }
      _M0MPB13StringBuilder17write__stringview(sb, new _M0TPC16string10StringView(p, 0, p.length));
      first.val = false;
      _tmp = _ + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  return _M0MPB13StringBuilder10to__string(sb);
}
function _M0FP311vicTop_2dcw10vsql_2dmbt4core25strip__trailing__newlines(s) {
  const t = new _M0TPB8MutLocalGsE(s);
  while (true) {
    if (_M0MPC16string6String11has__suffix(t.val, new _M0TPC16string10StringView("\n", 0, 1))) {
      t.val = _M0MPC16string10StringView9to__owned(_M0MPC16string6String21clamped__view_2einner(t.val, 0, t.val.length - 1 | 0));
      continue;
    } else {
      break;
    }
  }
  return t.val;
}
function _M0FP311vicTop_2dcw10vsql_2dmbt4core22date__expr__base__name(expr) {
  let spec;
  _L: {
    const _bind = _M0FP311vicTop_2dcw10vsql_2dmbt4core17parse__date__expr(expr);
    if (_bind.$tag === 1) {
      const _Ok = _bind;
      const _spec = _Ok._0;
      spec = _spec;
      break _L;
    } else {
      return "";
    }
  }
  const _bind = spec.kind;
  let plural;
  if (_bind === 8) {
    plural = true;
  } else {
    const _bind$2 = spec.kind;
    if (_bind$2 === 9) {
      plural = true;
    } else {
      const _bind$3 = spec.kind;
      if (_bind$3 === 10) {
        plural = true;
      } else {
        plural = false;
      }
    }
  }
  const _bind$2 = spec.kind;
  let stem;
  switch (_bind$2) {
    case 0: {
      stem = "date";
      break;
    }
    case 8: {
      stem = "date";
      break;
    }
    case 1: {
      stem = "day";
      break;
    }
    case 2: {
      stem = "week";
      break;
    }
    case 4: {
      stem = "week";
      break;
    }
    case 5: {
      stem = "week";
      break;
    }
    case 9: {
      stem = "week";
      break;
    }
    case 3: {
      stem = "month";
      break;
    }
    case 6: {
      stem = "month";
      break;
    }
    case 7: {
      stem = "month";
      break;
    }
    default: {
      stem = "month";
    }
  }
  const b = spec.begin_end === 1 ? "_begin" : spec.begin_end === -1 ? "_end" : "";
  if (plural) {
    const _string_builder = _M0MPB13StringBuilder21StringBuilder_2einner(8);
    _M0IPB13StringBuilderPB6Logger13write__string(_string_builder, "run_");
    _M0MPB13StringBuilder13write__objectGsE(_string_builder, stem);
    return _M0MPB13StringBuilder10to__string(_string_builder);
  } else {
    const _string_builder = _M0MPB13StringBuilder21StringBuilder_2einner(8);
    _M0IPB13StringBuilderPB6Logger13write__string(_string_builder, "run_");
    _M0MPB13StringBuilder13write__objectGsE(_string_builder, stem);
    _M0MPB13StringBuilder13write__objectGsE(_string_builder, b);
    return _M0MPB13StringBuilder10to__string(_string_builder);
  }
}
function _M0FP311vicTop_2dcw10vsql_2dmbt4core11add__months(y, m, off) {
  const total = BigInt.asUintN(64, BigInt.asUintN(64, BigInt.asUintN(64, BigInt.asUintN(64, BigInt(y)) * 12n) + BigInt.asUintN(64, BigInt(m - 1 | 0))) + BigInt.asUintN(64, BigInt(off)));
  if (12n === 0n) {
    $panic();
  }
  const ty = BigInt.asUintN(64, BigInt.asIntN(64, total) / BigInt.asIntN(64, 12n));
  if (12n === 0n) {
    $panic();
  }
  const tm = BigInt.asUintN(64, BigInt.asIntN(64, total) % BigInt.asIntN(64, 12n));
  if (BigInt.asIntN(64, ty) < BigInt.asIntN(64, 1n) || (BigInt.asIntN(64, ty) > BigInt.asIntN(64, 9999n) || (BigInt.asIntN(64, tm) < BigInt.asIntN(64, 0n) || BigInt.asIntN(64, tm) > BigInt.asIntN(64, 11n)))) {
    return new _M0DTPB6ResultGUiiERP311vicTop_2dcw10vsql_2dmbt4core13DateExprErrorE3Err(1);
  }
  return new _M0DTPB6ResultGUiiERP311vicTop_2dcw10vsql_2dmbt4core13DateExprErrorE2Ok({ _0: Number(BigInt.asIntN(32, ty)) | 0, _1: (Number(BigInt.asIntN(32, tm)) | 0) + 1 | 0 });
}
function _M0FP311vicTop_2dcw10vsql_2dmbt4core17civil__from__days(z) {
  const z$2 = z + 719468 | 0;
  if (146097 === 0) {
    $panic();
  }
  const era = (z$2 >= 0 ? z$2 : z$2 - 146096 | 0) / 146097 | 0;
  const doe = z$2 - (Math.imul(era, 146097) | 0) | 0;
  if (1460 === 0) {
    $panic();
  }
  const _tmp = doe - (doe / 1460 | 0) | 0;
  if (36524 === 0) {
    $panic();
  }
  const _tmp$2 = _tmp + (doe / 36524 | 0) | 0;
  if (146096 === 0) {
    $panic();
  }
  if (365 === 0) {
    $panic();
  }
  const yoe = (_tmp$2 - (doe / 146096 | 0) | 0) / 365 | 0;
  const y = yoe + (Math.imul(era, 400) | 0) | 0;
  const _tmp$3 = Math.imul(365, yoe) | 0;
  if (4 === 0) {
    $panic();
  }
  const _tmp$4 = _tmp$3 + (yoe / 4 | 0) | 0;
  if (100 === 0) {
    $panic();
  }
  const doy = doe - (_tmp$4 - (yoe / 100 | 0) | 0) | 0;
  if (153 === 0) {
    $panic();
  }
  const mp = ((Math.imul(5, doy) | 0) + 2 | 0) / 153 | 0;
  if (5 === 0) {
    $panic();
  }
  const d = (doy - (((Math.imul(153, mp) | 0) + 2 | 0) / 5 | 0) | 0) + 1 | 0;
  const m = mp < 10 ? mp + 3 | 0 : mp - 9 | 0;
  return { _0: m <= 2 ? y + 1 | 0 : y, _1: m, _2: d };
}
function _M0FP311vicTop_2dcw10vsql_2dmbt4core17days__from__civil(y, m, d) {
  const y$2 = m <= 2 ? y - 1 | 0 : y;
  if (400 === 0) {
    $panic();
  }
  const era = (y$2 >= 0 ? y$2 : y$2 - 399 | 0) / 400 | 0;
  const yoe = y$2 - (Math.imul(era, 400) | 0) | 0;
  if (12 === 0) {
    $panic();
  }
  const mp = (m + 9 | 0) % 12 | 0;
  if (5 === 0) {
    $panic();
  }
  const doy = ((((Math.imul(153, mp) | 0) + 2 | 0) / 5 | 0) + d | 0) - 1 | 0;
  const _tmp = Math.imul(yoe, 365) | 0;
  if (4 === 0) {
    $panic();
  }
  const _tmp$2 = _tmp + (yoe / 4 | 0) | 0;
  if (100 === 0) {
    $panic();
  }
  const doe = (_tmp$2 - (yoe / 100 | 0) | 0) + doy | 0;
  return ((Math.imul(era, 146097) | 0) + doe | 0) - 719468 | 0;
}
function _M0FP311vicTop_2dcw10vsql_2dmbt4core8is__leap(y) {
  if (4 === 0) {
    $panic();
  }
  if ((y % 4 | 0) === 0) {
    let _tmp;
    if (100 === 0) {
      $panic();
    }
    if ((y % 100 | 0) !== 0) {
      _tmp = true;
    } else {
      if (400 === 0) {
        $panic();
      }
      _tmp = (y % 400 | 0) === 0;
    }
    return _tmp;
  } else {
    return false;
  }
}
function _M0FP311vicTop_2dcw10vsql_2dmbt4core15days__in__month(y, m) {
  switch (m) {
    case 1: {
      return 31;
    }
    case 3: {
      return 31;
    }
    case 5: {
      return 31;
    }
    case 7: {
      return 31;
    }
    case 8: {
      return 31;
    }
    case 10: {
      return 31;
    }
    case 12: {
      return 31;
    }
    case 4: {
      return 30;
    }
    case 6: {
      return 30;
    }
    case 9: {
      return 30;
    }
    case 11: {
      return 30;
    }
    case 2: {
      return _M0FP311vicTop_2dcw10vsql_2dmbt4core8is__leap(y) ? 29 : 28;
    }
    default: {
      return 30;
    }
  }
}
function _M0FP311vicTop_2dcw10vsql_2dmbt4core4pad2(n) {
  if (n < 10) {
    const _string_builder = _M0MPB13StringBuilder21StringBuilder_2einner(8);
    _M0IPB13StringBuilderPB6Logger13write__string(_string_builder, "0");
    _M0MPB13StringBuilder13write__objectGiE(_string_builder, n);
    return _M0MPB13StringBuilder10to__string(_string_builder);
  } else {
    return _M0MPC13int3Int18to__string_2einner(n, 10);
  }
}
function _M0FP311vicTop_2dcw10vsql_2dmbt4core4pad4(n) {
  const s = _M0MPC13int3Int18to__string_2einner(n, 10);
  const out = new _M0TPB8MutLocalGsE(s);
  while (true) {
    if (out.val.length < 4) {
      const _string_builder = _M0MPB13StringBuilder21StringBuilder_2einner(8);
      _M0IPB13StringBuilderPB6Logger13write__string(_string_builder, "0");
      _M0MPB13StringBuilder13write__objectGsE(_string_builder, out.val);
      out.val = _M0MPB13StringBuilder10to__string(_string_builder);
      continue;
    } else {
      break;
    }
  }
  return out.val;
}
function _M0FP311vicTop_2dcw10vsql_2dmbt4core9fmt__date(t, std) {
  let m;
  let y;
  let d;
  _L: {
    const _y = t._0;
    const _m = t._1;
    const _d = t._2;
    m = _m;
    y = _y;
    d = _d;
    break _L;
  }
  const y_s = _M0FP311vicTop_2dcw10vsql_2dmbt4core4pad4(y);
  const m_s = _M0FP311vicTop_2dcw10vsql_2dmbt4core4pad2(m);
  const d_s = _M0FP311vicTop_2dcw10vsql_2dmbt4core4pad2(d);
  if (std) {
    const _string_builder = _M0MPB13StringBuilder21StringBuilder_2einner(8);
    _M0MPB13StringBuilder13write__objectGsE(_string_builder, y_s);
    _M0IPB13StringBuilderPB6Logger13write__string(_string_builder, "-");
    _M0MPB13StringBuilder13write__objectGsE(_string_builder, m_s);
    _M0IPB13StringBuilderPB6Logger13write__string(_string_builder, "-");
    _M0MPB13StringBuilder13write__objectGsE(_string_builder, d_s);
    return _M0MPB13StringBuilder10to__string(_string_builder);
  } else {
    const _string_builder = _M0MPB13StringBuilder21StringBuilder_2einner(8);
    _M0MPB13StringBuilder13write__objectGsE(_string_builder, y_s);
    _M0MPB13StringBuilder13write__objectGsE(_string_builder, m_s);
    _M0MPB13StringBuilder13write__objectGsE(_string_builder, d_s);
    return _M0MPB13StringBuilder10to__string(_string_builder);
  }
}
function _M0FP311vicTop_2dcw10vsql_2dmbt4core16max__day__number() {
  return BigInt.asUintN(64, BigInt(_M0FP311vicTop_2dcw10vsql_2dmbt4core17days__from__civil(9999, 12, 31)));
}
function _M0FP311vicTop_2dcw10vsql_2dmbt4core16min__day__number() {
  return BigInt.asUintN(64, BigInt(_M0FP311vicTop_2dcw10vsql_2dmbt4core17days__from__civil(1, 1, 1)));
}
function _M0FP311vicTop_2dcw10vsql_2dmbt4core6fmt__z(z, std) {
  if (BigInt.asIntN(64, z) < BigInt.asIntN(64, _M0FP311vicTop_2dcw10vsql_2dmbt4core16min__day__number()) || BigInt.asIntN(64, z) > BigInt.asIntN(64, _M0FP311vicTop_2dcw10vsql_2dmbt4core16max__day__number())) {
    return new _M0DTPB6ResultGsRP311vicTop_2dcw10vsql_2dmbt4core13DateExprErrorE3Err(1);
  }
  const t = _M0FP311vicTop_2dcw10vsql_2dmbt4core17civil__from__days(Number(BigInt.asIntN(32, z)) | 0);
  if (t._0 < 1 || t._0 > 9999) {
    return new _M0DTPB6ResultGsRP311vicTop_2dcw10vsql_2dmbt4core13DateExprErrorE3Err(1);
  }
  return new _M0DTPB6ResultGsRP311vicTop_2dcw10vsql_2dmbt4core13DateExprErrorE2Ok(_M0FP311vicTop_2dcw10vsql_2dmbt4core9fmt__date(t, std));
}
function _M0FP311vicTop_2dcw10vsql_2dmbt4core9iso__week(z) {
  if (7 === 0) {
    $panic();
  }
  const r = (z + 3 | 0) % 7 | 0;
  const n = r < 0 ? r + 7 | 0 : r;
  return n + 1 | 0;
}
function _M0FP311vicTop_2dcw10vsql_2dmbt4core11all__digits(s) {
  if (_M0MPC16string10StringView6length(s) === 0) {
    return false;
  }
  let _tmp = 0;
  while (true) {
    const i = _tmp;
    if (i < _M0MPC16string10StringView6length(s)) {
      const c = _M0MPC16string10StringView2at(s, i);
      if (c < 48 || c > 57) {
        return false;
      }
      _tmp = i + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  return true;
}
function _M0FP311vicTop_2dcw10vsql_2dmbt4core10parse__int(s) {
  const n = new _M0TPB8MutLocalGiE(0);
  const i = new _M0TPB8MutLocalGiE(0);
  while (true) {
    if (i.val < s.length) {
      const _tmp = i.val;
      const c = _tmp >>> 0 < s.length ? s.charCodeAt(_tmp) : $oob();
      if (c < 48 || c > 57) {
        return 0;
      }
      n.val = (Math.imul(n.val, 10) | 0) + (c - 48 | 0) | 0;
      i.val = i.val + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  return n.val;
}
function _M0FP311vicTop_2dcw10vsql_2dmbt4core11parse__base(s) {
  const n = s.length;
  if (n === 8) {
    if (_M0FP311vicTop_2dcw10vsql_2dmbt4core11all__digits(new _M0TPC16string10StringView(s, 0, s.length))) {
      const y = _M0FP311vicTop_2dcw10vsql_2dmbt4core10parse__int(_M0MPC16string10StringView9to__owned(_M0MPC16string6String21clamped__view_2einner(s, 0, 4)));
      const m = _M0FP311vicTop_2dcw10vsql_2dmbt4core10parse__int(_M0MPC16string10StringView9to__owned(_M0MPC16string6String21clamped__view_2einner(s, 4, 6)));
      const d = _M0FP311vicTop_2dcw10vsql_2dmbt4core10parse__int(_M0MPC16string10StringView9to__owned(_M0MPC16string6String21clamped__view_2einner(s, 6, 8)));
      if (y > 0 && (m >= 1 && (m <= 12 && (d >= 1 && d <= _M0FP311vicTop_2dcw10vsql_2dmbt4core15days__in__month(y, m))))) {
        return new _M0DTPB6ResultGUiiiERP311vicTop_2dcw10vsql_2dmbt4core13DateExprErrorE2Ok({ _0: y, _1: m, _2: d });
      }
    }
    return new _M0DTPB6ResultGUiiiERP311vicTop_2dcw10vsql_2dmbt4core13DateExprErrorE3Err(1);
  } else {
    if (n === 10) {
      if ((4 >>> 0 < s.length ? s.charCodeAt(4) : $oob()) === 45 && ((7 >>> 0 < s.length ? s.charCodeAt(7) : $oob()) === 45 && (_M0FP311vicTop_2dcw10vsql_2dmbt4core11all__digits(_M0MPC16string6String21clamped__view_2einner(s, 0, 4)) && (_M0FP311vicTop_2dcw10vsql_2dmbt4core11all__digits(_M0MPC16string6String21clamped__view_2einner(s, 5, 7)) && _M0FP311vicTop_2dcw10vsql_2dmbt4core11all__digits(_M0MPC16string6String21clamped__view_2einner(s, 8, 10)))))) {
        const y = _M0FP311vicTop_2dcw10vsql_2dmbt4core10parse__int(_M0MPC16string10StringView9to__owned(_M0MPC16string6String21clamped__view_2einner(s, 0, 4)));
        const m = _M0FP311vicTop_2dcw10vsql_2dmbt4core10parse__int(_M0MPC16string10StringView9to__owned(_M0MPC16string6String21clamped__view_2einner(s, 5, 7)));
        const d = _M0FP311vicTop_2dcw10vsql_2dmbt4core10parse__int(_M0MPC16string10StringView9to__owned(_M0MPC16string6String21clamped__view_2einner(s, 8, 10)));
        if (y > 0 && (m >= 1 && (m <= 12 && (d >= 1 && d <= _M0FP311vicTop_2dcw10vsql_2dmbt4core15days__in__month(y, m))))) {
          return new _M0DTPB6ResultGUiiiERP311vicTop_2dcw10vsql_2dmbt4core13DateExprErrorE2Ok({ _0: y, _1: m, _2: d });
        }
      }
      return new _M0DTPB6ResultGUiiiERP311vicTop_2dcw10vsql_2dmbt4core13DateExprErrorE3Err(1);
    } else {
      return new _M0DTPB6ResultGUiiiERP311vicTop_2dcw10vsql_2dmbt4core13DateExprErrorE3Err(1);
    }
  }
}
function _M0FP311vicTop_2dcw10vsql_2dmbt4core4step(kind) {
  switch (kind) {
    case 8: {
      return 1;
    }
    case 9: {
      return 7;
    }
    default: {
      return 1;
    }
  }
}
function _M0FP311vicTop_2dcw10vsql_2dmbt4core16eval__date__expr(expr, base) {
  let spec;
  let e;
  _L: {
    _L$2: {
      const _bind = _M0FP311vicTop_2dcw10vsql_2dmbt4core17parse__date__expr(expr);
      if (_bind.$tag === 1) {
        const _Ok = _bind;
        const _s = _Ok._0;
        spec = _s;
      } else {
        const _Err = _bind;
        const _e = _Err._0;
        e = _e;
        break _L$2;
      }
      break _L;
    }
    return new _M0DTPB6ResultGsRP311vicTop_2dcw10vsql_2dmbt4core13DateExprErrorE3Err(e);
  }
  let base_str;
  if (base === undefined) {
    return new _M0DTPB6ResultGsRP311vicTop_2dcw10vsql_2dmbt4core13DateExprErrorE3Err(0);
  } else {
    const _Some = base;
    const _b = _Some;
    base_str = _b;
  }
  let base_t;
  const _bind = _M0FP311vicTop_2dcw10vsql_2dmbt4core11parse__base(base_str);
  if (_bind.$tag === 1) {
    const _Ok = _bind;
    const _t = _Ok._0;
    base_t = _t;
  } else {
    return new _M0DTPB6ResultGsRP311vicTop_2dcw10vsql_2dmbt4core13DateExprErrorE3Err(1);
  }
  let bm;
  let by;
  let bd;
  _L$2: {
    const _by = base_t._0;
    const _bm = base_t._1;
    const _bd = base_t._2;
    bm = _bm;
    by = _by;
    bd = _bd;
    break _L$2;
  }
  const z0 = _M0FP311vicTop_2dcw10vsql_2dmbt4core17days__from__civil(by, bm, bd);
  _L$3: {
    _L$4: {
      const _bind$2 = spec.kind;
      switch (_bind$2) {
        case 0: {
          break _L$4;
        }
        case 1: {
          break _L$4;
        }
        case 2: {
          let w;
          const _bind$3 = spec.wd;
          if (_bind$3 === -1) {
            w = _M0FP311vicTop_2dcw10vsql_2dmbt4core9iso__week(z0);
          } else {
            w = _bind$3;
          }
          if (w < 1 || w > 7) {
            return new _M0DTPB6ResultGsRP311vicTop_2dcw10vsql_2dmbt4core13DateExprErrorE3Err(1);
          }
          const monday = BigInt.asUintN(64, BigInt.asUintN(64, BigInt(z0)) - BigInt.asUintN(64, BigInt(_M0FP311vicTop_2dcw10vsql_2dmbt4core9iso__week(z0) - 1 | 0)));
          return _M0FP311vicTop_2dcw10vsql_2dmbt4core6fmt__z(BigInt.asUintN(64, BigInt.asUintN(64, monday + BigInt.asUintN(64, BigInt(w - 1 | 0))) + BigInt.asUintN(64, BigInt.asUintN(64, BigInt(spec.off)) * 7n)), spec.std);
        }
        case 4: {
          const monday$2 = BigInt.asUintN(64, BigInt.asUintN(64, BigInt(z0)) - BigInt.asUintN(64, BigInt(_M0FP311vicTop_2dcw10vsql_2dmbt4core9iso__week(z0) - 1 | 0)));
          return _M0FP311vicTop_2dcw10vsql_2dmbt4core6fmt__z(BigInt.asUintN(64, monday$2 + BigInt.asUintN(64, BigInt.asUintN(64, BigInt(spec.off)) * 7n)), spec.std);
        }
        case 5: {
          const sunday = BigInt.asUintN(64, BigInt.asUintN(64, BigInt.asUintN(64, BigInt(z0)) - BigInt.asUintN(64, BigInt(_M0FP311vicTop_2dcw10vsql_2dmbt4core9iso__week(z0) - 1 | 0))) + 6n);
          return _M0FP311vicTop_2dcw10vsql_2dmbt4core6fmt__z(BigInt.asUintN(64, sunday + BigInt.asUintN(64, BigInt.asUintN(64, BigInt(spec.off)) * 7n)), spec.std);
        }
        case 3: {
          let d;
          const _bind$4 = spec.wd;
          if (_bind$4 === -1) {
            d = bd;
          } else {
            d = _bind$4;
          }
          if (d < 1 || d > 31) {
            return new _M0DTPB6ResultGsRP311vicTop_2dcw10vsql_2dmbt4core13DateExprErrorE3Err(1);
          }
          let ty;
          let tm;
          _L$5: {
            let e$2;
            _L$6: {
              const _bind$5 = _M0FP311vicTop_2dcw10vsql_2dmbt4core11add__months(by, bm, spec.off);
              if (_bind$5.$tag === 0) {
                const _Err = _bind$5;
                const _e = _Err._0;
                e$2 = _e;
                break _L$6;
              } else {
                const _Ok = _bind$5;
                const _x = _Ok._0;
                const _ty = _x._0;
                const _tm = _x._1;
                ty = _ty;
                tm = _tm;
                break _L$5;
              }
            }
            return new _M0DTPB6ResultGsRP311vicTop_2dcw10vsql_2dmbt4core13DateExprErrorE3Err(e$2);
          }
          const td = d > _M0FP311vicTop_2dcw10vsql_2dmbt4core15days__in__month(ty, tm) ? _M0FP311vicTop_2dcw10vsql_2dmbt4core15days__in__month(ty, tm) : d;
          return new _M0DTPB6ResultGsRP311vicTop_2dcw10vsql_2dmbt4core13DateExprErrorE2Ok(_M0FP311vicTop_2dcw10vsql_2dmbt4core9fmt__date({ _0: ty, _1: tm, _2: td }, spec.std));
        }
        case 6: {
          let ty$2;
          let tm$2;
          _L$6: {
            let e$2;
            _L$7: {
              const _bind$5 = _M0FP311vicTop_2dcw10vsql_2dmbt4core11add__months(by, bm, spec.off);
              if (_bind$5.$tag === 0) {
                const _Err = _bind$5;
                const _e = _Err._0;
                e$2 = _e;
                break _L$7;
              } else {
                const _Ok = _bind$5;
                const _x = _Ok._0;
                const _ty = _x._0;
                const _tm = _x._1;
                ty$2 = _ty;
                tm$2 = _tm;
                break _L$6;
              }
            }
            return new _M0DTPB6ResultGsRP311vicTop_2dcw10vsql_2dmbt4core13DateExprErrorE3Err(e$2);
          }
          return new _M0DTPB6ResultGsRP311vicTop_2dcw10vsql_2dmbt4core13DateExprErrorE2Ok(_M0FP311vicTop_2dcw10vsql_2dmbt4core9fmt__date({ _0: ty$2, _1: tm$2, _2: 1 }, spec.std));
        }
        case 7: {
          let ty$3;
          let tm$3;
          _L$7: {
            let e$2;
            _L$8: {
              const _bind$5 = _M0FP311vicTop_2dcw10vsql_2dmbt4core11add__months(by, bm, spec.off);
              if (_bind$5.$tag === 0) {
                const _Err = _bind$5;
                const _e = _Err._0;
                e$2 = _e;
                break _L$8;
              } else {
                const _Ok = _bind$5;
                const _x = _Ok._0;
                const _ty = _x._0;
                const _tm = _x._1;
                ty$3 = _ty;
                tm$3 = _tm;
                break _L$7;
              }
            }
            return new _M0DTPB6ResultGsRP311vicTop_2dcw10vsql_2dmbt4core13DateExprErrorE3Err(e$2);
          }
          return new _M0DTPB6ResultGsRP311vicTop_2dcw10vsql_2dmbt4core13DateExprErrorE2Ok(_M0FP311vicTop_2dcw10vsql_2dmbt4core9fmt__date({ _0: ty$3, _1: tm$3, _2: _M0FP311vicTop_2dcw10vsql_2dmbt4core15days__in__month(ty$3, tm$3) }, spec.std));
        }
        case 8: {
          break _L$3;
        }
        case 9: {
          break _L$3;
        }
        default: {
          break _L$3;
        }
      }
    }
    return _M0FP311vicTop_2dcw10vsql_2dmbt4core6fmt__z(BigInt.asUintN(64, BigInt.asUintN(64, BigInt(z0)) + BigInt.asUintN(64, BigInt(spec.off))), spec.std);
  }
  const count = spec.off < 0 ? -spec.off | 0 : spec.off;
  const _bind$2 = spec.kind;
  let anchor_z;
  if (_bind$2 === 9) {
    let w;
    const _bind$3 = spec.wd;
    if (_bind$3 === -1) {
      w = _M0FP311vicTop_2dcw10vsql_2dmbt4core9iso__week(z0);
    } else {
      w = _bind$3;
    }
    if (w < 1 || w > 7) {
      return new _M0DTPB6ResultGsRP311vicTop_2dcw10vsql_2dmbt4core13DateExprErrorE3Err(1);
    }
    anchor_z = BigInt.asUintN(64, BigInt.asUintN(64, BigInt.asUintN(64, BigInt(z0)) - BigInt.asUintN(64, BigInt(_M0FP311vicTop_2dcw10vsql_2dmbt4core9iso__week(z0) - 1 | 0))) + BigInt.asUintN(64, BigInt(w - 1 | 0)));
  } else {
    anchor_z = BigInt.asUintN(64, BigInt(z0));
  }
  if (BigInt.asIntN(64, anchor_z) < BigInt.asIntN(64, _M0FP311vicTop_2dcw10vsql_2dmbt4core16min__day__number()) || BigInt.asIntN(64, anchor_z) > BigInt.asIntN(64, _M0FP311vicTop_2dcw10vsql_2dmbt4core16max__day__number())) {
    return new _M0DTPB6ResultGsRP311vicTop_2dcw10vsql_2dmbt4core13DateExprErrorE3Err(1);
  }
  const z_items = new _M0TPB5ArrayGiE([], 0);
  const _bind$3 = spec.kind;
  if (_bind$3 === 10) {
    let dd;
    const _bind$4 = spec.wd;
    if (_bind$4 === -1) {
      dd = bd;
    } else {
      dd = _bind$4;
    }
    if (dd < 1 || dd > 31) {
      return new _M0DTPB6ResultGsRP311vicTop_2dcw10vsql_2dmbt4core13DateExprErrorE3Err(1);
    }
    let e$2;
    _L$4: {
      _L$5: {
        const _bind$5 = _M0FP311vicTop_2dcw10vsql_2dmbt4core11add__months(by, bm, Math.imul(spec.list_dir, count) | 0);
        if (_bind$5.$tag === 0) {
          const _Err = _bind$5;
          const _e = _Err._0;
          e$2 = _e;
          break _L$5;
        }
        break _L$4;
      }
      return new _M0DTPB6ResultGsRP311vicTop_2dcw10vsql_2dmbt4core13DateExprErrorE3Err(e$2);
    }
    const _bind$5 = 1;
    let _tmp = _bind$5;
    let _tmp$2 = _bind$5 <= count;
    while (true) {
      const k = _tmp;
      const _more = _tmp$2;
      if (_more) {
        let ty;
        let tm;
        _L$5: {
          let _bind$6;
          let e$3;
          _L$6: {
            _L$7: {
              const _bind$7 = _M0FP311vicTop_2dcw10vsql_2dmbt4core11add__months(by, bm, Math.imul(spec.list_dir, k) | 0);
              if (_bind$7.$tag === 1) {
                const _Ok = _bind$7;
                const _v = _Ok._0;
                _bind$6 = _v;
              } else {
                const _Err = _bind$7;
                const _e = _Err._0;
                e$3 = _e;
                break _L$7;
              }
              break _L$6;
            }
            return new _M0DTPB6ResultGsRP311vicTop_2dcw10vsql_2dmbt4core13DateExprErrorE3Err(e$3);
          }
          const _ty = _bind$6._0;
          const _tm = _bind$6._1;
          ty = _ty;
          tm = _tm;
          break _L$5;
        }
        const td = dd > _M0FP311vicTop_2dcw10vsql_2dmbt4core15days__in__month(ty, tm) ? _M0FP311vicTop_2dcw10vsql_2dmbt4core15days__in__month(ty, tm) : dd;
        _M0MPC15array5Array4pushGiE(z_items, _M0FP311vicTop_2dcw10vsql_2dmbt4core17days__from__civil(ty, tm, td));
        _tmp = k + 1 | 0;
        _tmp$2 = k < count;
        continue;
      } else {
        break;
      }
    }
  } else {
    const step_days = BigInt.asUintN(64, BigInt(_M0FP311vicTop_2dcw10vsql_2dmbt4core4step(spec.kind)));
    const far = BigInt.asUintN(64, anchor_z + BigInt.asUintN(64, BigInt.asUintN(64, BigInt(Math.imul(spec.list_dir, count) | 0)) * step_days));
    if (BigInt.asIntN(64, far) < BigInt.asIntN(64, _M0FP311vicTop_2dcw10vsql_2dmbt4core16min__day__number()) || BigInt.asIntN(64, far) > BigInt.asIntN(64, _M0FP311vicTop_2dcw10vsql_2dmbt4core16max__day__number())) {
      return new _M0DTPB6ResultGsRP311vicTop_2dcw10vsql_2dmbt4core13DateExprErrorE3Err(1);
    }
    const _bind$4 = 1;
    let _tmp = _bind$4;
    let _tmp$2 = _bind$4 <= count;
    while (true) {
      const k = _tmp;
      const _more = _tmp$2;
      if (_more) {
        const z_t = BigInt.asUintN(64, anchor_z + BigInt.asUintN(64, BigInt.asUintN(64, BigInt(Math.imul(spec.list_dir, k) | 0)) * step_days));
        _M0MPC15array5Array4pushGiE(z_items, Number(BigInt.asIntN(32, z_t)) | 0);
        _tmp = k + 1 | 0;
        _tmp$2 = k < count;
        continue;
      } else {
        break;
      }
    }
  }
  _M0MPC15array5Array4pushGiE(z_items, z0);
  const n = _M0MPC15array5Array6lengthGiE(z_items);
  const i = new _M0TPB8MutLocalGiE(0);
  while (true) {
    if (i.val < (n - 1 | 0)) {
      const j = new _M0TPB8MutLocalGiE(0);
      while (true) {
        if (j.val < ((n - 1 | 0) - i.val | 0)) {
          if (_M0MPC15array5Array2atGiE(z_items, j.val) > _M0MPC15array5Array2atGiE(z_items, j.val + 1 | 0)) {
            const tmp = _M0MPC15array5Array2atGiE(z_items, j.val);
            _M0MPC15array5Array3setGiE(z_items, j.val, _M0MPC15array5Array2atGiE(z_items, j.val + 1 | 0));
            _M0MPC15array5Array3setGiE(z_items, j.val + 1 | 0, tmp);
          }
          j.val = j.val + 1 | 0;
          continue;
        } else {
          break;
        }
      }
      i.val = i.val + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  const items = new _M0TPB5ArrayGsE([], 0);
  const _bind$4 = z_items.len;
  const _bind$5 = z_items.buf;
  let _tmp = 0;
  while (true) {
    const _ = _tmp;
    if (_ < _bind$4) {
      const z_i = _bind$5[_];
      const _string_builder = _M0MPB13StringBuilder21StringBuilder_2einner(8);
      _M0IPB13StringBuilderPB6Logger13write__string(_string_builder, "'");
      _M0MPB13StringBuilder13write__objectGsE(_string_builder, _M0FP311vicTop_2dcw10vsql_2dmbt4core9fmt__date(_M0FP311vicTop_2dcw10vsql_2dmbt4core17civil__from__days(z_i), spec.std));
      _M0IPB13StringBuilderPB6Logger13write__string(_string_builder, "'");
      _M0MPC15array5Array4pushGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(items, _M0MPB13StringBuilder10to__string(_string_builder));
      _tmp = _ + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  return new _M0DTPB6ResultGsRP311vicTop_2dcw10vsql_2dmbt4core13DateExprErrorE2Ok(_M0MPC15array5Array4joinGsE(items, new _M0TPC16string10StringView("，", 0, 1)));
}
function _M0FP311vicTop_2dcw10vsql_2dmbt4core23looks__like__date__expr(expr) {
  if (!_M0MPC16string6String11has__prefix(expr, new _M0TPC16string10StringView("run_", 0, 4))) {
    return false;
  }
  const rest = _M0MPC16string6String21clamped__view_2einner(expr, 4, undefined);
  const stems = new _M0TPB5ArrayGsE(["date_std", "date", "day", "week_begin", "week_end", "week", "month_begin", "month_end", "month", "days", "weeks", "months"], 12);
  const _bind = stems.len;
  const _bind$2 = stems.buf;
  let _tmp = 0;
  while (true) {
    const _ = _tmp;
    if (_ < _bind) {
      const s = _bind$2[_];
      if (_M0MPC16string10StringView11has__prefix(rest, new _M0TPC16string10StringView(s, 0, s.length))) {
        return true;
      }
      _tmp = _ + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  return false;
}
function _M0FP311vicTop_2dcw10vsql_2dmbt4core29write__brace__escaped_2einner(sb, view, mode, base, vars, line) {
  const rest = new _M0TPB8MutLocalGRPC16string10StringViewE(view);
  while (true) {
    if (_M0MPC16string10StringView6length(rest.val) > 0) {
      let p;
      _L: {
        const _bind = _M0MPC16string10StringView4find(rest.val, new _M0TPC16string10StringView("{", 0, 1));
        if (_bind === undefined) {
          _M0MPB13StringBuilder17write__stringview(sb, rest.val);
          break;
        } else {
          const _Some = _bind;
          const _p = _Some;
          p = _p;
          break _L;
        }
      }
      _M0MPB13StringBuilder17write__stringview(sb, _M0MPC16string10StringView21clamped__view_2einner(rest.val, 0, p));
      rest.val = _M0MPC16string10StringView21clamped__view_2einner(rest.val, p, undefined);
      if (_M0MPC16string10StringView6length(rest.val) >= 2 && _M0MPC16string10StringView9to__owned(_M0MPC16string10StringView21clamped__view_2einner(rest.val, 1, 2)) === "{") {
        let j;
        _L$2: {
          const _bind = _M0MPC16string10StringView4find(_M0MPC16string10StringView21clamped__view_2einner(rest.val, 2, undefined), new _M0TPC16string10StringView("}}", 0, 2));
          if (_bind === undefined) {
            _M0MPB13StringBuilder17write__stringview(sb, rest.val);
            break;
          } else {
            const _Some = _bind;
            const _j = _Some;
            j = _j;
            break _L$2;
          }
        }
        _M0IPB13StringBuilderPB6Logger13write__string(sb, "{");
        _M0MPB13StringBuilder17write__stringview(sb, _M0MPC16string10StringView21clamped__view_2einner(rest.val, 2, 2 + j | 0));
        _M0IPB13StringBuilderPB6Logger13write__string(sb, "}");
        rest.val = _M0MPC16string10StringView21clamped__view_2einner(rest.val, (2 + j | 0) + 2 | 0, undefined);
      } else {
        let j;
        _L$2: {
          const _bind = _M0MPC16string10StringView4find(rest.val, new _M0TPC16string10StringView("}", 0, 1));
          if (_bind === undefined) {
            _M0MPB13StringBuilder17write__stringview(sb, rest.val);
            break;
          } else {
            const _Some = _bind;
            const _j = _Some;
            j = _j;
            break _L$2;
          }
        }
        const name = _M0MPC16string10StringView9to__owned(_M0MPC16string10StringView21clamped__view_2einner(rest.val, 1, j));
        if (_M0FP311vicTop_2dcw10vsql_2dmbt4core14is__date__expr(name)) {
          if (mode === 1) {
            if (_M0FP311vicTop_2dcw10vsql_2dmbt4core22date__expr__base__name(name) === "run_date") {
              const _bind = _M0FP311vicTop_2dcw10vsql_2dmbt4core9find__var(vars, "run_date");
              if (_bind === undefined) {
                return new _M0DTPB6ResultGuRP311vicTop_2dcw10vsql_2dmbt4core9VsqlErrorE3Err(_M0MP311vicTop_2dcw10vsql_2dmbt4core9VsqlError9VsqlError("E_DATE_UNBOUND", line, "run_date* used without explicit binding; add `run_date <- run_date ;`"));
              }
            }
          }
          let v;
          _L$3: {
            _L$4: {
              const _bind = _M0FP311vicTop_2dcw10vsql_2dmbt4core16eval__date__expr(name, base);
              if (_bind.$tag === 1) {
                const _Ok = _bind;
                const _v = _Ok._0;
                v = _v;
                break _L$4;
              } else {
                const _Err = _bind;
                const _x = _Err._0;
                if (_x === 0) {
                  if (mode === 1) {
                    return new _M0DTPB6ResultGuRP311vicTop_2dcw10vsql_2dmbt4core9VsqlErrorE3Err(_M0MP311vicTop_2dcw10vsql_2dmbt4core9VsqlError9VsqlError("E_DATE_UNBOUND", line, `date expression requires --date base: ${name}`));
                  } else {
                    _M0MPB13StringBuilder17write__stringview(sb, _M0MPC16string10StringView21clamped__view_2einner(rest.val, 0, j + 1 | 0));
                    rest.val = _M0MPC16string10StringView21clamped__view_2einner(rest.val, j + 1 | 0, undefined);
                  }
                } else {
                  if (mode === 1) {
                    return new _M0DTPB6ResultGuRP311vicTop_2dcw10vsql_2dmbt4core9VsqlErrorE3Err(_M0MP311vicTop_2dcw10vsql_2dmbt4core9VsqlError9VsqlError("E_DATE_EXPR", line, `invalid date expression: ${name}`));
                  } else {
                    _M0MPB13StringBuilder17write__stringview(sb, _M0MPC16string10StringView21clamped__view_2einner(rest.val, 0, j + 1 | 0));
                    rest.val = _M0MPC16string10StringView21clamped__view_2einner(rest.val, j + 1 | 0, undefined);
                  }
                }
              }
              break _L$3;
            }
            _M0IPB13StringBuilderPB6Logger13write__string(sb, v);
            rest.val = _M0MPC16string10StringView21clamped__view_2einner(rest.val, j + 1 | 0, undefined);
          }
        } else {
          _M0MPB13StringBuilder17write__stringview(sb, _M0MPC16string10StringView21clamped__view_2einner(rest.val, 0, j + 1 | 0));
          rest.val = _M0MPC16string10StringView21clamped__view_2einner(rest.val, j + 1 | 0, undefined);
        }
      }
      continue;
    } else {
      break;
    }
  }
  return new _M0DTPB6ResultGuRP311vicTop_2dcw10vsql_2dmbt4core9VsqlErrorE2Ok(undefined);
}
function _M0FP311vicTop_2dcw10vsql_2dmbt4core12dollar__char() {
  const c = 36;
  return _M0MPC16option6Option10unwrap__orGcE(_M0MPC13int3Int8to__char(c), 36);
}
function _M0FP311vicTop_2dcw10vsql_2dmbt4core18write__placeholder(sb, name) {
  _M0IPB13StringBuilderPB6Logger11write__char(sb, _M0FP311vicTop_2dcw10vsql_2dmbt4core12dollar__char());
  _M0IPB13StringBuilderPB6Logger13write__string(sb, "{");
  _M0IPB13StringBuilderPB6Logger13write__string(sb, name);
  _M0IPB13StringBuilderPB6Logger13write__string(sb, "}");
}
function _M0FP311vicTop_2dcw10vsql_2dmbt4core24substitute__vars_2einner(text, vars, line, mode, base) {
  const sb = _M0MPB13StringBuilder21StringBuilder_2einner(8);
  const rest = new _M0TPB8MutLocalGRPC16string10StringViewE(new _M0TPC16string10StringView(text, 0, text.length));
  while (true) {
    if (_M0MPC16string10StringView6length(rest.val) > 0) {
      let p;
      _L: {
        const _bind = _M0MPC16string10StringView4find(rest.val, new _M0TPC16string10StringView("$", 0, 1));
        if (_bind === undefined) {
          let e;
          _L$2: {
            _L$3: {
              const _bind$2 = _M0FP311vicTop_2dcw10vsql_2dmbt4core29write__brace__escaped_2einner(sb, rest.val, mode, base, vars, line);
              if (_bind$2.$tag === 0) {
                const _Err = _bind$2;
                const _e = _Err._0;
                e = _e;
                break _L$3;
              }
              break _L$2;
            }
            return new _M0DTPB6ResultGsRP311vicTop_2dcw10vsql_2dmbt4core9VsqlErrorE3Err(e);
          }
          break;
        } else {
          const _Some = _bind;
          const _p = _Some;
          p = _p;
          break _L;
        }
      }
      let e;
      _L$2: {
        _L$3: {
          const _bind = _M0FP311vicTop_2dcw10vsql_2dmbt4core29write__brace__escaped_2einner(sb, _M0MPC16string10StringView21clamped__view_2einner(rest.val, 0, p), mode, base, vars, line);
          if (_bind.$tag === 0) {
            const _Err = _bind;
            const _e = _Err._0;
            e = _e;
            break _L$3;
          }
          break _L$2;
        }
        return new _M0DTPB6ResultGsRP311vicTop_2dcw10vsql_2dmbt4core9VsqlErrorE3Err(e);
      }
      rest.val = _M0MPC16string10StringView21clamped__view_2einner(rest.val, p, undefined);
      if (_M0MPC16string10StringView6length(rest.val) >= 2 && _M0MPC16string10StringView9to__owned(_M0MPC16string10StringView21clamped__view_2einner(rest.val, 1, 2)) === "$") {
        _M0IPB13StringBuilderPB6Logger13write__string(sb, "$");
        rest.val = _M0MPC16string10StringView21clamped__view_2einner(rest.val, 2, undefined);
        if (_M0MPC16string10StringView6length(rest.val) >= 2 && _M0MPC16string10StringView9to__owned(_M0MPC16string10StringView21clamped__view_2einner(rest.val, 0, 1)) === "{") {
          let j;
          _L$3: {
            const _bind = _M0MPC16string10StringView4find(rest.val, new _M0TPC16string10StringView("}", 0, 1));
            if (_bind === undefined) {
              _M0MPB13StringBuilder17write__stringview(sb, rest.val);
              break;
            } else {
              const _Some = _bind;
              const _j = _Some;
              j = _j;
              break _L$3;
            }
          }
          _M0MPB13StringBuilder17write__stringview(sb, _M0MPC16string10StringView21clamped__view_2einner(rest.val, 0, j + 1 | 0));
          rest.val = _M0MPC16string10StringView21clamped__view_2einner(rest.val, j + 1 | 0, undefined);
        }
      } else {
        if (_M0MPC16string10StringView6length(rest.val) >= 2 && _M0MPC16string10StringView9to__owned(_M0MPC16string10StringView21clamped__view_2einner(rest.val, 1, 2)) === "{") {
          const after = _M0MPC16string10StringView21clamped__view_2einner(rest.val, 2, undefined);
          let j;
          _L$3: {
            const _bind = _M0MPC16string10StringView4find(after, new _M0TPC16string10StringView("}", 0, 1));
            if (_bind === undefined) {
              _M0MPB13StringBuilder17write__stringview(sb, rest.val);
              break;
            } else {
              const _Some = _bind;
              const _j = _Some;
              j = _j;
              break _L$3;
            }
          }
          const name = _M0MPC16string10StringView9to__owned(_M0MPC16string10StringView21clamped__view_2einner(after, 0, j));
          let def;
          _L$4: {
            _L$5: {
              const _bind = _M0FP311vicTop_2dcw10vsql_2dmbt4core9find__var(vars, name);
              if (_bind === undefined) {
                if (_M0FP311vicTop_2dcw10vsql_2dmbt4core23looks__like__date__expr(name)) {
                  if (mode === 1) {
                    if (_M0FP311vicTop_2dcw10vsql_2dmbt4core22date__expr__base__name(name) === "run_date") {
                      const _bind$2 = _M0FP311vicTop_2dcw10vsql_2dmbt4core9find__var(vars, "run_date");
                      if (_bind$2 === undefined) {
                        return new _M0DTPB6ResultGsRP311vicTop_2dcw10vsql_2dmbt4core9VsqlErrorE3Err(_M0MP311vicTop_2dcw10vsql_2dmbt4core9VsqlError9VsqlError("E_DATE_UNBOUND", line, "run_date* used without explicit binding; add `run_date <- run_date ;`"));
                      }
                    }
                  }
                  let v;
                  _L$6: {
                    _L$7: {
                      const _bind$2 = _M0FP311vicTop_2dcw10vsql_2dmbt4core16eval__date__expr(name, base);
                      if (_bind$2.$tag === 1) {
                        const _Ok = _bind$2;
                        const _v = _Ok._0;
                        v = _v;
                        break _L$7;
                      } else {
                        const _Err = _bind$2;
                        const _x = _Err._0;
                        if (_x === 0) {
                          if (mode === 1) {
                            return new _M0DTPB6ResultGsRP311vicTop_2dcw10vsql_2dmbt4core9VsqlErrorE3Err(_M0MP311vicTop_2dcw10vsql_2dmbt4core9VsqlError9VsqlError("E_DATE_UNBOUND", line, `date expression requires --date base: ${name}`));
                          } else {
                            _M0FP311vicTop_2dcw10vsql_2dmbt4core18write__placeholder(sb, name);
                          }
                        } else {
                          if (mode === 1) {
                            return new _M0DTPB6ResultGsRP311vicTop_2dcw10vsql_2dmbt4core9VsqlErrorE3Err(_M0MP311vicTop_2dcw10vsql_2dmbt4core9VsqlError9VsqlError("E_DATE_EXPR", line, `invalid date expression: ${name}`));
                          } else {
                            _M0FP311vicTop_2dcw10vsql_2dmbt4core18write__placeholder(sb, name);
                          }
                        }
                      }
                      break _L$6;
                    }
                    _M0IPB13StringBuilderPB6Logger13write__string(sb, v);
                  }
                } else {
                  if (!_M0FP311vicTop_2dcw10vsql_2dmbt4core9is__ident(name)) {
                    return new _M0DTPB6ResultGsRP311vicTop_2dcw10vsql_2dmbt4core9VsqlErrorE3Err(_M0MP311vicTop_2dcw10vsql_2dmbt4core9VsqlError9VsqlError("E_VAR_BAD_NAME", line, `invalid variable name in substitution: ${name}`));
                  } else {
                    if (mode === 1) {
                      return new _M0DTPB6ResultGsRP311vicTop_2dcw10vsql_2dmbt4core9VsqlErrorE3Err(_M0MP311vicTop_2dcw10vsql_2dmbt4core9VsqlError9VsqlError("E_VAR_UNDEFINED", line, `variable ${name} is not bound by any --@var`));
                    }
                    _M0FP311vicTop_2dcw10vsql_2dmbt4core18write__placeholder(sb, name);
                  }
                }
              } else {
                const _Some = _bind;
                const _def = _Some;
                def = _def;
                break _L$5;
              }
              break _L$4;
            }
            let rendered_val;
            if (def.kind === "expr") {
              const _bind = _M0FP311vicTop_2dcw10vsql_2dmbt4core29eval__str__func__expr_2einner(def.value, vars, 0);
              if (_bind.$tag === 1) {
                const _Ok = _bind;
                const _v = _Ok._0;
                rendered_val = _v;
              } else {
                rendered_val = _M0IPC16string6StringPB4Show10to__string(def.value);
              }
            } else {
              rendered_val = _M0IPC16string6StringPB4Show10to__string(def.value);
            }
            if (rendered_val === name && _M0FP311vicTop_2dcw10vsql_2dmbt4core23looks__like__date__expr(name)) {
              let b;
              _L$6: {
                _L$7: {
                  if (base === undefined) {
                    const _bind = def.value;
                    _M0MPB13StringBuilder17write__stringview(sb, new _M0TPC16string10StringView(_bind, 0, _bind.length));
                  } else {
                    const _Some = base;
                    const _b = _Some;
                    b = _b;
                    break _L$7;
                  }
                  break _L$6;
                }
                _M0IPB13StringBuilderPB6Logger13write__string(sb, b);
              }
            } else {
              _M0IPB13StringBuilderPB6Logger13write__string(sb, rendered_val);
            }
          }
          rest.val = _M0MPC16string10StringView21clamped__view_2einner(after, j + 1 | 0, undefined);
        } else {
          _M0IPB13StringBuilderPB6Logger13write__string(sb, "$");
          rest.val = _M0MPC16string10StringView21clamped__view_2einner(rest.val, 1, undefined);
        }
      }
      continue;
    } else {
      break;
    }
  }
  return new _M0DTPB6ResultGsRP311vicTop_2dcw10vsql_2dmbt4core9VsqlErrorE2Ok(_M0MPB13StringBuilder10to__string(sb));
}
function _M0FP311vicTop_2dcw10vsql_2dmbt4core25render__doc__with_2einner(doc, vars, resolve_fragment, mode, base) {
  const _bind = doc.doc_segs;
  const _bind$2 = _bind.len;
  const _bind$3 = _bind.buf;
  let _tmp = 0;
  while (true) {
    const _ = _tmp;
    if (_ < _bind$2) {
      const ds = _bind$3[_];
      if (_M0IP016_24default__implPB2Eq10not__equalGsE(ds.render_decl, "")) {
        const refs = _M0FP311vicTop_2dcw10vsql_2dmbt4core20collect__refs__range(doc, ds.line, ds.end_line);
        let e;
        _L: {
          _L$2: {
            const _bind$4 = _M0FP311vicTop_2dcw10vsql_2dmbt4core26check__render__declaration(ds.render_decl, refs);
            if (_bind$4.$tag === 0) {
              const _Err = _bind$4;
              const _e = _Err._0;
              e = _e;
              break _L$2;
            }
            break _L;
          }
          return new _M0DTPB6ResultGsRP311vicTop_2dcw10vsql_2dmbt4core9VsqlErrorE3Err(e);
        }
      }
      _tmp = _ + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  const parts = new _M0TPB5ArrayGsE([], 0);
  const _bind$4 = doc.segments;
  const _bind$5 = _bind$4.len;
  const _bind$6 = _bind$4.buf;
  let _tmp$2 = 0;
  while (true) {
    const _ = _tmp$2;
    if (_ < _bind$5) {
      const seg = _bind$6[_];
      let text;
      let line;
      _L: {
        _L$2: {
          let line$2;
          let path;
          _L$3: {
            _L$4: {
              let raw;
              _L$5: {
                _L$6: {
                  let raw$2;
                  _L$7: {
                    _L$8: {
                      let raw$3;
                      _L$9: {
                        _L$10: {
                          let raw$4;
                          _L$11: {
                            _L$12: {
                              let raw$5;
                              _L$13: {
                                _L$14: {
                                  let raw$6;
                                  _L$15: {
                                    _L$16: {
                                      let raw$7;
                                      _L$17: {
                                        _L$18: {
                                          let raw$8;
                                          _L$19: {
                                            _L$20: {
                                              let raw$9;
                                              _L$21: {
                                                _L$22: {
                                                  let raw$10;
                                                  _L$23: {
                                                    _L$24: {
                                                      switch (seg.$tag) {
                                                        case 0: {
                                                          break;
                                                        }
                                                        case 4: {
                                                          break;
                                                        }
                                                        case 14: {
                                                          break;
                                                        }
                                                        case 5: {
                                                          const _LoopStart = seg;
                                                          const _raw = _LoopStart._4;
                                                          raw$10 = _raw;
                                                          break _L$24;
                                                        }
                                                        case 6: {
                                                          const _LoopEnd = seg;
                                                          const _raw$2 = _LoopEnd._0;
                                                          raw$9 = _raw$2;
                                                          break _L$22;
                                                        }
                                                        case 1: {
                                                          const _Check = seg;
                                                          const _raw$3 = _Check._2;
                                                          raw$8 = _raw$3;
                                                          break _L$20;
                                                        }
                                                        case 8: {
                                                          const _After = seg;
                                                          const _raw$4 = _After._2;
                                                          raw$7 = _raw$4;
                                                          break _L$18;
                                                        }
                                                        case 9: {
                                                          const _BlockStart = seg;
                                                          const _raw$5 = _BlockStart._2;
                                                          raw$6 = _raw$5;
                                                          break _L$16;
                                                        }
                                                        case 10: {
                                                          const _BlockEnd = seg;
                                                          const _raw$6 = _BlockEnd._0;
                                                          raw$5 = _raw$6;
                                                          break _L$14;
                                                        }
                                                        case 11: {
                                                          const _Transform = seg;
                                                          const _raw$7 = _Transform._2;
                                                          raw$4 = _raw$7;
                                                          break _L$12;
                                                        }
                                                        case 12: {
                                                          const _Sink = seg;
                                                          const _raw$8 = _Sink._2;
                                                          raw$3 = _raw$8;
                                                          break _L$10;
                                                        }
                                                        case 13: {
                                                          const _Dialect = seg;
                                                          const _raw$9 = _Dialect._2;
                                                          raw$2 = _raw$9;
                                                          break _L$8;
                                                        }
                                                        case 2: {
                                                          const _Sql = seg;
                                                          const _raw$10 = _Sql._2;
                                                          raw = _raw$10;
                                                          break _L$6;
                                                        }
                                                        case 3: {
                                                          const _Include = seg;
                                                          const _path = _Include._0;
                                                          const _line = _Include._1;
                                                          line$2 = _line;
                                                          path = _path;
                                                          break _L$4;
                                                        }
                                                        default: {
                                                          const _Raw = seg;
                                                          const _text = _Raw._0;
                                                          const _line$2 = _Raw._1;
                                                          text = _text;
                                                          line = _line$2;
                                                          break _L$2;
                                                        }
                                                      }
                                                      break _L$23;
                                                    }
                                                    _M0MPC15array5Array4pushGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(parts, raw$10);
                                                  }
                                                  break _L$21;
                                                }
                                                _M0MPC15array5Array4pushGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(parts, raw$9);
                                              }
                                              break _L$19;
                                            }
                                            _M0MPC15array5Array4pushGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(parts, raw$8);
                                          }
                                          break _L$17;
                                        }
                                        _M0MPC15array5Array4pushGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(parts, raw$7);
                                      }
                                      break _L$15;
                                    }
                                    _M0MPC15array5Array4pushGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(parts, raw$6);
                                  }
                                  break _L$13;
                                }
                                _M0MPC15array5Array4pushGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(parts, raw$5);
                              }
                              break _L$11;
                            }
                            _M0MPC15array5Array4pushGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(parts, raw$4);
                          }
                          break _L$9;
                        }
                        _M0MPC15array5Array4pushGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(parts, raw$3);
                      }
                      break _L$7;
                    }
                    _M0MPC15array5Array4pushGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(parts, raw$2);
                  }
                  break _L$5;
                }
                _M0MPC15array5Array4pushGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(parts, raw);
              }
              break _L$3;
            }
            let content;
            _L$5: {
              let msg;
              _L$6: {
                const _bind$7 = resolve_fragment(path);
                if (_bind$7.$tag === 0) {
                  const _Err = _bind$7;
                  const _msg = _Err._0;
                  msg = _msg;
                  break _L$6;
                } else {
                  const _Ok = _bind$7;
                  const _content = _Ok._0;
                  content = _content;
                  break _L$5;
                }
              }
              return new _M0DTPB6ResultGsRP311vicTop_2dcw10vsql_2dmbt4core9VsqlErrorE3Err(_M0MP311vicTop_2dcw10vsql_2dmbt4core9VsqlError9VsqlError("E_SQL_NO_FILE", line$2, `fragment not found: ${msg}`));
            }
            let c;
            _L$6: {
              let e;
              _L$7: {
                const _bind$7 = _M0FP311vicTop_2dcw10vsql_2dmbt4core24substitute__vars_2einner(_M0FP311vicTop_2dcw10vsql_2dmbt4core25strip__trailing__newlines(content), vars, line$2, mode, base);
                if (_bind$7.$tag === 0) {
                  const _Err = _bind$7;
                  const _e = _Err._0;
                  e = _e;
                  break _L$7;
                } else {
                  const _Ok = _bind$7;
                  const _c = _Ok._0;
                  c = _c;
                  break _L$6;
                }
              }
              return new _M0DTPB6ResultGsRP311vicTop_2dcw10vsql_2dmbt4core9VsqlErrorE3Err(e);
            }
            _M0MPC15array5Array4pushGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(parts, c);
          }
          break _L;
        }
        let c;
        _L$3: {
          let e;
          _L$4: {
            const _bind$7 = _M0FP311vicTop_2dcw10vsql_2dmbt4core24substitute__vars_2einner(text, vars, line, mode, base);
            if (_bind$7.$tag === 0) {
              const _Err = _bind$7;
              const _e = _Err._0;
              e = _e;
              break _L$4;
            } else {
              const _Ok = _bind$7;
              const _c = _Ok._0;
              c = _c;
              break _L$3;
            }
          }
          return new _M0DTPB6ResultGsRP311vicTop_2dcw10vsql_2dmbt4core9VsqlErrorE3Err(e);
        }
        _M0MPC15array5Array4pushGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(parts, c);
      }
      _tmp$2 = _ + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  const body = _M0FP311vicTop_2dcw10vsql_2dmbt4core8join__by(parts, "\n");
  return doc.ends_with_newline && !_M0MPC16string6String11has__suffix(body, new _M0TPC16string10StringView("\n", 0, 1)) ? new _M0DTPB6ResultGsRP311vicTop_2dcw10vsql_2dmbt4core9VsqlErrorE2Ok(`${body}\n`) : new _M0DTPB6ResultGsRP311vicTop_2dcw10vsql_2dmbt4core9VsqlErrorE2Ok(body);
}
function _M0FP311vicTop_2dcw10vsql_2dmbt4core14render_2einner(doc, resolve_fragment, mode, base) {
  return _M0FP311vicTop_2dcw10vsql_2dmbt4core25render__doc__with_2einner(doc, doc.vars, resolve_fragment, mode, base);
}
function _M0FP311vicTop_2dcw10vsql_2dmbt4core6render(doc, resolve_fragment, mode$46$opt, base$46$opt) {
  let mode;
  if (mode$46$opt === undefined) {
    mode = 0;
  } else {
    const _Some = mode$46$opt;
    mode = _Some;
  }
  let base;
  if (base$46$opt.$tag === 1) {
    const _Some = base$46$opt;
    base = _Some._0;
  } else {
    base = undefined;
  }
  return _M0FP311vicTop_2dcw10vsql_2dmbt4core14render_2einner(doc, resolve_fragment, mode, base);
}
function _M0FP311vicTop_2dcw10vsql_2dmbt4core19pass__through__text(doc) {
  const parts = new _M0TPB5ArrayGsE([], 0);
  const _bind = doc.segments;
  const _bind$2 = _bind.len;
  const _bind$3 = _bind.buf;
  let _tmp = 0;
  while (true) {
    const _ = _tmp;
    if (_ < _bind$2) {
      const seg = _bind$3[_];
      let text;
      _L: {
        _L$2: {
          let raw;
          _L$3: {
            _L$4: {
              let raw$2;
              _L$5: {
                _L$6: {
                  let raw$3;
                  _L$7: {
                    _L$8: {
                      let raw$4;
                      _L$9: {
                        _L$10: {
                          let raw$5;
                          _L$11: {
                            _L$12: {
                              let raw$6;
                              _L$13: {
                                _L$14: {
                                  let raw$7;
                                  _L$15: {
                                    _L$16: {
                                      let raw$8;
                                      _L$17: {
                                        _L$18: {
                                          let raw$9;
                                          _L$19: {
                                            _L$20: {
                                              let raw$10;
                                              _L$21: {
                                                _L$22: {
                                                  let raw$11;
                                                  _L$23: {
                                                    _L$24: {
                                                      switch (seg.$tag) {
                                                        case 0: {
                                                          break;
                                                        }
                                                        case 4: {
                                                          break;
                                                        }
                                                        case 14: {
                                                          break;
                                                        }
                                                        case 1: {
                                                          const _Check = seg;
                                                          const _raw = _Check._2;
                                                          raw$11 = _raw;
                                                          break _L$24;
                                                        }
                                                        case 8: {
                                                          const _After = seg;
                                                          const _raw$2 = _After._2;
                                                          raw$10 = _raw$2;
                                                          break _L$22;
                                                        }
                                                        case 9: {
                                                          const _BlockStart = seg;
                                                          const _raw$3 = _BlockStart._2;
                                                          raw$9 = _raw$3;
                                                          break _L$20;
                                                        }
                                                        case 10: {
                                                          const _BlockEnd = seg;
                                                          const _raw$4 = _BlockEnd._0;
                                                          raw$8 = _raw$4;
                                                          break _L$18;
                                                        }
                                                        case 5: {
                                                          const _LoopStart = seg;
                                                          const _raw$5 = _LoopStart._4;
                                                          raw$7 = _raw$5;
                                                          break _L$16;
                                                        }
                                                        case 6: {
                                                          const _LoopEnd = seg;
                                                          const _raw$6 = _LoopEnd._0;
                                                          raw$6 = _raw$6;
                                                          break _L$14;
                                                        }
                                                        case 2: {
                                                          const _Sql = seg;
                                                          const _raw$7 = _Sql._2;
                                                          raw$5 = _raw$7;
                                                          break _L$12;
                                                        }
                                                        case 3: {
                                                          const _Include = seg;
                                                          const _raw$8 = _Include._2;
                                                          raw$4 = _raw$8;
                                                          break _L$10;
                                                        }
                                                        case 11: {
                                                          const _Transform = seg;
                                                          const _raw$9 = _Transform._2;
                                                          raw$3 = _raw$9;
                                                          break _L$8;
                                                        }
                                                        case 12: {
                                                          const _Sink = seg;
                                                          const _raw$10 = _Sink._2;
                                                          raw$2 = _raw$10;
                                                          break _L$6;
                                                        }
                                                        case 13: {
                                                          const _Dialect = seg;
                                                          const _raw$11 = _Dialect._2;
                                                          raw = _raw$11;
                                                          break _L$4;
                                                        }
                                                        default: {
                                                          const _Raw = seg;
                                                          const _text = _Raw._0;
                                                          text = _text;
                                                          break _L$2;
                                                        }
                                                      }
                                                      break _L$23;
                                                    }
                                                    _M0MPC15array5Array4pushGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(parts, raw$11);
                                                  }
                                                  break _L$21;
                                                }
                                                _M0MPC15array5Array4pushGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(parts, raw$10);
                                              }
                                              break _L$19;
                                            }
                                            _M0MPC15array5Array4pushGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(parts, raw$9);
                                          }
                                          break _L$17;
                                        }
                                        _M0MPC15array5Array4pushGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(parts, raw$8);
                                      }
                                      break _L$15;
                                    }
                                    _M0MPC15array5Array4pushGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(parts, raw$7);
                                  }
                                  break _L$13;
                                }
                                _M0MPC15array5Array4pushGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(parts, raw$6);
                              }
                              break _L$11;
                            }
                            _M0MPC15array5Array4pushGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(parts, raw$5);
                          }
                          break _L$9;
                        }
                        _M0MPC15array5Array4pushGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(parts, raw$4);
                      }
                      break _L$7;
                    }
                    _M0MPC15array5Array4pushGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(parts, raw$3);
                  }
                  break _L$5;
                }
                _M0MPC15array5Array4pushGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(parts, raw$2);
              }
              break _L$3;
            }
            _M0MPC15array5Array4pushGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(parts, raw);
          }
          break _L;
        }
        _M0MPC15array5Array4pushGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(parts, text);
      }
      _tmp = _ + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  const body = _M0FP311vicTop_2dcw10vsql_2dmbt4core8join__by(parts, "\n");
  return doc.ends_with_newline && !_M0MPC16string6String11has__suffix(body, new _M0TPC16string10StringView("\n", 0, 1)) ? `${body}\n` : body;
}
function _M0MP311vicTop_2dcw10vsql_2dmbt4core13PartitionSpec13PartitionSpec(column, value) {
  return new _M0TP311vicTop_2dcw10vsql_2dmbt4core13PartitionSpec(column, value);
}
function _M0MP311vicTop_2dcw10vsql_2dmbt4core8TableDep8TableDep(kind, table, line) {
  return new _M0TP311vicTop_2dcw10vsql_2dmbt4core8TableDep(kind, table, line);
}
function _M0MP311vicTop_2dcw10vsql_2dmbt4core9CheckPlan10with__mode(rule, target, op, expected, spec, line, mode, opts) {
  return new _M0TP311vicTop_2dcw10vsql_2dmbt4core9CheckPlan(rule, target, op, expected, spec, line, mode, opts);
}
function _M0MP311vicTop_2dcw10vsql_2dmbt4core4Stmt4Stmt(text, line, deps, partitions, full_table_scan) {
  return new _M0TP311vicTop_2dcw10vsql_2dmbt4core4Stmt(text, line, deps, partitions, full_table_scan);
}
function _M0MP311vicTop_2dcw10vsql_2dmbt4core11SegmentPlan11SegmentPlan(key, transforms, sinks, dialect) {
  return new _M0TP311vicTop_2dcw10vsql_2dmbt4core11SegmentPlan(key, transforms, sinks, dialect);
}
function _M0MP311vicTop_2dcw10vsql_2dmbt4core4Plan4Plan(version, template, vars, loops, checks, statements, saves, segments) {
  return new _M0TP311vicTop_2dcw10vsql_2dmbt4core4Plan(version, template, vars, loops, checks, statements, saves, segments);
}
function _M0MP311vicTop_2dcw10vsql_2dmbt4core7DepKind4read() {
  return 0;
}
function _M0MP311vicTop_2dcw10vsql_2dmbt4core7DepKind4join() {
  return 1;
}
function _M0MP311vicTop_2dcw10vsql_2dmbt4core7DepKind6insert() {
  return 2;
}
function _M0MP311vicTop_2dcw10vsql_2dmbt4core7DepKind6create() {
  return 3;
}
function _M0MP311vicTop_2dcw10vsql_2dmbt4core7DepKind6update() {
  return 4;
}
function _M0MP311vicTop_2dcw10vsql_2dmbt4core7DepKind6delete() {
  return 5;
}
function _M0MP311vicTop_2dcw10vsql_2dmbt4core7DepKind5merge() {
  return 6;
}
function _M0FP311vicTop_2dcw10vsql_2dmbt4core20parse__dialect__spec(name, line) {
  const n = _M0MPC16string10StringView9to__owned(_M0MPC16string10StringView9to__lower(_M0MPC16string6String4trim(name, undefined)));
  const normalized = n === "sparksql" ? "spark" : n === "postgres" || n === "postgresql" ? "pg" : n;
  if (normalized === "spark" || (normalized === "pg" || (normalized === "sqlite" || (normalized === "mysql" || normalized === "oracle")))) {
    return new _M0DTPB6ResultGsRP311vicTop_2dcw10vsql_2dmbt4core9VsqlErrorE2Ok(normalized);
  }
  return new _M0DTPB6ResultGsRP311vicTop_2dcw10vsql_2dmbt4core9VsqlErrorE3Err(_M0MP311vicTop_2dcw10vsql_2dmbt4core9VsqlError9VsqlError("E_DIALECT_UNKNOWN", line, `--@dialect must be spark|pg|sqlite|mysql|oracle: ${name}`));
}
function _M0MP311vicTop_2dcw10vsql_2dmbt7analyze7SqlLine7SqlLine(line, text) {
  return new _M0TP311vicTop_2dcw10vsql_2dmbt7analyze7SqlLine(line, text);
}
function _M0FP311vicTop_2dcw10vsql_2dmbt7analyze12count__lines(text) {
  if (_M0MPC16string6String9is__empty(text)) {
    return 0;
  } else {
    const parts = _M0MPC16string6String5split(text, new _M0TPC16string10StringView("\n", 0, 1));
    const n = new _M0TPB8MutLocalGiE(0);
    const _it = parts;
    while (true) {
      const _bind = _M0MPB4Iter4nextGUsRPC14json4JsonEE(_it);
      if (_bind === undefined) {
        break;
      } else {
        n.val = n.val + 1 | 0;
        continue;
      }
    }
    return _M0MPC16string6String11has__suffix(text, new _M0TPC16string10StringView("\n", 0, 1)) ? n.val - 1 | 0 : n.val;
  }
}
function _M0FP311vicTop_2dcw10vsql_2dmbt7analyze17split__sql__lines(text) {
  const out = new _M0TPB5ArrayGRP311vicTop_2dcw10vsql_2dmbt7analyze7SqlLineE([], 0);
  if (_M0MPC16string6String9is__empty(text)) {
    return out;
  }
  const total = _M0FP311vicTop_2dcw10vsql_2dmbt7analyze12count__lines(text);
  const parts = _M0MPC16string6String5split(text, new _M0TPC16string10StringView("\n", 0, 1));
  const i = new _M0TPB8MutLocalGiE(0);
  const _it = parts;
  while (true) {
    let v;
    _L: {
      const _bind = _M0MPB4Iter4nextGUsRPC14json4JsonEE(_it);
      if (_bind === undefined) {
        break;
      } else {
        const _Some = _bind;
        const _v = _Some;
        v = _v;
        break _L;
      }
    }
    if (i.val >= total) {
      break;
    }
    _M0MPC15array5Array4pushGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(out, _M0MP311vicTop_2dcw10vsql_2dmbt7analyze7SqlLine7SqlLine(i.val + 1 | 0, _M0MPC16string10StringView9to__owned(v)));
    i.val = i.val + 1 | 0;
    continue;
  }
  return out;
}
function _M0MP311vicTop_2dcw10vsql_2dmbt7analyze9StmtBlock9StmtBlock(start_line, end_line, text) {
  return new _M0TP311vicTop_2dcw10vsql_2dmbt7analyze9StmtBlock(start_line, end_line, text);
}
function _M0FP311vicTop_2dcw10vsql_2dmbt7analyze19is__directive__line(t) {
  const body = new _M0TPB8MutLocalGsE(t);
  if (_M0MPC16string6String11has__suffix(body.val, new _M0TPC16string10StringView("--}", 0, 3))) {
    const head = _M0MPC16string10StringView9to__owned(_M0MPC16string10StringView4trim(_M0MPC16string6String21clamped__view_2einner(body.val, 0, body.val.length - 3 | 0), undefined));
    if (_M0MPC16string6String9is__empty(head)) {
      return true;
    }
    body.val = head;
  }
  if (_M0MPC16string6String11has__prefix(body.val, new _M0TPC16string10StringView("--@var", 0, 6))) {
    return true;
  }
  if (_M0MPC16string6String11has__prefix(body.val, new _M0TPC16string10StringView("--@", 0, 3))) {
    let open;
    _L: {
      const _bind = _M0MPC16string6String4find(body.val, new _M0TPC16string10StringView("{", 0, 1));
      if (_bind === undefined) {
        return true;
      } else {
        const _Some = _bind;
        const _open = _Some;
        open = _open;
        break _L;
      }
    }
    return _M0MPC16string10StringView9is__empty(_M0MPC16string10StringView4trim(_M0MPC16string6String21clamped__view_2einner(body.val, open + 1 | 0, undefined), undefined));
  }
  return false;
}
function _M0FP311vicTop_2dcw10vsql_2dmbt7analyze13is__sql__free(text) {
  const st = new _M0TPB8MutLocalGRP311vicTop_2dcw10vsql_2dmbt4core12SqlScanStateE(_M0MP311vicTop_2dcw10vsql_2dmbt4core12SqlScanState7initial());
  const _it = _M0MPC16string6String5split(text, new _M0TPC16string10StringView("\n", 0, 1));
  while (true) {
    let line;
    _L: {
      const _bind = _M0MPB4Iter4nextGUsRPC14json4JsonEE(_it);
      if (_bind === undefined) {
        break;
      } else {
        const _Some = _bind;
        const _line = _Some;
        line = _line;
        break _L;
      }
    }
    const t = _M0MPC16string10StringView9to__owned(_M0MPC16string10StringView4trim(line, undefined));
    if (_M0MPC16string6String9is__empty(t)) {
      continue;
    }
    if (_M0MPC16string6String11has__prefix(t, new _M0TPC16string10StringView("--@", 0, 3)) || (_M0MPC16string6String11has__suffix(t, new _M0TPC16string10StringView("--}", 0, 3)) || _M0MPC16string6String11has__prefix(t, new _M0TPC16string10StringView("--@endloop", 0, 10)))) {
      if (!_M0FP311vicTop_2dcw10vsql_2dmbt7analyze19is__directive__line(t)) {
        return false;
      }
      continue;
    }
    let code;
    let next;
    _L$2: {
      const _bind = _M0FP311vicTop_2dcw10vsql_2dmbt4core15scan__sql__line(_M0MPC16string10StringView9to__owned(line), st.val);
      const _code = _bind._0;
      const _next = _bind._1;
      code = _code;
      next = _next;
      break _L$2;
    }
    st.val = next;
    if (!_M0MPC16string10StringView9is__empty(_M0MPC16string6String4trim(code, undefined))) {
      return false;
    }
    continue;
  }
  return true;
}
function _M0FP311vicTop_2dcw10vsql_2dmbt7analyze11join__lines(lines) {
  const sb = _M0MPB13StringBuilder21StringBuilder_2einner(8);
  const first = new _M0TPB8MutLocalGbE(true);
  const _bind = lines.len;
  const _bind$2 = lines.buf;
  let _tmp = 0;
  while (true) {
    const _ = _tmp;
    if (_ < _bind) {
      const l = _bind$2[_];
      if (!first.val) {
        _M0MPB13StringBuilder17write__stringview(sb, new _M0TPC16string10StringView("\n", 0, 1));
      }
      _M0MPB13StringBuilder17write__stringview(sb, new _M0TPC16string10StringView(l, 0, l.length));
      first.val = false;
      _tmp = _ + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  return _M0MPB13StringBuilder10to__string(sb);
}
function _M0FP311vicTop_2dcw10vsql_2dmbt7analyze14region__closes(t) {
  return _M0MPC16string6String11has__suffix(t, new _M0TPC16string10StringView("--}", 0, 3)) || _M0MPC16string6String11has__prefix(t, new _M0TPC16string10StringView("--@endloop", 0, 10));
}
function _M0FP311vicTop_2dcw10vsql_2dmbt7analyze13region__opens(t) {
  if (_M0MPC16string6String11has__prefix(t, new _M0TPC16string10StringView("--@block", 0, 8))) {
    return _M0MPC16string6String8contains(t, new _M0TPC16string10StringView("{", 0, 1));
  }
  if (_M0MPC16string6String11has__prefix(t, new _M0TPC16string10StringView("--@var", 0, 6))) {
    const rest = _M0MPC16string10StringView11trim__start(_M0MPC16string6String21clamped__view_2einner(t, 6, undefined), undefined);
    return _M0MPC16string10StringView11has__prefix(rest, new _M0TPC16string10StringView("{", 0, 1));
  }
  return _M0MPC16string6String11has__prefix(t, new _M0TPC16string10StringView("--@loop", 0, 7));
}
function _M0FP311vicTop_2dcw10vsql_2dmbt7analyze19split__stmt__blocks(lines) {
  const out = new _M0TPB5ArrayGRP311vicTop_2dcw10vsql_2dmbt7analyze9StmtBlockE([], 0);
  const buf = new _M0TPB8MutLocalGRPB5ArrayGsEE(new _M0TPB5ArrayGsE([], 0));
  const start = new _M0TPB8MutLocalGiE(-1);
  const st = new _M0TPB8MutLocalGRP311vicTop_2dcw10vsql_2dmbt4core12SqlScanStateE(_M0MP311vicTop_2dcw10vsql_2dmbt4core12SqlScanState7initial());
  const in_region = new _M0TPB8MutLocalGbE(false);
  const _bind = lines.len;
  const _bind$2 = lines.buf;
  let _tmp = 0;
  while (true) {
    const _ = _tmp;
    if (_ < _bind) {
      const l = _bind$2[_];
      const t = _M0MPC16string10StringView9to__owned(_M0MPC16string6String4trim(l.text, undefined));
      const is_blank = _M0MPC16string6String9is__empty(t);
      const opens_region = _M0FP311vicTop_2dcw10vsql_2dmbt7analyze13region__opens(t);
      const closes_region = _M0FP311vicTop_2dcw10vsql_2dmbt7analyze14region__closes(t);
      if (opens_region && !in_region.val) {
        in_region.val = true;
      }
      if (start.val < 0 && !is_blank) {
        start.val = l.line;
      }
      _M0MPC15array5Array4pushGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(buf.val, l.text);
      let code;
      let next;
      _L: {
        const _bind$3 = _M0FP311vicTop_2dcw10vsql_2dmbt4core15scan__sql__line(l.text, st.val);
        const _code = _bind$3._0;
        const _next = _bind$3._1;
        code = _code;
        next = _next;
        break _L;
      }
      st.val = next;
      const boundary = new _M0TPB8MutLocalGbE(false);
      if (in_region.val && closes_region) {
        in_region.val = false;
        boundary.val = true;
      } else {
        if (!in_region.val) {
          boundary.val = _M0MP311vicTop_2dcw10vsql_2dmbt4core12SqlScanState14at__top__level(st.val) && (_M0MPC16string10StringView11has__suffix(_M0MPC16string6String4trim(code, undefined), new _M0TPC16string10StringView(";", 0, 1)) || is_blank && (start.val > 0 && _M0MPC15array5Array6lengthGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(buf.val) > 1));
        }
      }
      if (boundary.val) {
        const text = _M0FP311vicTop_2dcw10vsql_2dmbt7analyze11join__lines(buf.val);
        if (!_M0MPC16string10StringView9is__empty(_M0MPC16string6String4trim(text, undefined)) && !_M0FP311vicTop_2dcw10vsql_2dmbt7analyze13is__sql__free(text)) {
          _M0MPC15array5Array4pushGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(out, _M0MP311vicTop_2dcw10vsql_2dmbt7analyze9StmtBlock9StmtBlock(start.val, l.line, text));
        }
        buf.val = new _M0TPB5ArrayGsE([], 0);
        start.val = -1;
        st.val = _M0MP311vicTop_2dcw10vsql_2dmbt4core12SqlScanState7initial();
      }
      _tmp = _ + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  const tail = _M0FP311vicTop_2dcw10vsql_2dmbt7analyze11join__lines(buf.val);
  if (!_M0MPC16string10StringView9is__empty(_M0MPC16string6String4trim(tail, undefined)) && !_M0FP311vicTop_2dcw10vsql_2dmbt7analyze13is__sql__free(tail)) {
    _M0MPC15array5Array4pushGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(out, _M0MP311vicTop_2dcw10vsql_2dmbt7analyze9StmtBlock9StmtBlock(start.val, _M0MPC15array5Array2atGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(lines, _M0MPC15array5Array6lengthGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(lines) - 1 | 0).line, tail));
  }
  return out;
}
function _M0MP311vicTop_2dcw10vsql_2dmbt7analyze7DepEdge7DepEdge(stmt, table, kind, line) {
  return new _M0TP311vicTop_2dcw10vsql_2dmbt7analyze7DepEdge(stmt, table, kind, line);
}
function _M0FP311vicTop_2dcw10vsql_2dmbt7analyze9add__edge(list, stmt, table, kind, line) {
  const _bind = list.len;
  const _bind$2 = list.buf;
  let _tmp = 0;
  while (true) {
    const _ = _tmp;
    if (_ < _bind) {
      const e = _bind$2[_];
      if (e.stmt === stmt && (e.table === table && _M0IP311vicTop_2dcw10vsql_2dmbt4core7DepKindPB2Eq5equal(e.kind, kind))) {
        return list;
      }
      _tmp = _ + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  const out = list;
  _M0MPC15array5Array4pushGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(out, _M0MP311vicTop_2dcw10vsql_2dmbt7analyze7DepEdge7DepEdge(stmt, table, kind, line));
  return out;
}
function _M0FP311vicTop_2dcw10vsql_2dmbt7analyze16add__unique__str(list, item) {
  if (item === "") {
    return list;
  }
  const _bind = list.len;
  const _bind$2 = list.buf;
  let _tmp = 0;
  while (true) {
    const _ = _tmp;
    if (_ < _bind) {
      const s = _bind$2[_];
      if (s === item) {
        return list;
      }
      _tmp = _ + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  const out = list;
  _M0MPC15array5Array4pushGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(out, item);
  return out;
}
function _M0FP311vicTop_2dcw10vsql_2dmbt7analyze18closing__paren__at(s, open_idx) {
  const n = _M0MPC16string10StringView6length(s);
  const depth = new _M0TPB8MutLocalGiE(0);
  const in_quote = new _M0TPB8MutLocalGbE(false);
  const in_dquote = new _M0TPB8MutLocalGbE(false);
  const in_bquote = new _M0TPB8MutLocalGbE(false);
  const in_block = new _M0TPB8MutLocalGbE(false);
  const i = new _M0TPB8MutLocalGiE(open_idx);
  while (true) {
    if (i.val < n) {
      const c = _M0MPC16string10StringView2at(s, i.val);
      if (in_block.val) {
        if (c === 42 && ((i.val + 1 | 0) < n && _M0MPC16string10StringView2at(s, i.val + 1 | 0) === 47)) {
          in_block.val = false;
          i.val = i.val + 2 | 0;
          continue;
        }
        i.val = i.val + 1 | 0;
        continue;
      }
      if (in_quote.val) {
        if (c === 39) {
          if ((i.val + 1 | 0) < n && _M0MPC16string10StringView2at(s, i.val + 1 | 0) === 39) {
            i.val = i.val + 2 | 0;
            continue;
          }
          in_quote.val = false;
        }
        i.val = i.val + 1 | 0;
        continue;
      }
      if (in_dquote.val) {
        if (c === 34) {
          if ((i.val + 1 | 0) < n && _M0MPC16string10StringView2at(s, i.val + 1 | 0) === 34) {
            i.val = i.val + 2 | 0;
            continue;
          }
          in_dquote.val = false;
        }
        i.val = i.val + 1 | 0;
        continue;
      }
      if (in_bquote.val) {
        if (c === 96) {
          if ((i.val + 1 | 0) < n && _M0MPC16string10StringView2at(s, i.val + 1 | 0) === 96) {
            i.val = i.val + 2 | 0;
            continue;
          }
          in_bquote.val = false;
        }
        i.val = i.val + 1 | 0;
        continue;
      }
      if (c === 39) {
        in_quote.val = true;
      } else {
        if (c === 34) {
          in_dquote.val = true;
        } else {
          if (c === 96) {
            in_bquote.val = true;
          } else {
            if (c === 47 && ((i.val + 1 | 0) < n && _M0MPC16string10StringView2at(s, i.val + 1 | 0) === 42)) {
              in_block.val = true;
              i.val = i.val + 2 | 0;
              continue;
            } else {
              if (c === 45 && ((i.val + 1 | 0) < n && _M0MPC16string10StringView2at(s, i.val + 1 | 0) === 45)) {
                while (true) {
                  if (i.val < n && _M0MPC16string10StringView2at(s, i.val) !== 10) {
                    i.val = i.val + 1 | 0;
                    continue;
                  } else {
                    break;
                  }
                }
                continue;
              } else {
                if (c === 36) {
                  let end;
                  _L: {
                    _L$2: {
                      const _bind = _M0FP311vicTop_2dcw10vsql_2dmbt4core18dollar__quote__end(s, i.val);
                      if (_bind === undefined) {
                      } else {
                        const _Some = _bind;
                        const _end = _Some;
                        end = _end;
                        break _L$2;
                      }
                      break _L;
                    }
                    i.val = end;
                    continue;
                  }
                } else {
                  if (c === 40) {
                    depth.val = depth.val + 1 | 0;
                  } else {
                    if (c === 41) {
                      depth.val = depth.val - 1 | 0;
                      if (depth.val === 0) {
                        return i.val;
                      }
                    }
                  }
                }
              }
            }
          }
        }
      }
      i.val = i.val + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  return undefined;
}
function _M0FP311vicTop_2dcw10vsql_2dmbt7analyze15is__ident__char(c) {
  return c >= 65 && c <= 90 || (c >= 97 && c <= 122 || (c >= 48 && c <= 57 || c === 95));
}
function _M0FP311vicTop_2dcw10vsql_2dmbt7analyze21has__prefix__ci__word(s, word) {
  const m = word.length;
  if (_M0MPC16string10StringView6length(s) < m) {
    return false;
  }
  if (_M0IP016_24default__implPB2Eq10not__equalGsE(_M0MPC16string6String9to__lower(_M0MPC16string10StringView9to__owned(_M0MPC16string10StringView21clamped__view_2einner(s, 0, m))), _M0MPC16string6String9to__lower(word))) {
    return false;
  }
  if (m === _M0MPC16string10StringView6length(s)) {
    return true;
  }
  const c = _M0MPC16string10StringView2at(s, m);
  return !(_M0FP311vicTop_2dcw10vsql_2dmbt7analyze15is__ident__char(c) || c === 46);
}
function _M0FP311vicTop_2dcw10vsql_2dmbt7analyze8skip__ws(s) {
  const i = new _M0TPB8MutLocalGiE(0);
  const n = _M0MPC16string10StringView6length(s);
  while (true) {
    if (i.val < n) {
      const c = _M0MPC16string10StringView2at(s, i.val);
      if (c === 32 || (c === 9 || (c === 10 || c === 13))) {
        i.val = i.val + 1 | 0;
      } else {
        break;
      }
      continue;
    } else {
      break;
    }
  }
  return _M0MPC16string10StringView21clamped__view_2einner(s, i.val, undefined);
}
function _M0FP311vicTop_2dcw10vsql_2dmbt7analyze18skip__ws__comments(tl, start) {
  const n = tl.length;
  const i = new _M0TPB8MutLocalGiE(start);
  while (true) {
    if (i.val < n) {
      const _tmp = i.val;
      const c = _tmp >>> 0 < tl.length ? tl.charCodeAt(_tmp) : $oob();
      if (c === 32 || (c === 9 || (c === 10 || c === 13))) {
        i.val = i.val + 1 | 0;
      } else {
        let _tmp$2;
        if (c === 45) {
          let _tmp$3;
          if ((i.val + 1 | 0) < n) {
            const _tmp$4 = i.val + 1 | 0;
            _tmp$3 = (_tmp$4 >>> 0 < tl.length ? tl.charCodeAt(_tmp$4) : $oob()) === 45;
          } else {
            _tmp$3 = false;
          }
          _tmp$2 = _tmp$3;
        } else {
          _tmp$2 = false;
        }
        if (_tmp$2) {
          while (true) {
            let _tmp$3;
            if (i.val < n) {
              const _tmp$4 = i.val;
              _tmp$3 = (_tmp$4 >>> 0 < tl.length ? tl.charCodeAt(_tmp$4) : $oob()) !== 10;
            } else {
              _tmp$3 = false;
            }
            if (_tmp$3) {
              i.val = i.val + 1 | 0;
              continue;
            } else {
              break;
            }
          }
        } else {
          let _tmp$3;
          if (c === 47) {
            let _tmp$4;
            if ((i.val + 1 | 0) < n) {
              const _tmp$5 = i.val + 1 | 0;
              _tmp$4 = (_tmp$5 >>> 0 < tl.length ? tl.charCodeAt(_tmp$5) : $oob()) === 42;
            } else {
              _tmp$4 = false;
            }
            _tmp$3 = _tmp$4;
          } else {
            _tmp$3 = false;
          }
          if (_tmp$3) {
            i.val = i.val + 2 | 0;
            while (true) {
              if (i.val < n) {
                let _tmp$4;
                const _tmp$5 = i.val;
                if ((_tmp$5 >>> 0 < tl.length ? tl.charCodeAt(_tmp$5) : $oob()) === 42) {
                  let _tmp$6;
                  if ((i.val + 1 | 0) < n) {
                    const _tmp$7 = i.val + 1 | 0;
                    _tmp$6 = (_tmp$7 >>> 0 < tl.length ? tl.charCodeAt(_tmp$7) : $oob()) === 47;
                  } else {
                    _tmp$6 = false;
                  }
                  _tmp$4 = _tmp$6;
                } else {
                  _tmp$4 = false;
                }
                if (_tmp$4) {
                  i.val = i.val + 2 | 0;
                  break;
                }
                i.val = i.val + 1 | 0;
                continue;
              } else {
                break;
              }
            }
          } else {
            break;
          }
        }
      }
      continue;
    } else {
      break;
    }
  }
  return i.val;
}
function _M0FP311vicTop_2dcw10vsql_2dmbt7analyze20strip__ident__quotes(s) {
  const out = _M0MPB13StringBuilder21StringBuilder_2einner(8);
  const n = s.length;
  const quote = new _M0TPB8MutLocalGkE(0);
  const start = new _M0TPB8MutLocalGiE(0);
  const i = new _M0TPB8MutLocalGiE(0);
  while (true) {
    if (i.val < n) {
      const _tmp = i.val;
      const c = _tmp >>> 0 < s.length ? s.charCodeAt(_tmp) : $oob();
      if (quote.val === 0) {
        if (c === 96 || c === 34) {
          if (i.val > start.val) {
            _M0MPB13StringBuilder17write__stringview(out, _M0MPC16string6String21clamped__view_2einner(s, start.val, i.val));
          }
          quote.val = c;
          i.val = i.val + 1 | 0;
          start.val = i.val;
        } else {
          i.val = i.val + 1 | 0;
        }
      } else {
        if (c === quote.val) {
          let _tmp$2;
          if ((i.val + 1 | 0) < n) {
            const _tmp$3 = i.val + 1 | 0;
            _tmp$2 = (_tmp$3 >>> 0 < s.length ? s.charCodeAt(_tmp$3) : $oob()) === quote.val;
          } else {
            _tmp$2 = false;
          }
          if (_tmp$2) {
            if (i.val > start.val) {
              _M0MPB13StringBuilder17write__stringview(out, _M0MPC16string6String21clamped__view_2einner(s, start.val, i.val));
            }
            _M0MPB13StringBuilder17write__stringview(out, _M0MPC16string6String21clamped__view_2einner(s, i.val, i.val + 1 | 0));
            i.val = i.val + 2 | 0;
            start.val = i.val;
          } else {
            if (i.val > start.val) {
              _M0MPB13StringBuilder17write__stringview(out, _M0MPC16string6String21clamped__view_2einner(s, start.val, i.val));
            }
            quote.val = 0;
            i.val = i.val + 1 | 0;
            start.val = i.val;
          }
        } else {
          i.val = i.val + 1 | 0;
        }
      }
      continue;
    } else {
      break;
    }
  }
  if (n > start.val) {
    _M0MPB13StringBuilder17write__stringview(out, _M0MPC16string6String21clamped__view_2einner(s, start.val, undefined));
  }
  return _M0MPB13StringBuilder10to__string(out);
}
function _M0FP311vicTop_2dcw10vsql_2dmbt7analyze9cte__scan(tl) {
  const out = new _M0TPB5ArrayGsE([], 0);
  const total = tl.length;
  const start = _M0FP311vicTop_2dcw10vsql_2dmbt7analyze18skip__ws__comments(tl, 0);
  const cur = new _M0TPB8MutLocalGRPC16string10StringViewE(_M0MPC16string6String21clamped__view_2einner(tl, start, undefined));
  if (!_M0FP311vicTop_2dcw10vsql_2dmbt7analyze21has__prefix__ci__word(cur.val, "with")) {
    return { _0: out, _1: 0 };
  }
  cur.val = _M0FP311vicTop_2dcw10vsql_2dmbt7analyze8skip__ws(_M0MPC16string10StringView21clamped__view_2einner(cur.val, 4, undefined));
  const round = new _M0TPB8MutLocalGiE(0);
  while (true) {
    if (round.val < 4096) {
      round.val = round.val + 1 | 0;
      if (_M0FP311vicTop_2dcw10vsql_2dmbt7analyze21has__prefix__ci__word(cur.val, "recursive")) {
        cur.val = _M0FP311vicTop_2dcw10vsql_2dmbt7analyze8skip__ws(_M0MPC16string10StringView21clamped__view_2einner(cur.val, 9, undefined));
      }
      const n0 = _M0MPC16string10StringView6length(cur.val);
      const i = new _M0TPB8MutLocalGiE(0);
      if (i.val < n0 && (_M0MPC16string10StringView2at(cur.val, i.val) === 34 || _M0MPC16string10StringView2at(cur.val, i.val) === 96)) {
        const q = _M0MPC16string10StringView2at(cur.val, i.val);
        const j = new _M0TPB8MutLocalGiE(i.val + 1 | 0);
        const closed = new _M0TPB8MutLocalGiE(-1);
        while (true) {
          if (j.val < n0) {
            if (_M0MPC16string10StringView2at(cur.val, j.val) === q) {
              if (q === 34 && ((j.val + 1 | 0) < n0 && _M0MPC16string10StringView2at(cur.val, j.val + 1 | 0) === 34)) {
                j.val = j.val + 2 | 0;
                continue;
              }
              closed.val = j.val;
              j.val = j.val + 1 | 0;
              break;
            }
            j.val = j.val + 1 | 0;
            continue;
          } else {
            break;
          }
        }
        if (closed.val < 0) {
          return { _0: out, _1: total - _M0MPC16string10StringView6length(cur.val) | 0 };
        }
        i.val = j.val;
      } else {
        while (true) {
          if (i.val < n0 && _M0FP311vicTop_2dcw10vsql_2dmbt7analyze15is__ident__char(_M0MPC16string10StringView2at(cur.val, i.val))) {
            i.val = i.val + 1 | 0;
            continue;
          } else {
            break;
          }
        }
      }
      if (i.val === 0) {
        return { _0: out, _1: total - _M0MPC16string10StringView6length(cur.val) | 0 };
      }
      const name = _M0FP311vicTop_2dcw10vsql_2dmbt7analyze20strip__ident__quotes(_M0MPC16string10StringView9to__owned(_M0MPC16string10StringView21clamped__view_2einner(cur.val, 0, i.val)));
      cur.val = _M0FP311vicTop_2dcw10vsql_2dmbt7analyze8skip__ws(_M0MPC16string10StringView21clamped__view_2einner(cur.val, i.val, undefined));
      if (!_M0MPC16string10StringView9is__empty(cur.val) && _M0MPC16string10StringView2at(cur.val, 0) === 40) {
        let c;
        _L: {
          const _bind = _M0FP311vicTop_2dcw10vsql_2dmbt7analyze18closing__paren__at(cur.val, 0);
          if (_bind === undefined) {
            return { _0: out, _1: total - _M0MPC16string10StringView6length(cur.val) | 0 };
          } else {
            const _Some = _bind;
            const _c = _Some;
            c = _c;
            break _L;
          }
        }
        cur.val = _M0FP311vicTop_2dcw10vsql_2dmbt7analyze8skip__ws(_M0MPC16string10StringView21clamped__view_2einner(cur.val, c + 1 | 0, undefined));
      }
      if (!_M0FP311vicTop_2dcw10vsql_2dmbt7analyze21has__prefix__ci__word(cur.val, "as")) {
        return { _0: out, _1: total - _M0MPC16string10StringView6length(cur.val) | 0 };
      }
      cur.val = _M0FP311vicTop_2dcw10vsql_2dmbt7analyze8skip__ws(_M0MPC16string10StringView21clamped__view_2einner(cur.val, 3, undefined));
      if (_M0MPC16string10StringView9is__empty(cur.val) || _M0MPC16string10StringView2at(cur.val, 0) !== 40) {
        return { _0: out, _1: total - _M0MPC16string10StringView6length(cur.val) | 0 };
      }
      let body_end;
      const _bind = _M0FP311vicTop_2dcw10vsql_2dmbt7analyze18closing__paren__at(cur.val, 0);
      if (_bind === undefined) {
        return { _0: out, _1: total - _M0MPC16string10StringView6length(cur.val) | 0 };
      } else {
        const _Some = _bind;
        const _c = _Some;
        body_end = _c;
      }
      _M0MPC15array5Array4pushGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(out, name);
      cur.val = _M0FP311vicTop_2dcw10vsql_2dmbt7analyze8skip__ws(_M0MPC16string10StringView21clamped__view_2einner(cur.val, body_end + 1 | 0, undefined));
      if (_M0MPC16string10StringView9is__empty(cur.val) || _M0MPC16string10StringView2at(cur.val, 0) !== 44) {
        return { _0: out, _1: total - _M0MPC16string10StringView6length(cur.val) | 0 };
      }
      cur.val = _M0FP311vicTop_2dcw10vsql_2dmbt7analyze8skip__ws(_M0MPC16string10StringView21clamped__view_2einner(cur.val, 1, undefined));
      continue;
    } else {
      break;
    }
  }
  return { _0: out, _1: total - _M0MPC16string10StringView6length(cur.val) | 0 };
}
function _M0FP311vicTop_2dcw10vsql_2dmbt7analyze13lead__kw__pos(tl, kw) {
  const p = new _M0TPB8MutLocalGiE(_M0FP311vicTop_2dcw10vsql_2dmbt7analyze18skip__ws__comments(tl, 0));
  if (_M0FP311vicTop_2dcw10vsql_2dmbt7analyze21has__prefix__ci__word(_M0MPC16string6String21clamped__view_2einner(tl, p.val, undefined), "with")) {
    let end;
    _L: {
      const _bind = _M0FP311vicTop_2dcw10vsql_2dmbt7analyze9cte__scan(_M0MPC16string10StringView9to__owned(_M0MPC16string6String21clamped__view_2einner(tl, p.val, undefined)));
      const _end = _bind._1;
      end = _end;
      break _L;
    }
    if (end > 0) {
      p.val = _M0FP311vicTop_2dcw10vsql_2dmbt7analyze18skip__ws__comments(tl, p.val + end | 0);
    }
  }
  return _M0FP311vicTop_2dcw10vsql_2dmbt7analyze21has__prefix__ci__word(_M0MPC16string6String21clamped__view_2einner(tl, p.val, undefined), kw) ? p.val : -1;
}
function _M0FP311vicTop_2dcw10vsql_2dmbt7analyze8line__at(tl, pos) {
  const line = new _M0TPB8MutLocalGiE(0);
  const i = new _M0TPB8MutLocalGiE(0);
  while (true) {
    if (i.val < pos && i.val < tl.length) {
      const _tmp = i.val;
      if ((_tmp >>> 0 < tl.length ? tl.charCodeAt(_tmp) : $oob()) === 10) {
        line.val = line.val + 1 | 0;
      }
      i.val = i.val + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  return line.val;
}
function _M0FP311vicTop_2dcw10vsql_2dmbt7analyze19skip__optional__kws(s, kws) {
  const cur = new _M0TPB8MutLocalGRPC16string10StringViewE(_M0FP311vicTop_2dcw10vsql_2dmbt7analyze8skip__ws(s));
  const rounds = new _M0TPB8MutLocalGiE(0);
  while (true) {
    if (rounds.val < 8) {
      rounds.val = rounds.val + 1 | 0;
      const changed = new _M0TPB8MutLocalGbE(false);
      const _bind = kws.len;
      const _bind$2 = kws.buf;
      let _tmp = 0;
      while (true) {
        const _ = _tmp;
        if (_ < _bind) {
          const kw = _bind$2[_];
          if (_M0FP311vicTop_2dcw10vsql_2dmbt7analyze21has__prefix__ci__word(cur.val, kw)) {
            cur.val = _M0FP311vicTop_2dcw10vsql_2dmbt7analyze8skip__ws(_M0MPC16string10StringView21clamped__view_2einner(cur.val, kw.length, undefined));
            changed.val = true;
          }
          _tmp = _ + 1 | 0;
          continue;
        } else {
          break;
        }
      }
      if (!changed.val) {
        return cur.val;
      }
      continue;
    } else {
      break;
    }
  }
  return cur.val;
}
function _M0FP311vicTop_2dcw10vsql_2dmbt7analyze13is__tbl__char(c) {
  return c >= 65 && c <= 90 || (c >= 97 && c <= 122 || (c >= 48 && c <= 57 || (c === 95 || (c === 46 || c === 96))));
}
function _M0FP311vicTop_2dcw10vsql_2dmbt7analyze18table__token__span(s) {
  const t = _M0FP311vicTop_2dcw10vsql_2dmbt7analyze8skip__ws(s);
  const lead = _M0MPC16string10StringView6length(s) - _M0MPC16string10StringView6length(t) | 0;
  if (_M0MPC16string10StringView9is__empty(t) || _M0MPC16string10StringView2at(t, 0) === 40) {
    return { _0: "", _1: 0 };
  }
  const n = _M0MPC16string10StringView6length(t);
  const i = new _M0TPB8MutLocalGiE(0);
  while (true) {
    if (i.val < n) {
      const c = _M0MPC16string10StringView2at(t, i.val);
      if (c === 96) {
        const j = new _M0TPB8MutLocalGiE(i.val + 1 | 0);
        while (true) {
          if (j.val < n && _M0MPC16string10StringView2at(t, j.val) !== 96) {
            j.val = j.val + 1 | 0;
            continue;
          } else {
            break;
          }
        }
        if (j.val >= n) {
          return { _0: _M0FP311vicTop_2dcw10vsql_2dmbt7analyze20strip__ident__quotes(_M0MPC16string10StringView9to__owned(_M0MPC16string10StringView21clamped__view_2einner(t, 0, i.val))), _1: lead + i.val | 0 };
        }
        i.val = j.val + 1 | 0;
      } else {
        if (c === 34) {
          const j = new _M0TPB8MutLocalGiE(i.val + 1 | 0);
          const closed = new _M0TPB8MutLocalGiE(-1);
          while (true) {
            if (j.val < n) {
              if (_M0MPC16string10StringView2at(t, j.val) === 34) {
                if ((j.val + 1 | 0) < n && _M0MPC16string10StringView2at(t, j.val + 1 | 0) === 34) {
                  j.val = j.val + 2 | 0;
                  continue;
                }
                closed.val = j.val;
                j.val = j.val + 1 | 0;
                break;
              }
              j.val = j.val + 1 | 0;
              continue;
            } else {
              break;
            }
          }
          if (closed.val < 0) {
            return { _0: _M0FP311vicTop_2dcw10vsql_2dmbt7analyze20strip__ident__quotes(_M0MPC16string10StringView9to__owned(_M0MPC16string10StringView21clamped__view_2einner(t, 0, i.val))), _1: lead + i.val | 0 };
          }
          i.val = j.val;
        } else {
          if (_M0FP311vicTop_2dcw10vsql_2dmbt7analyze13is__tbl__char(c)) {
            i.val = i.val + 1 | 0;
          } else {
            break;
          }
        }
      }
      continue;
    } else {
      break;
    }
  }
  return { _0: _M0FP311vicTop_2dcw10vsql_2dmbt7analyze20strip__ident__quotes(_M0MPC16string10StringView9to__owned(_M0MPC16string10StringView21clamped__view_2einner(t, 0, i.val))), _1: lead + i.val | 0 };
}
function _M0FP311vicTop_2dcw10vsql_2dmbt7analyze12table__token(s) {
  const _bind = _M0FP311vicTop_2dcw10vsql_2dmbt7analyze18table__token__span(s);
  const _tbl = _bind._0;
  return _tbl;
}
function _M0FP311vicTop_2dcw10vsql_2dmbt7analyze14create__target(text, tl) {
  const pos = _M0FP311vicTop_2dcw10vsql_2dmbt7analyze13lead__kw__pos(tl, "create");
  if (pos < 0) {
    return undefined;
  }
  const rest = _M0FP311vicTop_2dcw10vsql_2dmbt7analyze19skip__optional__kws(_M0MPC16string6String21clamped__view_2einner(text, pos + 6 | 0, undefined), new _M0TPB5ArrayGsE(["TABLE", "OR", "REPLACE", "IF", "NOT", "EXISTS", "EXTERNAL", "TEMPORARY", "TEMP", "TRANSIENT", "GLOBAL", "LOCAL", "UNLOGGED", "MATERIALIZED", "VIEW"], 15));
  const tbl = _M0FP311vicTop_2dcw10vsql_2dmbt7analyze12table__token(rest);
  return _M0MPC16string6String9is__empty(tbl) ? undefined : { _0: tbl, _1: _M0FP311vicTop_2dcw10vsql_2dmbt7analyze8line__at(tl, pos) };
}
function _M0FP311vicTop_2dcw10vsql_2dmbt7analyze10cte__names(tl) {
  const _bind = _M0FP311vicTop_2dcw10vsql_2dmbt7analyze9cte__scan(tl);
  const _names = _bind._0;
  return _names;
}
function _M0FP311vicTop_2dcw10vsql_2dmbt7analyze14delete__target(text, tl) {
  const pos = _M0FP311vicTop_2dcw10vsql_2dmbt7analyze13lead__kw__pos(tl, "delete");
  if (pos < 0) {
    return undefined;
  }
  const rest = _M0FP311vicTop_2dcw10vsql_2dmbt7analyze19skip__optional__kws(_M0MPC16string6String21clamped__view_2einner(text, pos + 6 | 0, undefined), new _M0TPB5ArrayGsE(["FROM"], 1));
  const tbl = _M0FP311vicTop_2dcw10vsql_2dmbt7analyze12table__token(rest);
  return _M0MPC16string6String9is__empty(tbl) ? undefined : { _0: tbl, _1: _M0FP311vicTop_2dcw10vsql_2dmbt7analyze8line__at(tl, pos) };
}
function _M0FP311vicTop_2dcw10vsql_2dmbt7analyze15count__newlines(s, from, to) {
  const n = _M0MPC16string10StringView6length(s);
  const limit = to < n ? to : n;
  const count = new _M0TPB8MutLocalGiE(0);
  const k = new _M0TPB8MutLocalGiE(from);
  while (true) {
    if (k.val < limit) {
      if (_M0MPC16string10StringView2at(s, k.val) === 10) {
        count.val = count.val + 1 | 0;
      }
      k.val = k.val + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  return count.val;
}
function _M0FP311vicTop_2dcw10vsql_2dmbt7analyze20group__starts__query(tl, from) {
  const n = tl.length;
  const i = new _M0TPB8MutLocalGiE(from);
  const scanning = new _M0TPB8MutLocalGbE(true);
  while (true) {
    if (i.val < n && scanning.val) {
      const _tmp = i.val;
      const c = _tmp >>> 0 < tl.length ? tl.charCodeAt(_tmp) : $oob();
      if (c === 32 || (c === 9 || (c === 10 || c === 13))) {
        i.val = i.val + 1 | 0;
      } else {
        let _tmp$2;
        if (c === 45) {
          let _tmp$3;
          if ((i.val + 1 | 0) < n) {
            const _tmp$4 = i.val + 1 | 0;
            _tmp$3 = (_tmp$4 >>> 0 < tl.length ? tl.charCodeAt(_tmp$4) : $oob()) === 45;
          } else {
            _tmp$3 = false;
          }
          _tmp$2 = _tmp$3;
        } else {
          _tmp$2 = false;
        }
        if (_tmp$2) {
          while (true) {
            let _tmp$3;
            if (i.val < n) {
              const _tmp$4 = i.val;
              _tmp$3 = (_tmp$4 >>> 0 < tl.length ? tl.charCodeAt(_tmp$4) : $oob()) !== 10;
            } else {
              _tmp$3 = false;
            }
            if (_tmp$3) {
              i.val = i.val + 1 | 0;
              continue;
            } else {
              break;
            }
          }
        } else {
          let _tmp$3;
          if (c === 47) {
            let _tmp$4;
            if ((i.val + 1 | 0) < n) {
              const _tmp$5 = i.val + 1 | 0;
              _tmp$4 = (_tmp$5 >>> 0 < tl.length ? tl.charCodeAt(_tmp$5) : $oob()) === 42;
            } else {
              _tmp$4 = false;
            }
            _tmp$3 = _tmp$4;
          } else {
            _tmp$3 = false;
          }
          if (_tmp$3) {
            i.val = i.val + 2 | 0;
            const closed = new _M0TPB8MutLocalGbE(false);
            while (true) {
              if ((i.val + 1 | 0) < n) {
                let _tmp$4;
                const _tmp$5 = i.val;
                if ((_tmp$5 >>> 0 < tl.length ? tl.charCodeAt(_tmp$5) : $oob()) === 42) {
                  const _tmp$6 = i.val + 1 | 0;
                  _tmp$4 = (_tmp$6 >>> 0 < tl.length ? tl.charCodeAt(_tmp$6) : $oob()) === 47;
                } else {
                  _tmp$4 = false;
                }
                if (_tmp$4) {
                  i.val = i.val + 2 | 0;
                  closed.val = true;
                  break;
                }
                i.val = i.val + 1 | 0;
                continue;
              } else {
                break;
              }
            }
            if (!closed.val) {
              i.val = n;
            }
          } else {
            scanning.val = false;
          }
        }
      }
      continue;
    } else {
      break;
    }
  }
  return _M0FP311vicTop_2dcw10vsql_2dmbt7analyze21has__prefix__ci__word(_M0MPC16string6String21clamped__view_2einner(tl, i.val, undefined), "select") || (_M0FP311vicTop_2dcw10vsql_2dmbt7analyze21has__prefix__ci__word(_M0MPC16string6String21clamped__view_2einner(tl, i.val, undefined), "with") || _M0FP311vicTop_2dcw10vsql_2dmbt7analyze21has__prefix__ci__word(_M0MPC16string6String21clamped__view_2einner(tl, i.val, undefined), "values"));
}
function _M0FP311vicTop_2dcw10vsql_2dmbt7analyze21in__expression__group(groups) {
  return _M0MPC15array5Array6lengthGbE(groups) === 0 ? false : !_M0MPC15array5Array2atGbE(groups, _M0MPC15array5Array6lengthGbE(groups) - 1 | 0);
}
function _M0FP311vicTop_2dcw10vsql_2dmbt7analyze8word__at(tl, i, word) {
  const m = word.length;
  const k = new _M0TPB8MutLocalGiE(0);
  while (true) {
    if (k.val < m) {
      const _tmp = i + k.val | 0;
      const _tmp$2 = _tmp >>> 0 < tl.length ? tl.charCodeAt(_tmp) : $oob();
      const _tmp$3 = k.val;
      if (_tmp$2 !== (_tmp$3 >>> 0 < word.length ? word.charCodeAt(_tmp$3) : $oob())) {
        return false;
      }
      k.val = k.val + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  return true;
}
function _M0FP311vicTop_2dcw10vsql_2dmbt7analyze20find__all__words__in(tl, word) {
  const out = new _M0TPB5ArrayGUiiEE([], 0);
  const m = word.length;
  const n = tl.length;
  if (m === 0 || n < m) {
    return out;
  }
  const first = 0 >>> 0 < word.length ? word.charCodeAt(0) : $oob();
  const line = new _M0TPB8MutLocalGiE(0);
  const i = new _M0TPB8MutLocalGiE(0);
  const in_quote = new _M0TPB8MutLocalGbE(false);
  const in_dquote = new _M0TPB8MutLocalGbE(false);
  const in_backtick = new _M0TPB8MutLocalGbE(false);
  const in_block = new _M0TPB8MutLocalGbE(false);
  const groups = new _M0TPB5ArrayGbE([], 0);
  while (true) {
    if ((i.val + m | 0) <= n) {
      const _tmp = i.val;
      const c = _tmp >>> 0 < tl.length ? tl.charCodeAt(_tmp) : $oob();
      if (c === 10) {
        line.val = line.val + 1 | 0;
        i.val = i.val + 1 | 0;
        continue;
      }
      if (in_block.val) {
        let _tmp$2;
        if (c === 42) {
          let _tmp$3;
          if ((i.val + 1 | 0) < n) {
            const _tmp$4 = i.val + 1 | 0;
            _tmp$3 = (_tmp$4 >>> 0 < tl.length ? tl.charCodeAt(_tmp$4) : $oob()) === 47;
          } else {
            _tmp$3 = false;
          }
          _tmp$2 = _tmp$3;
        } else {
          _tmp$2 = false;
        }
        if (_tmp$2) {
          in_block.val = false;
          i.val = i.val + 2 | 0;
          continue;
        }
        i.val = i.val + 1 | 0;
        continue;
      }
      if (in_quote.val) {
        if (c === 39) {
          let _tmp$2;
          if ((i.val + 1 | 0) < n) {
            const _tmp$3 = i.val + 1 | 0;
            _tmp$2 = (_tmp$3 >>> 0 < tl.length ? tl.charCodeAt(_tmp$3) : $oob()) === 39;
          } else {
            _tmp$2 = false;
          }
          if (_tmp$2) {
            i.val = i.val + 2 | 0;
            continue;
          }
          in_quote.val = false;
        }
        i.val = i.val + 1 | 0;
        continue;
      }
      if (in_dquote.val) {
        if (c === 34) {
          let _tmp$2;
          if ((i.val + 1 | 0) < n) {
            const _tmp$3 = i.val + 1 | 0;
            _tmp$2 = (_tmp$3 >>> 0 < tl.length ? tl.charCodeAt(_tmp$3) : $oob()) === 34;
          } else {
            _tmp$2 = false;
          }
          if (_tmp$2) {
            i.val = i.val + 2 | 0;
            continue;
          }
          in_dquote.val = false;
        }
        i.val = i.val + 1 | 0;
        continue;
      }
      if (in_backtick.val) {
        if (c === 96) {
          let _tmp$2;
          if ((i.val + 1 | 0) < n) {
            const _tmp$3 = i.val + 1 | 0;
            _tmp$2 = (_tmp$3 >>> 0 < tl.length ? tl.charCodeAt(_tmp$3) : $oob()) === 96;
          } else {
            _tmp$2 = false;
          }
          if (_tmp$2) {
            i.val = i.val + 2 | 0;
            continue;
          }
          in_backtick.val = false;
        }
        i.val = i.val + 1 | 0;
        continue;
      }
      if (c === 39) {
        in_quote.val = true;
        i.val = i.val + 1 | 0;
        continue;
      }
      if (c === 34) {
        in_dquote.val = true;
        i.val = i.val + 1 | 0;
        continue;
      }
      if (c === 96) {
        in_backtick.val = true;
        i.val = i.val + 1 | 0;
        continue;
      }
      let _tmp$2;
      if (c === 47) {
        let _tmp$3;
        if ((i.val + 1 | 0) < n) {
          const _tmp$4 = i.val + 1 | 0;
          _tmp$3 = (_tmp$4 >>> 0 < tl.length ? tl.charCodeAt(_tmp$4) : $oob()) === 42;
        } else {
          _tmp$3 = false;
        }
        _tmp$2 = _tmp$3;
      } else {
        _tmp$2 = false;
      }
      if (_tmp$2) {
        in_block.val = true;
        i.val = i.val + 2 | 0;
        continue;
      }
      let _tmp$3;
      if (c === 45) {
        let _tmp$4;
        if ((i.val + 1 | 0) < n) {
          const _tmp$5 = i.val + 1 | 0;
          _tmp$4 = (_tmp$5 >>> 0 < tl.length ? tl.charCodeAt(_tmp$5) : $oob()) === 45;
        } else {
          _tmp$4 = false;
        }
        _tmp$3 = _tmp$4;
      } else {
        _tmp$3 = false;
      }
      if (_tmp$3) {
        while (true) {
          let _tmp$4;
          if (i.val < n) {
            const _tmp$5 = i.val;
            _tmp$4 = (_tmp$5 >>> 0 < tl.length ? tl.charCodeAt(_tmp$5) : $oob()) !== 10;
          } else {
            _tmp$4 = false;
          }
          if (_tmp$4) {
            i.val = i.val + 1 | 0;
            continue;
          } else {
            break;
          }
        }
        continue;
      }
      if (c === 36) {
        let end;
        _L: {
          _L$2: {
            const _bind = _M0FP311vicTop_2dcw10vsql_2dmbt4core18dollar__quote__end(new _M0TPC16string10StringView(tl, 0, tl.length), i.val);
            if (_bind === undefined) {
            } else {
              const _Some = _bind;
              const _end = _Some;
              end = _end;
              break _L$2;
            }
            break _L;
          }
          line.val = line.val + _M0FP311vicTop_2dcw10vsql_2dmbt7analyze15count__newlines(new _M0TPC16string10StringView(tl, 0, tl.length), i.val, end) | 0;
          i.val = end;
          continue;
        }
      }
      if (c === first && _M0FP311vicTop_2dcw10vsql_2dmbt7analyze8word__at(tl, i.val, word)) {
        let prev_ok;
        if (i.val === 0) {
          prev_ok = true;
        } else {
          const _tmp$4 = i.val - 1 | 0;
          prev_ok = !_M0FP311vicTop_2dcw10vsql_2dmbt7analyze15is__ident__char(_tmp$4 >>> 0 < tl.length ? tl.charCodeAt(_tmp$4) : $oob());
        }
        let next_ok;
        if ((i.val + m | 0) === n) {
          next_ok = true;
        } else {
          const _tmp$4 = i.val + m | 0;
          next_ok = !_M0FP311vicTop_2dcw10vsql_2dmbt7analyze15is__ident__char(_tmp$4 >>> 0 < tl.length ? tl.charCodeAt(_tmp$4) : $oob());
        }
        if (prev_ok && (next_ok && !_M0FP311vicTop_2dcw10vsql_2dmbt7analyze21in__expression__group(groups))) {
          _M0MPC15array5Array4pushGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(out, { _0: i.val, _1: line.val });
          i.val = i.val + m | 0;
          continue;
        }
      }
      if (c === 40) {
        _M0MPC15array5Array4pushGbE(groups, _M0FP311vicTop_2dcw10vsql_2dmbt7analyze20group__starts__query(tl, i.val + 1 | 0));
      } else {
        if (c === 41) {
          if (_M0MPC15array5Array6lengthGbE(groups) > 0) {
            _M0MPC15array5Array3popGbE(groups);
          }
        }
      }
      i.val = i.val + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  return out;
}
function _M0FP311vicTop_2dcw10vsql_2dmbt7analyze14find__word__in(tl, word) {
  const all = _M0FP311vicTop_2dcw10vsql_2dmbt7analyze20find__all__words__in(tl, word);
  return _M0MPC15array5Array6lengthGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(all) === 0 ? undefined : _M0MPC15array5Array2atGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(all, 0);
}
function _M0FP311vicTop_2dcw10vsql_2dmbt7analyze20is__insert__modifier(w) {
  return w === "ignore" || (w === "or" || (w === "replace" || (w === "abort" || (w === "fail" || (w === "rollback" || (w === "low_priority" || (w === "high_priority" || w === "delayed")))))));
}
function _M0FP311vicTop_2dcw10vsql_2dmbt7analyze21leading__ident__lower(s) {
  const n = _M0MPC16string10StringView6length(s);
  const i = new _M0TPB8MutLocalGiE(0);
  while (true) {
    if (i.val < n && _M0FP311vicTop_2dcw10vsql_2dmbt7analyze15is__ident__char(_M0MPC16string10StringView2at(s, i.val))) {
      i.val = i.val + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  return i.val === 0 ? "" : _M0MPC16string6String9to__lower(_M0MPC16string10StringView9to__owned(_M0MPC16string10StringView21clamped__view_2einner(s, 0, i.val)));
}
function _M0FP311vicTop_2dcw10vsql_2dmbt7analyze23skip__insert__modifiers(s) {
  const cur = new _M0TPB8MutLocalGRPC16string10StringViewE(_M0FP311vicTop_2dcw10vsql_2dmbt7analyze8skip__ws(s));
  const rounds = new _M0TPB8MutLocalGiE(0);
  while (true) {
    if (rounds.val < 8) {
      rounds.val = rounds.val + 1 | 0;
      const w = _M0FP311vicTop_2dcw10vsql_2dmbt7analyze21leading__ident__lower(cur.val);
      if (_M0MPC16string6String9is__empty(w) || !_M0FP311vicTop_2dcw10vsql_2dmbt7analyze20is__insert__modifier(w)) {
        return cur.val;
      }
      const rest = _M0FP311vicTop_2dcw10vsql_2dmbt7analyze8skip__ws(_M0MPC16string10StringView21clamped__view_2einner(cur.val, w.length, undefined));
      const next = _M0FP311vicTop_2dcw10vsql_2dmbt7analyze21leading__ident__lower(rest);
      const followed_by_clause = next === "into" || (next === "overwrite" || (next === "table" || _M0FP311vicTop_2dcw10vsql_2dmbt7analyze20is__insert__modifier(next)));
      if (!followed_by_clause) {
        return cur.val;
      }
      cur.val = rest;
      continue;
    } else {
      break;
    }
  }
  return cur.val;
}
function _M0FP311vicTop_2dcw10vsql_2dmbt7analyze14insert__target(text, tl) {
  const pos = _M0FP311vicTop_2dcw10vsql_2dmbt7analyze13lead__kw__pos(tl, "insert");
  if (pos < 0) {
    return undefined;
  }
  const rest = _M0FP311vicTop_2dcw10vsql_2dmbt7analyze19skip__optional__kws(_M0FP311vicTop_2dcw10vsql_2dmbt7analyze23skip__insert__modifiers(_M0MPC16string6String21clamped__view_2einner(text, pos + 6 | 0, undefined)), new _M0TPB5ArrayGsE(["OVERWRITE", "INTO", "TABLE"], 3));
  const tbl = _M0FP311vicTop_2dcw10vsql_2dmbt7analyze12table__token(rest);
  return _M0MPC16string6String9is__empty(tbl) ? undefined : { _0: tbl, _1: _M0FP311vicTop_2dcw10vsql_2dmbt7analyze8line__at(tl, pos) };
}
function _M0FP311vicTop_2dcw10vsql_2dmbt7analyze13is__cte__name(tbl, ctes) {
  const lt = _M0MPC16string6String9to__lower(tbl);
  const _bind = ctes.len;
  const _bind$2 = ctes.buf;
  let _tmp = 0;
  while (true) {
    const _ = _tmp;
    if (_ < _bind) {
      const c = _bind$2[_];
      if (_M0MPC16string6String9to__lower(c) === lt) {
        return true;
      }
      _tmp = _ + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  return false;
}
function _M0FP311vicTop_2dcw10vsql_2dmbt7analyze13merge__source(text, tl) {
  if (_M0FP311vicTop_2dcw10vsql_2dmbt7analyze13lead__kw__pos(tl, "merge") < 0) {
    return undefined;
  }
  let pos;
  let line_in_blk;
  _L: {
    const _bind = _M0FP311vicTop_2dcw10vsql_2dmbt7analyze14find__word__in(tl, "using");
    if (_bind === undefined) {
      return undefined;
    } else {
      const _Some = _bind;
      const _x = _Some;
      const _pos = _x._0;
      const _line_in_blk = _x._1;
      pos = _pos;
      line_in_blk = _line_in_blk;
      break _L;
    }
  }
  const tbl = _M0FP311vicTop_2dcw10vsql_2dmbt7analyze12table__token(_M0MPC16string6String21clamped__view_2einner(text, pos + 5 | 0, undefined));
  return _M0MPC16string6String9is__empty(tbl) ? undefined : { _0: tbl, _1: line_in_blk };
}
function _M0FP311vicTop_2dcw10vsql_2dmbt7analyze13merge__target(text, tl) {
  const pos = _M0FP311vicTop_2dcw10vsql_2dmbt7analyze13lead__kw__pos(tl, "merge");
  if (pos < 0) {
    return undefined;
  }
  const rest = _M0FP311vicTop_2dcw10vsql_2dmbt7analyze19skip__optional__kws(_M0MPC16string6String21clamped__view_2einner(text, pos + 5 | 0, undefined), new _M0TPB5ArrayGsE(["INTO"], 1));
  const tbl = _M0FP311vicTop_2dcw10vsql_2dmbt7analyze12table__token(rest);
  return _M0MPC16string6String9is__empty(tbl) ? undefined : { _0: tbl, _1: _M0FP311vicTop_2dcw10vsql_2dmbt7analyze8line__at(tl, pos) };
}
function _M0FP311vicTop_2dcw10vsql_2dmbt7analyze19next__non__ws__char(text, pos) {
  const n = text.length;
  const i = new _M0TPB8MutLocalGiE(pos);
  while (true) {
    if (i.val < n) {
      const _tmp = i.val;
      const c = _tmp >>> 0 < text.length ? text.charCodeAt(_tmp) : $oob();
      if (c === 32 || (c === 9 || (c === 10 || c === 13))) {
        i.val = i.val + 1 | 0;
      } else {
        return c;
      }
      continue;
    } else {
      break;
    }
  }
  return 0;
}
function _M0FP311vicTop_2dcw10vsql_2dmbt7analyze24dynamic__placeholder__of(s) {
  const t = _M0FP311vicTop_2dcw10vsql_2dmbt7analyze8skip__ws(s);
  if (_M0MPC16string10StringView9is__empty(t)) {
    return undefined;
  }
  const n = _M0MPC16string10StringView6length(t);
  const i = new _M0TPB8MutLocalGiE(0);
  while (true) {
    if (i.val < n) {
      const c = _M0MPC16string10StringView2at(t, i.val);
      if (_M0FP311vicTop_2dcw10vsql_2dmbt7analyze13is__tbl__char(c) || (c === 34 || (c === 36 || (c === 123 || c === 125)))) {
        i.val = i.val + 1 | 0;
      } else {
        break;
      }
      continue;
    } else {
      break;
    }
  }
  const raw = _M0MPC16string10StringView9to__owned(_M0MPC16string10StringView21clamped__view_2einner(t, 0, i.val));
  return _M0MPC16string6String8contains(raw, new _M0TPC16string10StringView("{", 0, 1)) ? raw : undefined;
}
function _M0FP311vicTop_2dcw10vsql_2dmbt7analyze22is__from__clause__stop(w) {
  switch (w) {
    case "on": {
      return true;
    }
    case "using": {
      return true;
    }
    case "where": {
      return true;
    }
    case "group": {
      return true;
    }
    case "order": {
      return true;
    }
    case "having": {
      return true;
    }
    case "limit": {
      return true;
    }
    case "offset": {
      return true;
    }
    case "union": {
      return true;
    }
    case "intersect": {
      return true;
    }
    case "except": {
      return true;
    }
    case "minus": {
      return true;
    }
    case "window": {
      return true;
    }
    case "qualify": {
      return true;
    }
    case "fetch": {
      return true;
    }
    case "returning": {
      return true;
    }
    case "select": {
      return true;
    }
    case "from": {
      return true;
    }
    case "set": {
      return true;
    }
    case "values": {
      return true;
    }
    case "when": {
      return true;
    }
    case "then": {
      return true;
    }
    case "else": {
      return true;
    }
    case "end": {
      return true;
    }
    case "lateral": {
      return true;
    }
    case "view": {
      return true;
    }
    case "distribute": {
      return true;
    }
    case "cluster": {
      return true;
    }
    case "sort": {
      return true;
    }
    case "insert": {
      return true;
    }
    case "create": {
      return true;
    }
    case "update": {
      return true;
    }
    case "delete": {
      return true;
    }
    case "with": {
      return true;
    }
    case "tablesample": {
      return true;
    }
    case "pivot": {
      return true;
    }
    case "unpivot": {
      return true;
    }
    default: {
      return false;
    }
  }
}
function _M0FP311vicTop_2dcw10vsql_2dmbt7analyze18is__join__modifier(w) {
  switch (w) {
    case "inner": {
      return true;
    }
    case "left": {
      return true;
    }
    case "right": {
      return true;
    }
    case "full": {
      return true;
    }
    case "cross": {
      return true;
    }
    case "natural": {
      return true;
    }
    case "outer": {
      return true;
    }
    case "semi": {
      return true;
    }
    case "anti": {
      return true;
    }
    case "asof": {
      return true;
    }
    default: {
      return false;
    }
  }
}
function _M0FP311vicTop_2dcw10vsql_2dmbt7analyze10word__span(text, pos) {
  const n = text.length;
  const i = new _M0TPB8MutLocalGiE(pos);
  while (true) {
    let _tmp;
    if (i.val < n) {
      const _tmp$2 = i.val;
      _tmp = _M0FP311vicTop_2dcw10vsql_2dmbt7analyze15is__ident__char(_tmp$2 >>> 0 < text.length ? text.charCodeAt(_tmp$2) : $oob());
    } else {
      _tmp = false;
    }
    if (_tmp) {
      i.val = i.val + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  return _M0MPC16string6String9to__lower(_M0MPC16string10StringView9to__owned(_M0MPC16string6String21clamped__view_2einner(text, pos, i.val)));
}
function _M0FP311vicTop_2dcw10vsql_2dmbt7analyze18parse__table__item(text, start, depth, from_join, out_tbl, out_dyn) {
  let _tmp = text;
  let _tmp$2 = start;
  let _tmp$3 = depth;
  let _tmp$4 = from_join;
  let _tmp$5 = out_tbl;
  let _tmp$6 = out_dyn;
  while (true) {
    const text$2 = _tmp;
    const start$2 = _tmp$2;
    const depth$2 = _tmp$3;
    const from_join$2 = _tmp$4;
    const out_tbl$2 = _tmp$5;
    const out_dyn$2 = _tmp$6;
    const n = text$2.length;
    const pos = _M0FP311vicTop_2dcw10vsql_2dmbt7analyze18skip__ws__comments(text$2, start$2);
    if (pos >= n) {
      return n;
    }
    if (_M0FP311vicTop_2dcw10vsql_2dmbt7analyze15is__ident__char(pos >>> 0 < text$2.length ? text$2.charCodeAt(pos) : $oob())) {
      const w = _M0FP311vicTop_2dcw10vsql_2dmbt7analyze10word__span(text$2, pos);
      if (w === "lateral") {
        const after = _M0FP311vicTop_2dcw10vsql_2dmbt7analyze18skip__ws__comments(text$2, pos + w.length | 0);
        if (after < n && (after >>> 0 < text$2.length ? text$2.charCodeAt(after) : $oob()) === 40) {
          _tmp$2 = after;
          continue;
        }
        return pos;
      }
      if (w === "only") {
        _tmp$2 = pos + w.length | 0;
        continue;
      }
    }
    if ((pos >>> 0 < text$2.length ? text$2.charCodeAt(pos) : $oob()) === 40) {
      let close;
      _L: {
        const _bind = _M0FP311vicTop_2dcw10vsql_2dmbt7analyze18closing__paren__at(new _M0TPC16string10StringView(text$2, 0, text$2.length), pos);
        if (_bind === undefined) {
          return n;
        } else {
          const _Some = _bind;
          const _close = _Some;
          close = _close;
          break _L;
        }
      }
      if (!_M0FP311vicTop_2dcw10vsql_2dmbt7analyze20group__starts__query(text$2, pos + 1 | 0) && depth$2 < 8) {
        _M0FP311vicTop_2dcw10vsql_2dmbt7analyze18walk__from__clause(text$2, pos + 1 | 0, depth$2 + 1 | 0, out_tbl$2, out_dyn$2);
      }
      return close + 1 | 0;
    } else {
      let d;
      _L: {
        const _bind = _M0FP311vicTop_2dcw10vsql_2dmbt7analyze24dynamic__placeholder__of(_M0MPC16string6String21clamped__view_2einner(text$2, pos, undefined));
        if (_bind === undefined) {
          let tbl;
          let span;
          _L$2: {
            const _bind$2 = _M0FP311vicTop_2dcw10vsql_2dmbt7analyze18table__token__span(_M0MPC16string6String21clamped__view_2einner(text$2, pos, undefined));
            const _tbl = _bind$2._0;
            const _span = _bind$2._1;
            tbl = _tbl;
            span = _span;
            break _L$2;
          }
          if (span <= 0) {
            return pos;
          }
          const after = _M0FP311vicTop_2dcw10vsql_2dmbt7analyze18skip__ws__comments(text$2, pos + span | 0);
          if (after < n && (after >>> 0 < text$2.length ? text$2.charCodeAt(after) : $oob()) === 40) {
            let close;
            _L$3: {
              const _bind$2 = _M0FP311vicTop_2dcw10vsql_2dmbt7analyze18closing__paren__at(new _M0TPC16string10StringView(text$2, 0, text$2.length), after);
              if (_bind$2 === undefined) {
                return n;
              } else {
                const _Some = _bind$2;
                const _close = _Some;
                close = _close;
                break _L$3;
              }
            }
            return close + 1 | 0;
          } else {
            if (!_M0MPC16string6String9is__empty(tbl)) {
              _M0MPC15array5Array4pushGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(out_tbl$2, { _0: tbl, _1: pos, _2: from_join$2 });
            }
            return pos + span | 0;
          }
        } else {
          const _Some = _bind;
          const _d = _Some;
          d = _d;
          break _L;
        }
      }
      _M0MPC15array5Array4pushGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(out_dyn$2, d);
      return pos + d.length | 0;
    }
  }
}
function _M0FP311vicTop_2dcw10vsql_2dmbt7analyze18walk__from__clause(text, start, depth, out_tbl, out_dyn) {
  const n = text.length;
  const pos = new _M0TPB8MutLocalGiE(start);
  const want_item = new _M0TPB8MutLocalGbE(true);
  const from_join = new _M0TPB8MutLocalGbE(false);
  const rounds = new _M0TPB8MutLocalGiE(0);
  while (true) {
    if (rounds.val < 100000 && pos.val < n) {
      rounds.val = rounds.val + 1 | 0;
      pos.val = _M0FP311vicTop_2dcw10vsql_2dmbt7analyze18skip__ws__comments(text, pos.val);
      if (pos.val >= n) {
        return;
      }
      if (want_item.val) {
        want_item.val = false;
        const next = _M0FP311vicTop_2dcw10vsql_2dmbt7analyze18parse__table__item(text, pos.val, depth, from_join.val, out_tbl, out_dyn);
        if (next <= pos.val) {
          return;
        }
        pos.val = next;
        continue;
      }
      const _tmp = pos.val;
      if ((_tmp >>> 0 < text.length ? text.charCodeAt(_tmp) : $oob()) === 44) {
        pos.val = pos.val + 1 | 0;
        want_item.val = true;
        from_join.val = false;
        continue;
      }
      const _tmp$2 = pos.val;
      if (!_M0FP311vicTop_2dcw10vsql_2dmbt7analyze15is__ident__char(_tmp$2 >>> 0 < text.length ? text.charCodeAt(_tmp$2) : $oob())) {
        return;
      }
      const w = _M0FP311vicTop_2dcw10vsql_2dmbt7analyze10word__span(text, pos.val);
      if (_M0MPC16string6String9is__empty(w)) {
        return;
      }
      if (w === "join") {
        pos.val = pos.val + w.length | 0;
        want_item.val = true;
        from_join.val = true;
        continue;
      }
      if (_M0FP311vicTop_2dcw10vsql_2dmbt7analyze18is__join__modifier(w)) {
        pos.val = pos.val + w.length | 0;
        continue;
      }
      if (_M0FP311vicTop_2dcw10vsql_2dmbt7analyze22is__from__clause__stop(w)) {
        return;
      }
      pos.val = pos.val + w.length | 0;
      continue;
    } else {
      return;
    }
  }
}
function _M0FP311vicTop_2dcw10vsql_2dmbt7analyze15replace__target(text, tl) {
  const pos = _M0FP311vicTop_2dcw10vsql_2dmbt7analyze13lead__kw__pos(tl, "replace");
  if (pos < 0) {
    return undefined;
  }
  const rest = _M0FP311vicTop_2dcw10vsql_2dmbt7analyze19skip__optional__kws(_M0MPC16string6String21clamped__view_2einner(text, pos + 7 | 0, undefined), new _M0TPB5ArrayGsE(["INTO", "TABLE"], 2));
  const tbl = _M0FP311vicTop_2dcw10vsql_2dmbt7analyze12table__token(rest);
  return _M0MPC16string6String9is__empty(tbl) ? undefined : { _0: tbl, _1: _M0FP311vicTop_2dcw10vsql_2dmbt7analyze8line__at(tl, pos) };
}
function _M0FP311vicTop_2dcw10vsql_2dmbt7analyze11stmt__label(start_line) {
  return `S${_M0MPC13int3Int18to__string_2einner(start_line, 10)}`;
}
function _M0FP311vicTop_2dcw10vsql_2dmbt7analyze14update__target(text, tl) {
  const pos = _M0FP311vicTop_2dcw10vsql_2dmbt7analyze13lead__kw__pos(tl, "update");
  if (pos < 0) {
    return undefined;
  }
  const tbl = _M0FP311vicTop_2dcw10vsql_2dmbt7analyze12table__token(_M0MPC16string6String21clamped__view_2einner(text, pos + 6 | 0, undefined));
  return _M0MPC16string6String9is__empty(tbl) ? undefined : { _0: tbl, _1: _M0FP311vicTop_2dcw10vsql_2dmbt7analyze8line__at(tl, pos) };
}
function _M0FP311vicTop_2dcw10vsql_2dmbt7analyze20extract__block__deps(b, tl) {
  const label = _M0FP311vicTop_2dcw10vsql_2dmbt7analyze11stmt__label(b.start_line);
  const reads = new _M0TPB8MutLocalGRPB5ArrayGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepEdgeEE(new _M0TPB5ArrayGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepEdgeE([], 0));
  const writes = new _M0TPB8MutLocalGRPB5ArrayGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepEdgeEE(new _M0TPB5ArrayGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepEdgeE([], 0));
  const dynamic_reads = new _M0TPB8MutLocalGRPB5ArrayGsEE(new _M0TPB5ArrayGsE([], 0));
  const ctes = _M0FP311vicTop_2dcw10vsql_2dmbt7analyze10cte__names(tl);
  const del = _M0FP311vicTop_2dcw10vsql_2dmbt7analyze14delete__target(b.text, tl);
  let del_tbl;
  if (del === undefined) {
    del_tbl = "";
  } else {
    const _Some = del;
    const _x = _Some;
    const _t = _x._0;
    del_tbl = _t;
  }
  const _bind = _M0FP311vicTop_2dcw10vsql_2dmbt7analyze20find__all__words__in(tl, "from");
  const _bind$2 = _bind.len;
  const _bind$3 = _bind.buf;
  let _tmp = 0;
  while (true) {
    const _ = _tmp;
    if (_ < _bind$2) {
      const _foreach_element = _bind$3[_];
      let pos;
      let line_in_blk;
      _L: {
        const _pos = _foreach_element._0;
        const _line_in_blk = _foreach_element._1;
        pos = _pos;
        line_in_blk = _line_in_blk;
        break _L;
      }
      const items = new _M0TPB5ArrayGUsibEE([], 0);
      const dyns = new _M0TPB5ArrayGsE([], 0);
      _M0FP311vicTop_2dcw10vsql_2dmbt7analyze18walk__from__clause(b.text, pos + 4 | 0, 0, items, dyns);
      const _bind$4 = dyns.len;
      const _bind$5 = dyns.buf;
      let _tmp$2 = 0;
      while (true) {
        const _$2 = _tmp$2;
        if (_$2 < _bind$4) {
          const d = _bind$5[_$2];
          dynamic_reads.val = _M0FP311vicTop_2dcw10vsql_2dmbt7analyze16add__unique__str(dynamic_reads.val, d);
          _tmp$2 = _$2 + 1 | 0;
          continue;
        } else {
          break;
        }
      }
      const _bind$6 = items.len;
      const _bind$7 = items.buf;
      let _tmp$3 = 0;
      while (true) {
        const _$2 = _tmp$3;
        if (_$2 < _bind$6) {
          const _foreach_element$2 = _bind$7[_$2];
          let tbl;
          let via_join;
          _L$2: {
            const _tbl = _foreach_element$2._0;
            const _via_join = _foreach_element$2._2;
            tbl = _tbl;
            via_join = _via_join;
            break _L$2;
          }
          if (!_M0MPC16string6String9is__empty(tbl) && (!_M0FP311vicTop_2dcw10vsql_2dmbt7analyze13is__cte__name(tbl, ctes) && _M0IP016_24default__implPB2Eq10not__equalGsE(tbl, del_tbl))) {
            const kind = via_join ? _M0MP311vicTop_2dcw10vsql_2dmbt4core7DepKind4join() : _M0MP311vicTop_2dcw10vsql_2dmbt4core7DepKind4read();
            reads.val = _M0FP311vicTop_2dcw10vsql_2dmbt7analyze9add__edge(reads.val, label, tbl, kind, b.start_line + line_in_blk | 0);
          }
          _tmp$3 = _$2 + 1 | 0;
          continue;
        } else {
          break;
        }
      }
      _tmp = _ + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  const _bind$4 = _M0FP311vicTop_2dcw10vsql_2dmbt7analyze20find__all__words__in(tl, "join");
  const _bind$5 = _bind$4.len;
  const _bind$6 = _bind$4.buf;
  let _tmp$2 = 0;
  while (true) {
    const _ = _tmp$2;
    if (_ < _bind$5) {
      const _foreach_element = _bind$6[_];
      let pos;
      let line_in_blk;
      _L: {
        const _pos = _foreach_element._0;
        const _line_in_blk = _foreach_element._1;
        pos = _pos;
        line_in_blk = _line_in_blk;
        break _L;
      }
      const items = new _M0TPB5ArrayGUsibEE([], 0);
      const dyns = new _M0TPB5ArrayGsE([], 0);
      _M0FP311vicTop_2dcw10vsql_2dmbt7analyze18parse__table__item(b.text, pos + 4 | 0, 0, true, items, dyns);
      const _bind$7 = dyns.len;
      const _bind$8 = dyns.buf;
      let _tmp$3 = 0;
      while (true) {
        const _$2 = _tmp$3;
        if (_$2 < _bind$7) {
          const d = _bind$8[_$2];
          dynamic_reads.val = _M0FP311vicTop_2dcw10vsql_2dmbt7analyze16add__unique__str(dynamic_reads.val, d);
          _tmp$3 = _$2 + 1 | 0;
          continue;
        } else {
          break;
        }
      }
      const _bind$9 = items.len;
      const _bind$10 = items.buf;
      let _tmp$4 = 0;
      while (true) {
        const _$2 = _tmp$4;
        if (_$2 < _bind$9) {
          const _foreach_element$2 = _bind$10[_$2];
          let tbl;
          let via_join;
          _L$2: {
            const _tbl = _foreach_element$2._0;
            const _via_join = _foreach_element$2._2;
            tbl = _tbl;
            via_join = _via_join;
            break _L$2;
          }
          if (!_M0MPC16string6String9is__empty(tbl) && !_M0FP311vicTop_2dcw10vsql_2dmbt7analyze13is__cte__name(tbl, ctes)) {
            const kind = via_join ? _M0MP311vicTop_2dcw10vsql_2dmbt4core7DepKind4join() : _M0MP311vicTop_2dcw10vsql_2dmbt4core7DepKind4read();
            reads.val = _M0FP311vicTop_2dcw10vsql_2dmbt7analyze9add__edge(reads.val, label, tbl, kind, b.start_line + line_in_blk | 0);
          }
          _tmp$4 = _$2 + 1 | 0;
          continue;
        } else {
          break;
        }
      }
      _tmp$2 = _ + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  let tbl;
  let line_in_blk;
  _L: {
    _L$2: {
      const _bind$7 = _M0FP311vicTop_2dcw10vsql_2dmbt7analyze13merge__source(b.text, tl);
      if (_bind$7 === undefined) {
      } else {
        const _Some = _bind$7;
        const _x = _Some;
        const _tbl = _x._0;
        const _line_in_blk = _x._1;
        tbl = _tbl;
        line_in_blk = _line_in_blk;
        break _L$2;
      }
      break _L;
    }
    if (!_M0MPC16string6String9is__empty(tbl) && !_M0FP311vicTop_2dcw10vsql_2dmbt7analyze13is__cte__name(tbl, ctes)) {
      reads.val = _M0FP311vicTop_2dcw10vsql_2dmbt7analyze9add__edge(reads.val, label, tbl, _M0MP311vicTop_2dcw10vsql_2dmbt4core7DepKind4read(), b.start_line + line_in_blk | 0);
    }
  }
  let tbl$2;
  let line_in_blk$2;
  _L$2: {
    _L$3: {
      const _bind$7 = _M0FP311vicTop_2dcw10vsql_2dmbt7analyze14insert__target(b.text, tl);
      if (_bind$7 === undefined) {
      } else {
        const _Some = _bind$7;
        const _x = _Some;
        const _tbl = _x._0;
        const _line_in_blk = _x._1;
        tbl$2 = _tbl;
        line_in_blk$2 = _line_in_blk;
        break _L$3;
      }
      break _L$2;
    }
    writes.val = _M0FP311vicTop_2dcw10vsql_2dmbt7analyze9add__edge(writes.val, label, tbl$2, _M0MP311vicTop_2dcw10vsql_2dmbt4core7DepKind6insert(), b.start_line + line_in_blk$2 | 0);
  }
  let tbl$3;
  let line_in_blk$3;
  _L$3: {
    _L$4: {
      const _bind$7 = _M0FP311vicTop_2dcw10vsql_2dmbt7analyze15replace__target(b.text, tl);
      if (_bind$7 === undefined) {
      } else {
        const _Some = _bind$7;
        const _x = _Some;
        const _tbl = _x._0;
        const _line_in_blk = _x._1;
        tbl$3 = _tbl;
        line_in_blk$3 = _line_in_blk;
        break _L$4;
      }
      break _L$3;
    }
    writes.val = _M0FP311vicTop_2dcw10vsql_2dmbt7analyze9add__edge(writes.val, label, tbl$3, _M0MP311vicTop_2dcw10vsql_2dmbt4core7DepKind6insert(), b.start_line + line_in_blk$3 | 0);
  }
  let tbl$4;
  let line_in_blk$4;
  _L$4: {
    _L$5: {
      const _bind$7 = _M0FP311vicTop_2dcw10vsql_2dmbt7analyze14create__target(b.text, tl);
      if (_bind$7 === undefined) {
      } else {
        const _Some = _bind$7;
        const _x = _Some;
        const _tbl = _x._0;
        const _line_in_blk = _x._1;
        tbl$4 = _tbl;
        line_in_blk$4 = _line_in_blk;
        break _L$5;
      }
      break _L$4;
    }
    writes.val = _M0FP311vicTop_2dcw10vsql_2dmbt7analyze9add__edge(writes.val, label, tbl$4, _M0MP311vicTop_2dcw10vsql_2dmbt4core7DepKind6create(), b.start_line + line_in_blk$4 | 0);
  }
  let tbl$5;
  let line_in_blk$5;
  _L$5: {
    _L$6: {
      const _bind$7 = _M0FP311vicTop_2dcw10vsql_2dmbt7analyze14update__target(b.text, tl);
      if (_bind$7 === undefined) {
      } else {
        const _Some = _bind$7;
        const _x = _Some;
        const _tbl = _x._0;
        const _line_in_blk = _x._1;
        tbl$5 = _tbl;
        line_in_blk$5 = _line_in_blk;
        break _L$6;
      }
      break _L$5;
    }
    writes.val = _M0FP311vicTop_2dcw10vsql_2dmbt7analyze9add__edge(writes.val, label, tbl$5, _M0MP311vicTop_2dcw10vsql_2dmbt4core7DepKind6update(), b.start_line + line_in_blk$5 | 0);
  }
  let tbl$6;
  let line_in_blk$6;
  _L$6: {
    _L$7: {
      if (del === undefined) {
      } else {
        const _Some = del;
        const _x = _Some;
        const _tbl = _x._0;
        const _line_in_blk = _x._1;
        tbl$6 = _tbl;
        line_in_blk$6 = _line_in_blk;
        break _L$7;
      }
      break _L$6;
    }
    writes.val = _M0FP311vicTop_2dcw10vsql_2dmbt7analyze9add__edge(writes.val, label, tbl$6, _M0MP311vicTop_2dcw10vsql_2dmbt4core7DepKind6delete(), b.start_line + line_in_blk$6 | 0);
  }
  if (del === undefined) {
  } else {
    let pos;
    let line_in_blk$7;
    _L$7: {
      _L$8: {
        const _bind$7 = _M0FP311vicTop_2dcw10vsql_2dmbt7analyze14find__word__in(tl, "using");
        if (_bind$7 === undefined) {
        } else {
          const _Some = _bind$7;
          const _x = _Some;
          const _pos = _x._0;
          const _line_in_blk = _x._1;
          pos = _pos;
          line_in_blk$7 = _line_in_blk;
          break _L$8;
        }
        break _L$7;
      }
      if (_M0FP311vicTop_2dcw10vsql_2dmbt7analyze19next__non__ws__char(b.text, pos + 5 | 0) !== 40) {
        const items = new _M0TPB5ArrayGUsibEE([], 0);
        const dyns = new _M0TPB5ArrayGsE([], 0);
        _M0FP311vicTop_2dcw10vsql_2dmbt7analyze18walk__from__clause(b.text, pos + 5 | 0, 0, items, dyns);
        const _bind$7 = dyns.len;
        const _bind$8 = dyns.buf;
        let _tmp$3 = 0;
        while (true) {
          const _ = _tmp$3;
          if (_ < _bind$7) {
            const d = _bind$8[_];
            dynamic_reads.val = _M0FP311vicTop_2dcw10vsql_2dmbt7analyze16add__unique__str(dynamic_reads.val, d);
            _tmp$3 = _ + 1 | 0;
            continue;
          } else {
            break;
          }
        }
        const _bind$9 = items.len;
        const _bind$10 = items.buf;
        let _tmp$4 = 0;
        while (true) {
          const _ = _tmp$4;
          if (_ < _bind$9) {
            const _foreach_element = _bind$10[_];
            let tbl$7;
            _L$9: {
              const _tbl = _foreach_element._0;
              tbl$7 = _tbl;
              break _L$9;
            }
            if (!_M0MPC16string6String9is__empty(tbl$7) && (!_M0FP311vicTop_2dcw10vsql_2dmbt7analyze13is__cte__name(tbl$7, ctes) && _M0IP016_24default__implPB2Eq10not__equalGsE(tbl$7, del_tbl))) {
              reads.val = _M0FP311vicTop_2dcw10vsql_2dmbt7analyze9add__edge(reads.val, label, tbl$7, _M0MP311vicTop_2dcw10vsql_2dmbt4core7DepKind4read(), b.start_line + line_in_blk$7 | 0);
            }
            _tmp$4 = _ + 1 | 0;
            continue;
          } else {
            break;
          }
        }
      }
    }
  }
  let tbl$7;
  let line_in_blk$7;
  _L$7: {
    _L$8: {
      const _bind$7 = _M0FP311vicTop_2dcw10vsql_2dmbt7analyze13merge__target(b.text, tl);
      if (_bind$7 === undefined) {
      } else {
        const _Some = _bind$7;
        const _x = _Some;
        const _tbl = _x._0;
        const _line_in_blk = _x._1;
        tbl$7 = _tbl;
        line_in_blk$7 = _line_in_blk;
        break _L$8;
      }
      break _L$7;
    }
    writes.val = _M0FP311vicTop_2dcw10vsql_2dmbt7analyze9add__edge(writes.val, label, tbl$7, _M0MP311vicTop_2dcw10vsql_2dmbt4core7DepKind5merge(), b.start_line + line_in_blk$7 | 0);
  }
  return { _0: reads.val, _1: writes.val, _2: dynamic_reads.val };
}
function _M0FP311vicTop_2dcw10vsql_2dmbt7analyze23split__partition__pairs(s) {
  const out = new _M0TPB5ArrayGsE([], 0);
  const n = _M0MPC16string10StringView6length(s);
  const start = new _M0TPB8MutLocalGiE(0);
  const i = new _M0TPB8MutLocalGiE(0);
  const in_quote = new _M0TPB8MutLocalGbE(false);
  while (true) {
    if (i.val < n) {
      const c = _M0MPC16string10StringView2at(s, i.val);
      if (in_quote.val) {
        if (c === 39) {
          if ((i.val + 1 | 0) < n && _M0MPC16string10StringView2at(s, i.val + 1 | 0) === 39) {
            i.val = i.val + 2 | 0;
            continue;
          }
          in_quote.val = false;
        }
      } else {
        if (c === 39) {
          in_quote.val = true;
        } else {
          if (c === 44) {
            _M0MPC15array5Array4pushGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(out, _M0MPC16string10StringView9to__owned(_M0MPC16string10StringView21clamped__view_2einner(s, start.val, i.val)));
            start.val = i.val + 1 | 0;
          }
        }
      }
      i.val = i.val + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  _M0MPC15array5Array4pushGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(out, _M0MPC16string10StringView9to__owned(_M0MPC16string10StringView21clamped__view_2einner(s, start.val, undefined)));
  return out;
}
function _M0FP311vicTop_2dcw10vsql_2dmbt7analyze13strip__quotes(s) {
  const n = s.length;
  let _tmp;
  if (n >= 2) {
    let _tmp$2;
    if ((0 >>> 0 < s.length ? s.charCodeAt(0) : $oob()) === 39) {
      const _tmp$3 = n - 1 | 0;
      _tmp$2 = (_tmp$3 >>> 0 < s.length ? s.charCodeAt(_tmp$3) : $oob()) === 39;
    } else {
      _tmp$2 = false;
    }
    _tmp = _tmp$2;
  } else {
    _tmp = false;
  }
  if (_tmp) {
    const inner = _M0MPC16string10StringView9to__owned(_M0MPC16string6String21clamped__view_2einner(s, 1, n - 1 | 0));
    if (!_M0MPC16string6String8contains(inner, new _M0TPC16string10StringView("''", 0, 2))) {
      return inner;
    }
    const sb = _M0MPB13StringBuilder21StringBuilder_2einner(8);
    const chars = new _M0TPB5ArrayGcE([], 0);
    const _bind = inner.length;
    let _tmp$2 = 0;
    while (true) {
      const _string_index = _tmp$2;
      if (_string_index < _bind) {
        let _decoded_next_string_index;
        let _decoded_char;
        _L: {
          const _bind$2 = inner.charCodeAt(_string_index);
          if (_bind$2 >= 55296 && _bind$2 <= 56319 && (_string_index + 1 | 0) < _bind) {
            const _bind$3 = inner.charCodeAt(_string_index + 1 | 0);
            if (_bind$3 >= 56320 && _bind$3 <= 57343) {
              _decoded_next_string_index = _string_index + 2 | 0;
              _decoded_char = _M0MPC13int3Int16unsafe__to__char((((Math.imul(_bind$2 - 55296 | 0, 1024) | 0) + _bind$3 | 0) - 56320 | 0) + 65536 | 0);
              break _L;
            } else {
              _decoded_next_string_index = _string_index + 1 | 0;
              _decoded_char = _M0MPC13int3Int16unsafe__to__char(_bind$2);
              break _L;
            }
          } else {
            _decoded_next_string_index = _string_index + 1 | 0;
            _decoded_char = _M0MPC13int3Int16unsafe__to__char(_bind$2);
            break _L;
          }
        }
        const _next_string_index = _decoded_next_string_index;
        const ch = _decoded_char;
        _M0MPC15array5Array4pushGcE(chars, ch);
        _tmp$2 = _next_string_index;
        continue;
      } else {
        break;
      }
    }
    const m = _M0MPC15array5Array6lengthGcE(chars);
    const i = new _M0TPB8MutLocalGiE(0);
    while (true) {
      if (i.val < m) {
        if (_M0MPC15array5Array2atGcE(chars, i.val) === 39 && ((i.val + 1 | 0) < m && _M0MPC15array5Array2atGcE(chars, i.val + 1 | 0) === 39)) {
          _M0IPB13StringBuilderPB6Logger11write__char(sb, 39);
          i.val = i.val + 2 | 0;
        } else {
          _M0IPB13StringBuilderPB6Logger11write__char(sb, _M0MPC15array5Array2atGcE(chars, i.val));
          i.val = i.val + 1 | 0;
        }
        continue;
      } else {
        break;
      }
    }
    return _M0MPB13StringBuilder10to__string(sb);
  } else {
    return s;
  }
}
function _M0FP311vicTop_2dcw10vsql_2dmbt7analyze12until__close(text, open_pos) {
  const depth = new _M0TPB8MutLocalGiE(0);
  const i = new _M0TPB8MutLocalGiE(open_pos);
  const n = text.length;
  const in_quote = new _M0TPB8MutLocalGbE(false);
  while (true) {
    if (i.val < n) {
      const _tmp = i.val;
      const c = _tmp >>> 0 < text.length ? text.charCodeAt(_tmp) : $oob();
      if (in_quote.val) {
        if (c === 39) {
          let _tmp$2;
          if ((i.val + 1 | 0) < n) {
            const _tmp$3 = i.val + 1 | 0;
            _tmp$2 = (_tmp$3 >>> 0 < text.length ? text.charCodeAt(_tmp$3) : $oob()) === 39;
          } else {
            _tmp$2 = false;
          }
          if (_tmp$2) {
            i.val = i.val + 2 | 0;
            continue;
          }
          in_quote.val = false;
        }
      } else {
        if (c === 39) {
          in_quote.val = true;
        } else {
          if (c === 40) {
            depth.val = depth.val + 1 | 0;
          } else {
            if (c === 41) {
              depth.val = depth.val - 1 | 0;
              if (depth.val === 0) {
                return _M0MPC16string6String21clamped__view_2einner(text, open_pos + 1 | 0, i.val);
              }
            }
          }
        }
      }
      i.val = i.val + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  return _M0MPC16string6String21clamped__view_2einner(text, open_pos + 1 | 0, undefined);
}
function _M0FP311vicTop_2dcw10vsql_2dmbt7analyze25extract__partition__specs(text, tl) {
  const out = new _M0TPB5ArrayGRP311vicTop_2dcw10vsql_2dmbt4core13PartitionSpecE([], 0);
  const _bind = _M0FP311vicTop_2dcw10vsql_2dmbt7analyze20find__all__words__in(tl, "partition");
  const _bind$2 = _bind.len;
  const _bind$3 = _bind.buf;
  let _tmp = 0;
  while (true) {
    const _ = _tmp;
    if (_ < _bind$2) {
      const _foreach_element = _bind$3[_];
      let pos;
      let _line;
      _L: {
        const _pos = _foreach_element._0;
        const __line = _foreach_element._1;
        pos = _pos;
        _line = __line;
        break _L;
      }
      const after = _M0FP311vicTop_2dcw10vsql_2dmbt7analyze8skip__ws(_M0MPC16string6String21clamped__view_2einner(text, pos + 9 | 0, undefined));
      const lp = _M0MPC16string10StringView4find(after, new _M0TPC16string10StringView("(", 0, 1));
      let p;
      _L$2: {
        _L$3: {
          if (lp === undefined) {
          } else {
            const _Some = lp;
            const _p = _Some;
            p = _p;
            break _L$3;
          }
          break _L$2;
        }
        const paren_abs = ((pos + 9 | 0) + (_M0MPC16string10StringView6length(_M0MPC16string6String21clamped__view_2einner(text, pos + 9 | 0, undefined)) - _M0MPC16string10StringView6length(after) | 0) | 0) + p | 0;
        const inner = _M0FP311vicTop_2dcw10vsql_2dmbt7analyze12until__close(text, paren_abs);
        const _bind$4 = _M0FP311vicTop_2dcw10vsql_2dmbt7analyze23split__partition__pairs(inner);
        const _bind$5 = _bind$4.len;
        const _bind$6 = _bind$4.buf;
        let _tmp$2 = 0;
        while (true) {
          const _$2 = _tmp$2;
          if (_$2 < _bind$5) {
            const pair = _bind$6[_$2];
            _L$4: {
              const kv = _M0MPC16string10StringView9to__owned(_M0MPC16string6String4trim(pair, undefined));
              if (_M0MPC16string6String9is__empty(kv)) {
                break _L$4;
              }
              let e;
              _L$5: {
                _L$6: {
                  const _bind$7 = _M0MPC16string6String4find(kv, new _M0TPC16string10StringView("=", 0, 1));
                  if (_bind$7 === undefined) {
                  } else {
                    const _Some = _bind$7;
                    const _e = _Some;
                    e = _e;
                    break _L$6;
                  }
                  break _L$5;
                }
                const col = _M0MPC16string10StringView9to__owned(_M0MPC16string10StringView4trim(_M0MPC16string6String21clamped__view_2einner(kv, 0, e), undefined));
                const val = _M0FP311vicTop_2dcw10vsql_2dmbt7analyze13strip__quotes(_M0MPC16string10StringView9to__owned(_M0MPC16string10StringView4trim(_M0MPC16string6String21clamped__view_2einner(kv, e + 1 | 0, undefined), undefined)));
                if (_M0MPC16string6String9is__empty(col)) {
                  break _L$4;
                }
                _M0MPC15array5Array4pushGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(out, _M0MP311vicTop_2dcw10vsql_2dmbt4core13PartitionSpec13PartitionSpec(col, val));
              }
              break _L$4;
            }
            _tmp$2 = _$2 + 1 | 0;
            continue;
          } else {
            break;
          }
        }
      }
      _tmp = _ + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  return out;
}
function _M0FP311vicTop_2dcw10vsql_2dmbt7analyze9add__node(list, n) {
  const _bind = list.len;
  const _bind$2 = list.buf;
  let _tmp = 0;
  while (true) {
    const _ = _tmp;
    if (_ < _bind) {
      const x = _bind$2[_];
      if (x === n) {
        return list;
      }
      _tmp = _ + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  const out = list;
  _M0MPC15array5Array4pushGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(out, n);
  return out;
}
function _M0FP311vicTop_2dcw10vsql_2dmbt7analyze14flatten__graph(statements) {
  const nodes = new _M0TPB8MutLocalGRPB5ArrayGsEE(new _M0TPB5ArrayGsE([], 0));
  const edges = new _M0TPB8MutLocalGRPB5ArrayGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepEdgeEE(new _M0TPB5ArrayGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepEdgeE([], 0));
  const _bind = statements.len;
  const _bind$2 = statements.buf;
  let _tmp = 0;
  while (true) {
    const _ = _tmp;
    if (_ < _bind) {
      const s = _bind$2[_];
      const _bind$3 = s.reads;
      const _bind$4 = _bind$3.len;
      const _bind$5 = _bind$3.buf;
      let _tmp$2 = 0;
      while (true) {
        const _$2 = _tmp$2;
        if (_$2 < _bind$4) {
          const e = _bind$5[_$2];
          nodes.val = _M0FP311vicTop_2dcw10vsql_2dmbt7analyze9add__node(nodes.val, e.table);
          edges.val = _M0FP311vicTop_2dcw10vsql_2dmbt7analyze9add__edge(edges.val, e.stmt, e.table, e.kind, e.line);
          _tmp$2 = _$2 + 1 | 0;
          continue;
        } else {
          break;
        }
      }
      const _bind$6 = s.writes;
      const _bind$7 = _bind$6.len;
      const _bind$8 = _bind$6.buf;
      let _tmp$3 = 0;
      while (true) {
        const _$2 = _tmp$3;
        if (_$2 < _bind$7) {
          const e = _bind$8[_$2];
          nodes.val = _M0FP311vicTop_2dcw10vsql_2dmbt7analyze9add__node(nodes.val, e.table);
          edges.val = _M0FP311vicTop_2dcw10vsql_2dmbt7analyze9add__edge(edges.val, e.stmt, e.table, e.kind, e.line);
          _tmp$3 = _$2 + 1 | 0;
          continue;
        } else {
          break;
        }
      }
      _tmp = _ + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  return { _0: nodes.val, _1: edges.val };
}
function _M0FP311vicTop_2dcw10vsql_2dmbt7analyze19is__partition__like(col) {
  return col === "dt" || (col === "ds" || (col === "pt" || (_M0MPC16string6String11has__suffix(col, new _M0TPC16string10StringView("_dt", 0, 3)) || (_M0MPC16string6String11has__suffix(col, new _M0TPC16string10StringView("_ds", 0, 3)) || (_M0MPC16string6String11has__suffix(col, new _M0TPC16string10StringView("_date", 0, 5)) || _M0MPC16string6String11has__suffix(col, new _M0TPC16string10StringView("_pt", 0, 3)))))));
}
function _M0FP311vicTop_2dcw10vsql_2dmbt7analyze22predicate__op__follows(s, pos) {
  const rest = _M0FP311vicTop_2dcw10vsql_2dmbt7analyze8skip__ws(_M0MPC16string10StringView21clamped__view_2einner(s, pos, undefined));
  if (_M0MPC16string10StringView9is__empty(rest)) {
    return false;
  }
  const rc = _M0MPC16string10StringView2at(rest, 0);
  if (rc === 61 || (rc === 60 || (rc === 62 || rc === 33))) {
    return true;
  }
  return _M0FP311vicTop_2dcw10vsql_2dmbt7analyze21has__prefix__ci__word(rest, "IN") || _M0FP311vicTop_2dcw10vsql_2dmbt7analyze21has__prefix__ci__word(rest, "BETWEEN");
}
function _M0FP311vicTop_2dcw10vsql_2dmbt7analyze19read__quoted__ident(s, i) {
  const n = _M0MPC16string10StringView6length(s);
  const q = _M0MPC16string10StringView2at(s, i);
  const j = new _M0TPB8MutLocalGiE(i + 1 | 0);
  const closed = new _M0TPB8MutLocalGiE(n);
  while (true) {
    if (j.val < n) {
      if (_M0MPC16string10StringView2at(s, j.val) === q) {
        if ((j.val + 1 | 0) < n && _M0MPC16string10StringView2at(s, j.val + 1 | 0) === q) {
          j.val = j.val + 2 | 0;
          continue;
        }
        closed.val = j.val;
        break;
      }
      j.val = j.val + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  const next_i = closed.val >= n ? n : closed.val + 1 | 0;
  return { _0: _M0FP311vicTop_2dcw10vsql_2dmbt7analyze20strip__ident__quotes(_M0MPC16string10StringView9to__owned(_M0MPC16string10StringView21clamped__view_2einner(s, i + 1 | 0, closed.val))), _1: next_i };
}
function _M0FP311vicTop_2dcw10vsql_2dmbt7analyze25has__partition__predicate(where_text) {
  const n = _M0MPC16string10StringView6length(where_text);
  const i = new _M0TPB8MutLocalGiE(0);
  while (true) {
    if (i.val < n) {
      const c = _M0MPC16string10StringView2at(where_text, i.val);
      if (c === 39) {
        i.val = i.val + 1 | 0;
        while (true) {
          if (i.val < n) {
            if (_M0MPC16string10StringView2at(where_text, i.val) === 39) {
              if ((i.val + 1 | 0) < n && _M0MPC16string10StringView2at(where_text, i.val + 1 | 0) === 39) {
                i.val = i.val + 2 | 0;
                continue;
              }
              i.val = i.val + 1 | 0;
              break;
            }
            i.val = i.val + 1 | 0;
            continue;
          } else {
            break;
          }
        }
        continue;
      }
      if (c === 47 && ((i.val + 1 | 0) < n && _M0MPC16string10StringView2at(where_text, i.val + 1 | 0) === 42)) {
        i.val = i.val + 2 | 0;
        while (true) {
          if (i.val < n) {
            if (_M0MPC16string10StringView2at(where_text, i.val) === 42 && ((i.val + 1 | 0) < n && _M0MPC16string10StringView2at(where_text, i.val + 1 | 0) === 47)) {
              i.val = i.val + 2 | 0;
              break;
            }
            i.val = i.val + 1 | 0;
            continue;
          } else {
            break;
          }
        }
        continue;
      }
      if (c === 45 && ((i.val + 1 | 0) < n && _M0MPC16string10StringView2at(where_text, i.val + 1 | 0) === 45)) {
        while (true) {
          if (i.val < n && _M0MPC16string10StringView2at(where_text, i.val) !== 10) {
            i.val = i.val + 1 | 0;
            continue;
          } else {
            break;
          }
        }
        continue;
      }
      if (c === 36) {
        let end;
        _L: {
          _L$2: {
            const _bind = _M0FP311vicTop_2dcw10vsql_2dmbt4core18dollar__quote__end(where_text, i.val);
            if (_bind === undefined) {
            } else {
              const _Some = _bind;
              const _end = _Some;
              end = _end;
              break _L$2;
            }
            break _L;
          }
          i.val = end;
          continue;
        }
      }
      if (_M0FP311vicTop_2dcw10vsql_2dmbt7analyze15is__ident__char(c)) {
        const s = i.val;
        const j = new _M0TPB8MutLocalGiE(i.val);
        while (true) {
          if (j.val < n && _M0FP311vicTop_2dcw10vsql_2dmbt7analyze15is__ident__char(_M0MPC16string10StringView2at(where_text, j.val))) {
            j.val = j.val + 1 | 0;
            continue;
          } else {
            break;
          }
        }
        const word = _M0MPC16string10StringView9to__owned(_M0MPC16string10StringView21clamped__view_2einner(where_text, s, j.val));
        if (_M0FP311vicTop_2dcw10vsql_2dmbt7analyze19is__partition__like(word) && _M0FP311vicTop_2dcw10vsql_2dmbt7analyze22predicate__op__follows(where_text, j.val)) {
          return true;
        }
        i.val = j.val;
      } else {
        if (c === 96 || c === 34) {
          let word;
          let next_i;
          _L: {
            const _bind = _M0FP311vicTop_2dcw10vsql_2dmbt7analyze19read__quoted__ident(where_text, i.val);
            const _word = _bind._0;
            const _next_i = _bind._1;
            word = _word;
            next_i = _next_i;
            break _L;
          }
          if (_M0FP311vicTop_2dcw10vsql_2dmbt7analyze19is__partition__like(word) && _M0FP311vicTop_2dcw10vsql_2dmbt7analyze22predicate__op__follows(where_text, next_i)) {
            return true;
          }
          i.val = next_i;
        } else {
          i.val = i.val + 1 | 0;
        }
      }
      continue;
    } else {
      break;
    }
  }
  return false;
}
function _M0FP311vicTop_2dcw10vsql_2dmbt7analyze22has__full__table__scan(tl, reads) {
  if (_M0MPC15array5Array6lengthGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(reads) === 0) {
    return false;
  }
  let p;
  _L: {
    const _bind = _M0FP311vicTop_2dcw10vsql_2dmbt7analyze14find__word__in(tl, "where");
    if (_bind === undefined) {
      return true;
    } else {
      const _Some = _bind;
      const _x = _Some;
      const _p = _x._0;
      p = _p;
      break _L;
    }
  }
  return !_M0FP311vicTop_2dcw10vsql_2dmbt7analyze25has__partition__predicate(_M0MPC16string6String21clamped__view_2einner(tl, p, undefined));
}
function _M0MP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmt7DepStmt(start_line, end_line, reads, writes, partitions, full_table_scan, dynamic_reads) {
  return new _M0TP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmt(start_line, end_line, reads, writes, partitions, full_table_scan, dynamic_reads);
}
function _M0MP311vicTop_2dcw10vsql_2dmbt7analyze10DepsReport10DepsReport(statements, nodes, edges) {
  return new _M0TP311vicTop_2dcw10vsql_2dmbt7analyze10DepsReport(statements, nodes, edges);
}
function _M0FP311vicTop_2dcw10vsql_2dmbt7analyze13extract__deps(rendered) {
  const lines = _M0FP311vicTop_2dcw10vsql_2dmbt7analyze17split__sql__lines(rendered);
  const blocks = _M0FP311vicTop_2dcw10vsql_2dmbt7analyze19split__stmt__blocks(lines);
  const statements = new _M0TPB5ArrayGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE([], 0);
  const _bind = blocks.len;
  const _bind$2 = blocks.buf;
  let _tmp = 0;
  while (true) {
    const _ = _tmp;
    if (_ < _bind) {
      const b = _bind$2[_];
      const tl = _M0MPC16string6String9to__lower(b.text);
      let writes;
      let reads;
      let dyn_reads;
      _L: {
        const _bind$3 = _M0FP311vicTop_2dcw10vsql_2dmbt7analyze20extract__block__deps(b, tl);
        const _reads = _bind$3._0;
        const _writes = _bind$3._1;
        const _dyn_reads = _bind$3._2;
        writes = _writes;
        reads = _reads;
        dyn_reads = _dyn_reads;
        break _L;
      }
      const parts = _M0FP311vicTop_2dcw10vsql_2dmbt7analyze25extract__partition__specs(b.text, tl);
      const fts = _M0FP311vicTop_2dcw10vsql_2dmbt7analyze22has__full__table__scan(tl, reads);
      _M0MPC15array5Array4pushGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(statements, _M0MP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmt7DepStmt(b.start_line, b.end_line, reads, writes, parts, fts, dyn_reads));
      _tmp = _ + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  let nodes;
  let edges;
  _L: {
    const _bind$3 = _M0FP311vicTop_2dcw10vsql_2dmbt7analyze14flatten__graph(statements);
    const _nodes = _bind$3._0;
    const _edges = _bind$3._1;
    nodes = _nodes;
    edges = _edges;
    break _L;
  }
  return _M0MP311vicTop_2dcw10vsql_2dmbt7analyze10DepsReport10DepsReport(statements, nodes, edges);
}
function _M0MP311vicTop_2dcw10vsql_2dmbt7analyze11LintFinding11LintFinding(code, level, line, message) {
  return new _M0TP311vicTop_2dcw10vsql_2dmbt7analyze11LintFinding(code, level, line, message);
}
function _M0FP311vicTop_2dcw10vsql_2dmbt7analyze13ann__findings(doc) {
  const out = new _M0TPB5ArrayGRP311vicTop_2dcw10vsql_2dmbt7analyze11LintFindingE([], 0);
  const _bind = doc.transforms;
  const _bind$2 = _bind.len;
  const _bind$3 = _bind.buf;
  let _tmp = 0;
  while (true) {
    const _ = _tmp;
    if (_ < _bind$2) {
      const t = _bind$3[_];
      let e;
      _L: {
        _L$2: {
          const _bind$4 = _M0FP311vicTop_2dcw10vsql_2dmbt4core22parse__transform__spec(t.spec, t.line);
          if (_bind$4.$tag === 1) {
          } else {
            const _Err = _bind$4;
            const _e = _Err._0;
            e = _e;
            break _L$2;
          }
          break _L;
        }
        _M0MPC15array5Array4pushGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(out, _M0MP311vicTop_2dcw10vsql_2dmbt7analyze11LintFinding11LintFinding(e.code, "error", e.line, e.message));
      }
      _tmp = _ + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  const _bind$4 = doc.sinks;
  const _bind$5 = _bind$4.len;
  const _bind$6 = _bind$4.buf;
  let _tmp$2 = 0;
  while (true) {
    const _ = _tmp$2;
    if (_ < _bind$5) {
      const s = _bind$6[_];
      let e;
      _L: {
        _L$2: {
          const _bind$7 = _M0FP311vicTop_2dcw10vsql_2dmbt4core17parse__sink__spec(s.spec, s.line);
          if (_bind$7.$tag === 1) {
          } else {
            const _Err = _bind$7;
            const _e = _Err._0;
            e = _e;
            break _L$2;
          }
          break _L;
        }
        _M0MPC15array5Array4pushGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(out, _M0MP311vicTop_2dcw10vsql_2dmbt7analyze11LintFinding11LintFinding(e.code, "error", e.line, e.message));
      }
      _tmp$2 = _ + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  const _bind$7 = doc.segments;
  const _bind$8 = _bind$7.len;
  const _bind$9 = _bind$7.buf;
  let _tmp$3 = 0;
  while (true) {
    const _ = _tmp$3;
    if (_ < _bind$8) {
      const seg = _bind$9[_];
      let line;
      let name;
      _L: {
        _L$2: {
          if (seg.$tag === 13) {
            const _Dialect = seg;
            const _name = _Dialect._0;
            const _line = _Dialect._1;
            line = _line;
            name = _name;
            break _L$2;
          }
          break _L;
        }
        let e;
        _L$3: {
          _L$4: {
            let normalized;
            _L$5: {
              const _bind$10 = _M0FP311vicTop_2dcw10vsql_2dmbt4core20parse__dialect__spec(name, line);
              if (_bind$10.$tag === 1) {
                const _Ok = _bind$10;
                const _normalized = _Ok._0;
                normalized = _normalized;
                break _L$5;
              } else {
                const _Err = _bind$10;
                const _e = _Err._0;
                e = _e;
                break _L$4;
              }
            }
            if (!(normalized === "spark" || normalized === "pg")) {
              _M0MPC15array5Array4pushGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(out, _M0MP311vicTop_2dcw10vsql_2dmbt7analyze11LintFinding11LintFinding("W_DIALECT_UNSUPPORTED", "warning", line, `--@dialect ${normalized} has no renderer in this repo (Clip-side only)`));
            }
            break _L$3;
          }
          _M0MPC15array5Array4pushGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(out, _M0MP311vicTop_2dcw10vsql_2dmbt7analyze11LintFinding11LintFinding(e.code, "error", e.line, e.message));
        }
      }
      _tmp$3 = _ + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  const t_attached = new _M0TPB8MutLocalGiE(0);
  const s_attached = new _M0TPB8MutLocalGiE(0);
  const d_attached = new _M0TPB8MutLocalGiE(0);
  const _bind$10 = doc.doc_segs;
  const _bind$11 = _bind$10.len;
  const _bind$12 = _bind$10.buf;
  let _tmp$4 = 0;
  while (true) {
    const _ = _tmp$4;
    if (_ < _bind$11) {
      const seg = _bind$12[_];
      t_attached.val = t_attached.val + _M0MPC15array5Array6lengthGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(seg.transforms) | 0;
      s_attached.val = s_attached.val + _M0MPC15array5Array6lengthGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(seg.sinks) | 0;
      if (_M0IP016_24default__implPB2Eq10not__equalGsE(seg.dialect, "")) {
        d_attached.val = d_attached.val + 1 | 0;
      }
      _tmp$4 = _ + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  if (_M0MPC15array5Array6lengthGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(doc.transforms) > t_attached.val || _M0MPC15array5Array6lengthGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(doc.sinks) > s_attached.val) {
    _M0MPC15array5Array4pushGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(out, _M0MP311vicTop_2dcw10vsql_2dmbt7analyze11LintFinding11LintFinding("E_DANGLING_MODIFIER", "error", 0, "transform/sink annotations attach to no segment"));
  }
  if (_M0MPC15array5Array6lengthGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(doc.dialects) > d_attached.val) {
    if (d_attached.val === 0) {
      _M0MPC15array5Array4pushGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(out, _M0MP311vicTop_2dcw10vsql_2dmbt7analyze11LintFinding11LintFinding("E_DANGLING_MODIFIER", "error", 0, "--@dialect attaches to no segment"));
    } else {
      _M0MPC15array5Array4pushGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(out, _M0MP311vicTop_2dcw10vsql_2dmbt7analyze11LintFinding11LintFinding("W_MULTI_DIALECT", "warning", 0, "multiple --@dialect on one segment"));
    }
  }
  return out;
}
function _M0FP311vicTop_2dcw10vsql_2dmbt7analyze11append__all(list, more) {
  const _bind = more.len;
  const _bind$2 = more.buf;
  let _tmp = 0;
  while (true) {
    const _ = _tmp;
    if (_ < _bind) {
      const m = _bind$2[_];
      _M0MPC15array5Array4pushGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(list, m);
      _tmp = _ + 1 | 0;
      continue;
    } else {
      return;
    }
  }
}
function _M0FP311vicTop_2dcw10vsql_2dmbt7analyze21check__spec__findings(doc) {
  const out = new _M0TPB5ArrayGRP311vicTop_2dcw10vsql_2dmbt7analyze11LintFindingE([], 0);
  const _bind = doc.checks;
  const _bind$2 = _bind.len;
  const _bind$3 = _bind.buf;
  let _tmp = 0;
  while (true) {
    const _ = _tmp;
    if (_ < _bind$2) {
      const c = _bind$3[_];
      const _bind$4 = c.codes;
      const _bind$5 = _bind$4.len;
      const _bind$6 = _bind$4.buf;
      let _tmp$2 = 0;
      while (true) {
        const _$2 = _tmp$2;
        if (_$2 < _bind$5) {
          const code = _bind$6[_$2];
          const msg = code === "E_CHECK_PARAM" ? `--@check option is not recognized (only \`k=v\` options and \`skip\` are allowed): ${c.spec}` : code === "E_CHECK_INT" ? `--@check \`min\` / \`max\` / \`wait.interval\` / \`wait.timeout\` must be non-negative integers: ${c.spec}` : code === "E_CHECK_CONFLICT" ? `--@check has incompatible options: ${c.spec}` : `--@check spec is invalid (${code}): ${c.spec}`;
          _M0MPC15array5Array4pushGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(out, _M0MP311vicTop_2dcw10vsql_2dmbt7analyze11LintFinding11LintFinding(code, "error", c.line, msg));
          _tmp$2 = _$2 + 1 | 0;
          continue;
        } else {
          break;
        }
      }
      _tmp = _ + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  return out;
}
function _M0FP311vicTop_2dcw10vsql_2dmbt7analyze16find__all__words(text, word) {
  const tl = _M0MPC16string6String9to__lower(text);
  return _M0FP311vicTop_2dcw10vsql_2dmbt7analyze20find__all__words__in(tl, _M0MPC16string6String9to__lower(word));
}
function _M0FP311vicTop_2dcw10vsql_2dmbt7analyze10find__word(text, word) {
  const all = _M0FP311vicTop_2dcw10vsql_2dmbt7analyze16find__all__words(text, word);
  return _M0MPC15array5Array6lengthGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(all) === 0 ? undefined : _M0MPC15array5Array2atGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(all, 0);
}
function _M0FP311vicTop_2dcw10vsql_2dmbt7analyze15line__has__word(text, w) {
  return _M0IP016_24default__implPB2Eq10not__equalGOUiiEE(_M0FP311vicTop_2dcw10vsql_2dmbt7analyze10find__word(text, w), undefined);
}
function _M0FP311vicTop_2dcw10vsql_2dmbt7analyze19dangerous__findings(rendered) {
  const out = new _M0TPB5ArrayGRP311vicTop_2dcw10vsql_2dmbt7analyze11LintFindingE([], 0);
  const lines = _M0FP311vicTop_2dcw10vsql_2dmbt7analyze17split__sql__lines(rendered);
  const st = new _M0TPB8MutLocalGRP311vicTop_2dcw10vsql_2dmbt4core12SqlScanStateE(_M0MP311vicTop_2dcw10vsql_2dmbt4core12SqlScanState7initial());
  const _bind = lines.len;
  const _bind$2 = lines.buf;
  let _tmp = 0;
  while (true) {
    const _ = _tmp;
    if (_ < _bind) {
      const l = _bind$2[_];
      _L: {
        const in_data = _M0MP311vicTop_2dcw10vsql_2dmbt4core12SqlScanState16in__data__region(st.val);
        let code;
        let next;
        _L$2: {
          const _bind$3 = _M0FP311vicTop_2dcw10vsql_2dmbt4core15scan__sql__line(l.text, st.val);
          const _code = _bind$3._0;
          const _next = _bind$3._1;
          code = _code;
          next = _next;
          break _L$2;
        }
        st.val = next;
        if (in_data) {
          break _L;
        }
        if (_M0FP311vicTop_2dcw10vsql_2dmbt7analyze15line__has__word(code, "DROP")) {
          _M0MPC15array5Array4pushGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(out, _M0MP311vicTop_2dcw10vsql_2dmbt7analyze11LintFinding11LintFinding("W_DANGEROUS", "warning", l.line, `dangerous statement: DROP at line ${_M0MPC13int3Int18to__string_2einner(l.line, 10)}`));
        }
        if (_M0FP311vicTop_2dcw10vsql_2dmbt7analyze15line__has__word(code, "TRUNCATE")) {
          _M0MPC15array5Array4pushGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(out, _M0MP311vicTop_2dcw10vsql_2dmbt7analyze11LintFinding11LintFinding("W_DANGEROUS", "warning", l.line, `dangerous statement: TRUNCATE at line ${_M0MPC13int3Int18to__string_2einner(l.line, 10)}`));
        }
        if (_M0FP311vicTop_2dcw10vsql_2dmbt7analyze15line__has__word(code, "DELETE")) {
          _M0MPC15array5Array4pushGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(out, _M0MP311vicTop_2dcw10vsql_2dmbt7analyze11LintFinding11LintFinding("W_DANGEROUS", "warning", l.line, `dangerous statement: DELETE at line ${_M0MPC13int3Int18to__string_2einner(l.line, 10)}`));
        }
        if (_M0FP311vicTop_2dcw10vsql_2dmbt7analyze15line__has__word(code, "ALTER")) {
          _M0MPC15array5Array4pushGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(out, _M0MP311vicTop_2dcw10vsql_2dmbt7analyze11LintFinding11LintFinding("W_DANGEROUS", "warning", l.line, `dangerous statement: ALTER at line ${_M0MPC13int3Int18to__string_2einner(l.line, 10)}`));
        }
        break _L;
      }
      _tmp = _ + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  return out;
}
function _M0FP311vicTop_2dcw10vsql_2dmbt7analyze25dangling__after__findings(doc) {
  const out = new _M0TPB5ArrayGRP311vicTop_2dcw10vsql_2dmbt7analyze11LintFindingE([], 0);
  const _bind = doc.afters;
  const _bind$2 = _bind.len;
  const _bind$3 = _bind.buf;
  let _tmp = 0;
  while (true) {
    const _ = _tmp;
    if (_ < _bind$2) {
      const a = _bind$3[_];
      const attached = new _M0TPB8MutLocalGbE(false);
      const _bind$4 = doc.doc_segs;
      const _bind$5 = _bind$4.len;
      const _bind$6 = _bind$4.buf;
      let _tmp$2 = 0;
      while (true) {
        const _$2 = _tmp$2;
        if (_$2 < _bind$5) {
          const s = _bind$6[_$2];
          const _bind$7 = s.afters;
          const _bind$8 = _bind$7.len;
          const _bind$9 = _bind$7.buf;
          let _tmp$3 = 0;
          while (true) {
            const _$3 = _tmp$3;
            if (_$3 < _bind$8) {
              const sa = _bind$9[_$3];
              if (sa.line === a.line && sa.file === a.file) {
                attached.val = true;
              }
              _tmp$3 = _$3 + 1 | 0;
              continue;
            } else {
              break;
            }
          }
          _tmp$2 = _$2 + 1 | 0;
          continue;
        } else {
          break;
        }
      }
      if (!attached.val) {
        _M0MPC15array5Array4pushGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(out, _M0MP311vicTop_2dcw10vsql_2dmbt7analyze11LintFinding11LintFinding("W_DANGLING_AFTER", "warning", a.line, `--@after ${a.file} attaches to no segment (dangling)`));
      }
      _tmp = _ + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  return out;
}
function _M0FP311vicTop_2dcw10vsql_2dmbt7analyze20full__scan__findings(rendered) {
  const out = new _M0TPB5ArrayGRP311vicTop_2dcw10vsql_2dmbt7analyze11LintFindingE([], 0);
  const r = _M0FP311vicTop_2dcw10vsql_2dmbt7analyze13extract__deps(rendered);
  const _bind = r.statements;
  const _bind$2 = _bind.len;
  const _bind$3 = _bind.buf;
  let _tmp = 0;
  while (true) {
    const _ = _tmp;
    if (_ < _bind$2) {
      const s = _bind$3[_];
      if (s.full_table_scan) {
        _M0MPC15array5Array4pushGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(out, _M0MP311vicTop_2dcw10vsql_2dmbt7analyze11LintFinding11LintFinding("W_FULL_TABLE_SCAN", "warning", s.start_line, "statement reads a table without a partition-like predicate (dt/ds/pt)"));
      }
      const _bind$4 = s.dynamic_reads;
      const _bind$5 = _bind$4.len;
      const _bind$6 = _bind$4.buf;
      let _tmp$2 = 0;
      while (true) {
        const _$2 = _tmp$2;
        if (_$2 < _bind$5) {
          const d = _bind$6[_$2];
          _M0MPC15array5Array4pushGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(out, _M0MP311vicTop_2dcw10vsql_2dmbt7analyze11LintFinding11LintFinding("W_DYNAMIC_TABLE", "warning", s.start_line, `dynamic table placeholder ${d} — dependency graph may miss edges (render before deps)`));
          _tmp$2 = _$2 + 1 | 0;
          continue;
        } else {
          break;
        }
      }
      _tmp = _ + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  return out;
}
function _M0FP311vicTop_2dcw10vsql_2dmbt7analyze14loop__findings(doc) {
  const out = new _M0TPB5ArrayGRP311vicTop_2dcw10vsql_2dmbt7analyze11LintFindingE([], 0);
  const open = new _M0TPB8MutLocalGiE(0);
  const _bind = doc.segments;
  const _bind$2 = _bind.len;
  const _bind$3 = _bind.buf;
  let _tmp = 0;
  while (true) {
    const _ = _tmp;
    if (_ < _bind$2) {
      const seg = _bind$3[_];
      let _raw;
      let line;
      _L: {
        _L$2: {
          let line$2;
          let _start;
          let name;
          let _end;
          let _raw$2;
          _L$3: {
            _L$4: {
              switch (seg.$tag) {
                case 5: {
                  const _LoopStart = seg;
                  const _name = _LoopStart._0;
                  const __start = _LoopStart._1;
                  const __end = _LoopStart._2;
                  const _line = _LoopStart._3;
                  const __raw = _LoopStart._4;
                  line$2 = _line;
                  _start = __start;
                  name = _name;
                  _end = __end;
                  _raw$2 = __raw;
                  break _L$4;
                }
                case 6: {
                  const _LoopEnd = seg;
                  const __raw$2 = _LoopEnd._0;
                  const _line$2 = _LoopEnd._1;
                  _raw = __raw$2;
                  line = _line$2;
                  break _L$2;
                }
              }
              break _L$3;
            }
            open.val = open.val + 1 | 0;
          }
          break _L;
        }
        if (open.val > 0) {
          open.val = open.val - 1 | 0;
        } else {
          _M0MPC15array5Array4pushGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(out, _M0MP311vicTop_2dcw10vsql_2dmbt7analyze11LintFinding11LintFinding("E_LOOP_DANGLING", "error", line, "--@endloop has no matching --@loop"));
        }
      }
      _tmp = _ + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  const _bind$4 = doc.loops;
  const _bind$5 = _bind$4.len;
  const _bind$6 = _bind$4.buf;
  let _tmp$2 = 0;
  while (true) {
    const _ = _tmp$2;
    if (_ < _bind$5) {
      const l = _bind$6[_];
      if (l.end_line === -1) {
        _M0MPC15array5Array4pushGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(out, _M0MP311vicTop_2dcw10vsql_2dmbt7analyze11LintFinding11LintFinding("E_LOOP_UNCLOSED", "error", l.line, `loop \`${l.name}\` opened at line ${_M0MPC13int3Int18to__string_2einner(l.line, 10)} is not closed with --@endloop`));
      }
      _tmp$2 = _ + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  return out;
}
function _M0FP311vicTop_2dcw10vsql_2dmbt7analyze7dep__in(tables, table) {
  const _bind = tables.len;
  const _bind$2 = tables.buf;
  let _tmp = 0;
  while (true) {
    const _ = _tmp;
    if (_ < _bind) {
      const t = _bind$2[_];
      if (t === table) {
        return true;
      }
      _tmp = _ + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  return false;
}
function _M0FP311vicTop_2dcw10vsql_2dmbt7analyze18loop__binding__var(doc, name) {
  const _bind = doc.loops;
  const _bind$2 = _bind.len;
  const _bind$3 = _bind.buf;
  let _tmp = 0;
  while (true) {
    const _ = _tmp;
    if (_ < _bind$2) {
      const lp = _bind$3[_];
      if (lp.name === name) {
        if (!_M0MPC16string6String9is__empty(lp.loop_var)) {
          return lp.loop_var;
        }
        return lp.name;
      }
      _tmp = _ + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  return name;
}
function _M0FP311vicTop_2dcw10vsql_2dmbt7analyze15deps__stmts__of(seg) {
  return seg.kind === "block" ? (seg.stmts > 0 ? 1 : 0) : seg.stmts;
}
function _M0FP311vicTop_2dcw10vsql_2dmbt7analyze18seg__reads__writes(doc, rendered) {
  const deps = _M0FP311vicTop_2dcw10vsql_2dmbt7analyze13extract__deps(rendered);
  const seg_reads = new _M0TPB5ArrayGRPB5ArrayGsEE([], 0);
  const seg_writes = new _M0TPB5ArrayGRPB5ArrayGsEE([], 0);
  const cursor = new _M0TPB8MutLocalGiE(0);
  const _bind = doc.doc_segs;
  const _bind$2 = _bind.len;
  const _bind$3 = _bind.buf;
  let _tmp = 0;
  while (true) {
    const _ = _tmp;
    if (_ < _bind$2) {
      const seg = _bind$3[_];
      const reads = new _M0TPB5ArrayGsE([], 0);
      const writes = new _M0TPB5ArrayGsE([], 0);
      const c = new _M0TPB8MutLocalGiE(0);
      const want = _M0FP311vicTop_2dcw10vsql_2dmbt7analyze15deps__stmts__of(seg);
      while (true) {
        if (c.val < want && cursor.val < _M0MPC15array5Array6lengthGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(deps.statements)) {
          const st = _M0MPC15array5Array2atGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(deps.statements, cursor.val);
          const _bind$4 = st.reads;
          const _bind$5 = _bind$4.len;
          const _bind$6 = _bind$4.buf;
          let _tmp$2 = 0;
          while (true) {
            const _$2 = _tmp$2;
            if (_$2 < _bind$5) {
              const e = _bind$6[_$2];
              if (!_M0FP311vicTop_2dcw10vsql_2dmbt7analyze7dep__in(reads, e.table)) {
                _M0MPC15array5Array4pushGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(reads, e.table);
              }
              _tmp$2 = _$2 + 1 | 0;
              continue;
            } else {
              break;
            }
          }
          const _bind$7 = st.writes;
          const _bind$8 = _bind$7.len;
          const _bind$9 = _bind$7.buf;
          let _tmp$3 = 0;
          while (true) {
            const _$2 = _tmp$3;
            if (_$2 < _bind$8) {
              const e = _bind$9[_$2];
              if (!_M0FP311vicTop_2dcw10vsql_2dmbt7analyze7dep__in(writes, e.table)) {
                _M0MPC15array5Array4pushGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(writes, e.table);
              }
              _tmp$3 = _$2 + 1 | 0;
              continue;
            } else {
              break;
            }
          }
          cursor.val = cursor.val + 1 | 0;
          c.val = c.val + 1 | 0;
          continue;
        } else {
          break;
        }
      }
      _M0MPC15array5Array4pushGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(seg_reads, reads);
      _M0MPC15array5Array4pushGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(seg_writes, writes);
      _tmp = _ + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  return { _0: seg_reads, _1: seg_writes };
}
function _M0FP311vicTop_2dcw10vsql_2dmbt7analyze20loop__save__findings(doc, rendered) {
  const out = new _M0TPB5ArrayGRP311vicTop_2dcw10vsql_2dmbt7analyze11LintFindingE([], 0);
  const named = new _M0TPB5ArrayGsE([], 0);
  const _bind = doc.doc_segs;
  const _bind$2 = _bind.len;
  const _bind$3 = _bind.buf;
  let _tmp = 0;
  while (true) {
    const _ = _tmp;
    if (_ < _bind$2) {
      const seg = _bind$3[_];
      if (seg.kind === "sql" && !_M0MPC16string6String9is__empty(seg.name)) {
        if (_M0FP311vicTop_2dcw10vsql_2dmbt7analyze7dep__in(named, seg.name)) {
          _M0MPC15array5Array4pushGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(out, _M0MP311vicTop_2dcw10vsql_2dmbt7analyze11LintFinding11LintFinding("E_SQL_DUP", "error", seg.line, `duplicate @sql name: ${seg.name}`));
        } else {
          _M0MPC15array5Array4pushGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(named, seg.name);
        }
      }
      _tmp = _ + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  const _bind$4 = doc.loops;
  const _bind$5 = _bind$4.len;
  const _bind$6 = _bind$4.buf;
  let _tmp$2 = 0;
  while (true) {
    const _ = _tmp$2;
    if (_ < _bind$5) {
      const lp = _bind$6[_];
      if (_M0FP311vicTop_2dcw10vsql_2dmbt4core24is__loop__bound__literal(lp.start) && _M0FP311vicTop_2dcw10vsql_2dmbt4core24is__loop__bound__literal(lp.end)) {
        let over;
        let c;
        _L: {
          _L$2: {
            const _bind$7 = _M0FP311vicTop_2dcw10vsql_2dmbt4core21loop__instance__count(lp.start, lp.end);
            if (_bind$7 === undefined) {
              over = true;
            } else {
              const _Some = _bind$7;
              const _c = _Some;
              c = _c;
              break _L$2;
            }
            break _L;
          }
          over = BigInt.asIntN(64, c) > BigInt.asIntN(64, 5000n);
        }
        if (over) {
          _M0MPC15array5Array4pushGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(out, _M0MP311vicTop_2dcw10vsql_2dmbt7analyze11LintFinding11LintFinding("E_LOOP_LIMIT", "error", lp.line, `loop instances exceed the 5000 dynamic cap: ${lp.start}..${lp.end}`));
        }
      }
      const reported = new _M0TPB5ArrayGsE([], 0);
      const _bind$7 = _M0FP311vicTop_2dcw10vsql_2dmbt4core13render__sites(lp.parallel_work_id);
      const _bind$8 = _bind$7.len;
      const _bind$9 = _bind$7.buf;
      let _tmp$3 = 0;
      while (true) {
        const _$2 = _tmp$3;
        if (_$2 < _bind$8) {
          const r = _bind$9[_$2];
          _L: {
            const ref_name = _M0MPC16string10StringView9to__owned(_M0MPC16string6String4trim(r, undefined));
            if (!_M0FP311vicTop_2dcw10vsql_2dmbt4core9is__ident(ref_name) || _M0FP311vicTop_2dcw10vsql_2dmbt7analyze7dep__in(reported, ref_name)) {
              break _L;
            }
            const defined = new _M0TPB8MutLocalGbE(false);
            const _bind$10 = doc.vars;
            const _bind$11 = _bind$10.len;
            const _bind$12 = _bind$10.buf;
            let _tmp$4 = 0;
            while (true) {
              const _$3 = _tmp$4;
              if (_$3 < _bind$11) {
                const _foreach_element = _bind$12[_$3];
                let vn;
                let _v;
                _L$2: {
                  const _vn = _foreach_element._0;
                  const __v = _foreach_element._1;
                  vn = _vn;
                  _v = __v;
                  break _L$2;
                }
                if (vn === ref_name) {
                  defined.val = true;
                }
                _tmp$4 = _$3 + 1 | 0;
                continue;
              } else {
                break;
              }
            }
            if (!defined.val) {
              _M0MPC15array5Array4pushGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(reported, ref_name);
              _M0MPC15array5Array4pushGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(out, _M0MP311vicTop_2dcw10vsql_2dmbt7analyze11LintFinding11LintFinding("E_PARALLEL_VAR", "error", lp.line, `parallel_work_id references undefined variable: ${ref_name}`));
            }
            break _L;
          }
          _tmp$3 = _$2 + 1 | 0;
          continue;
        } else {
          break;
        }
      }
      _tmp$2 = _ + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  let _seg_reads;
  let seg_writes;
  _L: {
    const _bind$7 = _M0FP311vicTop_2dcw10vsql_2dmbt7analyze18seg__reads__writes(doc, rendered);
    const __seg_reads = _bind$7._0;
    const _seg_writes = _bind$7._1;
    _seg_reads = __seg_reads;
    seg_writes = _seg_writes;
    break _L;
  }
  const prev_end = new _M0TPB8MutLocalGiE(0);
  const idx = new _M0TPB8MutLocalGiE(0);
  const _bind$7 = doc.doc_segs;
  const _bind$8 = _bind$7.len;
  const _bind$9 = _bind$7.buf;
  let _tmp$3 = 0;
  while (true) {
    const _ = _tmp$3;
    if (_ < _bind$8) {
      const seg = _bind$9[_];
      if (seg.kind === "block") {
        const _bind$10 = doc.saves;
        const _bind$11 = _bind$10.len;
        const _bind$12 = _bind$10.buf;
        let _tmp$4 = 0;
        while (true) {
          const _$2 = _tmp$4;
          if (_$2 < _bind$11) {
            const sv = _bind$12[_$2];
            if (sv.line > prev_end.val && (sv.line < seg.line && _M0MPC15array5Array6lengthGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(_M0MPC15array5Array2atGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(seg_writes, idx.val)) === 0)) {
              _M0MPC15array5Array4pushGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(out, _M0MP311vicTop_2dcw10vsql_2dmbt7analyze11LintFinding11LintFinding("E_SAVE_NO_WRITE", "error", sv.line, `--@save attached to a block with no write statement: ${sv.path}`));
            }
            _tmp$4 = _$2 + 1 | 0;
            continue;
          } else {
            break;
          }
        }
      }
      if (seg.kind === "loop" && _M0IP016_24default__implPB2Eq10not__equalGsE(seg.name, "")) {
        const dollar_i = 36;
        const dollar = _M0MPC16option6Option10unwrap__orGcE(_M0MPC13int3Int8to__char(dollar_i), 36);
        const bound = _M0FP311vicTop_2dcw10vsql_2dmbt7analyze18loop__binding__var(doc, seg.name);
        const placeholder = `${_M0IPC14char4CharPB4Show10to__string(dollar)}{${bound}}`;
        const loop_mode = new _M0TPB8MutLocalGsE("");
        const _bind$10 = doc.loops;
        const _bind$11 = _bind$10.len;
        const _bind$12 = _bind$10.buf;
        let _tmp$4 = 0;
        while (true) {
          const _$2 = _tmp$4;
          if (_$2 < _bind$11) {
            const lp = _bind$12[_$2];
            if (lp.name === seg.name) {
              loop_mode.val = lp.mode;
            }
            _tmp$4 = _$2 + 1 | 0;
            continue;
          } else {
            break;
          }
        }
        const _bind$13 = doc.saves;
        const _bind$14 = _bind$13.len;
        const _bind$15 = _bind$13.buf;
        let _tmp$5 = 0;
        while (true) {
          const _$2 = _tmp$5;
          if (_$2 < _bind$14) {
            const sv = _bind$15[_$2];
            if (sv.line >= seg.line && sv.line <= seg.end_line) {
              if (sv.kind === "dir") {
                if (_M0IP016_24default__implPB2Eq10not__equalGsE(loop_mode.val, "static")) {
                  _M0MPC15array5Array4pushGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(out, _M0MP311vicTop_2dcw10vsql_2dmbt7analyze11LintFinding11LintFinding("E_SAVE_DIR_LOOP", "error", sv.line, `save dir form inside dynamic loop \`${seg.name}\` has no compile-time iteration value; use the quoted full-path form with \`${bound}\` instead`));
                }
              } else {
                if (!_M0MPC16string6String8contains(sv.path, new _M0TPC16string10StringView(placeholder, 0, placeholder.length))) {
                  _M0MPC15array5Array4pushGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(out, _M0MP311vicTop_2dcw10vsql_2dmbt7analyze11LintFinding11LintFinding("E_SAVE_LOOP_FIXED", "error", sv.line, `--@save inside loop \`${seg.name}\` must reference its iteration variable \`${bound}\` in the path: ${sv.path}`));
                }
              }
            }
            _tmp$5 = _$2 + 1 | 0;
            continue;
          } else {
            break;
          }
        }
      }
      prev_end.val = seg.end_line;
      idx.val = idx.val + 1 | 0;
      _tmp$3 = _ + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  return out;
}
function _M0FP311vicTop_2dcw10vsql_2dmbt7analyze29missing__annotation__findings(doc, rendered) {
  const out = new _M0TPB5ArrayGRP311vicTop_2dcw10vsql_2dmbt7analyze11LintFindingE([], 0);
  const v0 = _M0MPC15array5Array6lengthGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(doc.vars) === 0;
  const v1 = _M0MPC15array5Array6lengthGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(doc.checks) === 0;
  const v2 = _M0MPC15array5Array6lengthGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(doc.includes) === 0;
  const v3 = _M0MPC15array5Array6lengthGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(doc.saves) === 0;
  const v4 = _M0MPC15array5Array6lengthGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(doc.loops) === 0;
  const v5 = _M0MPC15array5Array6lengthGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(doc.afters) === 0;
  const v6 = _M0MPC15array5Array6lengthGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(doc.transforms) === 0;
  const v7 = _M0MPC15array5Array6lengthGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(doc.sinks) === 0;
  const v8 = _M0MPC15array5Array6lengthGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(doc.dialects) === 0;
  const v9 = _M0MPC15array5Array6lengthGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(doc.render_decls) === 0;
  const has_block = new _M0TPB8MutLocalGbE(false);
  const _bind = doc.doc_segs;
  const _bind$2 = _bind.len;
  const _bind$3 = _bind.buf;
  let _tmp = 0;
  while (true) {
    const _ = _tmp;
    if (_ < _bind$2) {
      const seg = _bind$3[_];
      if (seg.kind === "block") {
        has_block.val = true;
      }
      _tmp = _ + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  const has_sql_seg = new _M0TPB8MutLocalGbE(false);
  const _bind$4 = doc.segments;
  const _bind$5 = _bind$4.len;
  const _bind$6 = _bind$4.buf;
  let _tmp$2 = 0;
  while (true) {
    const _ = _tmp$2;
    if (_ < _bind$5) {
      const seg = _bind$6[_];
      if (seg.$tag === 2) {
        has_sql_seg.val = true;
      }
      _tmp$2 = _ + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  const none = v0 && (v1 && (v2 && (v3 && (v4 && (v5 && (v6 && (v7 && (v8 && (v9 && (!has_block.val && !has_sql_seg.val))))))))));
  if (!none) {
    return out;
  }
  const lines = _M0FP311vicTop_2dcw10vsql_2dmbt7analyze17split__sql__lines(rendered);
  const has_sql = new _M0TPB8MutLocalGbE(false);
  const st = new _M0TPB8MutLocalGRP311vicTop_2dcw10vsql_2dmbt4core12SqlScanStateE(_M0MP311vicTop_2dcw10vsql_2dmbt4core12SqlScanState7initial());
  const _bind$7 = lines.len;
  const _bind$8 = lines.buf;
  let _tmp$3 = 0;
  while (true) {
    const _ = _tmp$3;
    if (_ < _bind$7) {
      const l = _bind$8[_];
      let code;
      let next;
      _L: {
        const _bind$9 = _M0FP311vicTop_2dcw10vsql_2dmbt4core15scan__sql__line(l.text, st.val);
        const _code = _bind$9._0;
        const _next = _bind$9._1;
        code = _code;
        next = _next;
        break _L;
      }
      st.val = next;
      if (_M0FP311vicTop_2dcw10vsql_2dmbt7analyze15line__has__word(code, "SELECT")) {
        has_sql.val = true;
      }
      if (_M0FP311vicTop_2dcw10vsql_2dmbt7analyze15line__has__word(code, "INSERT")) {
        has_sql.val = true;
      }
      if (_M0FP311vicTop_2dcw10vsql_2dmbt7analyze15line__has__word(code, "CREATE")) {
        has_sql.val = true;
      }
      if (_M0FP311vicTop_2dcw10vsql_2dmbt7analyze15line__has__word(code, "WITH")) {
        has_sql.val = true;
      }
      _tmp$3 = _ + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  if (has_sql.val) {
    _M0MPC15array5Array4pushGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(out, _M0MP311vicTop_2dcw10vsql_2dmbt7analyze11LintFinding11LintFinding("W_MISSING_ANNOTATION", "warning", 1, "no vsql annotations (--@var/--@check/--@sql/--@save/--@loop/--@after/--@block/--@sink/--@transform/--@render) found; the document is treated as plain SQL"));
  }
  return out;
}
function _M0FP311vicTop_2dcw10vsql_2dmbt7analyze21no__segment__findings(doc) {
  const out = new _M0TPB5ArrayGRP311vicTop_2dcw10vsql_2dmbt7analyze11LintFindingE([], 0);
  if (_M0MPC15array5Array6lengthGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(doc.doc_segs) === 0) {
    _M0MPC15array5Array4pushGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(out, _M0MP311vicTop_2dcw10vsql_2dmbt7analyze11LintFinding11LintFinding("W_NO_SEGMENT", "warning", 1, "document produces no SQL segment (only annotations) — plan will be empty (Python E_NO_NODE counterpart)"));
  }
  return out;
}
function _M0FP311vicTop_2dcw10vsql_2dmbt7analyze20order__dep__findings(doc, rendered) {
  const out = new _M0TPB5ArrayGRP311vicTop_2dcw10vsql_2dmbt7analyze11LintFindingE([], 0);
  let seg_reads;
  let seg_writes;
  _L: {
    const _bind = _M0FP311vicTop_2dcw10vsql_2dmbt7analyze18seg__reads__writes(doc, rendered);
    const _seg_reads = _bind._0;
    const _seg_writes = _bind._1;
    seg_reads = _seg_reads;
    seg_writes = _seg_writes;
    break _L;
  }
  const n = _M0MPC15array5Array6lengthGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(seg_reads);
  const k = new _M0TPB8MutLocalGiE(0);
  while (true) {
    if ((k.val + 1 | 0) < n) {
      const _bind = _M0MPC15array5Array2atGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(seg_reads, k.val);
      const _bind$2 = _bind.len;
      const _bind$3 = _bind.buf;
      let _tmp = 0;
      while (true) {
        const _ = _tmp;
        if (_ < _bind$2) {
          const t = _bind$3[_];
          if (_M0FP311vicTop_2dcw10vsql_2dmbt7analyze7dep__in(_M0MPC15array5Array2atGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(seg_writes, k.val + 1 | 0), t)) {
            _M0MPC15array5Array4pushGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(out, _M0MP311vicTop_2dcw10vsql_2dmbt7analyze11LintFinding11LintFinding("E_ORDER_CONFLICT", "error", _M0MPC15array5Array2atGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(doc.doc_segs, k.val).line, `table read at segment ${_M0MPC13int3Int18to__string_2einner(k.val + 1 | 0, 10)} but written at segment ${_M0MPC13int3Int18to__string_2einner(k.val + 2 | 0, 10)}: ${t}`));
          }
          _tmp = _ + 1 | 0;
          continue;
        } else {
          break;
        }
      }
      k.val = k.val + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  if (_M0MPC15array5Array6lengthGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(doc.afters) === 0) {
    const all_writes = new _M0TPB5ArrayGsE([], 0);
    const _bind = seg_writes.len;
    const _bind$2 = seg_writes.buf;
    let _tmp = 0;
    while (true) {
      const _ = _tmp;
      if (_ < _bind) {
        const w = _bind$2[_];
        const _bind$3 = w.len;
        const _bind$4 = w.buf;
        let _tmp$2 = 0;
        while (true) {
          const _$2 = _tmp$2;
          if (_$2 < _bind$3) {
            const t = _bind$4[_$2];
            if (!_M0FP311vicTop_2dcw10vsql_2dmbt7analyze7dep__in(all_writes, t)) {
              _M0MPC15array5Array4pushGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(all_writes, t);
            }
            _tmp$2 = _$2 + 1 | 0;
            continue;
          } else {
            break;
          }
        }
        _tmp = _ + 1 | 0;
        continue;
      } else {
        break;
      }
    }
    const reported = new _M0TPB5ArrayGsE([], 0);
    const si = new _M0TPB8MutLocalGiE(0);
    const _bind$3 = seg_reads.len;
    const _bind$4 = seg_reads.buf;
    let _tmp$2 = 0;
    while (true) {
      const _ = _tmp$2;
      if (_ < _bind$3) {
        const reads = _bind$4[_];
        const _bind$5 = reads.len;
        const _bind$6 = reads.buf;
        let _tmp$3 = 0;
        while (true) {
          const _$2 = _tmp$3;
          if (_$2 < _bind$5) {
            const t = _bind$6[_$2];
            if (!_M0FP311vicTop_2dcw10vsql_2dmbt7analyze7dep__in(all_writes, t) && !_M0FP311vicTop_2dcw10vsql_2dmbt7analyze7dep__in(reported, t)) {
              _M0MPC15array5Array4pushGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(reported, t);
              _M0MPC15array5Array4pushGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(out, _M0MP311vicTop_2dcw10vsql_2dmbt7analyze11LintFinding11LintFinding("W_UNCOVERED_DEP", "warning", _M0MPC15array5Array2atGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(doc.doc_segs, si.val).line, `table read but not covered by --@after chain: ${t}`));
            }
            _tmp$3 = _$2 + 1 | 0;
            continue;
          } else {
            break;
          }
        }
        si.val = si.val + 1 | 0;
        _tmp$2 = _ + 1 | 0;
        continue;
      } else {
        break;
      }
    }
  }
  return out;
}
function _M0FP311vicTop_2dcw10vsql_2dmbt7analyze15code__lines__of(doc) {
  const out = new _M0TPB5ArrayGUsiEE([], 0);
  const st = new _M0TPB8MutLocalGRP311vicTop_2dcw10vsql_2dmbt4core12SqlScanStateE(_M0MP311vicTop_2dcw10vsql_2dmbt4core12SqlScanState7initial());
  const _bind = doc.segments;
  const _bind$2 = _bind.len;
  const _bind$3 = _bind.buf;
  let _tmp = 0;
  while (true) {
    const _ = _tmp;
    if (_ < _bind$2) {
      const seg = _bind$3[_];
      let t;
      let l;
      _L: {
        _L$2: {
          let l$2;
          let _s;
          let _n;
          let _e;
          let t$2;
          _L$3: {
            _L$4: {
              let l$3;
              let _spec;
              let t$3;
              _L$5: {
                _L$6: {
                  let t$4;
                  let l$4;
                  _L$7: {
                    _L$8: {
                      switch (seg.$tag) {
                        case 7: {
                          const _Raw = seg;
                          const _t = _Raw._0;
                          const _l = _Raw._1;
                          t$4 = _t;
                          l$4 = _l;
                          break _L$8;
                        }
                        case 1: {
                          const _Check = seg;
                          const __spec = _Check._0;
                          const _l$2 = _Check._1;
                          const _t$2 = _Check._2;
                          l$3 = _l$2;
                          _spec = __spec;
                          t$3 = _t$2;
                          break _L$6;
                        }
                        case 5: {
                          const _LoopStart = seg;
                          const __n = _LoopStart._0;
                          const __s = _LoopStart._1;
                          const __e = _LoopStart._2;
                          const _l$3 = _LoopStart._3;
                          const _t$3 = _LoopStart._4;
                          l$2 = _l$3;
                          _s = __s;
                          _n = __n;
                          _e = __e;
                          t$2 = _t$3;
                          break _L$4;
                        }
                        case 6: {
                          const _LoopEnd = seg;
                          const _t$4 = _LoopEnd._0;
                          const _l$4 = _LoopEnd._1;
                          t = _t$4;
                          l = _l$4;
                          break _L$2;
                        }
                      }
                      break _L$7;
                    }
                    const code = _M0FP311vicTop_2dcw10vsql_2dmbt4core15scan__sql__line(t$4, st.val);
                    st.val = code._1;
                    _M0MPC15array5Array4pushGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(out, { _0: code._0, _1: l$4 });
                  }
                  break _L$5;
                }
                _M0MPC15array5Array4pushGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(out, { _0: t$3, _1: l$3 });
              }
              break _L$3;
            }
            _M0MPC15array5Array4pushGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(out, { _0: t$2, _1: l$2 });
          }
          break _L;
        }
        _M0MPC15array5Array4pushGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(out, { _0: t, _1: l });
      }
      _tmp = _ + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  return out;
}
function _M0FP311vicTop_2dcw10vsql_2dmbt7analyze15is__ident__code(code) {
  return code >= 65 && code <= 90 || (code >= 97 && code <= 122 || (code >= 48 && code <= 57 || code === 95));
}
function _M0FP311vicTop_2dcw10vsql_2dmbt7analyze10slice__str(sv, start, end) {
  return _M0MPC16string10StringView9to__owned(_M0MPC16string6String21clamped__view_2einner(sv, start, end));
}
function _M0FP311vicTop_2dcw10vsql_2dmbt7analyze16each__subst__ref(text) {
  const out = new _M0TPB5ArrayGsE([], 0);
  const n = text.length;
  const i = new _M0TPB8MutLocalGiE(0);
  while (true) {
    if (i.val < n) {
      const _tmp = i.val;
      const c = _tmp >>> 0 < text.length ? text.charCodeAt(_tmp) : $oob();
      if (c === 36) {
        if ((i.val + 1 | 0) >= n) {
          i.val = i.val + 1 | 0;
          continue;
        }
        const _tmp$2 = i.val + 1 | 0;
        const c1 = _tmp$2 >>> 0 < text.length ? text.charCodeAt(_tmp$2) : $oob();
        if (c1 === 36) {
          i.val = i.val + 2 | 0;
          let _tmp$3;
          if (i.val < n) {
            const _tmp$4 = i.val;
            _tmp$3 = (_tmp$4 >>> 0 < text.length ? text.charCodeAt(_tmp$4) : $oob()) === 123;
          } else {
            _tmp$3 = false;
          }
          if (_tmp$3) {
            const m = new _M0TPB8MutLocalGiE(i.val + 1 | 0);
            while (true) {
              let _tmp$4;
              if (m.val < n) {
                const _tmp$5 = m.val;
                _tmp$4 = (_tmp$5 >>> 0 < text.length ? text.charCodeAt(_tmp$5) : $oob()) !== 125;
              } else {
                _tmp$4 = false;
              }
              if (_tmp$4) {
                m.val = m.val + 1 | 0;
                continue;
              } else {
                break;
              }
            }
            i.val = m.val < n ? m.val + 1 | 0 : n;
          }
          continue;
        }
        if (c1 === 123) {
          const j = new _M0TPB8MutLocalGiE(i.val + 2 | 0);
          while (true) {
            let _tmp$3;
            if (j.val < n) {
              const _tmp$4 = j.val;
              _tmp$3 = (_tmp$4 >>> 0 < text.length ? text.charCodeAt(_tmp$4) : $oob()) !== 125;
            } else {
              _tmp$3 = false;
            }
            if (_tmp$3) {
              j.val = j.val + 1 | 0;
              continue;
            } else {
              break;
            }
          }
          if (j.val >= n) {
            i.val = n;
            continue;
          }
          const name = _M0FP311vicTop_2dcw10vsql_2dmbt7analyze10slice__str(text, i.val + 2 | 0, j.val);
          _M0MPC15array5Array4pushGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(out, name);
          i.val = j.val + 1 | 0;
          continue;
        }
        const j = new _M0TPB8MutLocalGiE(i.val + 1 | 0);
        while (true) {
          let _tmp$3;
          if (j.val < n) {
            const _tmp$4 = j.val;
            _tmp$3 = _M0FP311vicTop_2dcw10vsql_2dmbt7analyze15is__ident__code(_tmp$4 >>> 0 < text.length ? text.charCodeAt(_tmp$4) : $oob());
          } else {
            _tmp$3 = false;
          }
          if (_tmp$3) {
            j.val = j.val + 1 | 0;
            continue;
          } else {
            break;
          }
        }
        if (j.val > (i.val + 1 | 0)) {
          let _tmp$3;
          if (j.val < n) {
            const _tmp$4 = j.val;
            _tmp$3 = (_tmp$4 >>> 0 < text.length ? text.charCodeAt(_tmp$4) : $oob()) === 36;
          } else {
            _tmp$3 = false;
          }
          if (_tmp$3) {
            const delim = _M0FP311vicTop_2dcw10vsql_2dmbt7analyze10slice__str(text, i.val, j.val + 1 | 0);
            const tail = _M0FP311vicTop_2dcw10vsql_2dmbt7analyze10slice__str(text, j.val + 1 | 0, n);
            let p;
            _L: {
              const _bind = _M0MPC16string6String4find(tail, new _M0TPC16string10StringView(delim, 0, delim.length));
              if (_bind === undefined) {
                i.val = j.val + 1 | 0;
                continue;
              } else {
                const _Some = _bind;
                const _p = _Some;
                p = _p;
                break _L;
              }
            }
            i.val = ((j.val + 1 | 0) + p | 0) + delim.length | 0;
            continue;
          }
          _M0MPC15array5Array4pushGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(out, _M0FP311vicTop_2dcw10vsql_2dmbt7analyze10slice__str(text, i.val + 1 | 0, j.val));
          i.val = j.val;
          continue;
        }
        i.val = i.val + 1 | 0;
        continue;
      }
      if (c === 123) {
        if ((i.val + 1 | 0) >= n) {
          i.val = i.val + 1 | 0;
          continue;
        }
        const _tmp$2 = i.val + 1 | 0;
        const c1 = _tmp$2 >>> 0 < text.length ? text.charCodeAt(_tmp$2) : $oob();
        if (c1 === 123) {
          i.val = i.val + 2 | 0;
          continue;
        }
        const j = new _M0TPB8MutLocalGiE(i.val + 1 | 0);
        while (true) {
          let _tmp$3;
          if (j.val < n) {
            const _tmp$4 = j.val;
            _tmp$3 = (_tmp$4 >>> 0 < text.length ? text.charCodeAt(_tmp$4) : $oob()) !== 125;
          } else {
            _tmp$3 = false;
          }
          if (_tmp$3) {
            j.val = j.val + 1 | 0;
            continue;
          } else {
            break;
          }
        }
        if (j.val >= n) {
          i.val = n;
          continue;
        }
        const name = _M0MPC16string10StringView9to__owned(_M0MPC16string6String4trim(_M0FP311vicTop_2dcw10vsql_2dmbt7analyze10slice__str(text, i.val + 1 | 0, j.val), undefined));
        if (_M0FP311vicTop_2dcw10vsql_2dmbt4core9is__ident(name) || _M0FP311vicTop_2dcw10vsql_2dmbt4core14is__date__expr(name)) {
          _M0MPC15array5Array4pushGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(out, name);
        }
        i.val = j.val + 1 | 0;
        continue;
      }
      i.val = i.val + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  return out;
}
function _M0FP311vicTop_2dcw10vsql_2dmbt7analyze13var__findings(doc) {
  const out = new _M0TPB5ArrayGRP311vicTop_2dcw10vsql_2dmbt7analyze11LintFindingE([], 0);
  const _bind = _M0FP311vicTop_2dcw10vsql_2dmbt7analyze15code__lines__of(doc);
  const _bind$2 = _bind.len;
  const _bind$3 = _bind.buf;
  let _tmp = 0;
  while (true) {
    const _ = _tmp;
    if (_ < _bind$2) {
      const pair = _bind$3[_];
      let text;
      let line;
      _L: {
        const _text = pair._0;
        const _line = pair._1;
        text = _text;
        line = _line;
        break _L;
      }
      const _bind$4 = _M0FP311vicTop_2dcw10vsql_2dmbt7analyze16each__subst__ref(text);
      const _bind$5 = _bind$4.len;
      const _bind$6 = _bind$4.buf;
      let _tmp$2 = 0;
      while (true) {
        const _$2 = _tmp$2;
        if (_$2 < _bind$5) {
          const name = _bind$6[_$2];
          const defined = _M0FP311vicTop_2dcw10vsql_2dmbt4core9find__var(doc.vars, name);
          const is_loop_var = new _M0TPB8MutLocalGbE(false);
          const _bind$7 = doc.loops;
          const _bind$8 = _bind$7.len;
          const _bind$9 = _bind$7.buf;
          let _tmp$3 = 0;
          while (true) {
            const _$3 = _tmp$3;
            if (_$3 < _bind$8) {
              const lp = _bind$9[_$3];
              if (lp.name === name || _M0IP016_24default__implPB2Eq10not__equalGsE(lp.loop_var, "") && lp.loop_var === name) {
                is_loop_var.val = true;
              }
              _tmp$3 = _$3 + 1 | 0;
              continue;
            } else {
              break;
            }
          }
          if (defined === undefined) {
            if (is_loop_var.val) {
            } else {
              if (_M0FP311vicTop_2dcw10vsql_2dmbt4core14is__date__expr(name)) {
                if (_M0FP311vicTop_2dcw10vsql_2dmbt4core22date__expr__base__name(name) === "run_date") {
                  const _bind$10 = _M0FP311vicTop_2dcw10vsql_2dmbt4core9find__var(doc.vars, "run_date");
                  if (_bind$10 === undefined) {
                    _M0MPC15array5Array4pushGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(out, _M0MP311vicTop_2dcw10vsql_2dmbt7analyze11LintFinding11LintFinding("W_DATE_WITHOUT_BIND", "warning", line, "run_date* expression without explicit `run_date <- run_date ;` binding; upper-layer pre-render may ignore, execution layer will reject"));
                  }
                }
              } else {
                if (_M0FP311vicTop_2dcw10vsql_2dmbt4core9is__ident(name)) {
                  _M0MPC15array5Array4pushGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(out, _M0MP311vicTop_2dcw10vsql_2dmbt7analyze11LintFinding11LintFinding("W_VAR_UNBOUND", "warning", line, `variable \`${name}\` is not bound by --@var (passes through to executor)`));
                }
              }
            }
          }
          _tmp$2 = _$2 + 1 | 0;
          continue;
        } else {
          break;
        }
      }
      _tmp = _ + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  return out;
}
function _M0FP311vicTop_2dcw10vsql_2dmbt7analyze19var__line__findings(doc) {
  const out = new _M0TPB5ArrayGRP311vicTop_2dcw10vsql_2dmbt7analyze11LintFindingE([], 0);
  const _bind = doc.var_line_deprecated;
  const _bind$2 = _bind.len;
  const _bind$3 = _bind.buf;
  let _tmp = 0;
  while (true) {
    const _ = _tmp;
    if (_ < _bind$2) {
      const line = _bind$3[_];
      _M0MPC15array5Array4pushGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(out, _M0MP311vicTop_2dcw10vsql_2dmbt7analyze11LintFinding11LintFinding("W_VAR_LINE_DEPRECATED", "warning", line, "--@var line form is deprecated; use the block form `--@var { NAME <- 'value' --}`"));
      _tmp = _ + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  return out;
}
function _M0MP311vicTop_2dcw10vsql_2dmbt7analyze10LintReport10LintReport(findings, errors, warnings) {
  return new _M0TP311vicTop_2dcw10vsql_2dmbt7analyze10LintReport(findings, errors, warnings);
}
function _M0FP311vicTop_2dcw10vsql_2dmbt7analyze4lint(doc, rendered) {
  const findings = new _M0TPB5ArrayGRP311vicTop_2dcw10vsql_2dmbt7analyze11LintFindingE([], 0);
  const f1 = _M0FP311vicTop_2dcw10vsql_2dmbt7analyze14loop__findings(doc);
  const f2 = _M0FP311vicTop_2dcw10vsql_2dmbt7analyze13var__findings(doc);
  const f3 = _M0FP311vicTop_2dcw10vsql_2dmbt7analyze19dangerous__findings(rendered);
  const f4 = _M0FP311vicTop_2dcw10vsql_2dmbt7analyze20full__scan__findings(rendered);
  const f5 = _M0FP311vicTop_2dcw10vsql_2dmbt7analyze29missing__annotation__findings(doc, rendered);
  const f6 = _M0FP311vicTop_2dcw10vsql_2dmbt7analyze25dangling__after__findings(doc);
  _M0FP311vicTop_2dcw10vsql_2dmbt7analyze11append__all(findings, f1);
  _M0FP311vicTop_2dcw10vsql_2dmbt7analyze11append__all(findings, f2);
  _M0FP311vicTop_2dcw10vsql_2dmbt7analyze11append__all(findings, f3);
  _M0FP311vicTop_2dcw10vsql_2dmbt7analyze11append__all(findings, f4);
  _M0FP311vicTop_2dcw10vsql_2dmbt7analyze11append__all(findings, f5);
  _M0FP311vicTop_2dcw10vsql_2dmbt7analyze11append__all(findings, f6);
  _M0FP311vicTop_2dcw10vsql_2dmbt7analyze11append__all(findings, _M0FP311vicTop_2dcw10vsql_2dmbt7analyze13ann__findings(doc));
  _M0FP311vicTop_2dcw10vsql_2dmbt7analyze11append__all(findings, _M0FP311vicTop_2dcw10vsql_2dmbt7analyze20order__dep__findings(doc, rendered));
  _M0FP311vicTop_2dcw10vsql_2dmbt7analyze11append__all(findings, _M0FP311vicTop_2dcw10vsql_2dmbt7analyze20loop__save__findings(doc, rendered));
  _M0FP311vicTop_2dcw10vsql_2dmbt7analyze11append__all(findings, _M0FP311vicTop_2dcw10vsql_2dmbt7analyze19var__line__findings(doc));
  _M0FP311vicTop_2dcw10vsql_2dmbt7analyze11append__all(findings, _M0FP311vicTop_2dcw10vsql_2dmbt7analyze21check__spec__findings(doc));
  _M0FP311vicTop_2dcw10vsql_2dmbt7analyze11append__all(findings, _M0FP311vicTop_2dcw10vsql_2dmbt7analyze21no__segment__findings(doc));
  const errors = new _M0TPB8MutLocalGiE(0);
  const warnings = new _M0TPB8MutLocalGiE(0);
  const _bind = findings.len;
  const _bind$2 = findings.buf;
  let _tmp = 0;
  while (true) {
    const _ = _tmp;
    if (_ < _bind) {
      const f = _bind$2[_];
      if (f.level === "error") {
        errors.val = errors.val + 1 | 0;
      } else {
        warnings.val = warnings.val + 1 | 0;
      }
      _tmp = _ + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  return _M0MP311vicTop_2dcw10vsql_2dmbt7analyze10LintReport10LintReport(findings, errors.val, warnings.val);
}
function _M0FP311vicTop_2dcw10vsql_2dmbt7analyze18render__lint__text(r) {
  if (_M0MPC15array5Array6lengthGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(r.findings) === 0) {
    return "ok";
  }
  const sb = _M0MPB13StringBuilder21StringBuilder_2einner(8);
  const _bind = r.findings;
  const _bind$2 = _bind.len;
  const _bind$3 = _bind.buf;
  let _tmp = 0;
  while (true) {
    const _ = _tmp;
    if (_ < _bind$2) {
      const f = _bind$3[_];
      const prefix = f.level === "error" ? "E" : "W";
      const _bind$4 = `${prefix}:${_M0MPC13int3Int18to__string_2einner(f.line, 10)} ${f.code} ${f.message}\n`;
      _M0MPB13StringBuilder17write__stringview(sb, new _M0TPC16string10StringView(_bind$4, 0, _bind$4.length));
      _tmp = _ + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  return _M0MPB13StringBuilder10to__string(sb);
}
function _M0FP311vicTop_2dcw10vsql_2dmbt7analyze11join__parts(parts, sep) {
  const sb = _M0MPB13StringBuilder21StringBuilder_2einner(8);
  const first = new _M0TPB8MutLocalGbE(true);
  const _bind = parts.len;
  const _bind$2 = parts.buf;
  let _tmp = 0;
  while (true) {
    const _ = _tmp;
    if (_ < _bind) {
      const p = _bind$2[_];
      if (!first.val) {
        _M0MPB13StringBuilder17write__stringview(sb, new _M0TPC16string10StringView(sep, 0, sep.length));
      }
      _M0MPB13StringBuilder17write__stringview(sb, new _M0TPC16string10StringView(p, 0, p.length));
      first.val = false;
      _tmp = _ + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  return _M0MPB13StringBuilder10to__string(sb);
}
function _M0FP311vicTop_2dcw10vsql_2dmbt7analyze10kind__name(k) {
  switch (k) {
    case 0: {
      return "read";
    }
    case 1: {
      return "read";
    }
    case 2: {
      return "write";
    }
    case 3: {
      return "write";
    }
    case 4: {
      return "write";
    }
    case 5: {
      return "write";
    }
    default: {
      return "write";
    }
  }
}
function _M0FP311vicTop_2dcw10vsql_2dmbt7analyze18render__deps__text(r) {
  const sb = _M0MPB13StringBuilder21StringBuilder_2einner(8);
  const _bind = r.statements;
  const _bind$2 = _bind.len;
  const _bind$3 = _bind.buf;
  let _tmp = 0;
  while (true) {
    const _ = _tmp;
    if (_ < _bind$2) {
      const s = _bind$3[_];
      const label = _M0FP311vicTop_2dcw10vsql_2dmbt7analyze11stmt__label(s.start_line);
      const _bind$4 = s.reads;
      const _bind$5 = _bind$4.len;
      const _bind$6 = _bind$4.buf;
      let _tmp$2 = 0;
      while (true) {
        const _$2 = _tmp$2;
        if (_$2 < _bind$5) {
          const e = _bind$6[_$2];
          const _bind$7 = `${label}: read ${e.table}\n`;
          _M0MPB13StringBuilder17write__stringview(sb, new _M0TPC16string10StringView(_bind$7, 0, _bind$7.length));
          _tmp$2 = _$2 + 1 | 0;
          continue;
        } else {
          break;
        }
      }
      const _bind$7 = s.writes;
      const _bind$8 = _bind$7.len;
      const _bind$9 = _bind$7.buf;
      let _tmp$3 = 0;
      while (true) {
        const _$2 = _tmp$3;
        if (_$2 < _bind$8) {
          const e = _bind$9[_$2];
          const _bind$10 = `${label}: write ${e.table}`;
          _M0MPB13StringBuilder17write__stringview(sb, new _M0TPC16string10StringView(_bind$10, 0, _bind$10.length));
          if (_M0MPC15array5Array6lengthGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(s.partitions) > 0) {
            const parts = new _M0TPB5ArrayGsE([], 0);
            const _bind$11 = s.partitions;
            const _bind$12 = _bind$11.len;
            const _bind$13 = _bind$11.buf;
            let _tmp$4 = 0;
            while (true) {
              const _$3 = _tmp$4;
              if (_$3 < _bind$12) {
                const p = _bind$13[_$3];
                _M0MPC15array5Array4pushGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(parts, `${p.column}='${p.value}'`);
                _tmp$4 = _$3 + 1 | 0;
                continue;
              } else {
                break;
              }
            }
            const _bind$14 = ` (${_M0FP311vicTop_2dcw10vsql_2dmbt7analyze11join__parts(parts, ", ")})`;
            _M0MPB13StringBuilder17write__stringview(sb, new _M0TPC16string10StringView(_bind$14, 0, _bind$14.length));
          }
          _M0MPB13StringBuilder17write__stringview(sb, new _M0TPC16string10StringView("\n", 0, 1));
          _tmp$3 = _$2 + 1 | 0;
          continue;
        } else {
          break;
        }
      }
      if (s.full_table_scan) {
        const _bind$10 = `${label}: full_table_scan\n`;
        _M0MPB13StringBuilder17write__stringview(sb, new _M0TPC16string10StringView(_bind$10, 0, _bind$10.length));
      }
      const _bind$10 = s.dynamic_reads;
      const _bind$11 = _bind$10.len;
      const _bind$12 = _bind$10.buf;
      let _tmp$4 = 0;
      while (true) {
        const _$2 = _tmp$4;
        if (_$2 < _bind$11) {
          const d = _bind$12[_$2];
          const _bind$13 = `${label}: dynamic_table ${d}\n`;
          _M0MPB13StringBuilder17write__stringview(sb, new _M0TPC16string10StringView(_bind$13, 0, _bind$13.length));
          _tmp$4 = _$2 + 1 | 0;
          continue;
        } else {
          break;
        }
      }
      _tmp = _ + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  const _bind$4 = r.edges;
  const _bind$5 = _bind$4.len;
  const _bind$6 = _bind$4.buf;
  let _tmp$2 = 0;
  while (true) {
    const _ = _tmp$2;
    if (_ < _bind$5) {
      const e = _bind$6[_];
      const _bind$7 = `${e.stmt} -> ${e.table} [${_M0FP311vicTop_2dcw10vsql_2dmbt7analyze10kind__name(e.kind)}]\n`;
      _M0MPB13StringBuilder17write__stringview(sb, new _M0TPC16string10StringView(_bind$7, 0, _bind$7.length));
      _tmp$2 = _ + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  return _M0MPB13StringBuilder10to__string(sb);
}
function _M0MP311vicTop_2dcw10vsql_2dmbt7dialect12SparkDialect12SparkDialect() {}
function _M0IP311vicTop_2dcw10vsql_2dmbt7dialect12SparkDialectP311vicTop_2dcw10vsql_2dmbt7dialect7Dialect4name(_discard_) {
  return "spark";
}
function _M0IP311vicTop_2dcw10vsql_2dmbt7dialect12SparkDialectP311vicTop_2dcw10vsql_2dmbt7dialect7Dialect13escape__ident(_discard_, id) {
  const sb = _M0MPB13StringBuilder21StringBuilder_2einner(8);
  _M0MPB13StringBuilder17write__stringview(sb, new _M0TPC16string10StringView("`", 0, 1));
  const rest = new _M0TPB8MutLocalGRPC16string10StringViewE(new _M0TPC16string10StringView(id, 0, id.length));
  while (true) {
    if (_M0MPC16string10StringView6length(rest.val) > 0) {
      let p;
      _L: {
        const _bind = _M0MPC16string10StringView4find(rest.val, new _M0TPC16string10StringView("`", 0, 1));
        if (_bind === undefined) {
          _M0MPB13StringBuilder17write__stringview(sb, rest.val);
          break;
        } else {
          const _Some = _bind;
          const _p = _Some;
          p = _p;
          break _L;
        }
      }
      _M0MPB13StringBuilder17write__stringview(sb, _M0MPC16string10StringView21clamped__view_2einner(rest.val, 0, p));
      _M0MPB13StringBuilder17write__stringview(sb, new _M0TPC16string10StringView("``", 0, 2));
      rest.val = _M0MPC16string10StringView21clamped__view_2einner(rest.val, p + 1 | 0, undefined);
      continue;
    } else {
      break;
    }
  }
  _M0MPB13StringBuilder17write__stringview(sb, new _M0TPC16string10StringView("`", 0, 1));
  return _M0MPB13StringBuilder10to__string(sb);
}
function _M0IP311vicTop_2dcw10vsql_2dmbt7dialect12SparkDialectP311vicTop_2dcw10vsql_2dmbt7dialect7Dialect20transform__statement(_discard_, stmt) {
  return stmt;
}
function _M0MP311vicTop_2dcw10vsql_2dmbt7dialect15PostgresDialect15PostgresDialect() {}
function _M0FP311vicTop_2dcw10vsql_2dmbt7dialect14closing__paren(s, open_idx) {
  const n = _M0MPC16string10StringView6length(s);
  const i = new _M0TPB8MutLocalGiE(open_idx);
  const depth = new _M0TPB8MutLocalGiE(0);
  const in_quote = new _M0TPB8MutLocalGbE(false);
  while (true) {
    if (i.val < n) {
      const c = _M0MPC16string10StringView2at(s, i.val);
      if (in_quote.val) {
        if (c === 39) {
          if ((i.val + 1 | 0) < n && _M0MPC16string10StringView2at(s, i.val + 1 | 0) === 39) {
            i.val = i.val + 2 | 0;
            continue;
          }
          in_quote.val = false;
        }
      } else {
        if (c === 39) {
          in_quote.val = true;
        } else {
          if (c === 40) {
            depth.val = depth.val + 1 | 0;
          } else {
            if (c === 41) {
              depth.val = depth.val - 1 | 0;
              if (depth.val === 0) {
                return i.val;
              }
            }
          }
        }
      }
      i.val = i.val + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  return undefined;
}
function _M0FP311vicTop_2dcw10vsql_2dmbt7dialect15is__space__code(c) {
  return c === 32 || (c === 9 || (c === 10 || c === 13));
}
function _M0FP311vicTop_2dcw10vsql_2dmbt7dialect15is__ident__code(c) {
  return c >= 65 && c <= 90 || (c >= 97 && c <= 122 || (c >= 48 && c <= 57 || c === 95));
}
function _M0FP311vicTop_2dcw10vsql_2dmbt7dialect11lower__code(c) {
  return c >= 65 && c <= 90 ? c + 32 | 0 : c;
}
function _M0FP311vicTop_2dcw10vsql_2dmbt7dialect22starts__with__ci__word(s, i, word) {
  const n = _M0MPC16string10StringView6length(s);
  const m = word.length;
  if ((i + m | 0) > n) {
    return false;
  }
  if (i > 0 && _M0FP311vicTop_2dcw10vsql_2dmbt7dialect15is__ident__code(_M0MPC16string10StringView2at(s, i - 1 | 0))) {
    return false;
  }
  const k = new _M0TPB8MutLocalGiE(0);
  while (true) {
    if (k.val < m) {
      const _tmp = _M0FP311vicTop_2dcw10vsql_2dmbt7dialect11lower__code(_M0MPC16string10StringView2at(s, i + k.val | 0));
      const _tmp$2 = k.val;
      if (_tmp !== _M0FP311vicTop_2dcw10vsql_2dmbt7dialect11lower__code(_tmp$2 >>> 0 < word.length ? word.charCodeAt(_tmp$2) : $oob())) {
        return false;
      }
      k.val = k.val + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  return (i + m | 0) === n || !_M0FP311vicTop_2dcw10vsql_2dmbt7dialect15is__ident__code(_M0MPC16string10StringView2at(s, i + m | 0));
}
function _M0FP311vicTop_2dcw10vsql_2dmbt7dialect35find__top__level__insert__overwrite(s) {
  const n = s.length;
  const depth = new _M0TPB8MutLocalGiE(0);
  const in_quote = new _M0TPB8MutLocalGbE(false);
  const in_dquote = new _M0TPB8MutLocalGbE(false);
  const in_bquote = new _M0TPB8MutLocalGbE(false);
  const i = new _M0TPB8MutLocalGiE(0);
  while (true) {
    if (i.val < n) {
      const _tmp = i.val;
      const c = _tmp >>> 0 < s.length ? s.charCodeAt(_tmp) : $oob();
      if (in_quote.val) {
        if (c === 39) {
          let _tmp$2;
          if ((i.val + 1 | 0) < n) {
            const _tmp$3 = i.val + 1 | 0;
            _tmp$2 = (_tmp$3 >>> 0 < s.length ? s.charCodeAt(_tmp$3) : $oob()) === 39;
          } else {
            _tmp$2 = false;
          }
          if (_tmp$2) {
            i.val = i.val + 2 | 0;
            continue;
          }
          in_quote.val = false;
        }
        i.val = i.val + 1 | 0;
        continue;
      }
      if (in_dquote.val) {
        if (c === 34) {
          let _tmp$2;
          if ((i.val + 1 | 0) < n) {
            const _tmp$3 = i.val + 1 | 0;
            _tmp$2 = (_tmp$3 >>> 0 < s.length ? s.charCodeAt(_tmp$3) : $oob()) === 34;
          } else {
            _tmp$2 = false;
          }
          if (_tmp$2) {
            i.val = i.val + 2 | 0;
            continue;
          }
          in_dquote.val = false;
        }
        i.val = i.val + 1 | 0;
        continue;
      }
      if (in_bquote.val) {
        if (c === 96) {
          let _tmp$2;
          if ((i.val + 1 | 0) < n) {
            const _tmp$3 = i.val + 1 | 0;
            _tmp$2 = (_tmp$3 >>> 0 < s.length ? s.charCodeAt(_tmp$3) : $oob()) === 96;
          } else {
            _tmp$2 = false;
          }
          if (_tmp$2) {
            i.val = i.val + 2 | 0;
            continue;
          }
          in_bquote.val = false;
        }
        i.val = i.val + 1 | 0;
        continue;
      }
      if (c === 39) {
        in_quote.val = true;
        i.val = i.val + 1 | 0;
        continue;
      }
      if (c === 34) {
        in_dquote.val = true;
        i.val = i.val + 1 | 0;
        continue;
      }
      if (c === 96) {
        in_bquote.val = true;
        i.val = i.val + 1 | 0;
        continue;
      }
      let _tmp$2;
      if (c === 45) {
        let _tmp$3;
        if ((i.val + 1 | 0) < n) {
          const _tmp$4 = i.val + 1 | 0;
          _tmp$3 = (_tmp$4 >>> 0 < s.length ? s.charCodeAt(_tmp$4) : $oob()) === 45;
        } else {
          _tmp$3 = false;
        }
        _tmp$2 = _tmp$3;
      } else {
        _tmp$2 = false;
      }
      if (_tmp$2) {
        while (true) {
          let _tmp$3;
          if (i.val < n) {
            const _tmp$4 = i.val;
            _tmp$3 = (_tmp$4 >>> 0 < s.length ? s.charCodeAt(_tmp$4) : $oob()) !== 10;
          } else {
            _tmp$3 = false;
          }
          if (_tmp$3) {
            i.val = i.val + 1 | 0;
            continue;
          } else {
            break;
          }
        }
        continue;
      }
      let _tmp$3;
      if (c === 47) {
        let _tmp$4;
        if ((i.val + 1 | 0) < n) {
          const _tmp$5 = i.val + 1 | 0;
          _tmp$4 = (_tmp$5 >>> 0 < s.length ? s.charCodeAt(_tmp$5) : $oob()) === 42;
        } else {
          _tmp$4 = false;
        }
        _tmp$3 = _tmp$4;
      } else {
        _tmp$3 = false;
      }
      if (_tmp$3) {
        const k = new _M0TPB8MutLocalGiE(i.val + 2 | 0);
        const closed = new _M0TPB8MutLocalGbE(false);
        while (true) {
          if ((k.val + 1 | 0) < n) {
            let _tmp$4;
            const _tmp$5 = k.val;
            if ((_tmp$5 >>> 0 < s.length ? s.charCodeAt(_tmp$5) : $oob()) === 42) {
              const _tmp$6 = k.val + 1 | 0;
              _tmp$4 = (_tmp$6 >>> 0 < s.length ? s.charCodeAt(_tmp$6) : $oob()) === 47;
            } else {
              _tmp$4 = false;
            }
            if (_tmp$4) {
              closed.val = true;
              k.val = k.val + 2 | 0;
              break;
            }
            k.val = k.val + 1 | 0;
            continue;
          } else {
            break;
          }
        }
        i.val = closed.val ? k.val : n;
        continue;
      }
      if (c === 40) {
        depth.val = depth.val + 1 | 0;
      } else {
        if (c === 41) {
          depth.val = depth.val - 1 | 0;
        } else {
          if (depth.val === 0 && ((c === 73 || c === 105) && _M0FP311vicTop_2dcw10vsql_2dmbt7dialect22starts__with__ci__word(new _M0TPC16string10StringView(s, 0, s.length), i.val, "insert"))) {
            const k = new _M0TPB8MutLocalGiE(i.val + 6 | 0);
            while (true) {
              let _tmp$4;
              if (k.val < n) {
                const _tmp$5 = k.val;
                _tmp$4 = _M0FP311vicTop_2dcw10vsql_2dmbt7dialect15is__space__code(_tmp$5 >>> 0 < s.length ? s.charCodeAt(_tmp$5) : $oob());
              } else {
                _tmp$4 = false;
              }
              if (_tmp$4) {
                k.val = k.val + 1 | 0;
                continue;
              } else {
                break;
              }
            }
            if (_M0FP311vicTop_2dcw10vsql_2dmbt7dialect22starts__with__ci__word(new _M0TPC16string10StringView(s, 0, s.length), k.val, "overwrite")) {
              k.val = k.val + 9 | 0;
              while (true) {
                let _tmp$4;
                if (k.val < n) {
                  const _tmp$5 = k.val;
                  _tmp$4 = _M0FP311vicTop_2dcw10vsql_2dmbt7dialect15is__space__code(_tmp$5 >>> 0 < s.length ? s.charCodeAt(_tmp$5) : $oob());
                } else {
                  _tmp$4 = false;
                }
                if (_tmp$4) {
                  k.val = k.val + 1 | 0;
                  continue;
                } else {
                  break;
                }
              }
              if (_M0FP311vicTop_2dcw10vsql_2dmbt7dialect22starts__with__ci__word(new _M0TPC16string10StringView(s, 0, s.length), k.val, "table")) {
                return i.val;
              }
            }
          }
        }
      }
      i.val = i.val + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  return -1;
}
function _M0FP311vicTop_2dcw10vsql_2dmbt7dialect28insert__overwrite__head__end(s) {
  const n = _M0MPC16string10StringView6length(s);
  if (!_M0FP311vicTop_2dcw10vsql_2dmbt7dialect22starts__with__ci__word(s, 0, "insert")) {
    return -1;
  }
  const k = new _M0TPB8MutLocalGiE(6);
  const saw_space = new _M0TPB8MutLocalGbE(false);
  while (true) {
    if (k.val < n && _M0FP311vicTop_2dcw10vsql_2dmbt7dialect15is__space__code(_M0MPC16string10StringView2at(s, k.val))) {
      saw_space.val = true;
      k.val = k.val + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  if (!saw_space.val || !_M0FP311vicTop_2dcw10vsql_2dmbt7dialect22starts__with__ci__word(s, k.val, "overwrite")) {
    return -1;
  }
  k.val = k.val + 9 | 0;
  saw_space.val = false;
  while (true) {
    if (k.val < n && _M0FP311vicTop_2dcw10vsql_2dmbt7dialect15is__space__code(_M0MPC16string10StringView2at(s, k.val))) {
      saw_space.val = true;
      k.val = k.val + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  if (!saw_space.val || !_M0FP311vicTop_2dcw10vsql_2dmbt7dialect22starts__with__ci__word(s, k.val, "table")) {
    return -1;
  }
  return k.val + 5 | 0;
}
function _M0FP311vicTop_2dcw10vsql_2dmbt7dialect32is__static__partition__predicate(t) {
  const n = t.length;
  const depth = new _M0TPB8MutLocalGiE(0);
  const in_quote = new _M0TPB8MutLocalGbE(false);
  const i = new _M0TPB8MutLocalGiE(0);
  while (true) {
    if (i.val < n) {
      const _tmp = i.val;
      const c = _tmp >>> 0 < t.length ? t.charCodeAt(_tmp) : $oob();
      if (in_quote.val) {
        if (c === 39) {
          let _tmp$2;
          if ((i.val + 1 | 0) < n) {
            const _tmp$3 = i.val + 1 | 0;
            _tmp$2 = (_tmp$3 >>> 0 < t.length ? t.charCodeAt(_tmp$3) : $oob()) === 39;
          } else {
            _tmp$2 = false;
          }
          if (_tmp$2) {
            i.val = i.val + 2 | 0;
            continue;
          }
          in_quote.val = false;
        }
      } else {
        if (c === 39) {
          in_quote.val = true;
        } else {
          if (c === 40) {
            depth.val = depth.val + 1 | 0;
          } else {
            if (c === 41) {
              depth.val = depth.val - 1 | 0;
            } else {
              if (c === 61 && depth.val === 0) {
                return true;
              }
            }
          }
        }
      }
      i.val = i.val + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  return false;
}
function _M0FP311vicTop_2dcw10vsql_2dmbt7dialect22split__leading__trivia(s) {
  const n = s.length;
  const i = new _M0TPB8MutLocalGiE(0);
  while (true) {
    if (i.val < n) {
      const _tmp = i.val;
      const c = _tmp >>> 0 < s.length ? s.charCodeAt(_tmp) : $oob();
      if (c === 32 || (c === 9 || (c === 10 || c === 13))) {
        i.val = i.val + 1 | 0;
        continue;
      }
      let _tmp$2;
      if (c === 45) {
        let _tmp$3;
        if ((i.val + 1 | 0) < n) {
          const _tmp$4 = i.val + 1 | 0;
          _tmp$3 = (_tmp$4 >>> 0 < s.length ? s.charCodeAt(_tmp$4) : $oob()) === 45;
        } else {
          _tmp$3 = false;
        }
        _tmp$2 = _tmp$3;
      } else {
        _tmp$2 = false;
      }
      if (_tmp$2) {
        while (true) {
          let _tmp$3;
          if (i.val < n) {
            const _tmp$4 = i.val;
            _tmp$3 = (_tmp$4 >>> 0 < s.length ? s.charCodeAt(_tmp$4) : $oob()) !== 10;
          } else {
            _tmp$3 = false;
          }
          if (_tmp$3) {
            i.val = i.val + 1 | 0;
            continue;
          } else {
            break;
          }
        }
        continue;
      }
      let _tmp$3;
      if (c === 47) {
        let _tmp$4;
        if ((i.val + 1 | 0) < n) {
          const _tmp$5 = i.val + 1 | 0;
          _tmp$4 = (_tmp$5 >>> 0 < s.length ? s.charCodeAt(_tmp$5) : $oob()) === 42;
        } else {
          _tmp$4 = false;
        }
        _tmp$3 = _tmp$4;
      } else {
        _tmp$3 = false;
      }
      if (_tmp$3) {
        const k = new _M0TPB8MutLocalGiE(i.val + 2 | 0);
        const closed = new _M0TPB8MutLocalGbE(false);
        while (true) {
          if ((k.val + 1 | 0) < n) {
            let _tmp$4;
            const _tmp$5 = k.val;
            if ((_tmp$5 >>> 0 < s.length ? s.charCodeAt(_tmp$5) : $oob()) === 42) {
              const _tmp$6 = k.val + 1 | 0;
              _tmp$4 = (_tmp$6 >>> 0 < s.length ? s.charCodeAt(_tmp$6) : $oob()) === 47;
            } else {
              _tmp$4 = false;
            }
            if (_tmp$4) {
              closed.val = true;
              k.val = k.val + 2 | 0;
              break;
            }
            k.val = k.val + 1 | 0;
            continue;
          } else {
            break;
          }
        }
        if (!closed.val) {
          break;
        }
        i.val = k.val;
        continue;
      }
      break;
    } else {
      break;
    }
  }
  return { _0: _M0MPC16string10StringView9to__owned(_M0MPC16string6String21clamped__view_2einner(s, 0, i.val)), _1: _M0MPC16string10StringView9to__owned(_M0MPC16string6String21clamped__view_2einner(s, i.val, undefined)) };
}
function _M0FP311vicTop_2dcw10vsql_2dmbt7dialect25split__top__level__commas(s) {
  const out = new _M0TPB5ArrayGsE([], 0);
  const n = s.length;
  const start = new _M0TPB8MutLocalGiE(0);
  const depth = new _M0TPB8MutLocalGiE(0);
  const in_quote = new _M0TPB8MutLocalGbE(false);
  const i = new _M0TPB8MutLocalGiE(0);
  while (true) {
    if (i.val < n) {
      const _tmp = i.val;
      const c = _tmp >>> 0 < s.length ? s.charCodeAt(_tmp) : $oob();
      if (in_quote.val) {
        if (c === 39) {
          let _tmp$2;
          if ((i.val + 1 | 0) < n) {
            const _tmp$3 = i.val + 1 | 0;
            _tmp$2 = (_tmp$3 >>> 0 < s.length ? s.charCodeAt(_tmp$3) : $oob()) === 39;
          } else {
            _tmp$2 = false;
          }
          if (_tmp$2) {
            i.val = i.val + 2 | 0;
            continue;
          }
          in_quote.val = false;
        }
      } else {
        if (c === 39) {
          in_quote.val = true;
        } else {
          if (c === 40) {
            depth.val = depth.val + 1 | 0;
          } else {
            if (c === 41) {
              depth.val = depth.val - 1 | 0;
            } else {
              if (c === 44 && depth.val === 0) {
                _M0MPC15array5Array4pushGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(out, _M0MPC16string10StringView9to__owned(_M0MPC16string6String21clamped__view_2einner(s, start.val, i.val)));
                start.val = i.val + 1 | 0;
                i.val = i.val + 1 | 0;
                continue;
              }
            }
          }
        }
      }
      i.val = i.val + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  _M0MPC15array5Array4pushGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(out, _M0MPC16string10StringView9to__owned(_M0MPC16string6String21clamped__view_2einner(s, start.val, undefined)));
  return out;
}
function _M0FP311vicTop_2dcw10vsql_2dmbt7dialect35rewrite__insert__overwrite__checked(stmt) {
  let lead;
  let core;
  _L: {
    const _bind = _M0FP311vicTop_2dcw10vsql_2dmbt7dialect22split__leading__trivia(stmt);
    const _lead = _bind._0;
    const _core = _bind._1;
    lead = _lead;
    core = _core;
    break _L;
  }
  const cte_head = _M0FP311vicTop_2dcw10vsql_2dmbt7dialect28insert__overwrite__head__end(new _M0TPC16string10StringView(core, 0, core.length)) >= 0 ? 0 : _M0FP311vicTop_2dcw10vsql_2dmbt7dialect22starts__with__ci__word(new _M0TPC16string10StringView(core, 0, core.length), 0, "with") ? _M0FP311vicTop_2dcw10vsql_2dmbt7dialect35find__top__level__insert__overwrite(core) : -1;
  if (cte_head < 0) {
    return new _M0DTPB6ResultGssE2Ok(stmt);
  }
  const cte_part = _M0MPC16string10StringView9to__owned(_M0MPC16string10StringView4trim(_M0MPC16string6String21clamped__view_2einner(core, 0, cte_head), undefined));
  const core$2 = _M0MPC16string6String21clamped__view_2einner(core, cte_head, undefined);
  const head_end = _M0FP311vicTop_2dcw10vsql_2dmbt7dialect28insert__overwrite__head__end(core$2);
  if (head_end < 0) {
    return new _M0DTPB6ResultGssE2Ok(stmt);
  }
  const body_start = head_end;
  const n = _M0MPC16string10StringView6length(core$2);
  const ts = new _M0TPB8MutLocalGiE(body_start);
  while (true) {
    if (ts.val < n && _M0FP311vicTop_2dcw10vsql_2dmbt7dialect15is__space__code(_M0MPC16string10StringView2at(core$2, ts.val))) {
      ts.val = ts.val + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  if (ts.val === body_start || ts.val >= n) {
    return new _M0DTPB6ResultGssE2Ok(stmt);
  }
  const i = new _M0TPB8MutLocalGiE(ts.val);
  while (true) {
    if (i.val < n && !_M0FP311vicTop_2dcw10vsql_2dmbt7dialect15is__space__code(_M0MPC16string10StringView2at(core$2, i.val))) {
      i.val = i.val + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  const table = _M0MPC16string10StringView9to__owned(_M0MPC16string10StringView21clamped__view_2einner(core$2, ts.val, i.val));
  const where_clause = new _M0TPB8MutLocalGsE("");
  const j = new _M0TPB8MutLocalGiE(i.val);
  while (true) {
    if (j.val < n && _M0FP311vicTop_2dcw10vsql_2dmbt7dialect15is__space__code(_M0MPC16string10StringView2at(core$2, j.val))) {
      j.val = j.val + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  const tail = _M0MPC16string10StringView21clamped__view_2einner(core$2, j.val, undefined);
  const tail_low = _M0MPC16string10StringView9to__lower(tail);
  if (_M0MPC16string10StringView11has__prefix(tail_low, new _M0TPC16string10StringView("partition", 0, 9))) {
    let o;
    _L$2: {
      const _bind = _M0MPC16string10StringView4find(tail, new _M0TPC16string10StringView("(", 0, 1));
      if (_bind === undefined) {
        return new _M0DTPB6ResultGssE2Ok(stmt);
      } else {
        const _Some = _bind;
        const _o = _Some;
        o = _o;
        break _L$2;
      }
    }
    let c;
    _L$3: {
      const _bind = _M0FP311vicTop_2dcw10vsql_2dmbt7dialect14closing__paren(tail, o);
      if (_bind === undefined) {
        return new _M0DTPB6ResultGssE2Ok(stmt);
      } else {
        const _Some = _bind;
        const _c = _Some;
        c = _c;
        break _L$3;
      }
    }
    const part = _M0MPC16string10StringView9to__owned(_M0MPC16string10StringView4trim(_M0MPC16string10StringView21clamped__view_2einner(tail, o + 1 | 0, c), undefined));
    const conds = new _M0TPB5ArrayGsE([], 0);
    const _bind = _M0FP311vicTop_2dcw10vsql_2dmbt7dialect25split__top__level__commas(part);
    const _bind$2 = _bind.len;
    const _bind$3 = _bind.buf;
    let _tmp = 0;
    while (true) {
      const _ = _tmp;
      if (_ < _bind$2) {
        const p = _bind$3[_];
        const t = _M0MPC16string10StringView9to__owned(_M0MPC16string6String4trim(p, undefined));
        if (!_M0MPC16string6String9is__empty(t)) {
          if (!_M0FP311vicTop_2dcw10vsql_2dmbt7dialect32is__static__partition__predicate(t)) {
            return new _M0DTPB6ResultGssE3Err(`E_DIALECT_PARTITION: dynamic partition key '${t}' in PARTITION(...) has no \`=\` value — a Spark dynamic partition cannot be expressed as a PostgreSQL DELETE predicate (only \`key = 'literal'\` partitions are rewritten)`);
          }
          _M0MPC15array5Array4pushGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(conds, t);
        }
        _tmp = _ + 1 | 0;
        continue;
      } else {
        break;
      }
    }
    where_clause.val = ` WHERE ${_M0MPC15array5Array4joinGsE(conds, new _M0TPC16string10StringView(" AND ", 0, 5))}`;
    i.val = (j.val + c | 0) + 1 | 0;
  } else {
    i.val = j.val;
  }
  const select_body = _M0MPC16string10StringView9to__owned(_M0MPC16string10StringView21clamped__view_2einner(core$2, i.val, undefined));
  const sb = _M0MPB13StringBuilder21StringBuilder_2einner(8);
  _M0MPB13StringBuilder17write__stringview(sb, new _M0TPC16string10StringView(lead, 0, lead.length));
  _M0IPB13StringBuilderPB6Logger13write__string(sb, "DELETE FROM ");
  _M0IPB13StringBuilderPB6Logger13write__string(sb, table);
  _M0IPB13StringBuilderPB6Logger13write__string(sb, where_clause.val);
  _M0IPB13StringBuilderPB6Logger13write__string(sb, ";\n");
  if (!_M0MPC16string6String9is__empty(cte_part)) {
    _M0IPB13StringBuilderPB6Logger13write__string(sb, cte_part);
    _M0IPB13StringBuilderPB6Logger13write__string(sb, "\n");
  }
  _M0IPB13StringBuilderPB6Logger13write__string(sb, "INSERT INTO ");
  _M0IPB13StringBuilderPB6Logger13write__string(sb, table);
  _M0IPB13StringBuilderPB6Logger13write__string(sb, " ");
  _M0IPB13StringBuilderPB6Logger13write__string(sb, _M0MPC16string10StringView9to__owned(_M0MPC16string6String4trim(select_body, undefined)));
  return new _M0DTPB6ResultGssE2Ok(_M0MPB13StringBuilder10to__string(sb));
}
function _M0FP311vicTop_2dcw10vsql_2dmbt7dialect28transform__document__checked(d, text) {
  if (_M0IP016_24default__implPB2Eq10not__equalGsE(d.method_table.method_0(d.self), "postgres")) {
    return new _M0DTPB6ResultGssE2Ok(d.method_table.method_2(d.self, text));
  }
  const stmts = _M0FP311vicTop_2dcw10vsql_2dmbt4core17split__statements(text);
  if (_M0MPC15array5Array6lengthGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(stmts) <= 1) {
    return _M0FP311vicTop_2dcw10vsql_2dmbt7dialect35rewrite__insert__overwrite__checked(text);
  }
  const parts = new _M0TPB5ArrayGsE([], 0);
  const changed = new _M0TPB8MutLocalGbE(false);
  const _bind = stmts.len;
  const _bind$2 = stmts.buf;
  let _tmp = 0;
  while (true) {
    const _ = _tmp;
    if (_ < _bind) {
      const s = _bind$2[_];
      let r;
      let message;
      _L: {
        _L$2: {
          const _bind$3 = _M0FP311vicTop_2dcw10vsql_2dmbt7dialect35rewrite__insert__overwrite__checked(s);
          if (_bind$3.$tag === 1) {
            const _Ok = _bind$3;
            const _v = _Ok._0;
            r = _v;
          } else {
            const _Err = _bind$3;
            const _message = _Err._0;
            message = _message;
            break _L$2;
          }
          break _L;
        }
        return new _M0DTPB6ResultGssE3Err(message);
      }
      if (_M0IP016_24default__implPB2Eq10not__equalGsE(r, s)) {
        changed.val = true;
      }
      _M0MPC15array5Array4pushGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(parts, r);
      _tmp = _ + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  if (!changed.val) {
    return new _M0DTPB6ResultGssE2Ok(text);
  }
  const sb = _M0MPB13StringBuilder21StringBuilder_2einner(8);
  const first = new _M0TPB8MutLocalGbE(true);
  const _bind$3 = parts.len;
  const _bind$4 = parts.buf;
  let _tmp$2 = 0;
  while (true) {
    const _ = _tmp$2;
    if (_ < _bind$3) {
      const p = _bind$4[_];
      if (first.val) {
        first.val = false;
      } else {
        _M0IPB13StringBuilderPB6Logger13write__string(sb, "\n");
      }
      _M0IPB13StringBuilderPB6Logger13write__string(sb, p);
      _tmp$2 = _ + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  const body = _M0MPB13StringBuilder10to__string(sb);
  return _M0MPC16string6String11has__suffix(text, new _M0TPC16string10StringView("\n", 0, 1)) ? new _M0DTPB6ResultGssE2Ok(`${body}\n`) : new _M0DTPB6ResultGssE2Ok(body);
}
function _M0IP311vicTop_2dcw10vsql_2dmbt7dialect15PostgresDialectP311vicTop_2dcw10vsql_2dmbt7dialect7Dialect4name(_discard_) {
  return "postgres";
}
function _M0IP311vicTop_2dcw10vsql_2dmbt7dialect15PostgresDialectP311vicTop_2dcw10vsql_2dmbt7dialect7Dialect13escape__ident(_discard_, id) {
  const sb = _M0MPB13StringBuilder21StringBuilder_2einner(8);
  _M0MPB13StringBuilder17write__stringview(sb, new _M0TPC16string10StringView("\"", 0, 1));
  const rest = new _M0TPB8MutLocalGRPC16string10StringViewE(new _M0TPC16string10StringView(id, 0, id.length));
  while (true) {
    if (_M0MPC16string10StringView6length(rest.val) > 0) {
      let p;
      _L: {
        const _bind = _M0MPC16string10StringView4find(rest.val, new _M0TPC16string10StringView("\"", 0, 1));
        if (_bind === undefined) {
          _M0MPB13StringBuilder17write__stringview(sb, rest.val);
          break;
        } else {
          const _Some = _bind;
          const _p = _Some;
          p = _p;
          break _L;
        }
      }
      _M0MPB13StringBuilder17write__stringview(sb, _M0MPC16string10StringView21clamped__view_2einner(rest.val, 0, p));
      _M0MPB13StringBuilder17write__stringview(sb, new _M0TPC16string10StringView("\"\"", 0, 2));
      rest.val = _M0MPC16string10StringView21clamped__view_2einner(rest.val, p + 1 | 0, undefined);
      continue;
    } else {
      break;
    }
  }
  _M0MPB13StringBuilder17write__stringview(sb, new _M0TPC16string10StringView("\"", 0, 1));
  return _M0MPB13StringBuilder10to__string(sb);
}
function _M0FP311vicTop_2dcw10vsql_2dmbt7dialect26rewrite__insert__overwrite(stmt) {
  const _bind = _M0FP311vicTop_2dcw10vsql_2dmbt7dialect35rewrite__insert__overwrite__checked(stmt);
  if (_bind.$tag === 1) {
    const _Ok = _bind;
    const _s = _Ok._0;
    return _s;
  } else {
    return stmt;
  }
}
function _M0IP311vicTop_2dcw10vsql_2dmbt7dialect15PostgresDialectP311vicTop_2dcw10vsql_2dmbt7dialect7Dialect20transform__statement(_discard_, stmt) {
  return _M0FP311vicTop_2dcw10vsql_2dmbt7dialect26rewrite__insert__overwrite(stmt);
}
function _M0FP311vicTop_2dcw10vsql_2dmbt4emit21block__deps__to__plan(ds) {
  const out = new _M0TPB5ArrayGRP311vicTop_2dcw10vsql_2dmbt4core8TableDepE([], 0);
  const _bind = ds.reads;
  const _bind$2 = _bind.len;
  const _bind$3 = _bind.buf;
  let _tmp = 0;
  while (true) {
    const _ = _tmp;
    if (_ < _bind$2) {
      const e = _bind$3[_];
      _M0MPC15array5Array4pushGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(out, _M0MP311vicTop_2dcw10vsql_2dmbt4core8TableDep8TableDep(e.kind, e.table, e.line));
      _tmp = _ + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  const _bind$4 = ds.writes;
  const _bind$5 = _bind$4.len;
  const _bind$6 = _bind$4.buf;
  let _tmp$2 = 0;
  while (true) {
    const _ = _tmp$2;
    if (_ < _bind$5) {
      const e = _bind$6[_];
      _M0MPC15array5Array4pushGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(out, _M0MP311vicTop_2dcw10vsql_2dmbt4core8TableDep8TableDep(e.kind, e.table, e.line));
      _tmp$2 = _ + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  return out;
}
function _M0FP311vicTop_2dcw10vsql_2dmbt4emit13is__check__op(op) {
  const a = op === ">" || (op === "<" || (op === ">=" || op === "<="));
  const b = op === "==" || (op === "!=" || op === "=");
  const c = op === "in" || (op === "exists" || op === "contains");
  return a || (b || c);
}
function _M0FP311vicTop_2dcw10vsql_2dmbt4emit11join__words(parts, sep) {
  const sb = _M0MPB13StringBuilder21StringBuilder_2einner(8);
  const first = new _M0TPB8MutLocalGbE(true);
  const _bind = parts.len;
  const _bind$2 = parts.buf;
  let _tmp = 0;
  while (true) {
    const _ = _tmp;
    if (_ < _bind) {
      const p = _bind$2[_];
      if (!first.val) {
        _M0MPB13StringBuilder17write__stringview(sb, new _M0TPC16string10StringView(sep, 0, sep.length));
      }
      _M0MPB13StringBuilder17write__stringview(sb, new _M0TPC16string10StringView(p, 0, p.length));
      first.val = false;
      _tmp = _ + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  return _M0MPB13StringBuilder10to__string(sb);
}
function _M0FP311vicTop_2dcw10vsql_2dmbt4emit12split__words(s) {
  const out = new _M0TPB5ArrayGsE([], 0);
  const n = s.length;
  const start = new _M0TPB8MutLocalGiE(0);
  const i = new _M0TPB8MutLocalGiE(0);
  while (true) {
    if (i.val < n) {
      const _tmp = i.val;
      const c = _tmp >>> 0 < s.length ? s.charCodeAt(_tmp) : $oob();
      if (c === 32 || c === 9) {
        if (i.val > start.val) {
          _M0MPC15array5Array4pushGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(out, _M0MPC16string10StringView9to__owned(_M0MPC16string6String21clamped__view_2einner(s, start.val, i.val)));
        }
        start.val = i.val + 1 | 0;
      }
      i.val = i.val + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  if (n > start.val) {
    _M0MPC15array5Array4pushGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(out, _M0MPC16string10StringView9to__owned(_M0MPC16string6String21clamped__view_2einner(s, start.val, undefined)));
  }
  return out;
}
function _M0FP311vicTop_2dcw10vsql_2dmbt4emit15legacy__triplet(c) {
  if (_M0IP016_24default__implPB2Eq10not__equalGsE(c.mode, "legacy")) {
    return { _0: "", _1: "", _2: "" };
  }
  const parts = _M0FP311vicTop_2dcw10vsql_2dmbt4emit12split__words(c.spec);
  const n = _M0MPC15array5Array6lengthGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(parts);
  const op_pos = new _M0TPB8MutLocalGiE(-1);
  const i = new _M0TPB8MutLocalGiE(1);
  while (true) {
    if (i.val < n) {
      if (_M0FP311vicTop_2dcw10vsql_2dmbt4emit13is__check__op(_M0MPC15array5Array2atGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(parts, i.val))) {
        op_pos.val = i.val;
        i.val = n;
      } else {
        i.val = i.val + 1 | 0;
      }
      continue;
    } else {
      break;
    }
  }
  if (op_pos.val < 1) {
    return { _0: "", _1: "", _2: "" };
  }
  const target_parts = new _M0TPB5ArrayGsE([], 0);
  const j = new _M0TPB8MutLocalGiE(0);
  while (true) {
    if (j.val < op_pos.val) {
      _M0MPC15array5Array4pushGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(target_parts, _M0MPC15array5Array2atGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(parts, j.val));
      j.val = j.val + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  const target = _M0FP311vicTop_2dcw10vsql_2dmbt4emit11join__words(target_parts, " ");
  const op = _M0MPC15array5Array2atGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(parts, op_pos.val);
  const expected_parts = new _M0TPB5ArrayGsE([], 0);
  const k = new _M0TPB8MutLocalGiE(op_pos.val + 1 | 0);
  while (true) {
    if (k.val < n) {
      _M0MPC15array5Array4pushGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(expected_parts, _M0MPC15array5Array2atGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(parts, k.val));
      k.val = k.val + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  const expected = _M0FP311vicTop_2dcw10vsql_2dmbt4emit11join__words(expected_parts, " ");
  return { _0: target, _1: op, _2: expected };
}
function _M0FP311vicTop_2dcw10vsql_2dmbt4emit15check__plan__of(c) {
  let op;
  let target;
  let expected;
  _L: {
    const _bind = _M0FP311vicTop_2dcw10vsql_2dmbt4emit15legacy__triplet(c);
    const _target = _bind._0;
    const _op = _bind._1;
    const _expected = _bind._2;
    op = _op;
    target = _target;
    expected = _expected;
    break _L;
  }
  return _M0MP311vicTop_2dcw10vsql_2dmbt4core9CheckPlan10with__mode("", target, op, expected, c.spec, c.line, c.mode, c.opts);
}
function _M0FP311vicTop_2dcw10vsql_2dmbt4emit12check__plans(doc) {
  const out = new _M0TPB5ArrayGRP311vicTop_2dcw10vsql_2dmbt4core9CheckPlanE([], 0);
  const _bind = doc.checks;
  const _bind$2 = _bind.len;
  const _bind$3 = _bind.buf;
  let _tmp = 0;
  while (true) {
    const _ = _tmp;
    if (_ < _bind$2) {
      const c = _bind$3[_];
      _M0MPC15array5Array4pushGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(out, _M0FP311vicTop_2dcw10vsql_2dmbt4emit15check__plan__of(c));
      _tmp = _ + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  return out;
}
function _M0FP311vicTop_2dcw10vsql_2dmbt4emit11posix__path(p) {
  if (!_M0MPC16string6String8contains(p, new _M0TPC16string10StringView("\\", 0, 1))) {
    return p;
  }
  const sb = _M0MPB13StringBuilder21StringBuilder_2einner(8);
  const n = p.length;
  const start = new _M0TPB8MutLocalGiE(0);
  const i = new _M0TPB8MutLocalGiE(0);
  while (true) {
    if (i.val < n) {
      const _tmp = i.val;
      if ((_tmp >>> 0 < p.length ? p.charCodeAt(_tmp) : $oob()) === 92) {
        if (i.val > start.val) {
          _M0MPB13StringBuilder17write__stringview(sb, _M0MPC16string6String21clamped__view_2einner(p, start.val, i.val));
        }
        _M0IPB13StringBuilderPB6Logger13write__string(sb, "/");
        start.val = i.val + 1 | 0;
      }
      i.val = i.val + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  if (n > start.val) {
    _M0MPB13StringBuilder17write__stringview(sb, _M0MPC16string6String21clamped__view_2einner(p, start.val, undefined));
  }
  return _M0MPB13StringBuilder10to__string(sb);
}
function _M0FP311vicTop_2dcw10vsql_2dmbt4emit10stmt__text(lines, n, end) {
  const parts = new _M0TPB5ArrayGsE([], 0);
  const i = new _M0TPB8MutLocalGiE(n - 1 | 0);
  while (true) {
    if (i.val < _M0MPC15array5Array6lengthGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(lines)) {
      const t = _M0MPC15array5Array2atGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(lines, i.val).text;
      if (_M0MPC15array5Array2atGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(lines, i.val).line > end) {
        break;
      }
      if (!_M0MPC16string10StringView9is__empty(_M0MPC16string6String4trim(t, undefined))) {
        _M0MPC15array5Array4pushGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(parts, t);
      }
      i.val = i.val + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  return _M0FP311vicTop_2dcw10vsql_2dmbt4emit11join__words(parts, "\n");
}
function _M0FP311vicTop_2dcw10vsql_2dmbt4emit13var__defs__of(doc) {
  const out = new _M0TPB5ArrayGRP311vicTop_2dcw10vsql_2dmbt4core6VarDefE([], 0);
  const _bind = doc.vars;
  const _bind$2 = _bind.len;
  const _bind$3 = _bind.buf;
  let _tmp = 0;
  while (true) {
    const _ = _tmp;
    if (_ < _bind$2) {
      const _foreach_element = _bind$3[_];
      let _n;
      let v;
      _L: {
        const __n = _foreach_element._0;
        const _v = _foreach_element._1;
        _n = __n;
        v = _v;
        break _L;
      }
      _M0MPC15array5Array4pushGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(out, v);
      _tmp = _ + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  return out;
}
function _M0FP311vicTop_2dcw10vsql_2dmbt4emit11build__plan(doc, rendered, template) {
  const deps = _M0FP311vicTop_2dcw10vsql_2dmbt7analyze13extract__deps(rendered);
  const checks = _M0FP311vicTop_2dcw10vsql_2dmbt4emit12check__plans(doc);
  const var_defs = _M0FP311vicTop_2dcw10vsql_2dmbt4emit13var__defs__of(doc);
  const lines = _M0FP311vicTop_2dcw10vsql_2dmbt7analyze17split__sql__lines(rendered);
  const template$2 = _M0FP311vicTop_2dcw10vsql_2dmbt4emit11posix__path(template);
  const stmts = new _M0TPB5ArrayGRP311vicTop_2dcw10vsql_2dmbt4core4StmtE([], 0);
  const _bind = deps.statements;
  const _bind$2 = _bind.len;
  const _bind$3 = _bind.buf;
  let _tmp = 0;
  while (true) {
    const _ = _tmp;
    if (_ < _bind$2) {
      const ds = _bind$3[_];
      const text = _M0FP311vicTop_2dcw10vsql_2dmbt4emit10stmt__text(lines, ds.start_line, ds.end_line);
      _M0MPC15array5Array4pushGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(stmts, _M0MP311vicTop_2dcw10vsql_2dmbt4core4Stmt4Stmt(text, ds.start_line, _M0FP311vicTop_2dcw10vsql_2dmbt4emit21block__deps__to__plan(ds), ds.partitions, ds.full_table_scan));
      _tmp = _ + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  const seg_plans = new _M0TPB5ArrayGRP311vicTop_2dcw10vsql_2dmbt4core11SegmentPlanE([], 0);
  const _bind$4 = doc.doc_segs;
  const _bind$5 = _bind$4.len;
  const _bind$6 = _bind$4.buf;
  let _tmp$2 = 0;
  while (true) {
    const _ = _tmp$2;
    if (_ < _bind$5) {
      const seg = _bind$6[_];
      _M0MPC15array5Array4pushGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(seg_plans, _M0MP311vicTop_2dcw10vsql_2dmbt4core11SegmentPlan11SegmentPlan(`${template$2}#${_M0MPC13int3Int18to__string_2einner(seg.idx, 10)}`, seg.transforms, seg.sinks, seg.dialect));
      _tmp$2 = _ + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  const saves = new _M0TPB5ArrayGRP311vicTop_2dcw10vsql_2dmbt4core8SaveSpecE([], 0);
  const _bind$7 = doc.saves;
  const _bind$8 = _bind$7.len;
  const _bind$9 = _bind$7.buf;
  let _tmp$3 = 0;
  while (true) {
    const _ = _tmp$3;
    if (_ < _bind$8) {
      const sv = _bind$9[_];
      _M0MPC15array5Array4pushGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(saves, _M0MP311vicTop_2dcw10vsql_2dmbt4core8SaveSpec8SaveSpec(_M0FP311vicTop_2dcw10vsql_2dmbt4emit11posix__path(sv.path), sv.line, sv.mode, sv.kind));
      _tmp$3 = _ + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  return _M0MP311vicTop_2dcw10vsql_2dmbt4core4Plan4Plan(1, template$2, var_defs, doc.loops, checks, stmts, saves, seg_plans);
}
function _M0FP311vicTop_2dcw10vsql_2dmbt4emit3obj(pairs) {
  return _M0MPC14json4Json6object(_M0MPB3Map3MapGsRPC14json4JsonE(new _M0TPB9ArrayViewGUsRPC14json4JsonEE(pairs.buf, 0, pairs.len), undefined));
}
function _M0FP311vicTop_2dcw10vsql_2dmbt4emit14opts__to__json(opts) {
  const pairs = new _M0TPB5ArrayGUsRPC14json4JsonEE([], 0);
  const _bind = opts.len;
  const _bind$2 = opts.buf;
  let _tmp = 0;
  while (true) {
    const _ = _tmp;
    if (_ < _bind) {
      const _foreach_element = _bind$2[_];
      let k;
      let v;
      _L: {
        const _k = _foreach_element._0;
        const _v = _foreach_element._1;
        k = _k;
        v = _v;
        break _L;
      }
      _M0MPC15array5Array4pushGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(pairs, { _0: k, _1: _M0MPC14json4Json6string(v) });
      _tmp = _ + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  return _M0FP311vicTop_2dcw10vsql_2dmbt4emit3obj(pairs);
}
function _M0FP311vicTop_2dcw10vsql_2dmbt4emit14plan__to__json(plan) {
  const vars = new _M0TPB5ArrayGRPC14json4JsonE([], 0);
  const _bind = plan.vars;
  const _bind$2 = _bind.len;
  const _bind$3 = _bind.buf;
  let _tmp = 0;
  while (true) {
    const _ = _tmp;
    if (_ < _bind$2) {
      const v = _bind$3[_];
      const p = new _M0TPB5ArrayGUsRPC14json4JsonEE([], 0);
      _M0MPC15array5Array4pushGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(p, { _0: "name", _1: _M0MPC14json4Json6string(v.name) });
      _M0MPC15array5Array4pushGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(p, { _0: "value", _1: _M0MPC14json4Json6string(v.value) });
      _M0MPC15array5Array4pushGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(p, { _0: "line", _1: _M0MPC14json4Json6number(v.line + 0, undefined) });
      _M0MPC15array5Array4pushGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(p, { _0: "kind", _1: _M0MPC14json4Json6string(v.kind) });
      _M0MPC15array5Array4pushGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(p, { _0: "dialect", _1: _M0MPC14json4Json6string(v.dialect) });
      _M0MPC15array5Array4pushGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(p, { _0: "run_form", _1: _M0MPC14json4Json6string(v.run_form) });
      _M0MPC15array5Array4pushGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(vars, _M0FP311vicTop_2dcw10vsql_2dmbt4emit3obj(p));
      _tmp = _ + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  const loops = new _M0TPB5ArrayGRPC14json4JsonE([], 0);
  const _bind$4 = plan.loops;
  const _bind$5 = _bind$4.len;
  const _bind$6 = _bind$4.buf;
  let _tmp$2 = 0;
  while (true) {
    const _ = _tmp$2;
    if (_ < _bind$5) {
      const l = _bind$6[_];
      const p = new _M0TPB5ArrayGUsRPC14json4JsonEE([], 0);
      if (_M0IP016_24default__implPB2Eq10not__equalGsE(l.loop_var, "")) {
        _M0MPC15array5Array4pushGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(p, { _0: "name", _1: _M0MPC14json4Json6string(l.name) });
        _M0MPC15array5Array4pushGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(p, { _0: "var", _1: _M0MPC14json4Json6string(l.loop_var) });
        _M0MPC15array5Array4pushGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(p, { _0: "sep", _1: _M0MPC14json4Json6string(l.sep) });
        _M0MPC15array5Array4pushGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(p, { _0: "line", _1: _M0MPC14json4Json6number(l.line + 0, undefined) });
        _M0MPC15array5Array4pushGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(p, { _0: "end_line", _1: _M0MPC14json4Json6number(l.end_line + 0, undefined) });
        _M0MPC15array5Array4pushGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(p, { _0: "parallel_work_id", _1: _M0MPC14json4Json6string(l.parallel_work_id) });
        _M0MPC15array5Array4pushGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(p, { _0: "mode", _1: _M0MPC14json4Json6string(l.mode) });
      } else {
        _M0MPC15array5Array4pushGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(p, { _0: "name", _1: _M0MPC14json4Json6string(l.name) });
        _M0MPC15array5Array4pushGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(p, { _0: "start", _1: _M0MPC14json4Json6string(l.start) });
        _M0MPC15array5Array4pushGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(p, { _0: "end", _1: _M0MPC14json4Json6string(l.end) });
        _M0MPC15array5Array4pushGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(p, { _0: "line", _1: _M0MPC14json4Json6number(l.line + 0, undefined) });
        _M0MPC15array5Array4pushGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(p, { _0: "end_line", _1: _M0MPC14json4Json6number(l.end_line + 0, undefined) });
        _M0MPC15array5Array4pushGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(p, { _0: "parallel_work_id", _1: _M0MPC14json4Json6string(l.parallel_work_id) });
        _M0MPC15array5Array4pushGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(p, { _0: "mode", _1: _M0MPC14json4Json6string(l.mode) });
      }
      _M0MPC15array5Array4pushGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(loops, _M0FP311vicTop_2dcw10vsql_2dmbt4emit3obj(p));
      _tmp$2 = _ + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  const checks = new _M0TPB5ArrayGRPC14json4JsonE([], 0);
  const _bind$7 = plan.checks;
  const _bind$8 = _bind$7.len;
  const _bind$9 = _bind$7.buf;
  let _tmp$3 = 0;
  while (true) {
    const _ = _tmp$3;
    if (_ < _bind$8) {
      const c = _bind$9[_];
      const p = new _M0TPB5ArrayGUsRPC14json4JsonEE([], 0);
      _M0MPC15array5Array4pushGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(p, { _0: "rule", _1: _M0MPC14json4Json6string(c.rule) });
      _M0MPC15array5Array4pushGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(p, { _0: "target", _1: _M0MPC14json4Json6string(c.target) });
      _M0MPC15array5Array4pushGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(p, { _0: "op", _1: _M0MPC14json4Json6string(c.op) });
      _M0MPC15array5Array4pushGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(p, { _0: "expected", _1: _M0MPC14json4Json6string(c.expected) });
      _M0MPC15array5Array4pushGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(p, { _0: "spec", _1: _M0MPC14json4Json6string(c.spec) });
      _M0MPC15array5Array4pushGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(p, { _0: "line", _1: _M0MPC14json4Json6number(c.line + 0, undefined) });
      _M0MPC15array5Array4pushGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(p, { _0: "mode", _1: _M0MPC14json4Json6string(c.mode) });
      _M0MPC15array5Array4pushGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(p, { _0: "opts", _1: _M0FP311vicTop_2dcw10vsql_2dmbt4emit14opts__to__json(c.opts) });
      _M0MPC15array5Array4pushGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(checks, _M0FP311vicTop_2dcw10vsql_2dmbt4emit3obj(p));
      _tmp$3 = _ + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  const stmts = new _M0TPB5ArrayGRPC14json4JsonE([], 0);
  const _bind$10 = plan.statements;
  const _bind$11 = _bind$10.len;
  const _bind$12 = _bind$10.buf;
  let _tmp$4 = 0;
  while (true) {
    const _ = _tmp$4;
    if (_ < _bind$11) {
      const s = _bind$12[_];
      const dep_objs = new _M0TPB5ArrayGRPC14json4JsonE([], 0);
      const _bind$13 = s.deps;
      const _bind$14 = _bind$13.len;
      const _bind$15 = _bind$13.buf;
      let _tmp$5 = 0;
      while (true) {
        const _$2 = _tmp$5;
        if (_$2 < _bind$14) {
          const d = _bind$15[_$2];
          const p = new _M0TPB5ArrayGUsRPC14json4JsonEE([], 0);
          _M0MPC15array5Array4pushGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(p, { _0: "kind", _1: _M0MPC14json4Json6string(_M0FP311vicTop_2dcw10vsql_2dmbt7analyze10kind__name(d.kind)) });
          _M0MPC15array5Array4pushGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(p, { _0: "table", _1: _M0MPC14json4Json6string(d.table) });
          _M0MPC15array5Array4pushGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(p, { _0: "line", _1: _M0MPC14json4Json6number(d.line + 0, undefined) });
          _M0MPC15array5Array4pushGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(dep_objs, _M0FP311vicTop_2dcw10vsql_2dmbt4emit3obj(p));
          _tmp$5 = _$2 + 1 | 0;
          continue;
        } else {
          break;
        }
      }
      const part_objs = new _M0TPB5ArrayGRPC14json4JsonE([], 0);
      const _bind$16 = s.partitions;
      const _bind$17 = _bind$16.len;
      const _bind$18 = _bind$16.buf;
      let _tmp$6 = 0;
      while (true) {
        const _$2 = _tmp$6;
        if (_$2 < _bind$17) {
          const pt = _bind$18[_$2];
          const p = new _M0TPB5ArrayGUsRPC14json4JsonEE([], 0);
          _M0MPC15array5Array4pushGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(p, { _0: "column", _1: _M0MPC14json4Json6string(pt.column) });
          _M0MPC15array5Array4pushGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(p, { _0: "value", _1: _M0MPC14json4Json6string(pt.value) });
          _M0MPC15array5Array4pushGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(part_objs, _M0FP311vicTop_2dcw10vsql_2dmbt4emit3obj(p));
          _tmp$6 = _$2 + 1 | 0;
          continue;
        } else {
          break;
        }
      }
      const p = new _M0TPB5ArrayGUsRPC14json4JsonEE([], 0);
      _M0MPC15array5Array4pushGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(p, { _0: "line", _1: _M0MPC14json4Json6number(s.line + 0, undefined) });
      _M0MPC15array5Array4pushGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(p, { _0: "deps", _1: _M0MPC14json4Json5array(dep_objs) });
      _M0MPC15array5Array4pushGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(p, { _0: "partitions", _1: _M0MPC14json4Json5array(part_objs) });
      _M0MPC15array5Array4pushGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(p, { _0: "full_table_scan", _1: _M0MPC14json4Json7boolean(s.full_table_scan) });
      _M0MPC15array5Array4pushGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(p, { _0: "text", _1: _M0MPC14json4Json6string(s.text) });
      _M0MPC15array5Array4pushGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(stmts, _M0FP311vicTop_2dcw10vsql_2dmbt4emit3obj(p));
      _tmp$4 = _ + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  const saves = new _M0TPB5ArrayGRPC14json4JsonE([], 0);
  const _bind$13 = plan.saves;
  const _bind$14 = _bind$13.len;
  const _bind$15 = _bind$13.buf;
  let _tmp$5 = 0;
  while (true) {
    const _ = _tmp$5;
    if (_ < _bind$14) {
      const sv = _bind$15[_];
      const p = new _M0TPB5ArrayGUsRPC14json4JsonEE([], 0);
      _M0MPC15array5Array4pushGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(p, { _0: "path", _1: _M0MPC14json4Json6string(sv.path) });
      _M0MPC15array5Array4pushGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(p, { _0: "line", _1: _M0MPC14json4Json6number(sv.line + 0, undefined) });
      _M0MPC15array5Array4pushGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(p, { _0: "mode", _1: _M0MPC14json4Json6string(sv.mode) });
      _M0MPC15array5Array4pushGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(p, { _0: "kind", _1: _M0MPC14json4Json6string(sv.kind) });
      _M0MPC15array5Array4pushGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(saves, _M0FP311vicTop_2dcw10vsql_2dmbt4emit3obj(p));
      _tmp$5 = _ + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  const segs = new _M0TPB5ArrayGRPC14json4JsonE([], 0);
  const _bind$16 = plan.segments;
  const _bind$17 = _bind$16.len;
  const _bind$18 = _bind$16.buf;
  let _tmp$6 = 0;
  while (true) {
    const _ = _tmp$6;
    if (_ < _bind$17) {
      const sp = _bind$18[_];
      const tr = new _M0TPB5ArrayGRPC14json4JsonE([], 0);
      const _bind$19 = sp.transforms;
      const _bind$20 = _bind$19.len;
      const _bind$21 = _bind$19.buf;
      let _tmp$7 = 0;
      while (true) {
        const _$2 = _tmp$7;
        if (_$2 < _bind$20) {
          const t = _bind$21[_$2];
          _M0MPC15array5Array4pushGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(tr, _M0MPC14json4Json6string(t));
          _tmp$7 = _$2 + 1 | 0;
          continue;
        } else {
          break;
        }
      }
      const sk = new _M0TPB5ArrayGRPC14json4JsonE([], 0);
      const _bind$22 = sp.sinks;
      const _bind$23 = _bind$22.len;
      const _bind$24 = _bind$22.buf;
      let _tmp$8 = 0;
      while (true) {
        const _$2 = _tmp$8;
        if (_$2 < _bind$23) {
          const s = _bind$24[_$2];
          _M0MPC15array5Array4pushGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(sk, _M0MPC14json4Json6string(s));
          _tmp$8 = _$2 + 1 | 0;
          continue;
        } else {
          break;
        }
      }
      _M0MPC15array5Array4pushGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(segs, _M0FP311vicTop_2dcw10vsql_2dmbt4emit3obj(new _M0TPB5ArrayGUsRPC14json4JsonEE([{ _0: "key", _1: _M0MPC14json4Json6string(sp.key) }, { _0: "transforms", _1: _M0MPC14json4Json5array(tr) }, { _0: "sinks", _1: _M0MPC14json4Json5array(sk) }, { _0: "dialect", _1: _M0MPC14json4Json6string(sp.dialect) }], 4)));
      _tmp$6 = _ + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  const p = new _M0TPB5ArrayGUsRPC14json4JsonEE([], 0);
  _M0MPC15array5Array4pushGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(p, { _0: "version", _1: _M0MPC14json4Json6number(plan.version + 0, undefined) });
  _M0MPC15array5Array4pushGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(p, { _0: "template", _1: _M0MPC14json4Json6string(plan.template) });
  _M0MPC15array5Array4pushGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(p, { _0: "vars", _1: _M0MPC14json4Json5array(vars) });
  _M0MPC15array5Array4pushGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(p, { _0: "loops", _1: _M0MPC14json4Json5array(loops) });
  _M0MPC15array5Array4pushGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(p, { _0: "checks", _1: _M0MPC14json4Json5array(checks) });
  _M0MPC15array5Array4pushGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(p, { _0: "statements", _1: _M0MPC14json4Json5array(stmts) });
  _M0MPC15array5Array4pushGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(p, { _0: "saves", _1: _M0MPC14json4Json5array(saves) });
  _M0MPC15array5Array4pushGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(p, { _0: "segments", _1: _M0MPC14json4Json5array(segs) });
  return _M0FP311vicTop_2dcw10vsql_2dmbt4emit3obj(p);
}
function _M0FP311vicTop_2dcw10vsql_2dmbt4emit10emit__plan(plan) {
  const json = _M0FP311vicTop_2dcw10vsql_2dmbt4emit14plan__to__json(plan);
  return `${_M0MPC14json4Json17stringify_2einner(json, false, 2, undefined)}\n`;
}
function _M0FP311vicTop_2dcw10vsql_2dmbt4emit9add__edge(edges, a, b) {
  const _bind = edges.len;
  const _bind$2 = edges.buf;
  let _tmp = 0;
  while (true) {
    const _ = _tmp;
    if (_ < _bind) {
      const _foreach_element = _bind$2[_];
      let x;
      let y;
      _L: {
        const _x = _foreach_element._0;
        const _y = _foreach_element._1;
        x = _x;
        y = _y;
        break _L;
      }
      if (x === a && y === b) {
        return edges;
      }
      _tmp = _ + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  const out = edges;
  _M0MPC15array5Array4pushGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(out, { _0: a, _1: b });
  return out;
}
function _M0FP311vicTop_2dcw10vsql_2dmbt4emit8add__raw(raw_nodes, table) {
  const _bind = raw_nodes.len;
  const _bind$2 = raw_nodes.buf;
  let _tmp = 0;
  while (true) {
    const _ = _tmp;
    if (_ < _bind) {
      const x = _bind$2[_];
      if (x === table) {
        return raw_nodes;
      }
      _tmp = _ + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  const out = raw_nodes;
  _M0MPC15array5Array4pushGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(out, table);
  return out;
}
function _M0FP311vicTop_2dcw10vsql_2dmbt4emit6id__of(entries, table) {
  const _bind = entries.len;
  const _bind$2 = entries.buf;
  let _tmp = 0;
  while (true) {
    const _ = _tmp;
    if (_ < _bind) {
      const _foreach_element = _bind$2[_];
      let t;
      let id;
      _L: {
        const _t = _foreach_element._0;
        const _id = _foreach_element._1;
        t = _t;
        id = _id;
        break _L;
      }
      if (t === table) {
        return id;
      }
      _tmp = _ + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  return table;
}
function _M0FP311vicTop_2dcw10vsql_2dmbt4emit22mermaid__label__escape(label) {
  if (!_M0MPC16string6String8contains(label, new _M0TPC16string10StringView("\"", 0, 1))) {
    return label;
  }
  const sb = _M0MPB13StringBuilder21StringBuilder_2einner(8);
  const n = label.length;
  let _tmp = 0;
  while (true) {
    const i = _tmp;
    if (i < n) {
      if ((i >>> 0 < label.length ? label.charCodeAt(i) : $oob()) === 34) {
        _M0IPB13StringBuilderPB6Logger13write__string(sb, "#quot;");
      } else {
        _M0MPB13StringBuilder17write__stringview(sb, _M0MPC16string6String21clamped__view_2einner(label, i, i + 1 | 0));
      }
      _tmp = i + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  return _M0MPB13StringBuilder10to__string(sb);
}
function _M0FP311vicTop_2dcw10vsql_2dmbt4emit18has__duplicate__id(entries) {
  const n = _M0MPC15array5Array6lengthGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(entries);
  let _tmp = 0;
  while (true) {
    const i = _tmp;
    if (i < n) {
      let _tmp$2 = i + 1 | 0;
      while (true) {
        const j = _tmp$2;
        if (j < n) {
          if (_M0MPC15array5Array2atGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(entries, i)._1 === _M0MPC15array5Array2atGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(entries, j)._1) {
            return true;
          }
          _tmp$2 = j + 1 | 0;
          continue;
        } else {
          break;
        }
      }
      _tmp = i + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  return false;
}
function _M0FP311vicTop_2dcw10vsql_2dmbt4emit12hash__suffix(s) {
  const h = new _M0TPB8MutLocalGiE(5381);
  const n = s.length;
  const i = new _M0TPB8MutLocalGiE(0);
  while (true) {
    if (i.val < n) {
      const _tmp = Math.imul(h.val, 33) | 0;
      const _tmp$2 = i.val;
      h.val = _tmp + (_tmp$2 >>> 0 < s.length ? s.charCodeAt(_tmp$2) : $oob()) | 0;
      i.val = i.val + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  if (h.val < 0) {
    h.val = -h.val | 0;
  }
  const digits = "0123456789abcdefghijklmnopqrstuvwxyz";
  const dn = digits.length;
  const v = new _M0TPB8MutLocalGiE(h.val);
  const chars = new _M0TPB5ArrayGcE([], 0);
  const k = new _M0TPB8MutLocalGiE(0);
  while (true) {
    if (k.val < 4) {
      if (dn === 0) {
        $panic();
      }
      const _tmp = v.val % dn | 0;
      _M0MPC15array5Array4pushGcE(chars, _M0MPC16option6Option10unwrap__orGcE(_M0MPC16uint166UInt168to__char(_tmp >>> 0 < digits.length ? digits.charCodeAt(_tmp) : $oob()), 48));
      if (dn === 0) {
        $panic();
      }
      v.val = v.val / dn | 0;
      k.val = k.val + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  const sb = _M0MPB13StringBuilder21StringBuilder_2einner(8);
  const j = new _M0TPB8MutLocalGiE(3);
  while (true) {
    if (j.val >= 0) {
      _M0IPB13StringBuilderPB6Logger11write__char(sb, _M0MPC15array5Array2atGcE(chars, j.val));
      j.val = j.val - 1 | 0;
      continue;
    } else {
      break;
    }
  }
  return _M0MPB13StringBuilder10to__string(sb);
}
function _M0FP311vicTop_2dcw10vsql_2dmbt4emit9id__count(entries, id) {
  const n = new _M0TPB8MutLocalGiE(0);
  const _bind = entries.len;
  const _bind$2 = entries.buf;
  let _tmp = 0;
  while (true) {
    const _ = _tmp;
    if (_ < _bind) {
      const _foreach_element = _bind$2[_];
      let x;
      _L: {
        const _x = _foreach_element._1;
        x = _x;
        break _L;
      }
      if (x === id) {
        n.val = n.val + 1 | 0;
      }
      _tmp = _ + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  return n.val;
}
function _M0FP311vicTop_2dcw10vsql_2dmbt4emit23mermaid__node__id__base(table) {
  const sb = _M0MPB13StringBuilder21StringBuilder_2einner(8);
  const n = table.length;
  const i = new _M0TPB8MutLocalGiE(0);
  while (true) {
    if (i.val < n) {
      const _tmp = i.val;
      const c = _tmp >>> 0 < table.length ? table.charCodeAt(_tmp) : $oob();
      const ok = c >= 65 && c <= 90 || (c >= 97 && c <= 122 || (c >= 48 && c <= 57 || c === 95));
      if (ok) {
        _M0MPB13StringBuilder17write__stringview(sb, _M0MPC16string6String21clamped__view_2einner(table, i.val, i.val + 1 | 0));
      } else {
        _M0MPB13StringBuilder17write__stringview(sb, new _M0TPC16string10StringView("_", 0, 1));
      }
      i.val = i.val + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  return _M0MPB13StringBuilder10to__string(sb);
}
function _M0FP311vicTop_2dcw10vsql_2dmbt4emit18resolve__node__ids(raw_nodes) {
  const base = new _M0TPB5ArrayGUssEE([], 0);
  const _bind = raw_nodes.len;
  const _bind$2 = raw_nodes.buf;
  let _tmp = 0;
  while (true) {
    const _ = _tmp;
    if (_ < _bind) {
      const t = _bind$2[_];
      _M0MPC15array5Array4pushGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(base, { _0: t, _1: _M0FP311vicTop_2dcw10vsql_2dmbt4emit23mermaid__node__id__base(t) });
      _tmp = _ + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  const out = new _M0TPB5ArrayGUssEE([], 0);
  const _bind$3 = base.len;
  const _bind$4 = base.buf;
  let _tmp$2 = 0;
  while (true) {
    const _ = _tmp$2;
    if (_ < _bind$3) {
      const _foreach_element = _bind$4[_];
      let t;
      let b;
      _L: {
        const _t = _foreach_element._0;
        const _b = _foreach_element._1;
        t = _t;
        b = _b;
        break _L;
      }
      const count = new _M0TPB8MutLocalGiE(0);
      const _bind$5 = base.len;
      const _bind$6 = base.buf;
      let _tmp$3 = 0;
      while (true) {
        const _$2 = _tmp$3;
        if (_$2 < _bind$5) {
          const _foreach_element$2 = _bind$6[_$2];
          let b2;
          _L$2: {
            const _b2 = _foreach_element$2._1;
            b2 = _b2;
            break _L$2;
          }
          if (b2 === b) {
            count.val = count.val + 1 | 0;
          }
          _tmp$3 = _$2 + 1 | 0;
          continue;
        } else {
          break;
        }
      }
      if (count.val >= 2) {
        _M0MPC15array5Array4pushGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(out, { _0: t, _1: `${b}__${_M0FP311vicTop_2dcw10vsql_2dmbt4emit12hash__suffix(t)}` });
      } else {
        _M0MPC15array5Array4pushGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(out, { _0: t, _1: b });
      }
      _tmp$2 = _ + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  const salt = new _M0TPB8MutLocalGiE(0);
  while (true) {
    if (salt.val < 64 && _M0FP311vicTop_2dcw10vsql_2dmbt4emit18has__duplicate__id(out)) {
      salt.val = salt.val + 1 | 0;
      let _tmp$3 = 0;
      while (true) {
        const idx = _tmp$3;
        if (idx < _M0MPC15array5Array6lengthGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(out)) {
          let t;
          let id;
          _L: {
            const _bind$5 = _M0MPC15array5Array2atGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(out, idx);
            const _t = _bind$5._0;
            const _id = _bind$5._1;
            t = _t;
            id = _id;
            break _L;
          }
          if (_M0FP311vicTop_2dcw10vsql_2dmbt4emit9id__count(out, id) >= 2) {
            const b = _M0FP311vicTop_2dcw10vsql_2dmbt4emit23mermaid__node__id__base(t);
            _M0MPC15array5Array3setGUssEE(out, idx, { _0: t, _1: `${b}__${_M0FP311vicTop_2dcw10vsql_2dmbt4emit12hash__suffix(`${t}#${_M0MPC13int3Int18to__string_2einner(salt.val, 10)}`)}` });
          }
          _tmp$3 = idx + 1 | 0;
          continue;
        } else {
          break;
        }
      }
      continue;
    } else {
      break;
    }
  }
  return out;
}
function _M0FP311vicTop_2dcw10vsql_2dmbt4emit13emit__mermaid(deps) {
  const sb = _M0MPB13StringBuilder21StringBuilder_2einner(8);
  _M0MPB13StringBuilder17write__stringview(sb, new _M0TPC16string10StringView("graph LR\n", 0, 9));
  const raw_nodes = new _M0TPB8MutLocalGRPB5ArrayGsEE(new _M0TPB5ArrayGsE([], 0));
  const _bind = deps.statements;
  const _bind$2 = _bind.len;
  const _bind$3 = _bind.buf;
  let _tmp = 0;
  while (true) {
    const _ = _tmp;
    if (_ < _bind$2) {
      const s = _bind$3[_];
      const _bind$4 = s.reads;
      const _bind$5 = _bind$4.len;
      const _bind$6 = _bind$4.buf;
      let _tmp$2 = 0;
      while (true) {
        const _$2 = _tmp$2;
        if (_$2 < _bind$5) {
          const r = _bind$6[_$2];
          raw_nodes.val = _M0FP311vicTop_2dcw10vsql_2dmbt4emit8add__raw(raw_nodes.val, r.table);
          _tmp$2 = _$2 + 1 | 0;
          continue;
        } else {
          break;
        }
      }
      const _bind$7 = s.writes;
      const _bind$8 = _bind$7.len;
      const _bind$9 = _bind$7.buf;
      let _tmp$3 = 0;
      while (true) {
        const _$2 = _tmp$3;
        if (_$2 < _bind$8) {
          const w = _bind$9[_$2];
          raw_nodes.val = _M0FP311vicTop_2dcw10vsql_2dmbt4emit8add__raw(raw_nodes.val, w.table);
          _tmp$3 = _$2 + 1 | 0;
          continue;
        } else {
          break;
        }
      }
      _tmp = _ + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  const id_entries = _M0FP311vicTop_2dcw10vsql_2dmbt4emit18resolve__node__ids(raw_nodes.val);
  const nodes = new _M0TPB5ArrayGUssEE([], 0);
  const _bind$4 = raw_nodes.val;
  const _bind$5 = _bind$4.len;
  const _bind$6 = _bind$4.buf;
  let _tmp$2 = 0;
  while (true) {
    const _ = _tmp$2;
    if (_ < _bind$5) {
      const t = _bind$6[_];
      _M0MPC15array5Array4pushGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(nodes, { _0: _M0FP311vicTop_2dcw10vsql_2dmbt4emit6id__of(id_entries, t), _1: t });
      _tmp$2 = _ + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  const edges = new _M0TPB8MutLocalGRPB5ArrayGUssEEE(new _M0TPB5ArrayGUssEE([], 0));
  const _bind$7 = deps.statements;
  const _bind$8 = _bind$7.len;
  const _bind$9 = _bind$7.buf;
  let _tmp$3 = 0;
  while (true) {
    const _ = _tmp$3;
    if (_ < _bind$8) {
      const s = _bind$9[_];
      const _bind$10 = s.reads;
      const _bind$11 = _bind$10.len;
      const _bind$12 = _bind$10.buf;
      let _tmp$4 = 0;
      while (true) {
        const _$2 = _tmp$4;
        if (_$2 < _bind$11) {
          const r = _bind$12[_$2];
          const _bind$13 = s.writes;
          const _bind$14 = _bind$13.len;
          const _bind$15 = _bind$13.buf;
          let _tmp$5 = 0;
          while (true) {
            const _$3 = _tmp$5;
            if (_$3 < _bind$14) {
              const w = _bind$15[_$3];
              edges.val = _M0FP311vicTop_2dcw10vsql_2dmbt4emit9add__edge(edges.val, _M0FP311vicTop_2dcw10vsql_2dmbt4emit6id__of(id_entries, r.table), _M0FP311vicTop_2dcw10vsql_2dmbt4emit6id__of(id_entries, w.table));
              _tmp$5 = _$3 + 1 | 0;
              continue;
            } else {
              break;
            }
          }
          _tmp$4 = _$2 + 1 | 0;
          continue;
        } else {
          break;
        }
      }
      _tmp$3 = _ + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  const _bind$10 = nodes.len;
  const _bind$11 = nodes.buf;
  let _tmp$4 = 0;
  while (true) {
    const _ = _tmp$4;
    if (_ < _bind$10) {
      const _foreach_element = _bind$11[_];
      let id;
      let label;
      _L: {
        const _id = _foreach_element._0;
        const _label = _foreach_element._1;
        id = _id;
        label = _label;
        break _L;
      }
      const _bind$12 = `  ${id}[\"${_M0FP311vicTop_2dcw10vsql_2dmbt4emit22mermaid__label__escape(label)}\"]\n`;
      _M0MPB13StringBuilder17write__stringview(sb, new _M0TPC16string10StringView(_bind$12, 0, _bind$12.length));
      _tmp$4 = _ + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  const _bind$12 = edges.val;
  const _bind$13 = _bind$12.len;
  const _bind$14 = _bind$12.buf;
  let _tmp$5 = 0;
  while (true) {
    const _ = _tmp$5;
    if (_ < _bind$13) {
      const _foreach_element = _bind$14[_];
      let a;
      let b;
      _L: {
        const _a = _foreach_element._0;
        const _b = _foreach_element._1;
        a = _a;
        b = _b;
        break _L;
      }
      const _bind$15 = `  ${a} --> ${b}\n`;
      _M0MPB13StringBuilder17write__stringview(sb, new _M0TPC16string10StringView(_bind$15, 0, _bind$15.length));
      _tmp$5 = _ + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  return _M0MPB13StringBuilder10to__string(sb);
}
function _M0FP411vicTop_2dcw10vsql_2dmbt8adapters10playground12dialect__ref(name) {
  return name === "postgres" ? { self: _M0MP311vicTop_2dcw10vsql_2dmbt7dialect15PostgresDialect15PostgresDialect(), method_table: _M0FP0107vicTop_2dcw_2fvsql_2dmbt_2fdialect_2fPostgresDialect_24as_24_40vicTop_2dcw_2fvsql_2dmbt_2fdialect_2eDialect } : { self: _M0MP311vicTop_2dcw10vsql_2dmbt7dialect12SparkDialect12SparkDialect(), method_table: _M0FP0104vicTop_2dcw_2fvsql_2dmbt_2fdialect_2fSparkDialect_24as_24_40vicTop_2dcw_2fvsql_2dmbt_2fdialect_2eDialect };
}
function _M0FP411vicTop_2dcw10vsql_2dmbt8adapters10playground11render__err(e) {
  return `render error at line ${_M0MPC13int3Int18to__string_2einner(e.line, 10)}: [${e.code}] ${e.message}`;
}
function _M0FP411vicTop_2dcw10vsql_2dmbt8adapters10playground21render__selfcontained(doc) {
  const resolve = (_discard_) => new _M0DTPB6ResultGssE3Err("no --@sql fragments in the playground (browser has no filesystem)");
  return _M0FP311vicTop_2dcw10vsql_2dmbt4core6render(doc, resolve, undefined, _M0DTPC16option6OptionGOsE4None__);
}
function _M0FP411vicTop_2dcw10vsql_2dmbt8adapters10playground9scan__err(e) {
  return `scan error at line ${_M0MPC13int3Int18to__string_2einner(e.line, 10)}: [${e.code}] ${e.message}`;
}
function _M0FP411vicTop_2dcw10vsql_2dmbt8adapters10playground10vsql__emit(template, dialect) {
  const d = _M0FP411vicTop_2dcw10vsql_2dmbt8adapters10playground12dialect__ref(dialect);
  let doc;
  _L: {
    let e;
    _L$2: {
      const _bind = _M0FP311vicTop_2dcw10vsql_2dmbt4core4scan(template);
      if (_bind.$tag === 0) {
        const _Err = _bind;
        const _e = _Err._0;
        e = _e;
        break _L$2;
      } else {
        const _Ok = _bind;
        const _doc = _Ok._0;
        doc = _doc;
        break _L;
      }
    }
    return _M0FP411vicTop_2dcw10vsql_2dmbt8adapters10playground9scan__err(e);
  }
  let r;
  _L$2: {
    let e;
    _L$3: {
      const _bind = _M0FP411vicTop_2dcw10vsql_2dmbt8adapters10playground21render__selfcontained(doc);
      if (_bind.$tag === 0) {
        const _Err = _bind;
        const _e = _Err._0;
        e = _e;
        break _L$3;
      } else {
        const _Ok = _bind;
        const _r = _Ok._0;
        r = _r;
        break _L$2;
      }
    }
    return _M0FP411vicTop_2dcw10vsql_2dmbt8adapters10playground11render__err(e);
  }
  let message;
  _L$3: {
    const _bind = _M0FP311vicTop_2dcw10vsql_2dmbt7dialect28transform__document__checked(d, r);
    if (_bind.$tag === 1) {
      const _Ok = _bind;
      const _sql = _Ok._0;
      return _sql;
    } else {
      const _Err = _bind;
      const _message = _Err._0;
      message = _message;
      break _L$3;
    }
  }
  return `dialect error: ${message}`;
}
function _M0FP411vicTop_2dcw10vsql_2dmbt8adapters10playground10vsql__plan(template, _opt) {
  let doc;
  _L: {
    let e;
    _L$2: {
      const _bind = _M0FP311vicTop_2dcw10vsql_2dmbt4core4scan(template);
      if (_bind.$tag === 0) {
        const _Err = _bind;
        const _e = _Err._0;
        e = _e;
        break _L$2;
      } else {
        const _Ok = _bind;
        const _doc = _Ok._0;
        doc = _doc;
        break _L;
      }
    }
    return _M0FP411vicTop_2dcw10vsql_2dmbt8adapters10playground9scan__err(e);
  }
  let r;
  _L$2: {
    let e;
    _L$3: {
      const _bind = _M0FP411vicTop_2dcw10vsql_2dmbt8adapters10playground21render__selfcontained(doc);
      if (_bind.$tag === 0) {
        const _Err = _bind;
        const _e = _Err._0;
        e = _e;
        break _L$3;
      } else {
        const _Ok = _bind;
        const _r = _Ok._0;
        r = _r;
        break _L$2;
      }
    }
    return _M0FP411vicTop_2dcw10vsql_2dmbt8adapters10playground11render__err(e);
  }
  return _M0FP311vicTop_2dcw10vsql_2dmbt4emit10emit__plan(_M0FP311vicTop_2dcw10vsql_2dmbt4emit11build__plan(doc, r, "<playground>"));
}
function _M0FP411vicTop_2dcw10vsql_2dmbt8adapters10playground10vsql__deps(template, _opt) {
  let doc;
  _L: {
    let e;
    _L$2: {
      const _bind = _M0FP311vicTop_2dcw10vsql_2dmbt4core4scan(template);
      if (_bind.$tag === 0) {
        const _Err = _bind;
        const _e = _Err._0;
        e = _e;
        break _L$2;
      } else {
        const _Ok = _bind;
        const _doc = _Ok._0;
        doc = _doc;
        break _L;
      }
    }
    return _M0FP411vicTop_2dcw10vsql_2dmbt8adapters10playground9scan__err(e);
  }
  let r;
  _L$2: {
    let e;
    _L$3: {
      const _bind = _M0FP411vicTop_2dcw10vsql_2dmbt8adapters10playground21render__selfcontained(doc);
      if (_bind.$tag === 0) {
        const _Err = _bind;
        const _e = _Err._0;
        e = _e;
        break _L$3;
      } else {
        const _Ok = _bind;
        const _r = _Ok._0;
        r = _r;
        break _L$2;
      }
    }
    return _M0FP411vicTop_2dcw10vsql_2dmbt8adapters10playground11render__err(e);
  }
  return _M0FP311vicTop_2dcw10vsql_2dmbt7analyze18render__deps__text(_M0FP311vicTop_2dcw10vsql_2dmbt7analyze13extract__deps(r));
}
function _M0FP411vicTop_2dcw10vsql_2dmbt8adapters10playground11vsql__graph(template, _opt) {
  let doc;
  _L: {
    let e;
    _L$2: {
      const _bind = _M0FP311vicTop_2dcw10vsql_2dmbt4core4scan(template);
      if (_bind.$tag === 0) {
        const _Err = _bind;
        const _e = _Err._0;
        e = _e;
        break _L$2;
      } else {
        const _Ok = _bind;
        const _doc = _Ok._0;
        doc = _doc;
        break _L;
      }
    }
    return _M0FP411vicTop_2dcw10vsql_2dmbt8adapters10playground9scan__err(e);
  }
  let r;
  _L$2: {
    let e;
    _L$3: {
      const _bind = _M0FP411vicTop_2dcw10vsql_2dmbt8adapters10playground21render__selfcontained(doc);
      if (_bind.$tag === 0) {
        const _Err = _bind;
        const _e = _Err._0;
        e = _e;
        break _L$3;
      } else {
        const _Ok = _bind;
        const _r = _Ok._0;
        r = _r;
        break _L$2;
      }
    }
    return _M0FP411vicTop_2dcw10vsql_2dmbt8adapters10playground11render__err(e);
  }
  return _M0FP311vicTop_2dcw10vsql_2dmbt4emit13emit__mermaid(_M0FP311vicTop_2dcw10vsql_2dmbt7analyze13extract__deps(r));
}
function _M0FP411vicTop_2dcw10vsql_2dmbt8adapters10playground10vsql__lint(template, _opt) {
  let doc;
  _L: {
    let e;
    _L$2: {
      const _bind = _M0FP311vicTop_2dcw10vsql_2dmbt4core4scan(template);
      if (_bind.$tag === 0) {
        const _Err = _bind;
        const _e = _Err._0;
        e = _e;
        break _L$2;
      } else {
        const _Ok = _bind;
        const _doc = _Ok._0;
        doc = _doc;
        break _L;
      }
    }
    return _M0FP411vicTop_2dcw10vsql_2dmbt8adapters10playground9scan__err(e);
  }
  let r;
  _L$2: {
    const _bind = _M0FP411vicTop_2dcw10vsql_2dmbt8adapters10playground21render__selfcontained(doc);
    if (_bind.$tag === 1) {
      const _Ok = _bind;
      const _r = _Ok._0;
      r = _r;
      break _L$2;
    } else {
      return _M0FP311vicTop_2dcw10vsql_2dmbt7analyze18render__lint__text(_M0FP311vicTop_2dcw10vsql_2dmbt7analyze4lint(doc, _M0FP311vicTop_2dcw10vsql_2dmbt4core19pass__through__text(doc)));
    }
  }
  return _M0FP311vicTop_2dcw10vsql_2dmbt7analyze18render__lint__text(_M0FP311vicTop_2dcw10vsql_2dmbt7analyze4lint(doc, r));
}
function _M0FP411vicTop_2dcw10vsql_2dmbt8adapters10playground13vsql__version(_a, _b) {
  return "0.1.0";
}
(() => {
  _M0FP411vicTop_2dcw10vsql_2dmbt8adapters10playground7publish("vsqlEmit", _M0FP411vicTop_2dcw10vsql_2dmbt8adapters10playground10vsql__emit);
  _M0FP411vicTop_2dcw10vsql_2dmbt8adapters10playground7publish("vsqlPlan", _M0FP411vicTop_2dcw10vsql_2dmbt8adapters10playground10vsql__plan);
  _M0FP411vicTop_2dcw10vsql_2dmbt8adapters10playground7publish("vsqlDeps", _M0FP411vicTop_2dcw10vsql_2dmbt8adapters10playground10vsql__deps);
  _M0FP411vicTop_2dcw10vsql_2dmbt8adapters10playground7publish("vsqlGraph", _M0FP411vicTop_2dcw10vsql_2dmbt8adapters10playground11vsql__graph);
  _M0FP411vicTop_2dcw10vsql_2dmbt8adapters10playground7publish("vsqlLint", _M0FP411vicTop_2dcw10vsql_2dmbt8adapters10playground10vsql__lint);
  _M0FP411vicTop_2dcw10vsql_2dmbt8adapters10playground7publish("vsqlVersion", _M0FP411vicTop_2dcw10vsql_2dmbt8adapters10playground13vsql__version);
})();
//# sourceMappingURL=playground.js.map
