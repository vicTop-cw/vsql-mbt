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
function _M0TPB8MutLocalGjE(param0) {
  this.val = param0;
}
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
function _M0TPB4IterGRPC16string10StringViewE(param0, param1) {
  this.f = param0;
  this.size_hint = param1;
}
function _M0TPB8MutLocalGORPC16string10StringViewE(param0) {
  this.val = param0;
}
function _M0TPB3MapGsRPC14json4JsonE(param0, param1, param2, param3, param4, param5, param6) {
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
function _M0TPB8MutLocalGORPB5EntryGsRPC14json4JsonEE(param0) {
  this.val = param0;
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
function _M0TPB8MutLocalGRPC14json4JsonE(param0) {
  this.val = param0;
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
function _M0TP311vicTop_2dcw10vsql_2dmbt4core9CheckSpec(param0, param1) {
  this.spec = param0;
  this.line = param1;
}
function _M0TP311vicTop_2dcw10vsql_2dmbt4core8Document(param0, param1, param2, param3, param4, param5, param6) {
  this.segments = param0;
  this.vars = param1;
  this.checks = param2;
  this.includes = param3;
  this.saves = param4;
  this.loops = param5;
  this.ends_with_newline = param6;
}
function _M0TP311vicTop_2dcw10vsql_2dmbt4core8LoopSpec(param0, param1, param2, param3, param4) {
  this.name = param0;
  this.start = param1;
  this.end = param2;
  this.line = param3;
  this.end_line = param4;
}
function _M0TP311vicTop_2dcw10vsql_2dmbt4core8SaveSpec(param0, param1) {
  this.path = param0;
  this.line = param1;
}
function _M0TP311vicTop_2dcw10vsql_2dmbt4core10SqlInclude(param0, param1) {
  this.path = param0;
  this.line = param1;
}
function _M0TP311vicTop_2dcw10vsql_2dmbt4core6VarDef(param0, param1, param2) {
  this.name = param0;
  this.value = param1;
  this.line = param2;
}
function _M0TP311vicTop_2dcw10vsql_2dmbt4core9VsqlError(param0, param1, param2) {
  this.code = param0;
  this.line = param1;
  this.message = param2;
}
function _M0TPB8MutLocalGRPB5ArrayGsEE(param0) {
  this.val = param0;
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
function _M0TPB5ArrayGiE(param0, param1) {
  this.buf = param0;
  this.len = param1;
}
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
function _M0DTP311vicTop_2dcw10vsql_2dmbt4core7Segment4Save(param0, param1, param2) {
  this._0 = param0;
  this._1 = param1;
  this._2 = param2;
}
_M0DTP311vicTop_2dcw10vsql_2dmbt4core7Segment4Save.prototype.$tag = 3;
function _M0DTP311vicTop_2dcw10vsql_2dmbt4core7Segment9LoopStart(param0, param1, param2, param3, param4) {
  this._0 = param0;
  this._1 = param1;
  this._2 = param2;
  this._3 = param3;
  this._4 = param4;
}
_M0DTP311vicTop_2dcw10vsql_2dmbt4core7Segment9LoopStart.prototype.$tag = 4;
function _M0DTP311vicTop_2dcw10vsql_2dmbt4core7Segment7LoopEnd(param0, param1) {
  this._0 = param0;
  this._1 = param1;
}
_M0DTP311vicTop_2dcw10vsql_2dmbt4core7Segment7LoopEnd.prototype.$tag = 5;
function _M0DTP311vicTop_2dcw10vsql_2dmbt4core7Segment3Raw(param0, param1) {
  this._0 = param0;
  this._1 = param1;
}
_M0DTP311vicTop_2dcw10vsql_2dmbt4core7Segment3Raw.prototype.$tag = 6;
function _M0DTPB6ResultGRP311vicTop_2dcw10vsql_2dmbt4core8DocumentRP311vicTop_2dcw10vsql_2dmbt4core9VsqlErrorE3Err(param0) {
  this._0 = param0;
}
_M0DTPB6ResultGRP311vicTop_2dcw10vsql_2dmbt4core8DocumentRP311vicTop_2dcw10vsql_2dmbt4core9VsqlErrorE3Err.prototype.$tag = 0;
function _M0DTPB6ResultGRP311vicTop_2dcw10vsql_2dmbt4core8DocumentRP311vicTop_2dcw10vsql_2dmbt4core9VsqlErrorE2Ok(param0) {
  this._0 = param0;
}
_M0DTPB6ResultGRP311vicTop_2dcw10vsql_2dmbt4core8DocumentRP311vicTop_2dcw10vsql_2dmbt4core9VsqlErrorE2Ok.prototype.$tag = 1;
function _M0TPB8MutLocalGbE(param0) {
  this.val = param0;
}
function _M0TPB8MutLocalGsE(param0) {
  this.val = param0;
}
function _M0TPB8MutLocalGRPC16string10StringViewE(param0) {
  this.val = param0;
}
function _M0DTPB6ResultGsRP311vicTop_2dcw10vsql_2dmbt4core9VsqlErrorE3Err(param0) {
  this._0 = param0;
}
_M0DTPB6ResultGsRP311vicTop_2dcw10vsql_2dmbt4core9VsqlErrorE3Err.prototype.$tag = 0;
function _M0DTPB6ResultGsRP311vicTop_2dcw10vsql_2dmbt4core9VsqlErrorE2Ok(param0) {
  this._0 = param0;
}
_M0DTPB6ResultGsRP311vicTop_2dcw10vsql_2dmbt4core9VsqlErrorE2Ok.prototype.$tag = 1;
function _M0TP311vicTop_2dcw10vsql_2dmbt4core13PartitionSpec(param0, param1) {
  this.column = param0;
  this.value = param1;
}
function _M0TP311vicTop_2dcw10vsql_2dmbt4core8TableDep(param0, param1, param2) {
  this.kind = param0;
  this.table = param1;
  this.line = param2;
}
function _M0TP311vicTop_2dcw10vsql_2dmbt4core9CheckPlan(param0, param1, param2, param3, param4, param5) {
  this.rule = param0;
  this.target = param1;
  this.op = param2;
  this.expected = param3;
  this.spec = param4;
  this.line = param5;
}
function _M0TP311vicTop_2dcw10vsql_2dmbt4core4Stmt(param0, param1, param2, param3, param4) {
  this.text = param0;
  this.line = param1;
  this.deps = param2;
  this.partitions = param3;
  this.full_table_scan = param4;
}
function _M0TP311vicTop_2dcw10vsql_2dmbt4core4Plan(param0, param1, param2, param3, param4, param5, param6) {
  this.version = param0;
  this.template = param1;
  this.vars = param2;
  this.loops = param3;
  this.checks = param4;
  this.statements = param5;
  this.saves = param6;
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
function _M0TPB5ArrayGUiiEE(param0, param1) {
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
function _M0TPB5ArrayGRP311vicTop_2dcw10vsql_2dmbt4core13PartitionSpecE(param0, param1) {
  this.buf = param0;
  this.len = param1;
}
function _M0TP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmt(param0, param1, param2, param3, param4, param5) {
  this.start_line = param0;
  this.end_line = param1;
  this.reads = param2;
  this.writes = param3;
  this.partitions = param4;
  this.full_table_scan = param5;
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
function _M0TP311vicTop_2dcw10vsql_2dmbt7analyze10LintReport(param0, param1, param2) {
  this.findings = param0;
  this.errors = param1;
  this.warnings = param2;
}
function _M0TPB5ArrayGRP311vicTop_2dcw10vsql_2dmbt4core8TableDepE(param0, param1) {
  this.buf = param0;
  this.len = param1;
}
function _M0TPB8MutLocalGRPB13StringBuilderE(param0) {
  this.val = param0;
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
function _M0TPB9ArrayViewGUsRPC14json4JsonEE(param0, param1, param2) {
  this.buf = param0;
  this.start = param1;
  this.end = param2;
}
function _M0TPB5ArrayGRPC14json4JsonE(param0, param1) {
  this.buf = param0;
  this.len = param1;
}
function _M0TPB5ArrayGUsRPC14json4JsonEE(param0, param1) {
  this.buf = param0;
  this.len = param1;
}
function _M0TPB8MutLocalGRPB5ArrayGUssEEE(param0) {
  this.val = param0;
}
function _M0TPB5ArrayGUssEE(param0, param1) {
  this.buf = param0;
  this.len = param1;
}
var _M0FP411vicTop_2dcw10vsql_2dmbt8adapters10playground7publish = (name, f) => { globalThis[name] = f };
function _M0DTPB6ResultGssE3Err(param0) {
  this._0 = param0;
}
_M0DTPB6ResultGssE3Err.prototype.$tag = 0;
function _M0DTPB6ResultGssE2Ok(param0) {
  this._0 = param0;
}
_M0DTPB6ResultGssE2Ok.prototype.$tag = 1;
var _M0FP0104vicTop_2dcw_2fvsql_2dmbt_2fdialect_2fSparkDialect_24as_24_40vicTop_2dcw_2fvsql_2dmbt_2fdialect_2eDialect = { method_0: _M0IP311vicTop_2dcw10vsql_2dmbt7dialect12SparkDialectP311vicTop_2dcw10vsql_2dmbt7dialect7Dialect4name, method_1: _M0IP311vicTop_2dcw10vsql_2dmbt7dialect12SparkDialectP311vicTop_2dcw10vsql_2dmbt7dialect7Dialect13escape__ident, method_2: _M0IP311vicTop_2dcw10vsql_2dmbt7dialect12SparkDialectP311vicTop_2dcw10vsql_2dmbt7dialect7Dialect20transform__statement };
var _M0FP092moonbitlang_2fcore_2fbuiltin_2fStringBuilder_24as_24_40moonbitlang_2fcore_2fbuiltin_2eLogger = { method_0: _M0IPB13StringBuilderPB6Logger13write__string, method_1: _M0IP016_24default__implPB6Logger16write__substringGRPB13StringBuilderE, method_2: _M0IPB13StringBuilderPB6Logger11write__view, method_3: _M0IPB13StringBuilderPB6Logger11write__char, method_4: _M0IP016_24default__implPB6Logger28write__string__interpolationGRPB13StringBuilderE, method_5: _M0IP016_24default__implPB6Logger5writeGRPB13StringBuilderE };
var _M0FP0107vicTop_2dcw_2fvsql_2dmbt_2fdialect_2fPostgresDialect_24as_24_40vicTop_2dcw_2fvsql_2dmbt_2fdialect_2eDialect = { method_0: _M0IP311vicTop_2dcw10vsql_2dmbt7dialect15PostgresDialectP311vicTop_2dcw10vsql_2dmbt7dialect7Dialect4name, method_1: _M0IP311vicTop_2dcw10vsql_2dmbt7dialect15PostgresDialectP311vicTop_2dcw10vsql_2dmbt7dialect7Dialect13escape__ident, method_2: _M0IP311vicTop_2dcw10vsql_2dmbt7dialect15PostgresDialectP311vicTop_2dcw10vsql_2dmbt7dialect7Dialect20transform__statement };
var _M0FPB23default__init__capacity = 8;
var _M0FPB18double__max__value = $i64_reinterpret_f64(9218868437227405311n);
var _M0FPB18double__min__value = $i64_reinterpret_f64(18442240474082181119n);
var _M0FPB4seed = _M0FPB12random__seed();
function _M0MPC15array5Array6bufferGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(self) {
  return self.buf;
}
function _M0MPC15array5Array6bufferGiE(self) {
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
function _M0MPB18UninitializedArray6lengthGiE(self) {
  return self.length;
}
function _M0MPC15array10FixedArray12unsafe__blitGRPB17UnsafeMaybeUninitGRP311vicTop_2dcw10vsql_2dmbt7analyze9StmtBlockEE(dst, dst_offset, src, src_offset, len) {
  if (dst === src && dst_offset < src_offset) {
    const _bind = 0;
    let _tmp = _bind;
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
    const _bind = 0;
    let _tmp = len - 1 | 0;
    let _tmp$2 = len > _bind;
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
        _tmp$2 = i > _bind;
        continue;
      } else {
        return;
      }
    }
  }
}
function _M0MPC15array10FixedArray12unsafe__blitGRPB17UnsafeMaybeUninitGiEE(dst, dst_offset, src, src_offset, len) {
  if (dst === src && dst_offset < src_offset) {
    const _bind = 0;
    let _tmp = _bind;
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
    const _bind = 0;
    let _tmp = len - 1 | 0;
    let _tmp$2 = len > _bind;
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
        _tmp$2 = i > _bind;
        continue;
      } else {
        return;
      }
    }
  }
}
function _M0MPB18UninitializedArray12unsafe__blitGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(dst, dst_offset, src, src_offset, len) {
  _M0MPC15array10FixedArray12unsafe__blitGRPB17UnsafeMaybeUninitGRP311vicTop_2dcw10vsql_2dmbt7analyze9StmtBlockEE(dst, dst_offset, src, src_offset, len);
}
function _M0MPB18UninitializedArray12unsafe__blitGiE(dst, dst_offset, src, src_offset, len) {
  _M0MPC15array10FixedArray12unsafe__blitGRPB17UnsafeMaybeUninitGiEE(dst, dst_offset, src, src_offset, len);
}
function _M0MPB18UninitializedArray23unsafe__make__and__blitGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(src, allocate_len, src_offset, dst_offset, blit_len) {
  const dst = new Array(allocate_len);
  _M0MPB18UninitializedArray12unsafe__blitGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(dst, dst_offset, src, src_offset, blit_len);
  return dst;
}
function _M0MPB18UninitializedArray23unsafe__make__and__blitGiE(src, allocate_len, src_offset, dst_offset, blit_len) {
  const dst = new Array(allocate_len);
  _M0MPB18UninitializedArray12unsafe__blitGiE(dst, dst_offset, src, src_offset, blit_len);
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
function _M0MPC13int3Int16unsafe__to__char(self) {
  return self;
}
function _M0MPC14byte4Byte8to__char(self) {
  return self;
}
function _M0MPB13StringBuilder21StringBuilder_2einner(capacity) {
  if (capacity >= 0) {
    return new _M0TPB13StringBuilder("");
  } else {
    return $panic("capacity must be non-negative");
  }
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
function _M0MPC14byte4Byte7to__hex(b) {
  const to_hex_digit = (i) => i < 10 ? _M0MPC14byte4Byte8to__char(_M0IPC14byte4BytePB3Add3add(i, 48)) : _M0MPC14byte4Byte8to__char(_M0IPC14byte4BytePB3Sub3sub(_M0IPC14byte4BytePB3Add3add(i, 97), 10));
  const _self = _M0MPB13StringBuilder21StringBuilder_2einner(8);
  _M0IPB13StringBuilderPB6Logger11write__char(_self, to_hex_digit(_M0IPC14byte4BytePB3Div3div(b, 16)));
  _M0IPB13StringBuilderPB6Logger11write__char(_self, to_hex_digit(_M0IPC14byte4BytePB3Mod3mod(b, 16)));
  return _M0MPB13StringBuilder10to__string(_self);
}
function _M0MPC16string10StringView6length(self) {
  return self.end - self.start | 0;
}
function _M0MPC16string10StringView21clamped__view_2einner(self, start, end) {
  const len = _M0MPC16string10StringView6length(self);
  const str = self.str;
  const base = self.start;
  const lo = start <= 0 ? 0 : start >= len ? len : _M0MPC16uint166UInt1623is__trailing__surrogate(str.charCodeAt(base + start | 0)) && _M0MPC16uint166UInt1622is__leading__surrogate(str.charCodeAt((base + start | 0) - 1 | 0)) ? start + 1 | 0 : start;
  let hi;
  let e;
  _L: {
    _L$2: {
      if (end === undefined) {
        hi = len;
      } else {
        const _Some = end;
        const _e = _Some;
        e = _e;
        break _L$2;
      }
      break _L;
    }
    hi = e <= 0 ? 0 : e >= len ? len : _M0MPC16uint166UInt1623is__trailing__surrogate(str.charCodeAt(base + e | 0)) && _M0MPC16uint166UInt1622is__leading__surrogate(str.charCodeAt((base + e | 0) - 1 | 0)) ? e - 1 | 0 : e;
  }
  return lo >= hi ? new _M0TPC16string10StringView(str, base + lo | 0, base + lo | 0) : new _M0TPC16string10StringView(str, base + lo | 0, base + hi | 0);
}
function _M0MPC16string10StringView11unsafe__get(self, index) {
  return self.str.charCodeAt(self.start + index | 0);
}
function _M0MPC15array9ArrayView6lengthGUsRPC14json4JsonEE(self) {
  return self.end - self.start | 0;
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
  const acc$2 = new _M0TPB8MutLocalGjE(acc);
  acc$2.val = acc$2.val ^ (acc$2.val >>> 15 | 0);
  acc$2.val = Math.imul(acc$2.val, -2048144777) | 0;
  acc$2.val = acc$2.val ^ (acc$2.val >>> 13 | 0);
  acc$2.val = Math.imul(acc$2.val, -1028477379) | 0;
  acc$2.val = acc$2.val ^ (acc$2.val >>> 16 | 0);
  return acc$2.val;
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
  let e;
  _L: {
    _L$2: {
      if (end === undefined) {
        hi = len;
      } else {
        const _Some = end;
        const _e = _Some;
        e = _e;
        break _L$2;
      }
      break _L;
    }
    hi = e <= 0 ? 0 : e >= len ? len : _M0MPC16uint166UInt1623is__trailing__surrogate(self.charCodeAt(e)) && _M0MPC16uint166UInt1622is__leading__surrogate(self.charCodeAt(e - 1 | 0)) ? e - 1 | 0 : e;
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
  let n;
  _L: {
    _L$2: {
      const _bind = self.size_hint;
      if (result === undefined) {
        self.size_hint = 0;
      } else {
        if (_bind === undefined) {
        } else {
          const _Some = _bind;
          const _n = _Some;
          n = _n;
          break _L$2;
        }
      }
      break _L;
    }
    self.size_hint = n > 0 ? n - 1 | 0 : 0;
  }
  return result;
}
function _M0MPB4Iter4nextGcE(self) {
  const _func = self.f;
  const result = _func();
  let n;
  _L: {
    _L$2: {
      const _bind = self.size_hint;
      if (result === -1) {
        self.size_hint = 0;
      } else {
        if (_bind === undefined) {
        } else {
          const _Some = _bind;
          const _n = _Some;
          n = _n;
          break _L$2;
        }
      }
      break _L;
    }
    self.size_hint = n > 0 ? n - 1 | 0 : 0;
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
  return index >= 0 && index < _M0MPC16string10StringView6length(self) ? _M0MPC16string10StringView11unsafe__get(self, index) : _M0FPB22index__out__of__boundsGkE(_M0MPC16string10StringView6length(self), index);
}
function _M0MPB4Iter4IterGUsRPC14json4JsonEE(f, size_hint) {
  let size_hint$2;
  let n;
  _L: {
    _L$2: {
      if (size_hint === undefined) {
        size_hint$2 = undefined;
      } else {
        const _Some = size_hint;
        const _n = _Some;
        if (_n > 0) {
          n = _n;
          break _L$2;
        } else {
          size_hint$2 = 0;
        }
      }
      break _L;
    }
    size_hint$2 = n;
  }
  return new _M0TPB4IterGUsRPC14json4JsonEE(f, size_hint$2);
}
function _M0MPB4Iter4IterGcE(f, size_hint) {
  let size_hint$2;
  let n;
  _L: {
    _L$2: {
      if (size_hint === undefined) {
        size_hint$2 = undefined;
      } else {
        const _Some = size_hint;
        const _n = _Some;
        if (_n > 0) {
          n = _n;
          break _L$2;
        } else {
          size_hint$2 = 0;
        }
      }
      break _L;
    }
    size_hint$2 = n;
  }
  return new _M0TPB4IterGcE(f, size_hint$2);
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
  const _bind = 0;
  let _tmp = _bind;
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
function _M0MPC16string6String19exact__view_2einner(self, start, end) {
  const len = self.length;
  let end$2;
  if (end === undefined) {
    const end$3 = len;
    end$2 = end$3;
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
  let utf16_offset;
  let char_count;
  _L: {
    let _tmp = end_offset;
    let _tmp$2 = 0;
    while (true) {
      const utf16_offset$2 = _tmp;
      const char_count$2 = _tmp$2;
      if ((utf16_offset$2 - 1 | 0) >= start_offset && char_count$2 < n) {
        const c = self.charCodeAt(utf16_offset$2 - 1 | 0);
        if (_M0MPC16uint166UInt1623is__trailing__surrogate(c)) {
          _tmp = utf16_offset$2 - 2 | 0;
          _tmp$2 = char_count$2 + 1 | 0;
          continue;
        } else {
          _tmp = utf16_offset$2 - 1 | 0;
          _tmp$2 = char_count$2 + 1 | 0;
          continue;
        }
      } else {
        utf16_offset = utf16_offset$2;
        char_count = char_count$2;
        break _L;
      }
    }
  }
  return char_count < n || utf16_offset < start_offset ? undefined : utf16_offset;
}
function _M0MPC16string6String30offset__of__nth__char__forward(self, n, start_offset, end_offset) {
  if (start_offset >= 0 && start_offset <= end_offset) {
    let utf16_offset;
    let char_count;
    _L: {
      let _tmp = start_offset;
      let _tmp$2 = 0;
      while (true) {
        const utf16_offset$2 = _tmp;
        const char_count$2 = _tmp$2;
        if (utf16_offset$2 < end_offset && char_count$2 < n) {
          const c = self.charCodeAt(utf16_offset$2);
          if (_M0MPC16uint166UInt1622is__leading__surrogate(c)) {
            _tmp = utf16_offset$2 + 2 | 0;
            _tmp$2 = char_count$2 + 1 | 0;
            continue;
          } else {
            _tmp = utf16_offset$2 + 1 | 0;
            _tmp$2 = char_count$2 + 1 | 0;
            continue;
          }
        } else {
          utf16_offset = utf16_offset$2;
          char_count = char_count$2;
          break _L;
        }
      }
    }
    return char_count < n || utf16_offset >= end_offset ? undefined : utf16_offset;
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
    const _o = _Some;
    end$2 = _o;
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
  const m = _M0MPC16string10StringView6length(pattern);
  const table = $make_array_len_and_init(m, 0);
  const k = new _M0TPB8MutLocalGiE(0);
  const _bind = 1;
  let _tmp = _bind;
  while (true) {
    const i = _tmp;
    if (i < m) {
      const c = _M0MPC16string10StringView11unsafe__get(pattern, i);
      while (true) {
        if (k.val > 0 && c !== _M0MPC16string10StringView11unsafe__get(pattern, k.val)) {
          const _tmp$2 = k.val - 1 | 0;
          k.val = _tmp$2 >>> 0 < table.length ? table[_tmp$2] : $oob();
          continue;
        } else {
          break;
        }
      }
      if (c === _M0MPC16string10StringView11unsafe__get(pattern, k.val)) {
        k.val = k.val + 1 | 0;
      }
      if (i >>> 0 < table.length) {
        table[i] = k.val;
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
  const n = _M0MPC16string10StringView6length(target);
  const m = _M0MPC16string10StringView6length(pattern);
  const table = _M0FPB19kmp__failure__table(pattern);
  const k = new _M0TPB8MutLocalGiE(0);
  let _tmp = start;
  while (true) {
    const i = _tmp;
    if (i < n) {
      const c = _M0MPC16string10StringView11unsafe__get(target, i);
      while (true) {
        if (k.val > 0 && c !== _M0MPC16string10StringView11unsafe__get(pattern, k.val)) {
          const _tmp$2 = k.val - 1 | 0;
          k.val = _tmp$2 >>> 0 < table.length ? table[_tmp$2] : $oob();
          continue;
        } else {
          break;
        }
      }
      if (c === _M0MPC16string10StringView11unsafe__get(pattern, k.val)) {
        k.val = k.val + 1 | 0;
      }
      if (k.val === m) {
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
  const _bind = 0;
  let _tmp = _bind;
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
  const target_len = _M0MPC16string10StringView6length(target);
  const pattern_len = _M0MPC16string10StringView6length(pattern);
  const target_start = _M0MPC16string10StringView13start__offset(target);
  const pattern_start = _M0MPC16string10StringView13start__offset(pattern);
  const last_offset = pattern_len - 1 | 0;
  const candidate_end = ((target_start + target_len | 0) - pattern_len | 0) + 1 | 0;
  const first = _M0MPC16string10StringView11unsafe__get(pattern, 0);
  const last = _M0MPC16string10StringView11unsafe__get(pattern, last_offset);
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
  if (_M0MPC16string10StringView6length(pattern) <= 250) {
    const target_start = _M0MPC16string10StringView13start__offset(target);
    const pattern_start = _M0MPC16string10StringView13start__offset(pattern);
    const found = _M0FPB13js__index__of(_M0MPC16string10StringView4data(target), target_start, target_start + _M0MPC16string10StringView6length(target) | 0, _M0FPB13js__substring(_M0MPC16string10StringView4data(pattern), pattern_start, pattern_start + _M0MPC16string10StringView6length(pattern) | 0));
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
  const found = _M0FPB28find__code__unit__from__view(self, 0, _M0MPC16string10StringView6length(self), code);
  return found < 0 ? undefined : found;
}
function _M0MPC16string10StringView4find(self, str) {
  const pattern_len = _M0MPC16string10StringView6length(str);
  switch (pattern_len) {
    case 0: {
      return 0;
    }
    case 1: {
      return _M0MPC16string10StringView16find__code__unit(self, _M0MPC16string10StringView11unsafe__get(str, 0));
    }
    default: {
      return pattern_len > _M0MPC16string10StringView6length(self) ? undefined : _M0FPB13find__pattern(self, str);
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
          const _bind = 0;
          let _tmp$2 = _bind;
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
      const _next_string_index = _decoded_next_string_index;
      const c = _decoded_char;
      if (pred(c)) {
        return offset;
      }
      _tmp = _next_string_index;
      _tmp$2 = offset + _M0MPC14char4Char10utf16__len(c) | 0;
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
  const self_len = _M0MPC16string10StringView6length(self);
  const str_len = _M0MPC16string10StringView6length(str);
  if (str_len <= self_len) {
    const start = self_len - str_len | 0;
    return str_len === 0 || _M0MPC16string10StringView11unsafe__get(self, start) === _M0MPC16string10StringView11unsafe__get(str, 0) ? _M0MPC16string6String20unsafe__range__equal(self.str, self.start + start | 0, str.str, str.start, str_len) : false;
  } else {
    return false;
  }
}
function _M0MPC16string6String11has__suffix(self, str) {
  return _M0MPC16string10StringView11has__suffix(new _M0TPC16string10StringView(self, 0, self.length), str);
}
function _M0MPC16string10StringView11has__prefix(self, str) {
  const str_len = _M0MPC16string10StringView6length(str);
  return str_len <= _M0MPC16string10StringView6length(self) ? (str_len === 0 || _M0MPC16string10StringView11unsafe__get(self, 0) === _M0MPC16string10StringView11unsafe__get(str, 0) ? _M0MPC16string6String20unsafe__range__equal(self.str, self.start, str.str, str.start, str_len) : false) : false;
}
function _M0MPC16string6String11has__prefix(self, str) {
  return _M0MPC16string10StringView11has__prefix(new _M0TPC16string10StringView(self, 0, self.length), str);
}
function _M0MPC15array5Array6lengthGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(self) {
  return self.len;
}
function _M0MPC15array5Array6lengthGiE(self) {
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
function _M0MPC15array5Array8capacityGiE(self) {
  return _M0MPC15array5Array6bufferGiE(self).length;
}
function _M0MPC15array5Array14resize__bufferGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(self, new_capacity) {
  const old_buf = self.buf;
  self.buf = [];
  const len = self.len;
  const copy_len = len < new_capacity ? len : new_capacity;
  const new_buf = _M0MPB18UninitializedArray23make__and__blit_2einnerGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(old_buf, new_capacity, copy_len, 0, 0);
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
function _M0MPC15array5Array7reallocGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(self, required) {
  const old_cap = _M0MPC15array5Array8capacityGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(self);
  const new_cap = _M0FPB23array__growth__capacity(old_cap, _M0MPC15array5Array6lengthGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(self), required);
  _M0MPC15array5Array14resize__bufferGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(self, new_cap);
}
function _M0MPC15array5Array7reallocGiE(self, required) {
  const old_cap = _M0MPC15array5Array8capacityGiE(self);
  const new_cap = _M0FPB23array__growth__capacity(old_cap, _M0MPC15array5Array6lengthGiE(self), required);
  _M0MPC15array5Array14resize__bufferGiE(self, new_cap);
}
function _M0MPC15array5Array11unsafe__setGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(self, idx, val) {
  _M0MPC15array5Array6bufferGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(self)[idx] = val;
}
function _M0MPC15array5Array11unsafe__setGiE(self, idx, val) {
  _M0MPC15array5Array6bufferGiE(self)[idx] = val;
}
function _M0MPC15array5Array4pushGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(self, value) {
  if (_M0MPC15array5Array6lengthGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(self) === _M0MPC15array5Array6bufferGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(self).length) {
    _M0MPC15array5Array7reallocGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(self, _M0MPC15array5Array6lengthGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(self) + 1 | 0);
  }
  const length = _M0MPC15array5Array6lengthGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(self);
  _M0MPC15array5Array11unsafe__setGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(self, length, value);
  self.len = length + 1 | 0;
}
function _M0MPC15array5Array4pushGiE(self, value) {
  if (_M0MPC15array5Array6lengthGiE(self) === _M0MPC15array5Array6bufferGiE(self).length) {
    _M0MPC15array5Array7reallocGiE(self, _M0MPC15array5Array6lengthGiE(self) + 1 | 0);
  }
  const length = _M0MPC15array5Array6lengthGiE(self);
  _M0MPC15array5Array11unsafe__setGiE(self, length, value);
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
function _M0MPC14char4Char8to__uint(self) {
  return self;
}
function _M0FPB23build__ascii__char__set(chars) {
  const bits0 = new _M0TPB8MutLocalGjE(0);
  const bits1 = new _M0TPB8MutLocalGjE(0);
  const bits2 = new _M0TPB8MutLocalGjE(0);
  const bits3 = new _M0TPB8MutLocalGjE(0);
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
      const _next_string_index = _decoded_next_string_index;
      const c = _decoded_char;
      const code = _M0MPC14char4Char8to__uint(c);
      if (code >>> 0 < 128 >>> 0) {
        const bit = 1 << (code & 31);
        const _bind$4 = code >>> 5 | 0;
        switch (_bind$4) {
          case 0: {
            bits0.val = bits0.val | bit;
            break;
          }
          case 1: {
            bits1.val = bits1.val | bit;
            break;
          }
          case 2: {
            bits2.val = bits2.val | bit;
            break;
          }
          default: {
            bits3.val = bits3.val | bit;
          }
        }
      } else {
        return undefined;
      }
      _tmp = _next_string_index;
      continue;
    } else {
      break;
    }
  }
  return { _0: bits0.val, _1: bits1.val, _2: bits2.val, _3: bits3.val };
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
  const len = _M0MPC16string10StringView6length(self);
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
                if (_M0MPC16string10StringView11unsafe__get(self, i) === high$2) {
                  if (_M0MPC16string10StringView11unsafe__get(self, i + 1 | 0) === low) {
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
    let v;
    let rest;
    let c;
    _L: {
      let v$2;
      _L$2: {
        if ((x.end - x.start | 0) === 0) {
          v$2 = x;
          break _L$2;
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
          v = x;
          rest = _x;
          c = _c;
          break _L;
        }
      }
      return v$2;
    }
    if (_M0MPC16string10StringView14contains__char(chars, c)) {
      _tmp = rest;
      continue;
    } else {
      return v;
    }
  }
}
function _M0MPC16string10StringView22trim__end__with__chars(self, chars) {
  let _tmp = self;
  while (true) {
    const x = _tmp;
    let v;
    let rest;
    let c;
    _L: {
      let v$2;
      _L$2: {
        if ((x.end - x.start | 0) === 0) {
          v$2 = x;
          break _L$2;
        } else {
          const _c = _M0MPC16string6String16unsafe__char__at(x.str, _M0MPC16string6String29offset__of__nth__char_2einner(x.str, -1, x.start, x.end));
          const _x = new _M0TPC16string10StringView(x.str, x.start, _M0MPC16string6String29offset__of__nth__char_2einner(x.str, -1, x.start, x.end));
          v = x;
          rest = _x;
          c = _c;
          break _L;
        }
      }
      return v$2;
    }
    if (_M0MPC16string10StringView14contains__char(chars, c)) {
      _tmp = rest;
      continue;
    } else {
      return v;
    }
  }
}
function _M0MPC16string10StringView12trim_2einner(self, chars) {
  let bits2;
  let bits0;
  let bits1;
  let bits3;
  _L: {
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
      bits2 = _bits2;
      bits0 = _bits0;
      bits1 = _bits1;
      bits3 = _bits3;
      break _L;
    }
  }
  const start = _M0FPB26string__trim__start__ascii(self.str, self.start, self.end, chars, bits0, bits1, bits2, bits3);
  const end = _M0FPB24string__trim__end__ascii(self.str, start, self.end, chars, bits0, bits1, bits2, bits3);
  return new _M0TPC16string10StringView(self.str, start, end);
}
function _M0MPC16string10StringView4trim(self, chars$46$opt) {
  let chars;
  if (chars$46$opt === undefined) {
    chars = new _M0TPC16string10StringView("\t\n\r ", 0, 4);
  } else {
    const _Some = chars$46$opt;
    chars = _Some;
  }
  return _M0MPC16string10StringView12trim_2einner(self, chars);
}
function _M0MPC16string6String12trim_2einner(self, chars) {
  return _M0MPC16string10StringView12trim_2einner(new _M0TPC16string10StringView(self, 0, self.length), chars);
}
function _M0MPC16string6String4trim(self, chars$46$opt) {
  let chars;
  if (chars$46$opt === undefined) {
    chars = new _M0TPC16string10StringView("\t\n\r ", 0, 4);
  } else {
    const _Some = chars$46$opt;
    chars = _Some;
  }
  return _M0MPC16string6String12trim_2einner(self, chars);
}
function _M0MPC16string10StringView9is__empty(self) {
  return _M0MPC16string10StringView6length(self) === 0;
}
function _M0MPC16string6String9is__empty(self) {
  return self === "";
}
function _M0MPB4Iter3mapGcRPC16string10StringViewE(self, f) {
  return new _M0TPB4IterGRPC16string10StringViewE(() => {
    let x;
    _L: {
      const _bind = _M0MPB4Iter4nextGcE(self);
      if (_bind === -1) {
        return undefined;
      } else {
        const _Some = _bind;
        const _x = _Some;
        x = _x;
        break _L;
      }
    }
    return f(x);
  }, self.size_hint);
}
function _M0IPC14char4CharPB4Show10to__string(self) {
  return String.fromCodePoint(self);
}
function _M0MPC16string10StringView5split(self, sep) {
  const sep_len = _M0MPC16string10StringView6length(sep);
  if (sep_len === 0) {
    return _M0MPB4Iter3mapGcRPC16string10StringViewE(_M0MPC16string10StringView4iter(self), (c) => {
      const _bind = _M0IPC14char4CharPB4Show10to__string(c);
      return new _M0TPC16string10StringView(_bind, 0, _bind.length);
    });
  }
  const remaining = new _M0TPB8MutLocalGORPC16string10StringViewE(self);
  return _M0MPB4Iter4IterGUsRPC14json4JsonEE(() => {
    let view;
    _L: {
      const _bind = remaining.val;
      if (_bind === undefined) {
        return undefined;
      } else {
        const _Some = _bind;
        const _view = _Some;
        view = _view;
        break _L;
      }
    }
    let end;
    _L$2: {
      const _bind = _M0MPC16string10StringView4find(view, sep);
      if (_bind === undefined) {
        remaining.val = undefined;
        return view;
      } else {
        const _Some = _bind;
        const _end = _Some;
        end = _end;
        break _L$2;
      }
    }
    remaining.val = _M0MPC16string10StringView12unsafe__view(view, end + sep_len | 0, _M0MPC16string10StringView6length(view));
    return _M0MPC16string10StringView12unsafe__view(view, 0, end);
  }, undefined);
}
function _M0MPC16string6String5split(self, sep) {
  return _M0MPC16string10StringView5split(new _M0TPC16string10StringView(self, 0, self.length), sep);
}
function _M0MPC14char4Char20is__ascii__uppercase(self) {
  return self >= 65 && self <= 90;
}
function _M0MPC16string6String9to__lower(self) {
  let idx;
  _L: {
    const _bind = _M0MPC16string6String8find__by(self, (c) => _M0MPC14char4Char20is__ascii__uppercase(c));
    if (_bind === undefined) {
      return self;
    } else {
      const _Some = _bind;
      const _idx = _Some;
      idx = _idx;
      break _L;
    }
  }
  const buf = _M0MPB13StringBuilder21StringBuilder_2einner(self.length);
  const head = new _M0TPC16string10StringView(self, 0, idx);
  _M0IP016_24default__implPB6Logger16write__substringGRPB13StringBuilderE(buf, _M0MPC16string10StringView4data(head), _M0MPC16string10StringView13start__offset(head), _M0MPC16string10StringView6length(head));
  const _bind = new _M0TPC16string10StringView(self, idx, self.length);
  const _bind$2 = _bind.str;
  const _bind$3 = _bind.start;
  const _bind$4 = _bind.end;
  let _tmp = _bind$3;
  while (true) {
    const _string_index = _tmp;
    if (_string_index < _bind$4) {
      let _decoded_next_string_index;
      let _decoded_char;
      _L$2: {
        const _bind$5 = _bind$2.charCodeAt(_string_index);
        if (_bind$5 >= 55296 && _bind$5 <= 56319 && (_string_index + 1 | 0) < _bind$4) {
          const _bind$6 = _bind$2.charCodeAt(_string_index + 1 | 0);
          if (_bind$6 >= 56320 && _bind$6 <= 57343) {
            _decoded_next_string_index = _string_index + 2 | 0;
            _decoded_char = _M0MPC13int3Int16unsafe__to__char((((Math.imul(_bind$5 - 55296 | 0, 1024) | 0) + _bind$6 | 0) - 56320 | 0) + 65536 | 0);
            break _L$2;
          } else {
            _decoded_next_string_index = _string_index + 1 | 0;
            _decoded_char = _M0MPC13int3Int16unsafe__to__char(_bind$5);
            break _L$2;
          }
        } else {
          _decoded_next_string_index = _string_index + 1 | 0;
          _decoded_char = _M0MPC13int3Int16unsafe__to__char(_bind$5);
          break _L$2;
        }
      }
      const _next_string_index = _decoded_next_string_index;
      const c = _decoded_char;
      if (_M0MPC14char4Char20is__ascii__uppercase(c)) {
        _M0IPB13StringBuilderPB6Logger11write__char(buf, c + 32 | 0);
      } else {
        _M0IPB13StringBuilderPB6Logger11write__char(buf, c);
      }
      _tmp = _next_string_index;
      continue;
    } else {
      break;
    }
  }
  return _M0MPB13StringBuilder10to__string(buf);
}
function _M0IPC13int3IntPB4Show10to__string(self) {
  return _M0MPC13int3Int18to__string_2einner(self, 10);
}
function _M0IPC16option6OptionPB2Eq5equalGUiiEE(self, other) {
  let x;
  let y;
  _L: {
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
        x = _x;
        y = _y;
        break _L;
      }
    }
  }
  return _M0IPC15tuple6Tuple2PB2Eq5equalGiiE(x, y);
}
function _M0MPC16option6Option6unwrapGRPB5EntryGsRPC14json4JsonEE(self) {
  if (self === undefined) {
    return $panic();
  } else {
    const _Some = self;
    const _x = _Some;
    return _x;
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
    const max_power_of_two = 1073741824;
    if (self > max_power_of_two) {
      return max_power_of_two;
    }
    return (2147483647 >> (Math.clz32(self - 1 | 0) - 1 | 0)) + 1 | 0;
  } else {
    return $panic();
  }
}
function _M0FPB8new__mapGsRPC14json4JsonE(capacity) {
  const capacity$2 = _M0MPC13int3Int20next__power__of__two(capacity);
  const _bind = 0;
  const _bind$2 = capacity$2 - 1 | 0;
  const _bind$3 = _M0FPB21calc__grow__threshold(capacity$2);
  const _bind$4 = $make_array_len_and_init(capacity$2, undefined);
  const _bind$5 = undefined;
  const _bind$6 = -1;
  return new _M0TPB3MapGsRPC14json4JsonE(_bind$4, _bind, capacity$2, _bind$2, _bind$3, _bind$5, _bind$6);
}
function _M0FPB21capacity__for__length(length) {
  if (length <= _M0FPB21calc__grow__threshold(1073741824)) {
    const capacity = new _M0TPB8MutLocalGiE(_M0MPC13int3Int20next__power__of__two(length));
    if (length > _M0FPB21calc__grow__threshold(capacity.val)) {
      capacity.val = Math.imul(capacity.val, 2) | 0;
    }
    return capacity.val;
  } else {
    return $panic("Map capacity overflow");
  }
}
function _M0MPC13int3Int3max(self, other) {
  return self > other ? self : other;
}
function _M0MPB3Map20add__entry__to__tailGsRPC14json4JsonE(self, idx, entry) {
  let tail;
  _L: {
    _L$2: {
      const _bind = self.tail;
      if (_bind === -1) {
        self.head = entry;
      } else {
        tail = _bind;
        break _L$2;
      }
      break _L;
    }
    const _tmp = self.entries;
    _M0MPC16option6Option6unwrapGRPB5EntryGsRPC14json4JsonEE(tail >>> 0 < _tmp.length ? _tmp[tail] : $oob()).next = entry;
  }
  self.tail = idx;
  self.entries[idx] = entry;
  self.size = self.size + 1 | 0;
}
function _M0MPB3Map10set__entryGsRPC14json4JsonE(self, entry, new_idx) {
  let next;
  _L: {
    _L$2: {
      const _bind = entry.next;
      if (_bind === undefined) {
        self.tail = new_idx;
      } else {
        const _Some = _bind;
        const _next = _Some;
        next = _next;
        break _L$2;
      }
      break _L;
    }
    next.prev = new_idx;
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
    let curr_entry;
    _L: {
      const _bind = self.entries[idx$2];
      if (_bind === undefined) {
        entry$2.psl = psl;
        _M0MPB3Map10set__entryGsRPC14json4JsonE(self, entry$2, idx$2);
        return;
      } else {
        const _Some = _bind;
        const _curr_entry = _Some;
        curr_entry = _curr_entry;
        break _L;
      }
    }
    if (psl > curr_entry.psl) {
      entry$2.psl = psl;
      _M0MPB3Map10set__entryGsRPC14json4JsonE(self, entry$2, idx$2);
      _tmp = curr_entry.psl + 1 | 0;
      _tmp$2 = (idx$2 + 1 | 0) & self.capacity_mask;
      _tmp$3 = curr_entry;
      continue;
    } else {
      _tmp = psl + 1 | 0;
      _tmp$2 = (idx$2 + 1 | 0) & self.capacity_mask;
      continue;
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
    let curr;
    _L: {
      const _bind = self.entries[idx];
      if (_bind === undefined) {
        outer.psl = psl;
        outer.prev = self.tail;
        _M0MPB3Map20add__entry__to__tailGsRPC14json4JsonE(self, idx, outer);
        return undefined;
      } else {
        const _Some = _bind;
        const _curr = _Some;
        curr = _curr;
        break _L;
      }
    }
    if (psl > curr.psl) {
      _M0MPB3Map10push__awayGsRPC14json4JsonE(self, idx, curr);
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
    let e;
    _L: {
      if (x === undefined) {
        return;
      } else {
        const _Some = x;
        const _e = _Some;
        e = _e;
        break _L;
      }
    }
    const next_in_chain = e.next;
    e.next = undefined;
    _M0MPB3Map20rehash__place__entryGsRPC14json4JsonE(self, e);
    _tmp = next_in_chain;
    continue;
  }
}
function _M0MPB3Map15set__with__hashGsRPC14json4JsonE(self, key, value, hash) {
  let _tmp = 0;
  let _tmp$2 = hash & self.capacity_mask;
  while (true) {
    const psl = _tmp;
    const idx = _tmp$2;
    let curr_entry;
    _L: {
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
        curr_entry = _curr_entry;
        break _L;
      }
    }
    if (curr_entry.hash === hash && curr_entry.key === key) {
      curr_entry.value = value;
      return undefined;
    }
    if (psl > curr_entry.psl) {
      if (self.size >= self.grow_at) {
        _M0MPB3Map4growGsRPC14json4JsonE(self);
        _tmp = 0;
        _tmp$2 = hash & self.capacity_mask;
        continue;
      }
      _M0MPB3Map10push__awayGsRPC14json4JsonE(self, idx, curr_entry);
      const _bind = self.tail;
      const _bind$2 = undefined;
      const entry = new _M0TPB5EntryGsRPC14json4JsonE(_bind, _bind$2, psl, hash, key, value);
      _M0MPB3Map20add__entry__to__tailGsRPC14json4JsonE(self, idx, entry);
      return undefined;
    }
    _tmp = psl + 1 | 0;
    _tmp$2 = (idx + 1 | 0) & self.capacity_mask;
    continue;
  }
}
function _M0MPB3Map3setGsRPC14json4JsonE(self, key, value) {
  _M0MPB3Map15set__with__hashGsRPC14json4JsonE(self, key, value, _M0IPC16string6StringPB4Hash4hash(key));
}
function _M0MPB3Map3MapGsRPC14json4JsonE(arr, capacity) {
  const length = _M0MPC15array9ArrayView6lengthGUsRPC14json4JsonEE(arr);
  let capacity$2;
  let capacity$3;
  _L: {
    _L$2: {
      if (capacity === undefined) {
        capacity$2 = length === 0 ? _M0FPB23default__init__capacity : _M0FPB21capacity__for__length(length);
      } else {
        const _Some = capacity;
        const _capacity = _Some;
        capacity$3 = _capacity;
        break _L$2;
      }
      break _L;
    }
    capacity$2 = capacity$3 >= 0 ? _M0FPB21capacity__for__length(_M0MPC13int3Int3max(capacity$3, length)) : $panic("capacity must be non-negative");
  }
  const m = _M0FPB8new__mapGsRPC14json4JsonE(capacity$2);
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
        let value;
        let key;
        let next;
        _L$2: {
          const _bind = curr_entry.val;
          if (_bind === undefined) {
            break _L;
          } else {
            const _Some = _bind;
            const _x = _Some;
            const _key = _x.key;
            const _value = _x.value;
            const _next = _x.next;
            value = _value;
            key = _key;
            next = _next;
            break _L$2;
          }
        }
        curr_entry.val = next;
        remaining.val = remaining.val - 1 | 0;
        return { _0: key, _1: value };
      } else {
        break _L;
      }
    }
    return undefined;
  }, len);
}
function _M0MPC15array5Array9is__emptyGRPC14json4JsonE(self) {
  return _M0MPC15array5Array6lengthGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(self) === 0;
}
function _M0IPC16string6StringPB4Hash4hash(self) {
  const acc = new _M0TPB8MutLocalGjE((_M0FPB4seed >>> 0) + (374761393 >>> 0) | 0);
  const _bind = 0;
  const _bind$2 = self.length;
  let _tmp = _bind;
  while (true) {
    const i = _tmp;
    if (i < _bind$2) {
      acc.val = (acc.val >>> 0) + (4 >>> 0) | 0;
      const v = self.charCodeAt(i);
      acc.val = _M0FPB13consume4__acc(acc.val, v);
      _tmp = i + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  return _M0FPB13finalize__acc(acc.val);
}
function _M0MPC16double6Double10is__finite(self) {
  return self >= _M0FPB18double__min__value && self <= _M0FPB18double__max__value;
}
function _M0IPC16double6DoublePB4Show10to__string(self) {
  return String(self);
}
function _M0MPC15array5Array2atGUiiEE(self, index) {
  const len = _M0MPC15array5Array6lengthGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(self);
  return index >= 0 && index < len ? _M0MPC15array5Array6bufferGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(self)[index] : $panic();
}
function _M0MPC15array5Array2atGiE(self, index) {
  const len = _M0MPC15array5Array6lengthGiE(self);
  return index >= 0 && index < len ? _M0MPC15array5Array6bufferGiE(self)[index] : $panic();
}
function _M0MPC15array5Array11unsafe__getGiE(self, idx) {
  return _M0MPC15array5Array6bufferGiE(self)[idx];
}
function _M0MPC15array5Array11unsafe__getGRPC14json10WriteFrameE(self, idx) {
  return _M0MPC15array5Array6bufferGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(self)[idx];
}
function _M0MPC15array5Array3setGRP311vicTop_2dcw10vsql_2dmbt4core8LoopSpecE(self, index, value) {
  const len = _M0MPC15array5Array6lengthGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(self);
  if (index >= 0 && index < len) {
    _M0MPC15array5Array6bufferGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(self)[index] = value;
    return;
  } else {
    $panic();
    return;
  }
}
function _M0MPC15array5Array3popGiE(self) {
  const len = _M0MPC15array5Array6lengthGiE(self);
  if (len === 0) {
    return undefined;
  } else {
    const index = len - 1 | 0;
    const v = _M0MPC15array5Array11unsafe__getGiE(self, index);
    self.len = index;
    return v;
  }
}
function _M0MPC15array5Array3popGRPC14json10WriteFrameE(self) {
  const len = _M0MPC15array5Array6lengthGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(self);
  if (len === 0) {
    return undefined;
  } else {
    const index = len - 1 | 0;
    const v = _M0MPC15array5Array11unsafe__getGRPC14json10WriteFrameE(self, index);
    self.len = index;
    return v;
  }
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
function _M0FPC14json20need__escape__scalar(str, escape_slash, start, end) {
  let _tmp = start;
  while (true) {
    const i = _tmp;
    if (i < end) {
      if (_M0FPC14json19needs__escape__unit(str.charCodeAt(i), escape_slash)) {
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
function _M0FPC14json12need__escape(str, escape_slash) {
  return _M0FPC14json20need__escape__scalar(str, escape_slash, 0, str.length);
}
function _M0FPC14json13write__escape(buf, code) {
  switch (code) {
    case 34: {
      const _writer_25 = buf;
      _M0IPB13StringBuilderPB6Logger13write__string(_writer_25, "\\\"");
      return;
    }
    case 92: {
      const _writer_26 = buf;
      _M0IPB13StringBuilderPB6Logger13write__string(_writer_26, "\\\\");
      return;
    }
    case 47: {
      const _writer_27 = buf;
      _M0IPB13StringBuilderPB6Logger13write__string(_writer_27, "\\/");
      return;
    }
    case 10: {
      const _writer_28 = buf;
      _M0IPB13StringBuilderPB6Logger13write__string(_writer_28, "\\n");
      return;
    }
    case 13: {
      const _writer_29 = buf;
      _M0IPB13StringBuilderPB6Logger13write__string(_writer_29, "\\r");
      return;
    }
    case 8: {
      const _writer_30 = buf;
      _M0IPB13StringBuilderPB6Logger13write__string(_writer_30, "\\b");
      return;
    }
    case 9: {
      const _writer_31 = buf;
      _M0IPB13StringBuilderPB6Logger13write__string(_writer_31, "\\t");
      return;
    }
    case 12: {
      const _writer_32 = buf;
      _M0IPB13StringBuilderPB6Logger13write__string(_writer_32, "\\f");
      return;
    }
    default: {
      const _writer_33 = buf;
      _M0IPB13StringBuilderPB6Logger13write__string(_writer_33, "\\u00");
      _M0MPB13StringBuilder13write__objectGsE(_writer_33, _M0MPC14byte4Byte7to__hex(code & 255));
      return;
    }
  }
}
function _M0FPC14json14write__escaped(buf, str, escape_slash) {
  if (!_M0FPC14json12need__escape(str, escape_slash)) {
    _M0IPB13StringBuilderPB6Logger13write__string(buf, str);
    return undefined;
  }
  const _bind = str.length;
  let _tmp = 0;
  let _tmp$2 = 0;
  while (true) {
    const i = _tmp;
    const run_start = _tmp$2;
    if (i < _bind) {
      const code = str.charCodeAt(i);
      if (_M0FPC14json19needs__escape__unit(code, escape_slash)) {
        _M0IPB13StringBuilderPB6Logger11write__view(buf, _M0MPC16string6String19exact__view_2einner(str, run_start, i));
        _M0FPC14json13write__escape(buf, code);
        _tmp = i + 1 | 0;
        _tmp$2 = i + 1 | 0;
        continue;
      } else {
        _tmp = i + 1 | 0;
        continue;
      }
    } else {
      _M0IPB13StringBuilderPB6Logger11write__view(buf, _M0MPC16string6String19exact__view_2einner(str, run_start, undefined));
      return;
    }
  }
}
function _M0FPC14json13write__indent(buf, cache, level, indent) {
  while (true) {
    if (_M0MPC15array5Array6lengthGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(cache) <= level) {
      let last;
      _L: {
        _L$2: {
          if (cache.len >= 1) {
            const _bind = cache.len - 1 | 0;
            const _last = cache.buf[_bind];
            last = _last;
            break _L$2;
          } else {
            _M0MPC15array5Array4pushGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(cache, "\n");
          }
          break _L;
        }
        _M0MPC15array5Array4pushGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(cache, `${last}${_M0MPC16string6String6repeat(" ", indent)}`);
      }
      continue;
    } else {
      break;
    }
  }
  _M0IPB13StringBuilderPB6Logger13write__string(buf, _M0MPC15array5Array2atGUiiEE(cache, level));
}
function _M0MPC14json4Json17stringify_2einner(self, escape_slash, indent, replacer) {
  const buf = _M0MPB13StringBuilder21StringBuilder_2einner(0);
  const indent_cache = new _M0TPB5ArrayGsE([], 0);
  const stack = new _M0TPB5ArrayGRPC14json10WriteFrameE([], 0);
  const depth = new _M0TPB8MutLocalGiE(0);
  let _tmp = self;
  while (true) {
    const x = _tmp;
    let value;
    _L: {
      if (x === undefined) {
        let frame;
        let iterator;
        let first;
        _L$2: {
          let frame$2;
          let arr;
          let i;
          _L$3: {
            if (stack.len === 0) {
              break;
            } else {
              const _bind = stack.len - 1 | 0;
              const _x = stack.buf[_bind];
              if (_x.$tag === 0) {
                const _Array = _x;
                const _arr = _Array._0;
                const _i = _Array._1;
                frame$2 = _Array;
                arr = _arr;
                i = _i;
                break _L$3;
              } else {
                const _Object = _x;
                const _iterator = _Object._0;
                const _first = _Object._1;
                frame = _Object;
                iterator = _iterator;
                first = _first;
                break _L$2;
              }
            }
          }
          if (i < _M0MPC15array5Array6lengthGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(arr)) {
            const element = _M0MPC15array5Array2atGUiiEE(arr, i);
            frame$2._1 = i + 1 | 0;
            if (i > 0) {
              _M0IPB13StringBuilderPB6Logger11write__char(buf, 44);
              if (indent > 0) {
                _M0FPC14json13write__indent(buf, indent_cache, depth.val, indent);
              }
            }
            _tmp = element;
            continue;
          } else {
            depth.val = depth.val - 1 | 0;
            _M0MPC15array5Array3popGRPC14json10WriteFrameE(stack);
            if (indent > 0) {
              _M0FPC14json13write__indent(buf, indent_cache, depth.val, indent);
            }
            _M0IPB13StringBuilderPB6Logger11write__char(buf, 93);
            _tmp = undefined;
            continue;
          }
        }
        let k;
        let v;
        _L$3: {
          const _bind = _M0MPB4Iter4nextGUsRPC14json4JsonEE(iterator);
          if (_bind === undefined) {
            depth.val = depth.val - 1 | 0;
            _M0MPC15array5Array3popGRPC14json10WriteFrameE(stack);
            if (indent > 0 && !first) {
              _M0FPC14json13write__indent(buf, indent_cache, depth.val, indent);
            }
            _M0IPB13StringBuilderPB6Logger11write__char(buf, 125);
            _tmp = undefined;
            continue;
          } else {
            const _Some = _bind;
            const _x = _Some;
            const _k = _x._0;
            const _v = _x._1;
            k = _k;
            v = _v;
            break _L$3;
          }
        }
        const v2 = new _M0TPB8MutLocalGRPC14json4JsonE(v);
        let replacer$2;
        _L$4: {
          _L$5: {
            if (replacer === undefined) {
            } else {
              const _Some = replacer;
              const _replacer = _Some;
              replacer$2 = _replacer;
              break _L$5;
            }
            break _L$4;
          }
          let v$2;
          _L$6: {
            const _func = replacer$2.f;
            const _bind = _func(k, v);
            if (_bind === undefined) {
              _tmp = undefined;
              continue;
            } else {
              const _Some = _bind;
              const _v = _Some;
              v$2 = _v;
              break _L$6;
            }
          }
          v2.val = v$2;
        }
        if (!first) {
          _M0IPB13StringBuilderPB6Logger11write__char(buf, 44);
        }
        if (indent > 0) {
          _M0FPC14json13write__indent(buf, indent_cache, depth.val, indent);
        }
        _M0IPB13StringBuilderPB6Logger11write__char(buf, 34);
        _M0FPC14json14write__escaped(buf, k, escape_slash);
        const _writer_24 = buf;
        _M0IPB13StringBuilderPB6Logger13write__string(_writer_24, "\":");
        if (indent > 0) {
          _M0IPB13StringBuilderPB6Logger11write__char(buf, 32);
        }
        frame._1 = false;
        _tmp = v2.val;
        continue;
      } else {
        const _Some = x;
        const _value = _Some;
        value = _value;
        break _L;
      }
    }
    let n;
    let repr;
    _L$2: {
      _L$3: {
        let s;
        _L$4: {
          _L$5: {
            let arr;
            _L$6: {
              _L$7: {
                let members;
                _L$8: {
                  _L$9: {
                    switch (value.$tag) {
                      case 6: {
                        const _Object = value;
                        const _members = _Object._0;
                        members = _members;
                        break _L$9;
                      }
                      case 5: {
                        const _Array = value;
                        const _arr = _Array._0;
                        arr = _arr;
                        break _L$7;
                      }
                      case 4: {
                        const _String = value;
                        const _s = _String._0;
                        s = _s;
                        break _L$5;
                      }
                      case 3: {
                        const _Number = value;
                        const _n = _Number._0;
                        const _repr = _Number._1;
                        n = _n;
                        repr = _repr;
                        break _L$3;
                      }
                      case 1: {
                        const _writer_21 = buf;
                        _M0IPB13StringBuilderPB6Logger13write__string(_writer_21, "true");
                        break;
                      }
                      case 2: {
                        const _writer_22 = buf;
                        _M0IPB13StringBuilderPB6Logger13write__string(_writer_22, "false");
                        break;
                      }
                      default: {
                        const _writer_23 = buf;
                        _M0IPB13StringBuilderPB6Logger13write__string(_writer_23, "null");
                      }
                    }
                    break _L$8;
                  }
                  if (_M0MPB3Map9is__emptyGsRPC14json4JsonE(members)) {
                    const _writer_19 = buf;
                    _M0IPB13StringBuilderPB6Logger13write__string(_writer_19, "{}");
                  } else {
                    depth.val = depth.val + 1 | 0;
                    _M0IPB13StringBuilderPB6Logger11write__char(buf, 123);
                    _M0MPC15array5Array4pushGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(stack, new _M0DTPC14json10WriteFrame6Object(_M0MPB3Map4iterGsRPC14json4JsonE(members), true));
                  }
                }
                break _L$6;
              }
              if (_M0MPC15array5Array9is__emptyGRPC14json4JsonE(arr)) {
                const _writer_20 = buf;
                _M0IPB13StringBuilderPB6Logger13write__string(_writer_20, "[]");
              } else {
                depth.val = depth.val + 1 | 0;
                _M0IPB13StringBuilderPB6Logger11write__char(buf, 91);
                if (indent > 0) {
                  _M0FPC14json13write__indent(buf, indent_cache, depth.val, indent);
                }
                _M0MPC15array5Array4pushGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(stack, new _M0DTPC14json10WriteFrame5Array(arr, 0));
              }
            }
            break _L$4;
          }
          _M0IPB13StringBuilderPB6Logger11write__char(buf, 34);
          _M0FPC14json14write__escaped(buf, s, escape_slash);
          _M0IPB13StringBuilderPB6Logger11write__char(buf, 34);
        }
        break _L$2;
      }
      let r;
      _L$4: {
        _L$5: {
          if (repr === undefined) {
            if (!_M0MPC16double6Double10is__finite(n)) {
              _tmp = _M0MPC14json4Json4JsonGdE(n);
              continue;
            } else {
              _M0MPB13StringBuilder13write__objectGdE(buf, n);
            }
          } else {
            const _Some = repr;
            const _r = _Some;
            r = _r;
            break _L$5;
          }
          break _L$4;
        }
        _M0IPB13StringBuilderPB6Logger13write__string(buf, r);
      }
    }
    _tmp = undefined;
    continue;
  }
  return _M0MPB13StringBuilder10to__string(buf);
}
function _M0IP311vicTop_2dcw10vsql_2dmbt4core7DepKindPB2Eq5equal(_x_142, _x_143) {
  switch (_x_142) {
    case 0: {
      if (_x_143 === 0) {
        return true;
      } else {
        return false;
      }
    }
    case 1: {
      if (_x_143 === 1) {
        return true;
      } else {
        return false;
      }
    }
    case 2: {
      if (_x_143 === 2) {
        return true;
      } else {
        return false;
      }
    }
    default: {
      if (_x_143 === 3) {
        return true;
      } else {
        return false;
      }
    }
  }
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
function _M0FP311vicTop_2dcw10vsql_2dmbt4core14is__annotation(trimmed, tag) {
  if (!_M0MPC16string6String11has__prefix(trimmed, new _M0TPC16string10StringView(tag, 0, tag.length))) {
    return false;
  }
  const rest = _M0MPC16string6String21clamped__view_2einner(trimmed, tag.length, undefined);
  return _M0MPC16string10StringView9is__empty(rest) || (_M0MPC16string10StringView11has__prefix(rest, new _M0TPC16string10StringView(" ", 0, 1)) || _M0MPC16string10StringView11has__prefix(rest, new _M0TPC16string10StringView("\t", 0, 1)));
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
function _M0MP311vicTop_2dcw10vsql_2dmbt4core9CheckSpec9CheckSpec(spec, line) {
  return new _M0TP311vicTop_2dcw10vsql_2dmbt4core9CheckSpec(spec, line);
}
function _M0MP311vicTop_2dcw10vsql_2dmbt4core8Document8Document(segments, vars, checks, includes, saves, loops, ends_with_newline) {
  return new _M0TP311vicTop_2dcw10vsql_2dmbt4core8Document(segments, vars, checks, includes, saves, loops, ends_with_newline);
}
function _M0MP311vicTop_2dcw10vsql_2dmbt4core8LoopSpec8LoopSpec(name, start, end, line, end_line) {
  return new _M0TP311vicTop_2dcw10vsql_2dmbt4core8LoopSpec(name, start, end, line, end_line);
}
function _M0MP311vicTop_2dcw10vsql_2dmbt4core8SaveSpec8SaveSpec(path, line) {
  return new _M0TP311vicTop_2dcw10vsql_2dmbt4core8SaveSpec(path, line);
}
function _M0MP311vicTop_2dcw10vsql_2dmbt4core10SqlInclude10SqlInclude(path, line) {
  return new _M0TP311vicTop_2dcw10vsql_2dmbt4core10SqlInclude(path, line);
}
function _M0MP311vicTop_2dcw10vsql_2dmbt4core6VarDef6VarDef(name, value, line) {
  return new _M0TP311vicTop_2dcw10vsql_2dmbt4core6VarDef(name, value, line);
}
function _M0MP311vicTop_2dcw10vsql_2dmbt4core9VsqlError9VsqlError(code, line, message) {
  return new _M0TP311vicTop_2dcw10vsql_2dmbt4core9VsqlError(code, line, message);
}
function _M0FP311vicTop_2dcw10vsql_2dmbt4core4scan(text) {
  const ends_nl = _M0MPC16string6String11has__suffix(text, new _M0TPC16string10StringView("\n", 0, 1));
  const lines = new _M0TPB8MutLocalGRPB5ArrayGsEE(new _M0TPB5ArrayGsE([], 0));
  const _it = _M0MPC16string6String5split(text, new _M0TPC16string10StringView("\n", 0, 1));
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
  if (ends_nl && (_M0MPC15array5Array6lengthGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(lines.val) > 0 && _M0MPC16string6String9is__empty(_M0MPC15array5Array2atGUiiEE(lines.val, _M0MPC15array5Array6lengthGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(lines.val) - 1 | 0)))) {
    const dropped = new _M0TPB5ArrayGsE([], 0);
    const k = new _M0TPB8MutLocalGiE(0);
    while (true) {
      if (k.val < (_M0MPC15array5Array6lengthGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(lines.val) - 1 | 0)) {
        _M0MPC15array5Array4pushGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(dropped, _M0MPC15array5Array2atGUiiEE(lines.val, k.val));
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
      const line_no = i.val + 1 | 0;
      const trimmed = _M0MPC16string10StringView9to__owned(_M0MPC16string6String4trim(line, undefined));
      if (_M0FP311vicTop_2dcw10vsql_2dmbt4core14is__annotation(trimmed, "--@loop")) {
        const rest = _M0MPC16string10StringView9to__owned(_M0MPC16string10StringView4trim(_M0MPC16string6String21clamped__view_2einner(trimmed, 7, undefined), undefined));
        let name;
        let range;
        _L: {
          const _bind$4 = _M0FP311vicTop_2dcw10vsql_2dmbt4core16split__once__str(rest, " in ");
          const _name = _bind$4._0;
          const _range = _bind$4._1;
          name = _name;
          range = _range;
          break _L;
        }
        let start;
        let end;
        _L$2: {
          const _bind$4 = _M0FP311vicTop_2dcw10vsql_2dmbt4core16split__once__str(range, "..");
          const _start = _bind$4._0;
          const _end = _bind$4._1;
          start = _start;
          end = _end;
          break _L$2;
        }
        if (_M0MPC16string6String9is__empty(name) || _M0MPC16string6String9is__empty(range)) {
          return new _M0DTPB6ResultGRP311vicTop_2dcw10vsql_2dmbt4core8DocumentRP311vicTop_2dcw10vsql_2dmbt4core9VsqlErrorE3Err(_M0MP311vicTop_2dcw10vsql_2dmbt4core9VsqlError9VsqlError("E_LOOP_SYNTAX", line_no, "loop syntax: `--@loop <name> in <start>..<end>`"));
        }
        if (!_M0FP311vicTop_2dcw10vsql_2dmbt4core9is__ident(name)) {
          return new _M0DTPB6ResultGRP311vicTop_2dcw10vsql_2dmbt4core8DocumentRP311vicTop_2dcw10vsql_2dmbt4core9VsqlErrorE3Err(_M0MP311vicTop_2dcw10vsql_2dmbt4core9VsqlError9VsqlError("E_LOOP_NAME", line_no, `invalid loop name: ${name}`));
        }
        if (_M0MPC16string6String9is__empty(start) || _M0MPC16string6String9is__empty(end)) {
          return new _M0DTPB6ResultGRP311vicTop_2dcw10vsql_2dmbt4core8DocumentRP311vicTop_2dcw10vsql_2dmbt4core9VsqlErrorE3Err(_M0MP311vicTop_2dcw10vsql_2dmbt4core9VsqlError9VsqlError("E_LOOP_RANGE", line_no, `loop range must be \`<start>..<end>\`: ${range}`));
        }
        _M0MPC15array5Array4pushGiE(open_stack, _M0MPC15array5Array6lengthGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(loops));
        _M0MPC15array5Array4pushGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(loops, _M0MP311vicTop_2dcw10vsql_2dmbt4core8LoopSpec8LoopSpec(name, start, end, line_no, -1));
        _M0MPC15array5Array4pushGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(segments, new _M0DTP311vicTop_2dcw10vsql_2dmbt4core7Segment9LoopStart(name, start, end, line_no, line));
      } else {
        if (_M0FP311vicTop_2dcw10vsql_2dmbt4core14is__annotation(trimmed, "--@endloop")) {
          if (_M0MPC15array5Array6lengthGiE(open_stack) > 0) {
            const idx = _M0MPC15array5Array2atGiE(open_stack, _M0MPC15array5Array6lengthGiE(open_stack) - 1 | 0);
            _M0MPC15array5Array3popGiE(open_stack);
            const l = _M0MPC15array5Array2atGUiiEE(loops, idx);
            _M0MPC15array5Array3setGRP311vicTop_2dcw10vsql_2dmbt4core8LoopSpecE(loops, idx, _M0MP311vicTop_2dcw10vsql_2dmbt4core8LoopSpec8LoopSpec(l.name, l.start, l.end, l.line, line_no));
          }
          _M0MPC15array5Array4pushGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(segments, new _M0DTP311vicTop_2dcw10vsql_2dmbt4core7Segment7LoopEnd(line, line_no));
        } else {
          if (_M0FP311vicTop_2dcw10vsql_2dmbt4core14is__annotation(trimmed, "--@var")) {
            const rest = _M0MPC16string10StringView9to__owned(_M0MPC16string10StringView4trim(_M0MPC16string6String21clamped__view_2einner(trimmed, 6, undefined), undefined));
            let name;
            let value;
            _L: {
              const _bind$4 = _M0FP311vicTop_2dcw10vsql_2dmbt4core18split__once__space(rest);
              const _name = _bind$4._0;
              const _value = _bind$4._1;
              name = _name;
              value = _value;
              break _L;
            }
            if (_M0MPC16string6String9is__empty(name) || _M0MPC16string6String9is__empty(value)) {
              return new _M0DTPB6ResultGRP311vicTop_2dcw10vsql_2dmbt4core8DocumentRP311vicTop_2dcw10vsql_2dmbt4core9VsqlErrorE3Err(_M0MP311vicTop_2dcw10vsql_2dmbt4core9VsqlError9VsqlError("E_VAR_MISSING", line_no, "--@var requires `name` and `value`"));
            }
            if (!_M0FP311vicTop_2dcw10vsql_2dmbt4core9is__ident(name)) {
              return new _M0DTPB6ResultGRP311vicTop_2dcw10vsql_2dmbt4core8DocumentRP311vicTop_2dcw10vsql_2dmbt4core9VsqlErrorE3Err(_M0MP311vicTop_2dcw10vsql_2dmbt4core9VsqlError9VsqlError("E_VAR_NAME", line_no, `invalid variable name: ${name}`));
            }
            let prev;
            _L$2: {
              _L$3: {
                const _bind$4 = _M0FP311vicTop_2dcw10vsql_2dmbt4core9find__var(vars, name);
                if (_bind$4 === undefined) {
                } else {
                  const _Some = _bind$4;
                  const _prev = _Some;
                  prev = _prev;
                  break _L$3;
                }
                break _L$2;
              }
              return new _M0DTPB6ResultGRP311vicTop_2dcw10vsql_2dmbt4core8DocumentRP311vicTop_2dcw10vsql_2dmbt4core9VsqlErrorE3Err(_M0MP311vicTop_2dcw10vsql_2dmbt4core9VsqlError9VsqlError("E_VAR_REDEFINE", line_no, `variable ${name} redefined (first defined at line ${_M0MPC13int3Int18to__string_2einner(prev.line, 10)})`));
            }
            _M0MPC15array5Array4pushGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(vars, { _0: name, _1: _M0MP311vicTop_2dcw10vsql_2dmbt4core6VarDef6VarDef(name, value, line_no) });
            _M0MPC15array5Array4pushGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(segments, new _M0DTP311vicTop_2dcw10vsql_2dmbt4core7Segment3Var(name, value, line_no, line));
          } else {
            if (_M0FP311vicTop_2dcw10vsql_2dmbt4core14is__annotation(trimmed, "--@check")) {
              const spec = _M0MPC16string10StringView9to__owned(_M0MPC16string10StringView4trim(_M0MPC16string6String21clamped__view_2einner(trimmed, 8, undefined), undefined));
              if (_M0MPC16string6String9is__empty(spec)) {
                return new _M0DTPB6ResultGRP311vicTop_2dcw10vsql_2dmbt4core8DocumentRP311vicTop_2dcw10vsql_2dmbt4core9VsqlErrorE3Err(_M0MP311vicTop_2dcw10vsql_2dmbt4core9VsqlError9VsqlError("E_CHECK_EMPTY", line_no, "--@check requires a spec"));
              }
              _M0MPC15array5Array4pushGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(checks, _M0MP311vicTop_2dcw10vsql_2dmbt4core9CheckSpec9CheckSpec(spec, line_no));
              _M0MPC15array5Array4pushGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(segments, new _M0DTP311vicTop_2dcw10vsql_2dmbt4core7Segment5Check(spec, line_no, line));
            } else {
              if (_M0FP311vicTop_2dcw10vsql_2dmbt4core14is__annotation(trimmed, "--@sql")) {
                const path = _M0MPC16string10StringView9to__owned(_M0MPC16string10StringView4trim(_M0MPC16string6String21clamped__view_2einner(trimmed, 6, undefined), undefined));
                if (_M0MPC16string6String9is__empty(path)) {
                  return new _M0DTPB6ResultGRP311vicTop_2dcw10vsql_2dmbt4core8DocumentRP311vicTop_2dcw10vsql_2dmbt4core9VsqlErrorE3Err(_M0MP311vicTop_2dcw10vsql_2dmbt4core9VsqlError9VsqlError("E_SQL_EMPTY", line_no, "--@sql requires a path"));
                }
                _M0MPC15array5Array4pushGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(includes, _M0MP311vicTop_2dcw10vsql_2dmbt4core10SqlInclude10SqlInclude(path, line_no));
                _M0MPC15array5Array4pushGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(segments, new _M0DTP311vicTop_2dcw10vsql_2dmbt4core7Segment3Sql(path, line_no, line));
              } else {
                if (_M0FP311vicTop_2dcw10vsql_2dmbt4core14is__annotation(trimmed, "--@save")) {
                  const path = _M0MPC16string10StringView9to__owned(_M0MPC16string10StringView4trim(_M0MPC16string6String21clamped__view_2einner(trimmed, 7, undefined), undefined));
                  if (_M0MPC16string6String9is__empty(path)) {
                    return new _M0DTPB6ResultGRP311vicTop_2dcw10vsql_2dmbt4core8DocumentRP311vicTop_2dcw10vsql_2dmbt4core9VsqlErrorE3Err(_M0MP311vicTop_2dcw10vsql_2dmbt4core9VsqlError9VsqlError("E_SAVE_EMPTY", line_no, "--@save requires a path"));
                  }
                  _M0MPC15array5Array4pushGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(saves, _M0MP311vicTop_2dcw10vsql_2dmbt4core8SaveSpec8SaveSpec(path, line_no));
                  _M0MPC15array5Array4pushGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(segments, new _M0DTP311vicTop_2dcw10vsql_2dmbt4core7Segment4Save(path, line_no, line));
                } else {
                  _M0MPC15array5Array4pushGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(segments, new _M0DTP311vicTop_2dcw10vsql_2dmbt4core7Segment3Raw(line, line_no));
                }
              }
            }
          }
        }
      }
      i.val = i.val + 1 | 0;
      _tmp = _ + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  return new _M0DTPB6ResultGRP311vicTop_2dcw10vsql_2dmbt4core8DocumentRP311vicTop_2dcw10vsql_2dmbt4core9VsqlErrorE2Ok(_M0MP311vicTop_2dcw10vsql_2dmbt4core8Document8Document(segments, vars, checks, includes, saves, loops, ends_nl));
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
function _M0FP311vicTop_2dcw10vsql_2dmbt4core16substitute__vars(text, vars, line) {
  const sb = _M0MPB13StringBuilder21StringBuilder_2einner(8);
  const rest = new _M0TPB8MutLocalGRPC16string10StringViewE(new _M0TPC16string10StringView(text, 0, text.length));
  while (true) {
    if (_M0MPC16string10StringView6length(rest.val) > 0) {
      let p;
      _L: {
        const _bind = _M0MPC16string10StringView4find(rest.val, new _M0TPC16string10StringView("${", 0, 2));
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
      const after = _M0MPC16string10StringView21clamped__view_2einner(rest.val, p + 2 | 0, undefined);
      let j;
      _L$2: {
        const _bind = _M0MPC16string10StringView4find(after, new _M0TPC16string10StringView("}", 0, 1));
        if (_bind === undefined) {
          _M0MPB13StringBuilder17write__stringview(sb, _M0MPC16string10StringView21clamped__view_2einner(rest.val, p, undefined));
          break;
        } else {
          const _Some = _bind;
          const _j = _Some;
          j = _j;
          break _L$2;
        }
      }
      const name = _M0MPC16string10StringView9to__owned(_M0MPC16string10StringView21clamped__view_2einner(after, 0, j));
      if (!_M0FP311vicTop_2dcw10vsql_2dmbt4core9is__ident(name)) {
        return new _M0DTPB6ResultGsRP311vicTop_2dcw10vsql_2dmbt4core9VsqlErrorE3Err(_M0MP311vicTop_2dcw10vsql_2dmbt4core9VsqlError9VsqlError("E_VAR_BAD_NAME", line, `invalid variable name in substitution: ${name}`));
      }
      let def;
      _L$3: {
        const _bind = _M0FP311vicTop_2dcw10vsql_2dmbt4core9find__var(vars, name);
        if (_bind === undefined) {
          return new _M0DTPB6ResultGsRP311vicTop_2dcw10vsql_2dmbt4core9VsqlErrorE3Err(_M0MP311vicTop_2dcw10vsql_2dmbt4core9VsqlError9VsqlError("E_VAR_UNDEFINED", line, `variable ${name} is not defined by any --@var`));
        } else {
          const _Some = _bind;
          const _def = _Some;
          def = _def;
          break _L$3;
        }
      }
      const _bind = def.value;
      _M0MPB13StringBuilder17write__stringview(sb, new _M0TPC16string10StringView(_bind, 0, _bind.length));
      rest.val = _M0MPC16string10StringView21clamped__view_2einner(after, j + 1 | 0, undefined);
      continue;
    } else {
      break;
    }
  }
  return new _M0DTPB6ResultGsRP311vicTop_2dcw10vsql_2dmbt4core9VsqlErrorE2Ok(_M0MPB13StringBuilder10to__string(sb));
}
function _M0FP311vicTop_2dcw10vsql_2dmbt4core6render(doc, resolve_fragment) {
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
                          switch (seg.$tag) {
                            case 0: {
                              break;
                            }
                            case 3: {
                              break;
                            }
                            case 4: {
                              const _LoopStart = seg;
                              const _raw = _LoopStart._4;
                              raw$3 = _raw;
                              break _L$10;
                            }
                            case 5: {
                              const _LoopEnd = seg;
                              const _raw$2 = _LoopEnd._0;
                              raw$2 = _raw$2;
                              break _L$8;
                            }
                            case 1: {
                              const _Check = seg;
                              const _raw$3 = _Check._2;
                              raw = _raw$3;
                              break _L$6;
                            }
                            case 2: {
                              const _Sql = seg;
                              const _path = _Sql._0;
                              const _line = _Sql._1;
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
                const _bind$4 = resolve_fragment(path);
                if (_bind$4.$tag === 0) {
                  const _Err = _bind$4;
                  const _msg = _Err._0;
                  msg = _msg;
                  break _L$6;
                } else {
                  const _Ok = _bind$4;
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
                const _bind$4 = _M0FP311vicTop_2dcw10vsql_2dmbt4core16substitute__vars(_M0FP311vicTop_2dcw10vsql_2dmbt4core25strip__trailing__newlines(content), doc.vars, line$2);
                if (_bind$4.$tag === 0) {
                  const _Err = _bind$4;
                  const _e = _Err._0;
                  e = _e;
                  break _L$7;
                } else {
                  const _Ok = _bind$4;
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
            const _bind$4 = _M0FP311vicTop_2dcw10vsql_2dmbt4core16substitute__vars(text, doc.vars, line);
            if (_bind$4.$tag === 0) {
              const _Err = _bind$4;
              const _e = _Err._0;
              e = _e;
              break _L$4;
            } else {
              const _Ok = _bind$4;
              const _c = _Ok._0;
              c = _c;
              break _L$3;
            }
          }
          return new _M0DTPB6ResultGsRP311vicTop_2dcw10vsql_2dmbt4core9VsqlErrorE3Err(e);
        }
        _M0MPC15array5Array4pushGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(parts, c);
      }
      _tmp = _ + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  const body = _M0FP311vicTop_2dcw10vsql_2dmbt4core8join__by(parts, "\n");
  return doc.ends_with_newline && !_M0MPC16string6String11has__suffix(body, new _M0TPC16string10StringView("\n", 0, 1)) ? new _M0DTPB6ResultGsRP311vicTop_2dcw10vsql_2dmbt4core9VsqlErrorE2Ok(`${body}\n`) : new _M0DTPB6ResultGsRP311vicTop_2dcw10vsql_2dmbt4core9VsqlErrorE2Ok(body);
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
                          switch (seg.$tag) {
                            case 0: {
                              break;
                            }
                            case 3: {
                              break;
                            }
                            case 1: {
                              const _Check = seg;
                              const _raw = _Check._2;
                              raw$4 = _raw;
                              break _L$10;
                            }
                            case 4: {
                              const _LoopStart = seg;
                              const _raw$2 = _LoopStart._4;
                              raw$3 = _raw$2;
                              break _L$8;
                            }
                            case 5: {
                              const _LoopEnd = seg;
                              const _raw$3 = _LoopEnd._0;
                              raw$2 = _raw$3;
                              break _L$6;
                            }
                            case 2: {
                              const _Sql = seg;
                              const _raw$4 = _Sql._2;
                              raw = _raw$4;
                              break _L$4;
                            }
                            default: {
                              const _Raw = seg;
                              const _text = _Raw._0;
                              text = _text;
                              break _L$2;
                            }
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
function _M0MP311vicTop_2dcw10vsql_2dmbt4core9CheckPlan9CheckPlan(rule, target, op, expected, spec, line) {
  return new _M0TP311vicTop_2dcw10vsql_2dmbt4core9CheckPlan(rule, target, op, expected, spec, line);
}
function _M0MP311vicTop_2dcw10vsql_2dmbt4core4Stmt4Stmt(text, line, deps, partitions, full_table_scan) {
  return new _M0TP311vicTop_2dcw10vsql_2dmbt4core4Stmt(text, line, deps, partitions, full_table_scan);
}
function _M0MP311vicTop_2dcw10vsql_2dmbt4core4Plan4Plan(version, template, vars, loops, checks, statements, saves) {
  return new _M0TP311vicTop_2dcw10vsql_2dmbt4core4Plan(version, template, vars, loops, checks, statements, saves);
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
  const ends_nl = _M0MPC16string6String11has__suffix(text, new _M0TPC16string10StringView("\n", 0, 1));
  const parts = _M0MPC16string6String5split(text, new _M0TPC16string10StringView("\n", 0, 1));
  const out = new _M0TPB5ArrayGRP311vicTop_2dcw10vsql_2dmbt7analyze7SqlLineE([], 0);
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
    const s = _M0MPC16string10StringView9to__owned(v);
    if (ends_nl && (_M0MPC16string6String9is__empty(s) && (i.val + 1 | 0) === _M0FP311vicTop_2dcw10vsql_2dmbt7analyze12count__lines(text))) {
      i.val = i.val + 1 | 0;
      continue;
    }
    _M0MPC15array5Array4pushGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(out, _M0MP311vicTop_2dcw10vsql_2dmbt7analyze7SqlLine7SqlLine(i.val + 1 | 0, s));
    i.val = i.val + 1 | 0;
    continue;
  }
  return out;
}
function _M0MP311vicTop_2dcw10vsql_2dmbt7analyze9StmtBlock9StmtBlock(start_line, end_line, text) {
  return new _M0TP311vicTop_2dcw10vsql_2dmbt7analyze9StmtBlock(start_line, end_line, text);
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
function _M0FP311vicTop_2dcw10vsql_2dmbt7analyze17scan__line__state(line, depth_in, squote_in) {
  const depth = new _M0TPB8MutLocalGiE(depth_in);
  const in_q = new _M0TPB8MutLocalGbE(squote_in);
  const n = line.length;
  const i = new _M0TPB8MutLocalGiE(0);
  while (true) {
    if (i.val < n) {
      const _tmp = i.val;
      const c = _tmp >>> 0 < line.length ? line.charCodeAt(_tmp) : $oob();
      if (in_q.val) {
        if (c === 39) {
          in_q.val = false;
        }
      } else {
        if (c === 39) {
          in_q.val = true;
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
      i.val = i.val + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  return { _0: depth.val, _1: in_q.val };
}
function _M0FP311vicTop_2dcw10vsql_2dmbt7analyze19split__stmt__blocks(lines) {
  const out = new _M0TPB5ArrayGRP311vicTop_2dcw10vsql_2dmbt7analyze9StmtBlockE([], 0);
  const buf = new _M0TPB8MutLocalGRPB5ArrayGsEE(new _M0TPB5ArrayGsE([], 0));
  const start = new _M0TPB8MutLocalGiE(-1);
  const depth = new _M0TPB8MutLocalGiE(0);
  const in_squote = new _M0TPB8MutLocalGbE(false);
  const _bind = lines.len;
  const _bind$2 = lines.buf;
  let _tmp = 0;
  while (true) {
    const _ = _tmp;
    if (_ < _bind) {
      const l = _bind$2[_];
      const is_blank = _M0MPC16string10StringView9is__empty(_M0MPC16string6String4trim(l.text, undefined));
      if (start.val < 0 && !is_blank) {
        start.val = l.line;
      }
      _M0MPC15array5Array4pushGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(buf.val, l.text);
      let d;
      let sq;
      _L: {
        const _bind$3 = _M0FP311vicTop_2dcw10vsql_2dmbt7analyze17scan__line__state(l.text, depth.val, in_squote.val);
        const _d = _bind$3._0;
        const _sq = _bind$3._1;
        d = _d;
        sq = _sq;
        break _L;
      }
      depth.val = d;
      in_squote.val = sq;
      const boundary = depth.val === 0 && (_M0MPC16string6String11has__suffix(l.text, new _M0TPC16string10StringView(";", 0, 1)) || is_blank && (start.val > 0 && _M0MPC15array5Array6lengthGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(buf.val) > 1));
      if (boundary) {
        const text = _M0FP311vicTop_2dcw10vsql_2dmbt7analyze11join__lines(buf.val);
        if (!_M0MPC16string10StringView9is__empty(_M0MPC16string6String4trim(text, undefined))) {
          _M0MPC15array5Array4pushGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(out, _M0MP311vicTop_2dcw10vsql_2dmbt7analyze9StmtBlock9StmtBlock(start.val, l.line, text));
        }
        buf.val = new _M0TPB5ArrayGsE([], 0);
        start.val = -1;
        depth.val = 0;
        in_squote.val = false;
      }
      _tmp = _ + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  const tail = _M0FP311vicTop_2dcw10vsql_2dmbt7analyze11join__lines(buf.val);
  if (!_M0MPC16string10StringView9is__empty(_M0MPC16string6String4trim(tail, undefined))) {
    _M0MPC15array5Array4pushGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(out, _M0MP311vicTop_2dcw10vsql_2dmbt7analyze9StmtBlock9StmtBlock(start.val, _M0MPC15array5Array2atGUiiEE(lines, _M0MPC15array5Array6lengthGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(lines) - 1 | 0).line, tail));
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
      if (e.table === table && _M0IP311vicTop_2dcw10vsql_2dmbt4core7DepKindPB2Eq5equal(kind, e.kind)) {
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
function _M0FP311vicTop_2dcw10vsql_2dmbt7analyze15is__ident__char(c) {
  return c >= 65 && c <= 90 || (c >= 97 && c <= 122 || (c >= 48 && c <= 57 || c === 95));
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
  while (true) {
    if ((i.val + m | 0) <= n) {
      const _tmp = i.val;
      const c = _tmp >>> 0 < tl.length ? tl.charCodeAt(_tmp) : $oob();
      if (c === 10) {
        line.val = line.val + 1 | 0;
        i.val = i.val + 1 | 0;
        continue;
      }
      if (c === first && _M0FP311vicTop_2dcw10vsql_2dmbt7analyze8word__at(tl, i.val, word)) {
        let prev_ok;
        if (i.val === 0) {
          prev_ok = true;
        } else {
          const _tmp$2 = i.val - 1 | 0;
          prev_ok = !_M0FP311vicTop_2dcw10vsql_2dmbt7analyze15is__ident__char(_tmp$2 >>> 0 < tl.length ? tl.charCodeAt(_tmp$2) : $oob());
        }
        let next_ok;
        if ((i.val + m | 0) === n) {
          next_ok = true;
        } else {
          const _tmp$2 = i.val + m | 0;
          next_ok = !_M0FP311vicTop_2dcw10vsql_2dmbt7analyze15is__ident__char(_tmp$2 >>> 0 < tl.length ? tl.charCodeAt(_tmp$2) : $oob());
        }
        if (prev_ok && next_ok) {
          _M0MPC15array5Array4pushGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(out, { _0: i.val, _1: line.val });
          i.val = i.val + m | 0;
          continue;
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
  return _M0MPC15array5Array6lengthGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(all) === 0 ? undefined : _M0MPC15array5Array2atGUiiEE(all, 0);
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
function _M0FP311vicTop_2dcw10vsql_2dmbt7analyze16strip__backticks(s) {
  const out = _M0MPB13StringBuilder21StringBuilder_2einner(8);
  const n = s.length;
  const i = new _M0TPB8MutLocalGiE(0);
  while (true) {
    if (i.val < n) {
      const _tmp = i.val;
      const c = _tmp >>> 0 < s.length ? s.charCodeAt(_tmp) : $oob();
      if (c !== 96) {
        _M0MPB13StringBuilder17write__stringview(out, _M0MPC16string6String21clamped__view_2einner(s, i.val, i.val + 1 | 0));
      }
      i.val = i.val + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  return _M0MPB13StringBuilder10to__string(out);
}
function _M0FP311vicTop_2dcw10vsql_2dmbt7analyze12table__token(s) {
  const t = _M0FP311vicTop_2dcw10vsql_2dmbt7analyze8skip__ws(s);
  if (_M0MPC16string10StringView9is__empty(t) || _M0MPC16string10StringView2at(t, 0) === 40) {
    return "";
  }
  const n = _M0MPC16string10StringView6length(t);
  const i = new _M0TPB8MutLocalGiE(0);
  while (true) {
    if (i.val < n) {
      const c = _M0MPC16string10StringView2at(t, i.val);
      if (_M0FP311vicTop_2dcw10vsql_2dmbt7analyze13is__tbl__char(c)) {
        i.val = i.val + 1 | 0;
      } else {
        break;
      }
      continue;
    } else {
      break;
    }
  }
  return _M0FP311vicTop_2dcw10vsql_2dmbt7analyze16strip__backticks(_M0MPC16string10StringView9to__owned(_M0MPC16string10StringView21clamped__view_2einner(t, 0, i.val)));
}
function _M0FP311vicTop_2dcw10vsql_2dmbt7analyze14create__target(text, tl) {
  let pos;
  let line_in_blk;
  _L: {
    const _bind = _M0FP311vicTop_2dcw10vsql_2dmbt7analyze14find__word__in(tl, "create");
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
  const rest = _M0FP311vicTop_2dcw10vsql_2dmbt7analyze19skip__optional__kws(_M0MPC16string6String21clamped__view_2einner(text, pos + 6 | 0, undefined), new _M0TPB5ArrayGsE(["TABLE", "OR", "REPLACE", "IF", "NOT", "EXISTS"], 6));
  const tbl = _M0FP311vicTop_2dcw10vsql_2dmbt7analyze12table__token(rest);
  return _M0MPC16string6String9is__empty(tbl) ? undefined : { _0: tbl, _1: line_in_blk };
}
function _M0FP311vicTop_2dcw10vsql_2dmbt7analyze14insert__target(text, tl) {
  let pos;
  let line_in_blk;
  _L: {
    const _bind = _M0FP311vicTop_2dcw10vsql_2dmbt7analyze14find__word__in(tl, "insert");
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
  const rest = _M0FP311vicTop_2dcw10vsql_2dmbt7analyze19skip__optional__kws(_M0MPC16string6String21clamped__view_2einner(text, pos + 6 | 0, undefined), new _M0TPB5ArrayGsE(["OVERWRITE", "INTO", "TABLE"], 3));
  const tbl = _M0FP311vicTop_2dcw10vsql_2dmbt7analyze12table__token(rest);
  return _M0MPC16string6String9is__empty(tbl) ? undefined : { _0: tbl, _1: line_in_blk };
}
function _M0FP311vicTop_2dcw10vsql_2dmbt7analyze11stmt__label(start_line) {
  return `S${_M0MPC13int3Int18to__string_2einner(start_line, 10)}`;
}
function _M0FP311vicTop_2dcw10vsql_2dmbt7analyze20extract__block__deps(b, tl) {
  const label = _M0FP311vicTop_2dcw10vsql_2dmbt7analyze11stmt__label(b.start_line);
  const reads = new _M0TPB8MutLocalGRPB5ArrayGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepEdgeEE(new _M0TPB5ArrayGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepEdgeE([], 0));
  const writes = new _M0TPB8MutLocalGRPB5ArrayGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepEdgeEE(new _M0TPB5ArrayGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepEdgeE([], 0));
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
      const tbl = _M0FP311vicTop_2dcw10vsql_2dmbt7analyze12table__token(_M0MPC16string6String21clamped__view_2einner(b.text, pos + 4 | 0, undefined));
      if (!_M0MPC16string6String9is__empty(tbl)) {
        reads.val = _M0FP311vicTop_2dcw10vsql_2dmbt7analyze9add__edge(reads.val, label, tbl, _M0MP311vicTop_2dcw10vsql_2dmbt4core7DepKind4read(), b.start_line + line_in_blk | 0);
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
      const tbl = _M0FP311vicTop_2dcw10vsql_2dmbt7analyze12table__token(_M0MPC16string6String21clamped__view_2einner(b.text, pos + 4 | 0, undefined));
      if (!_M0MPC16string6String9is__empty(tbl)) {
        reads.val = _M0FP311vicTop_2dcw10vsql_2dmbt7analyze9add__edge(reads.val, label, tbl, _M0MP311vicTop_2dcw10vsql_2dmbt4core7DepKind4join(), b.start_line + line_in_blk | 0);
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
      const _bind$7 = _M0FP311vicTop_2dcw10vsql_2dmbt7analyze14insert__target(b.text, tl);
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
    writes.val = _M0FP311vicTop_2dcw10vsql_2dmbt7analyze9add__edge(writes.val, label, tbl, _M0MP311vicTop_2dcw10vsql_2dmbt4core7DepKind6insert(), b.start_line + line_in_blk | 0);
  }
  let tbl$2;
  let line_in_blk$2;
  _L$2: {
    _L$3: {
      const _bind$7 = _M0FP311vicTop_2dcw10vsql_2dmbt7analyze14create__target(b.text, tl);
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
    writes.val = _M0FP311vicTop_2dcw10vsql_2dmbt7analyze9add__edge(writes.val, label, tbl$2, _M0MP311vicTop_2dcw10vsql_2dmbt4core7DepKind6create(), b.start_line + line_in_blk$2 | 0);
  }
  return { _0: reads.val, _1: writes.val };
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
    return _M0MPC16string10StringView9to__owned(_M0MPC16string6String21clamped__view_2einner(s, 1, n - 1 | 0));
  } else {
    return s;
  }
}
function _M0FP311vicTop_2dcw10vsql_2dmbt7analyze12until__close(text, open_pos) {
  const depth = new _M0TPB8MutLocalGiE(0);
  const i = new _M0TPB8MutLocalGiE(open_pos);
  const n = text.length;
  while (true) {
    if (i.val < n) {
      const _tmp = i.val;
      const c = _tmp >>> 0 < text.length ? text.charCodeAt(_tmp) : $oob();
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
        const _it = _M0MPC16string10StringView5split(inner, new _M0TPC16string10StringView(",", 0, 1));
        while (true) {
          let pair;
          _L$4: {
            const _bind$4 = _M0MPB4Iter4nextGUsRPC14json4JsonEE(_it);
            if (_bind$4 === undefined) {
              break;
            } else {
              const _Some = _bind$4;
              const _pair = _Some;
              pair = _pair;
              break _L$4;
            }
          }
          const kv = _M0MPC16string10StringView9to__owned(_M0MPC16string10StringView4trim(pair, undefined));
          if (_M0MPC16string6String9is__empty(kv)) {
            continue;
          }
          let e;
          _L$5: {
            _L$6: {
              const _bind$4 = _M0MPC16string6String4find(kv, new _M0TPC16string10StringView("=", 0, 1));
              if (_bind$4 === undefined) {
              } else {
                const _Some = _bind$4;
                const _e = _Some;
                e = _e;
                break _L$6;
              }
              break _L$5;
            }
            const col = _M0MPC16string10StringView9to__owned(_M0MPC16string10StringView4trim(_M0MPC16string6String21clamped__view_2einner(kv, 0, e), undefined));
            const val = _M0FP311vicTop_2dcw10vsql_2dmbt7analyze13strip__quotes(_M0MPC16string10StringView9to__owned(_M0MPC16string10StringView4trim(_M0MPC16string6String21clamped__view_2einner(kv, e + 1 | 0, undefined), undefined)));
            if (_M0MPC16string6String9is__empty(col)) {
              continue;
            }
            _M0MPC15array5Array4pushGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(out, _M0MP311vicTop_2dcw10vsql_2dmbt4core13PartitionSpec13PartitionSpec(col, val));
          }
          continue;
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
function _M0FP311vicTop_2dcw10vsql_2dmbt7analyze25has__partition__predicate(where_text) {
  const n = _M0MPC16string10StringView6length(where_text);
  const i = new _M0TPB8MutLocalGiE(0);
  while (true) {
    if (i.val < n) {
      if (_M0FP311vicTop_2dcw10vsql_2dmbt7analyze15is__ident__char(_M0MPC16string10StringView2at(where_text, i.val))) {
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
        if (_M0FP311vicTop_2dcw10vsql_2dmbt7analyze19is__partition__like(word)) {
          const rest = _M0FP311vicTop_2dcw10vsql_2dmbt7analyze8skip__ws(_M0MPC16string10StringView21clamped__view_2einner(where_text, j.val, undefined));
          if (!_M0MPC16string10StringView9is__empty(rest)) {
            const c = _M0MPC16string10StringView2at(rest, 0);
            if (c === 61 || (c === 60 || (c === 62 || c === 33))) {
              return true;
            }
            if (_M0FP311vicTop_2dcw10vsql_2dmbt7analyze21has__prefix__ci__word(rest, "IN") || _M0FP311vicTop_2dcw10vsql_2dmbt7analyze21has__prefix__ci__word(rest, "BETWEEN")) {
              return true;
            }
          }
        }
        i.val = j.val;
      } else {
        i.val = i.val + 1 | 0;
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
function _M0MP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmt7DepStmt(start_line, end_line, reads, writes, partitions, full_table_scan) {
  return new _M0TP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmt(start_line, end_line, reads, writes, partitions, full_table_scan);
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
      let reads;
      let writes;
      _L: {
        const _bind$3 = _M0FP311vicTop_2dcw10vsql_2dmbt7analyze20extract__block__deps(b, tl);
        const _reads = _bind$3._0;
        const _writes = _bind$3._1;
        reads = _reads;
        writes = _writes;
        break _L;
      }
      const parts = _M0FP311vicTop_2dcw10vsql_2dmbt7analyze25extract__partition__specs(b.text, tl);
      const fts = _M0FP311vicTop_2dcw10vsql_2dmbt7analyze22has__full__table__scan(tl, reads);
      _M0MPC15array5Array4pushGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(statements, _M0MP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmt7DepStmt(b.start_line, b.end_line, reads, writes, parts, fts));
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
function _M0FP311vicTop_2dcw10vsql_2dmbt7analyze16find__all__words(text, word) {
  const tl = _M0MPC16string6String9to__lower(text);
  return _M0FP311vicTop_2dcw10vsql_2dmbt7analyze20find__all__words__in(tl, _M0MPC16string6String9to__lower(word));
}
function _M0FP311vicTop_2dcw10vsql_2dmbt7analyze10find__word(text, word) {
  const all = _M0FP311vicTop_2dcw10vsql_2dmbt7analyze16find__all__words(text, word);
  return _M0MPC15array5Array6lengthGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(all) === 0 ? undefined : _M0MPC15array5Array2atGUiiEE(all, 0);
}
function _M0FP311vicTop_2dcw10vsql_2dmbt7analyze15line__has__word(text, w) {
  return _M0IP016_24default__implPB2Eq10not__equalGOUiiEE(_M0FP311vicTop_2dcw10vsql_2dmbt7analyze10find__word(text, w), undefined);
}
function _M0MP311vicTop_2dcw10vsql_2dmbt7analyze11LintFinding11LintFinding(code, level, line, message) {
  return new _M0TP311vicTop_2dcw10vsql_2dmbt7analyze11LintFinding(code, level, line, message);
}
function _M0FP311vicTop_2dcw10vsql_2dmbt7analyze19dangerous__findings(rendered) {
  const out = new _M0TPB5ArrayGRP311vicTop_2dcw10vsql_2dmbt7analyze11LintFindingE([], 0);
  const lines = _M0FP311vicTop_2dcw10vsql_2dmbt7analyze17split__sql__lines(rendered);
  const _bind = lines.len;
  const _bind$2 = lines.buf;
  let _tmp = 0;
  while (true) {
    const _ = _tmp;
    if (_ < _bind) {
      const l = _bind$2[_];
      if (_M0FP311vicTop_2dcw10vsql_2dmbt7analyze15line__has__word(l.text, "DROP")) {
        _M0MPC15array5Array4pushGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(out, _M0MP311vicTop_2dcw10vsql_2dmbt7analyze11LintFinding11LintFinding("W_DANGEROUS", "warning", l.line, `dangerous statement: DROP at line ${_M0MPC13int3Int18to__string_2einner(l.line, 10)}`));
      }
      if (_M0FP311vicTop_2dcw10vsql_2dmbt7analyze15line__has__word(l.text, "TRUNCATE")) {
        _M0MPC15array5Array4pushGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(out, _M0MP311vicTop_2dcw10vsql_2dmbt7analyze11LintFinding11LintFinding("W_DANGEROUS", "warning", l.line, `dangerous statement: TRUNCATE at line ${_M0MPC13int3Int18to__string_2einner(l.line, 10)}`));
      }
      if (_M0FP311vicTop_2dcw10vsql_2dmbt7analyze15line__has__word(l.text, "DELETE")) {
        _M0MPC15array5Array4pushGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(out, _M0MP311vicTop_2dcw10vsql_2dmbt7analyze11LintFinding11LintFinding("W_DANGEROUS", "warning", l.line, `dangerous statement: DELETE at line ${_M0MPC13int3Int18to__string_2einner(l.line, 10)}`));
      }
      if (_M0FP311vicTop_2dcw10vsql_2dmbt7analyze15line__has__word(l.text, "ALTER")) {
        _M0MPC15array5Array4pushGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(out, _M0MP311vicTop_2dcw10vsql_2dmbt7analyze11LintFinding11LintFinding("W_DANGEROUS", "warning", l.line, `dangerous statement: ALTER at line ${_M0MPC13int3Int18to__string_2einner(l.line, 10)}`));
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
                case 4: {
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
                case 5: {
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
function _M0FP311vicTop_2dcw10vsql_2dmbt7analyze29missing__annotation__findings(doc, rendered) {
  const out = new _M0TPB5ArrayGRP311vicTop_2dcw10vsql_2dmbt7analyze11LintFindingE([], 0);
  const v0 = _M0MPC15array5Array6lengthGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(doc.vars) === 0;
  const v1 = _M0MPC15array5Array6lengthGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(doc.checks) === 0;
  const v2 = _M0MPC15array5Array6lengthGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(doc.includes) === 0;
  const v3 = _M0MPC15array5Array6lengthGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(doc.saves) === 0;
  const v4 = _M0MPC15array5Array6lengthGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(doc.loops) === 0;
  const none = v0 && (v1 && (v2 && (v3 && v4)));
  if (!none) {
    return out;
  }
  const lines = _M0FP311vicTop_2dcw10vsql_2dmbt7analyze17split__sql__lines(rendered);
  const has_sql = new _M0TPB8MutLocalGbE(false);
  const _bind = lines.len;
  const _bind$2 = lines.buf;
  let _tmp = 0;
  while (true) {
    const _ = _tmp;
    if (_ < _bind) {
      const l = _bind$2[_];
      if (_M0FP311vicTop_2dcw10vsql_2dmbt7analyze15line__has__word(l.text, "SELECT")) {
        has_sql.val = true;
      }
      if (_M0FP311vicTop_2dcw10vsql_2dmbt7analyze15line__has__word(l.text, "INSERT")) {
        has_sql.val = true;
      }
      if (_M0FP311vicTop_2dcw10vsql_2dmbt7analyze15line__has__word(l.text, "CREATE")) {
        has_sql.val = true;
      }
      if (_M0FP311vicTop_2dcw10vsql_2dmbt7analyze15line__has__word(l.text, "WITH")) {
        has_sql.val = true;
      }
      _tmp = _ + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  if (has_sql.val) {
    _M0MPC15array5Array4pushGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(out, _M0MP311vicTop_2dcw10vsql_2dmbt7analyze11LintFinding11LintFinding("W_MISSING_ANNOTATION", "warning", 1, "no vsql annotations (--@var/--@check/--@sql/--@save/--@loop) found; the document is treated as plain SQL"));
  }
  return out;
}
function _M0FP311vicTop_2dcw10vsql_2dmbt7analyze16each__subst__ref(text) {
  const out = new _M0TPB5ArrayGsE([], 0);
  const rest = new _M0TPB8MutLocalGRPC16string10StringViewE(new _M0TPC16string10StringView(text, 0, text.length));
  while (true) {
    let p;
    _L: {
      const _bind = _M0MPC16string10StringView4find(rest.val, new _M0TPC16string10StringView("${", 0, 2));
      if (_bind === undefined) {
        break;
      } else {
        const _Some = _bind;
        const _p = _Some;
        p = _p;
        break _L;
      }
    }
    const after = _M0MPC16string10StringView21clamped__view_2einner(rest.val, p + 2 | 0, undefined);
    let j;
    _L$2: {
      const _bind = _M0MPC16string10StringView4find(after, new _M0TPC16string10StringView("}", 0, 1));
      if (_bind === undefined) {
        break;
      } else {
        const _Some = _bind;
        const _j = _Some;
        j = _j;
        break _L$2;
      }
    }
    const name = _M0MPC16string10StringView9to__owned(_M0MPC16string10StringView21clamped__view_2einner(after, 0, j));
    if (_M0FP311vicTop_2dcw10vsql_2dmbt4core9is__ident(name)) {
      _M0MPC15array5Array4pushGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(out, name);
    }
    rest.val = _M0MPC16string10StringView21clamped__view_2einner(after, j + 1 | 0, undefined);
    continue;
  }
  return out;
}
function _M0FP311vicTop_2dcw10vsql_2dmbt7analyze13var__findings(doc) {
  const out = new _M0TPB5ArrayGRP311vicTop_2dcw10vsql_2dmbt7analyze11LintFindingE([], 0);
  const _bind = doc.segments;
  const _bind$2 = _bind.len;
  const _bind$3 = _bind.buf;
  let _tmp = 0;
  while (true) {
    const _ = _tmp;
    if (_ < _bind$2) {
      const seg = _bind$3[_];
      _L: {
        let text;
        let line;
        _L$2: {
          let t;
          let l;
          _L$3: {
            let l$2;
            let _s;
            let _n;
            let _e;
            let t$2;
            _L$4: {
              let l$3;
              let _spec;
              let t$3;
              _L$5: {
                let t$4;
                let l$4;
                _L$6: {
                  switch (seg.$tag) {
                    case 6: {
                      const _Raw = seg;
                      const _t = _Raw._0;
                      const _l = _Raw._1;
                      t$4 = _t;
                      l$4 = _l;
                      break _L$6;
                    }
                    case 1: {
                      const _Check = seg;
                      const __spec = _Check._0;
                      const _l$2 = _Check._1;
                      const _t$2 = _Check._2;
                      l$3 = _l$2;
                      _spec = __spec;
                      t$3 = _t$2;
                      break _L$5;
                    }
                    case 4: {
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
                    case 5: {
                      const _LoopEnd = seg;
                      const _t$4 = _LoopEnd._0;
                      const _l$4 = _LoopEnd._1;
                      t = _t$4;
                      l = _l$4;
                      break _L$3;
                    }
                    default: {
                      break _L;
                    }
                  }
                }
                text = t$4;
                line = l$4;
                break _L$2;
              }
              text = t$3;
              line = l$3;
              break _L$2;
            }
            text = t$2;
            line = l$2;
            break _L$2;
          }
          text = t;
          line = l;
          break _L$2;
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
            if (defined === undefined) {
              _M0MPC15array5Array4pushGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(out, _M0MP311vicTop_2dcw10vsql_2dmbt7analyze11LintFinding11LintFinding("E_VAR_UNDEFINED", "error", line, `variable \`${name}\` is not defined by any --@var`));
            }
            _tmp$2 = _$2 + 1 | 0;
            continue;
          } else {
            break;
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
  _M0FP311vicTop_2dcw10vsql_2dmbt7analyze11append__all(findings, f1);
  _M0FP311vicTop_2dcw10vsql_2dmbt7analyze11append__all(findings, f2);
  _M0FP311vicTop_2dcw10vsql_2dmbt7analyze11append__all(findings, f3);
  _M0FP311vicTop_2dcw10vsql_2dmbt7analyze11append__all(findings, f4);
  _M0FP311vicTop_2dcw10vsql_2dmbt7analyze11append__all(findings, f5);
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
function _M0IP311vicTop_2dcw10vsql_2dmbt7dialect15PostgresDialectP311vicTop_2dcw10vsql_2dmbt7dialect7Dialect20transform__statement(_discard_, stmt) {
  return stmt;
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
  const cur = new _M0TPB8MutLocalGRPB13StringBuilderE(_M0MPB13StringBuilder21StringBuilder_2einner(8));
  const n = s.length;
  const i = new _M0TPB8MutLocalGiE(0);
  while (true) {
    if (i.val < n) {
      const _tmp = i.val;
      const c = _tmp >>> 0 < s.length ? s.charCodeAt(_tmp) : $oob();
      if (c === 32 || c === 9) {
        const t = _M0MPB13StringBuilder10to__string(cur.val);
        if (!_M0MPC16string6String9is__empty(t)) {
          _M0MPC15array5Array4pushGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(out, t);
        }
        cur.val = _M0MPB13StringBuilder21StringBuilder_2einner(8);
      } else {
        _M0MPB13StringBuilder17write__stringview(cur.val, _M0MPC16string6String21clamped__view_2einner(s, i.val, i.val + 1 | 0));
      }
      i.val = i.val + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  const t = _M0MPB13StringBuilder10to__string(cur.val);
  if (!_M0MPC16string6String9is__empty(t)) {
    _M0MPC15array5Array4pushGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(out, t);
  }
  return out;
}
function _M0FP311vicTop_2dcw10vsql_2dmbt4emit12parse__check(spec, line) {
  const parts = _M0FP311vicTop_2dcw10vsql_2dmbt4emit12split__words(spec);
  const n = _M0MPC15array5Array6lengthGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(parts);
  const op_pos = new _M0TPB8MutLocalGiE(-1);
  const i = new _M0TPB8MutLocalGiE(1);
  while (true) {
    if (i.val < n) {
      if (_M0FP311vicTop_2dcw10vsql_2dmbt4emit13is__check__op(_M0MPC15array5Array2atGUiiEE(parts, i.val))) {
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
    return _M0MP311vicTop_2dcw10vsql_2dmbt4core9CheckPlan9CheckPlan("", "", "", "", spec, line);
  }
  const target_parts = new _M0TPB5ArrayGsE([], 0);
  const j = new _M0TPB8MutLocalGiE(0);
  while (true) {
    if (j.val < op_pos.val) {
      _M0MPC15array5Array4pushGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(target_parts, _M0MPC15array5Array2atGUiiEE(parts, j.val));
      j.val = j.val + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  const target = _M0FP311vicTop_2dcw10vsql_2dmbt4emit11join__words(target_parts, " ");
  const op = _M0MPC15array5Array2atGUiiEE(parts, op_pos.val);
  const expected_parts = new _M0TPB5ArrayGsE([], 0);
  const k = new _M0TPB8MutLocalGiE(op_pos.val + 1 | 0);
  while (true) {
    if (k.val < n) {
      _M0MPC15array5Array4pushGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(expected_parts, _M0MPC15array5Array2atGUiiEE(parts, k.val));
      k.val = k.val + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  const expected = _M0FP311vicTop_2dcw10vsql_2dmbt4emit11join__words(expected_parts, " ");
  return _M0MP311vicTop_2dcw10vsql_2dmbt4core9CheckPlan9CheckPlan("", target, op, expected, spec, line);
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
      _M0MPC15array5Array4pushGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(out, _M0FP311vicTop_2dcw10vsql_2dmbt4emit12parse__check(c.spec, c.line));
      _tmp = _ + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  return out;
}
function _M0FP311vicTop_2dcw10vsql_2dmbt4emit10stmt__text(lines, n) {
  const parts = new _M0TPB5ArrayGsE([], 0);
  const i = new _M0TPB8MutLocalGiE(n - 1 | 0);
  while (true) {
    if (i.val < _M0MPC15array5Array6lengthGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(lines)) {
      const t = _M0MPC15array5Array2atGUiiEE(lines, i.val).text;
      if (_M0MPC16string10StringView9is__empty(_M0MPC16string6String4trim(t, undefined))) {
        if (_M0MPC15array5Array6lengthGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(parts) > 0) {
          break;
        }
      } else {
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
  const stmts = new _M0TPB5ArrayGRP311vicTop_2dcw10vsql_2dmbt4core4StmtE([], 0);
  const _bind = deps.statements;
  const _bind$2 = _bind.len;
  const _bind$3 = _bind.buf;
  let _tmp = 0;
  while (true) {
    const _ = _tmp;
    if (_ < _bind$2) {
      const ds = _bind$3[_];
      const text = _M0FP311vicTop_2dcw10vsql_2dmbt4emit10stmt__text(lines, ds.start_line);
      _M0MPC15array5Array4pushGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(stmts, _M0MP311vicTop_2dcw10vsql_2dmbt4core4Stmt4Stmt(text, ds.start_line, _M0FP311vicTop_2dcw10vsql_2dmbt4emit21block__deps__to__plan(ds), ds.partitions, ds.full_table_scan));
      _tmp = _ + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  return _M0MP311vicTop_2dcw10vsql_2dmbt4core4Plan4Plan(1, template, var_defs, doc.loops, checks, stmts, doc.saves);
}
function _M0FP311vicTop_2dcw10vsql_2dmbt4emit3obj(pairs) {
  return _M0MPC14json4Json6object(_M0MPB3Map3MapGsRPC14json4JsonE(new _M0TPB9ArrayViewGUsRPC14json4JsonEE(pairs.buf, 0, pairs.len), undefined));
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
      _M0MPC15array5Array4pushGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(p, { _0: "name", _1: _M0MPC14json4Json6string(l.name) });
      _M0MPC15array5Array4pushGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(p, { _0: "start", _1: _M0MPC14json4Json6string(l.start) });
      _M0MPC15array5Array4pushGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(p, { _0: "end", _1: _M0MPC14json4Json6string(l.end) });
      _M0MPC15array5Array4pushGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(p, { _0: "line", _1: _M0MPC14json4Json6number(l.line + 0, undefined) });
      _M0MPC15array5Array4pushGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(p, { _0: "end_line", _1: _M0MPC14json4Json6number(l.end_line + 0, undefined) });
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
      _M0MPC15array5Array4pushGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(saves, _M0FP311vicTop_2dcw10vsql_2dmbt4emit3obj(p));
      _tmp$5 = _ + 1 | 0;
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
function _M0FP311vicTop_2dcw10vsql_2dmbt4emit17mermaid__node__id(table) {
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
function _M0FP311vicTop_2dcw10vsql_2dmbt4emit9add__node(nodes, table) {
  const id = _M0FP311vicTop_2dcw10vsql_2dmbt4emit17mermaid__node__id(table);
  const _bind = nodes.len;
  const _bind$2 = nodes.buf;
  let _tmp = 0;
  while (true) {
    const _ = _tmp;
    if (_ < _bind) {
      const _foreach_element = _bind$2[_];
      let nid;
      let _l;
      _L: {
        const _nid = _foreach_element._0;
        const __l = _foreach_element._1;
        nid = _nid;
        _l = __l;
        break _L;
      }
      if (nid === id) {
        return nodes;
      }
      _tmp = _ + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  const out = nodes;
  _M0MPC15array5Array4pushGRP311vicTop_2dcw10vsql_2dmbt7analyze7DepStmtE(out, { _0: id, _1: table });
  return out;
}
function _M0FP311vicTop_2dcw10vsql_2dmbt4emit13emit__mermaid(deps) {
  const sb = _M0MPB13StringBuilder21StringBuilder_2einner(8);
  _M0MPB13StringBuilder17write__stringview(sb, new _M0TPC16string10StringView("graph LR\n", 0, 9));
  const nodes = new _M0TPB8MutLocalGRPB5ArrayGUssEEE(new _M0TPB5ArrayGUssEE([], 0));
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
          nodes.val = _M0FP311vicTop_2dcw10vsql_2dmbt4emit9add__node(nodes.val, r.table);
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
          nodes.val = _M0FP311vicTop_2dcw10vsql_2dmbt4emit9add__node(nodes.val, w.table);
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
  const edges = new _M0TPB8MutLocalGRPB5ArrayGUssEEE(new _M0TPB5ArrayGUssEE([], 0));
  const _bind$4 = deps.statements;
  const _bind$5 = _bind$4.len;
  const _bind$6 = _bind$4.buf;
  let _tmp$2 = 0;
  while (true) {
    const _ = _tmp$2;
    if (_ < _bind$5) {
      const s = _bind$6[_];
      const _bind$7 = s.reads;
      const _bind$8 = _bind$7.len;
      const _bind$9 = _bind$7.buf;
      let _tmp$3 = 0;
      while (true) {
        const _$2 = _tmp$3;
        if (_$2 < _bind$8) {
          const r = _bind$9[_$2];
          const _bind$10 = s.writes;
          const _bind$11 = _bind$10.len;
          const _bind$12 = _bind$10.buf;
          let _tmp$4 = 0;
          while (true) {
            const _$3 = _tmp$4;
            if (_$3 < _bind$11) {
              const w = _bind$12[_$3];
              edges.val = _M0FP311vicTop_2dcw10vsql_2dmbt4emit9add__edge(edges.val, _M0FP311vicTop_2dcw10vsql_2dmbt4emit17mermaid__node__id(r.table), _M0FP311vicTop_2dcw10vsql_2dmbt4emit17mermaid__node__id(w.table));
              _tmp$4 = _$3 + 1 | 0;
              continue;
            } else {
              break;
            }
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
  const _bind$7 = nodes.val;
  const _bind$8 = _bind$7.len;
  const _bind$9 = _bind$7.buf;
  let _tmp$3 = 0;
  while (true) {
    const _ = _tmp$3;
    if (_ < _bind$8) {
      const _foreach_element = _bind$9[_];
      let id;
      let label;
      _L: {
        const _id = _foreach_element._0;
        const _label = _foreach_element._1;
        id = _id;
        label = _label;
        break _L;
      }
      const _bind$10 = `  ${id}[\"${label}\"]\n`;
      _M0MPB13StringBuilder17write__stringview(sb, new _M0TPC16string10StringView(_bind$10, 0, _bind$10.length));
      _tmp$3 = _ + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  const _bind$10 = edges.val;
  const _bind$11 = _bind$10.len;
  const _bind$12 = _bind$10.buf;
  let _tmp$4 = 0;
  while (true) {
    const _ = _tmp$4;
    if (_ < _bind$11) {
      const _foreach_element = _bind$12[_];
      let a;
      let b;
      _L: {
        const _a = _foreach_element._0;
        const _b = _foreach_element._1;
        a = _a;
        b = _b;
        break _L;
      }
      const _bind$13 = `  ${a} --> ${b}\n`;
      _M0MPB13StringBuilder17write__stringview(sb, new _M0TPC16string10StringView(_bind$13, 0, _bind$13.length));
      _tmp$4 = _ + 1 | 0;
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
  return _M0FP311vicTop_2dcw10vsql_2dmbt4core6render(doc, resolve);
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
  return d.method_table.method_2(d.self, r);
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
