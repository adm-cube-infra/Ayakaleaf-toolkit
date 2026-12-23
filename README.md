# Ayakaleaf Toolkit · Cube 版本

本仓库维护 Cube 使用的 Overleaf Toolkit。部署前先在 [Ayakaleaf](https://github.com/adm-cube-infra/Ayakaleaf) 选择应用版本。独立站点使用 `server-pro` 构建的镜像，接入 Cube ID 的站点使用 `cube-server-pro` 构建的镜像。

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

