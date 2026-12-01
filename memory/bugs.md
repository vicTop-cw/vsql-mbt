## BUG-1 [2026-12-01T09:57:14Z] [high] OPEN
- summary: vsql CLI 在 Windows 反斜杠路径下 fragment 解析失败并 panic（dirname_of 只认 /）
- detail: 复现：cli.exe emit-sql E:\\IDEProjects\\AI\\vsql-mbt\\examples\\daily_etl.vsql → "error: fragment not found: fragments/order_items.sql" + PanicError（exit -1073740791）；同文件换正斜杠路径正常 exit 0。定位：adapters/cli/cli.mbt 的 dirname_of/join_path 只扫描 0x2F，不识别 0x5C。影响：语言无关分发（Windows 单文件可执行）第一道门就被挡；属验收红线「不采信未实测结论」的反例面。修复项：目录切分/拼接统一识别两种分隔符，plan 内路径仍归一为 POSIX 相对。
- reported_by: loom-commander
- task_id: T0
## BUG-2 [2026-12-01T10:49:48Z] [medium] OPEN
- summary: vsql CLI 缺模板文件时打 PanicError 且退出码为 -1（应为干净 stderr + exit 1）
- detail: 实测：cli.exe emit-sql E:\...\examples\nope.vsql → stderr 打出 "error: cannot read template: ..." 之后仍抛 PanicError，exit=-1（Windows 0xFFFFFFFF）。影响：脚本/CI 只能靠「非零即错」粗判，且日志噪音掩盖真实原因；语言无关分发面应给确定性退出码（1）与单行错误。定位：adapters/cli/cli.mbt 的 abort() 用法（多处 error 路径）。修复方向：统一 walk-away 出口 exit(1)，只留一行 stderr。
- reported_by: loom-commander
