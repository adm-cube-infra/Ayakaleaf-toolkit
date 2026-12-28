# Ayakaleaf Toolkit · Cube 版本

本仓库用于单独维护 Ayakaleaf 站点。首次安装默认选用组织的 `cube-ayakaleaf` 和 `cube-git-bridge` 双架构镜像，按 [镜像清单](lib/images.lock) 中的摘要拉取。新安装的容器按项目名区分，默认是 `cube-ayakaleaf-web`、`cube-ayakaleaf-git-bridge`、`cube-ayakaleaf-mongo`、`cube-ayakaleaf-redis` 和可选的 `cube-ayakaleaf-nginx`。

[部署与升级](Deploy.md) · [应用源码](https://github.com/adm-cube-infra/Ayakaleaf/tree/cube-server-pro) · [统一部署 Toolkit](https://github.com/adm-cube-infra/Toolkit)

门户签发的 `config.yaml` 交给外层 [Cube Toolkit](https://github.com/adm-cube-infra/Toolkit/blob/main/Web.md)。外层按发行清单安装本站所需的内层工具，站点目录是 `data/ayakaleaf-toolkit/`。在外层执行 `bin/up`、启停、备份和恢复。请勿在内层重复初始化或单独升级。

以下步骤用于独立安装。独立站点可自行指定 `server-pro` 的本地镜像。当前默认打开沙箱编译选项，首次启动前需选定上游 TeX Live 镜像。

1. 首次部署运行 `bin/init` 生成配置，检查 `config/overleaf.rc`、`config/version` 和 `config/variables.env`。
2. 在 `config/variables.env` 设置应用参数。启用沙箱编译时，按 [TeX Live 镜像说明](https://github.com/adm-cube-infra/Ayakaleaf-texlive-full) 配置可选版本和默认版本。
3. 首次启动或修改配置后运行 `bin/up -d`。日常启停使用 `bin/start` 和 `bin/stop`，检查环境使用 `bin/doctor`。

下方保留上游 Toolkit 的使用说明。使用 Cube 维护的版本时，请从 [adm-cube-infra/Ayakaleaf-toolkit](https://github.com/adm-cube-infra/Ayakaleaf-toolkit) 克隆。

---

# Overleaf Toolkit

This repository contains the Overleaf Toolkit, the standard tools for running a local
instance of [Overleaf](https://overleaf.com). This toolkit will help you to set up and administer both Overleaf Community Edition (free to use, and community supported), and Overleaf Server Pro (commercial, with professional support).

The [Developer wiki](https://github.com/overleaf/overleaf/wiki) contains further documentation on releases, features and other configuration elements.


## Getting Started

Clone this repository locally:

``` sh
git clone https://github.com/overleaf/toolkit.git ./overleaf-toolkit
```

Then follow the [Quick Start Guide](./doc/quick-start-guide.md).


## Documentation

See [Documentation Index](./doc/README.md)


## Contributing

See the [CONTRIBUTING](https://github.com/overleaf/overleaf/blob/main/CONTRIBUTING.md) file.


## Getting Help

Users of the free Community Edition should [open an issue on github](https://github.com/overleaf/toolkit/issues). 

Users of Server Pro should contact `support@overleaf.com` for assistance.

In both cases, it is a good idea to include the output of the `bin/doctor` script in your message.

