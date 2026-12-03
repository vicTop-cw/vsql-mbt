# 待落地计划:双上下文渲染模型与四项裁定(2026-12-03)

> 状态:**待落地**(本文为执行依据;落地后逐项勾销)。
> 语法真源:`SYNTAX/vsql_syntax.md`(现行规范,本文的实现项均以其为准)。
> 红线:R1 不做执行器 / R2 不连库 / R3 不自造语法 / R4 不采信未实测。四件套纪律每项同批交付。

---

## 用户裁定(2026-12-03)

1. **`@save` 堆叠**:存多个文件时可堆叠,一条 save 只写一个文件。
2. **双上下文渲染模型**:渲染只消费 `--@var` 区域建立的 `flow_ctx`;执行器侧注入 `base_ctx`;`${X}` ∈ flow_ctx → 本次渲染替换,否则原样透传。引用绑定 `run_date <- run_date`:右值查 base_ctx,左值写入 flow_ctx。
3. **musl spike 放行**:批准在 WSL 内安装 `musl-tools` 并执行 W8-0 静态链接 spike。
4. **plan.db 先 b 后 a**:现阶段只产 `plan.sql`(消费方自行执行得 plan.db),CLI 不加内嵌 sqlite 执行;后续有需要再评估 a。

---

## T15.1 裁定 1 回退:106 恢复堆叠

- `tests/golden/106_plan_saves.vsql`:恢复第二条 `--@save 'out/b.sql'`(保持引号形态)。
- `tests/golden/106_plan_saves.plan.json`:恢复双 saves(A3 引号剥离存储不变,路径值干净)。
- `SYNTAX/vsql_syntax.md` §4.7 已载明「堆叠合法、单条一文件」,无需改。
- core_test A3 断言「106 收敛」相关如涉及,同步订正。
- 验收:moon fmt/check --deny-warn 零告警 + moon test 全绿。

## T15.2 裁定 2 双上下文渲染模型(核心)

- `core/render.mbt` `substitute_vars`:
  - 可替换集合改为 `flow_ctx`(var 块定义 + 引用绑定 + 循环变量注入);
  - `${X}` ∉ flow_ctx → 原样透传(`E_VAR_UNDEFINED` 在渲染路径退役);
  - 转义规则不变:`$${X}`→`${X}`、`$$`→`$`、`{{X}}`→`{X}`(纯标识符折叠)、`{{a${X}}}` → 双括号保留 + 内部替换(护栏格 core_test 已锁)。
- 引用绑定解析:`X <- Y` 且 Y 非字面量/表达式可解时,查 flow_ctx → base_ctx;命中即绑定。
- 循环变量:range/paren 展开注入 flow_ctx(paren 动态循环体 `${v}` 透传缺口随之关闭)。
- `analyze/lint.mbt`:新增 `W_VAR_UNBOUND`(未绑定透传的 `${X}`,防静默拼写错);`E_VAR_UNDEFINED` 渲染路径退役。
- 金样:100–121 中涉及未定义报错语义的用例按订正流程重钉(严禁为凑绿改期望,逐条人工复核)。
- 四件套:parser + plan schema(vars[] 语义不变,仅渲染行为变)+ 金样 + 文档(`SYNTAX/vsql_syntax.md` §3 已先行)。
- 验收:moon fmt/info/check/test 全绿;护栏格与新语义金样绿;327_escape 等既有转义金样零改动。

## T15.3 裁定 3 WSL musl spike(W8-0)

- WSL(Ubuntu-22.04)内 `apt install musl-tools`(用户已批准)。
- native `-static` + sqlite3 amalgamation 静态链接实证;产出 spike 报告:无 libsqlite3 的干净容器可跑 `@run`。
- 产物落 `docs/` 或 `reports/`,不动本机 Windows 环境。

## T15.4 裁定 4 plan.db 先 b

- 现阶段只产 `plan.sql`(`emit/plan_db.mbt::plan_to_sql` 已就绪),消费方自行执行得 plan.db。
- `USAGE.md`/README 增补「plan.db = 执行 plan.sql 得到的 sqlite 视图」说明;CLI 不加内嵌 sqlite 执行(R1 零接触)。
- 后续如需 CLI 内嵌执行(方案 a),另起计划再评。

---

## 执行纪律

- 每项一主题提交;fist-mbt 全程 omega 链 + heartbeat;末步 `moon info && moon fmt`,检查 `.mbti` diff。
- 金样重钉逐条人工复核,严禁为凑绿改期望。
- 顺序:T15.1 → T15.2 → T15.3 → T15.4(T15.3 与 1/2 无依赖可并行,但 spike 产物报告单独成笔)。
