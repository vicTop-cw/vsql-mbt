# 黑盒分发落地计划（p3 生产部署向，2026-12-14）

> **状态（2026-12-14 审批后校准）：P1/P2 实验计划，不属于本期赛事验收承诺。**
> 赛事基础验收只要求可运行示例、可复现 README、测试、CI 和 mooncakes 发布。
> 本文中的 p3 普通账号、Linux 静态包、Node 快速路径和“同事账号即用”均尚无
> 完整验收证据；不得写入“预期验收产物”的保证项，也不得描述为已交付。
> 当前只完成 JS zip 与 doctor 的初步实现，emit-sql 方言路由已于 R147 修复；
> musl 链接仍有对象混链/重复定义问题，p3 记录中的 Node 未安装、Java 8 与
> JVM runtime 的 Java 11 目标也需要另行实测和适配。

> 目标：本项目提供"下载 zip → 解压 → 同事账号即用"的黑盒分发形态；
> Linux 压缩包直接部署 p3 生产环境（D:/work/clip 的 Spark 生产）。

## 现状盘点（本机实测）

| 能力 | 现状 |
|---|---|
| Windows js 产物 | ✅ `moon build --target js` 产出 `cli.js`（node 直跑，零第三方依赖） |
| Windows native 产物 | ✅ `moon build --target native` 产出 `cli.exe`（本机已实测） |
| doctor 自检 | ❌ AGENTS.md §8 承诺"产物带 doctor 自检"，CLI 尚未实现该子命令 |
| 打包脚本（zip+版本+README） | ❌ 无 scripts/pack，无命名规范 |
| Linux 产物 | ❌ musl spike 受阻于工具链 403（`docs/musl_spike_20261214.md` 已落续作步骤） |

## p3 部署形态（对照 D:/work/clip）

p3 = Spark 生产环境（同事账号，任务经 PG broker `vic_p3_tasks` 消费，vools 生态）。
同事账号的使用面只有两件事：

1. 把 `.vsql` 工作流编译成方言 SQL / plan.json（编译期，无 DB 连接，符合 R1/R2）；
2. 结果直接被 p3 现有任务通道消费（不需要装 moon 工具链）。

因此黑盒包最小形态：

```
vsql-cli-{ver}-{platform}.zip
├── vsql(.exe|无后缀)        # native 静态二进制（首选）
├── cli.js                   # JS 备选（p3 有 node 即可用）
├── doctor.sh / doctor.ps1   # 自检（或内建 doctor 子命令）
├── README-DEPLOY.md         # 解压即用说明：PATH、样例 .vsql、常见错
└── examples/                # 3 条金样工作流（emit-sql/plan 直跑验证）
```

## 缺口清单（按落地顺序）

1. **doctor 子命令**（CLI 加 `doctor`：检查二进制版本/方言表/样例编译自跑，exit 0/1）
2. **打包脚本** `scripts/pack.py`：构建 js+native → 组 zip（上述布局）→ 输出双平台压缩包
3. **Linux 静态二进制**：musl spike 续作（唯一硬缺口；WSL `~/fist-spike` 已就绪，
   换 moon 0.1.20261126 后 `moon build --target native` + `musl-gcc -static` 重链）
4. **p3 侧对接验证**：zip 传 p3 → 同事账号解压 → `./vsql doctor` → `./vsql emit-sql` 金样自跑

## 备选快速路径（不等 musl）

p3 若有 node：`cli.js` 直接可用（本仓 js 后端零第三方依赖）。
打包脚本先产 js-only zip（`vsql-cli-{ver}-js.zip`），native 包后续补——
申报与演示不受 musl 阻塞影响。
