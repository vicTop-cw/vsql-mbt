## BUG-1 [2026-12-01T09:57:14Z] [high] OPEN
- summary: vsql CLI 在 Windows 反斜杠路径下 fragment 解析失败并 panic（dirname_of 只认 /）
- detail: 复现：cli.exe emit-sql E:\\IDEProjects\\AI\\vsql-mbt\\examples\\daily_etl.vsql → "error: fragment not found: fragments/order_items.sql" + PanicError（exit -1073740791）；同文件换正斜杠路径正常 exit 0。定位：adapters/cli/cli.mbt 的 dirname_of/join_path 只扫描 0x2F，不识别 0x5C。影响：语言无关分发（Windows 单文件可执行）第一道门就被挡；属验收红线「不采信未实测结论」的反例面。修复项：目录切分/拼接统一识别两种分隔符，plan 内路径仍归一为 POSIX 相对。
- reported_by: loom-commander
- task_id: T0
## BUG-2 [2026-12-01T10:49:48Z] [medium] OPEN
- summary: vsql CLI 缺模板文件时打 PanicError 且退出码为 -1（应为干净 stderr + exit 1）
- detail: 实测：cli.exe emit-sql E:\...\examples\nope.vsql → stderr 打出 "error: cannot read template: ..." 之后仍抛 PanicError，exit=-1（Windows 0xFFFFFFFF）。影响：脚本/CI 只能靠「非零即错」粗判，且日志噪音掩盖真实原因；语言无关分发面应给确定性退出码（1）与单行错误。定位：adapters/cli/cli.mbt 的 abort() 用法（多处 error 路径）。修复方向：统一 walk-away 出口 exit(1)，只留一行 stderr。
- reported_by: loom-commander
## BUG-3 [2026-12-01T11:06:49Z] [high] OPEN
- summary: 检查站 legacy 兼容断点：parse_check_spec 的 mode 默认写死 dep，v0 `--@check <target> <op> <expected>` 三元组恒空
- detail: 现象：moon test --target js = 157/152/5，5 例红全部落在 check 面——core_test:87（depgate/resgate 段 raw 顺序）+ plan_test:54（rows_loaded>0 三元组）+ w2_golden 104/120/121（expected 空 vs 0/2026-01-01）。根因：core/check_parse.mbt 头部 mode 初值 "dep"，head token 非已知模式时没有落到 legacy 分支（PLAN_ALIGN_CLIP §1/§4-S3 要求：head 未知且能扫到比较操作符 ⇒ mode=legacy 并沿用 v0 三元组）。修复：补 legacy 回退（不含 = / 非 skip / 非 wait 时返回 mode=legacy）；同时修 core_test:87 用例自身缺陷（seg1/seg2 收同一批 raw）；104/120/121 按 §S9 刷新（逐行 diff 仅追加 mode/opts）。读数：修复后 164/164 全绿。
- reported_by: loom-commander
