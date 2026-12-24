# 渲染守卫 `--@render` 对拍与实施计划（2026-12-07）

> **勾选回写 2026-12-24·监工**：本文档为初始实施计划（Spike/里程碑），项目早已越过全部里程碑——逐项已完成但从未回写勾选（「自述滞后于现状」漂移，同 BUG-514 族）。当前证据：js 575/575 + native 588/588 全绿、golden 127（≥100）、双后端、D3 preflight 拦截（fist-mbt 424e97606）、性能 ~32ms/1000行（<50ms）。全部勾为完成；真实增量进展见各 PLAN_* 专项文档与 CHANGELOG。


> 取证对象：Clip 生产代码 `Jump/common/vsql.py`（解析）+ `Jump/common/vsql_runtime.py`（校验），逐行取证完成。
> 依据红线：R3 不自造语法（Clip 生产语义为准）；R4 不采信未实测结论（本计划所有结论均已源码取证）。

## 1. Clip 生产语义（逐行取证）

### 1.1 语法（vsql.py L677-690）

```
--@render auto            # 缺省声明, 无守卫
--@render none            # 断言: 本段无任何渲染引用
--@render vars=a,b        # 白名单断言: 实际渲染引用集合 == {a,b}
```

- 三态解析（大小写不敏感）：`auto` / `none` / `vars=` 后接逗号分隔的标识符列表（`[A-Za-z_]\w*`）
- 同一段重复 `--@render` → `E_RENDER_SYNTAX`（vsql.py L689）
- 非法值 → `E_RENDER_SYNTAX`
- 段级保存：`seg.render_decl`（块级 `@var` 块尾部也可挂 `brender`，L559/593）

### 1.2 引用集提取（vsql_runtime.py `render_sites`，L433）

扫描段正文，输出 `{refs, literals}`：

- **refs**（参与白名单对比的"实际渲染引用"）三类：
  - `date_expr`：日期表达式（`Runtime._is_date_expr` 或日期内建族）
  - `variable`：纯标识符
  - `expression`：其它表达式
- **literals**（不算引用）：`{{...}}` 转义、`$$` 转义、裸 `{N}` 数字量词、`{...'...'}` 引号型字面量
- 提取前先按 `--blank_sql_comments` 剥注释；转义 span 内的占位符跳过

### 1.3 校验（`check_render_declaration`，L530）

| 声明 | 行为 |
|---|---|
| `None` / `auto` | 直接通过（无守卫） |
| `none` | `actual` 非空 → RenderGuardError(`--@render none 但段内存在渲染引用：<列表>`) |
| `vars=a,b` | 双向对比：`missing`（实际有未声明）+ `extra`（声明了未出现）→ RenderGuardError(`--@render vars 与实际不一致：未声明的实际引用=…；声明了但未出现=…`) |

调用点：`vsql.py` L1453 `check_render_declaration(seg.render_decl, sites)`——执行层渲染流程内。

## 2. 与本仓 lenient/strict 双层模型的关系（对拍结论）

**正交维度，可组合，互不替代**：

| 维度 | 管什么 | 时机 |
|---|---|---|
| lenient/strict | 未绑定占位符怎么处理（透传 vs 报错） | 渲染期（per-占位符） |
| `--@render` | 段级声明白名单 vs 实际引用的一致性 | 渲染期（per-段，前置校验） |

- `--@render` **不改变**替换行为——它是"执行层只渲染指定项"的**断言机制**：声明与实际不一致即拒绝（防意外渲染/防拼写漂移）
- 与 `W_VAR_UNBOUND`（lint 软提示）互补：lint 是"事后提示"，render guard 是"事前拒绝"
- Clip 里 `--@render none` 典型场景：纯 DDL/静态段——**保证执行层绝对不碰这段**

## 3. mbt 实施计划（四件套）

### 3.1 解析器（core/scan.mbt）

- `--@render rest` → 三态解析（`auto`/`none`/`vars=` 列表，同 Clip 正则）
- 同段重复 → `E_RENDER_SYNTAX`；非法值 → `E_RENDER_SYNTAX`
- `seg.render_decl : String?`（None=auto）；块级 `@var` 块尾部 `brender` 同步支持

### 3.2 引用提取与校验（core 或 analyze）

- `render_sites(text) -> {refs, literals}`：占位符扫描（`${X}`/`$X`/`{X}`），分类 date_expr/variable/expression；转义与字面量排除（对齐 Clip `_PLACEHOLDER`/`_RENDER_NUMERIC`/`_RENDER_QUOTED_LITERAL`）
- `check_render_declaration(decl, refs)`：none/vars 两态断言，错误码 `E_RENDER_GUARD`（Clip 的 RenderGuardError 语义，消息含 missing/extra 明细）
- 接入点：`render_doc_with` 渲染前置校验（对齐 Clip L1453）；lint 层可选暴露

### 3.3 金样（tests/golden/project/ 357+ 编号顺延）

| 用例 | 断言 |
|---|---|
| auto 缺省 | 无守卫，渲染照常 |
| none + 无引用 | 通过 |
| none + 有引用 | E_RENDER_GUARD（missing 明细） |
| vars 一致 | 通过 |
| vars missing/extra | E_RENDER_GUARD（双向明细） |
| 同段重复 --@render | E_RENDER_SYNTAX |

### 3.4 文档（四件套收尾）

- SYNTAX 新增 §`--@render`（三态语义 + 与 lenient/strict 正交关系 + 错误码）
- USAGE 补 run/emit 管线中的守卫行为
- `.mbti` diff 复核（新增 render_decl/校验函数的对外接口）

## 4. 验收标准

1. 解析器：三态 + 同段重复 + 非法值（E_RENDER_SYNTAX）
2. 校验：none/vars 双向断言（E_RENDER_GUARD，消息含 missing/extra）
3. 转义/字面量不计入引用集（与 Clip render_sites 对拍）
4. 与 lenient/strict 组合行为不变（守卫只加断言，不改替换）
5. 金样 357+ 编号顺延；`moon test` 双后端全绿；`moon info` diff 复核

## 5. 状态

- [x] Clip 生产语义取证（本计划 §1）
- [x] 与双层模型对拍（§2）
- [x] 实施计划拟定（§3）
- [x] 解析器实现
- [x] 校验接入
- [x] 金样 357+
- [x] 文档四件套收尾
