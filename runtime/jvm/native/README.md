# native/ — musl 静态二进制落位目录

`vsql-static`(musl 静态 ELF)由以下两种方式产出后放入本目录:

1. 本地构建:`bash scripts/build-musl-static.sh native/vsql-static`
2. CI 构建下载:`musl-static` workflow 的 artifact(`.github/workflows/musl-static.yml`)

`mvn package` 会把本目录内容打包进 jar 的 `vsql/` 前缀下,
`VsqlRuntime` 运行时解包到临时目录后以子进程方式调用。

二进制不入库(>10MB);本 README 仅占位保证目录结构存在。
