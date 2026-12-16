# scenario3-abstract-layer — 抽象架构（两阶段渲染）

上层 lenient 透传未绑定占位符，下层执行层 strict 逐级补充具体值——抽象架构分层渲染验证。

## 自治契约（copy 即用）

本目录自包含，无需父仓。唯一外部依赖：vsql CLI（编译前端，与 moon 工具链无关）。
获取途径二选一：

1. 解压 `vsql-cli-{ver}-js.zip`（mooncakes / GitHub Releases 分发）到本目录或子目录 `vsql-cli/`；
2. 设置环境变量 `VSQL_CLI_JS` 指向 cli.js。

## 冒烟

    node cli.js emit-sql abstract.vsql --dialect spark
    node cli.js emit-plan abstract.vsql

## 文件

- abstract.vsql — 抽象架构分层渲染工作流
- plan.json — 编译期计划快照
