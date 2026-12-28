# 用 Toolkit 部署 Ayakaleaf

在安装了 Git、Bash、Docker Engine 与 Compose v2 的 Linux 主机执行。准备能解析到本站的域名、证书和反向代理。已有项目先备份 `config`、MongoDB、Overleaf 文件及 Git 数据，保留原版本。以下从全新目录开始。

## 1. 准备镜像与配置

新站点默认使用 [lib/images.lock](lib/images.lock) 中的 `ghcr.io/adm-cube-infra/cube-ayakaleaf` 和 `ghcr.io/adm-cube-infra/cube-git-bridge`，两个镜像按同一源码提交配套发布，支持 AMD64 与 ARM64。配置版本 `6.3.4` 描述 Overleaf 的兼容版本，镜像发布标签以 `lib/images.lock` 为准，请勿把该标签写入 config/version。

门户签发的 `config.yaml` 交给外层 [Cube Toolkit](https://github.com/adm-cube-infra/Toolkit/blob/main/Web.md)。外层按发行清单安装本站所需的内层工具，站点目录是 `data/ayakaleaf-toolkit/`。在外层执行 `bin/up`、启停、备份和恢复。请勿在内层重复初始化或单独升级。

本页介绍单独维护的站点。手工接入 IAM 时按 [Cube 版说明](https://github.com/adm-cube-infra/Ayakaleaf/blob/cube-server-pro/Deploy.md) 安装实例接收端、生成 variables.env 和配置状态接口，跳过应用镜像构建和 Compose 启动部分。

```bash
git clone https://github.com/adm-cube-infra/Ayakaleaf-toolkit.git
cd Ayakaleaf-toolkit
bin/init
cat config/version
editor config/overleaf.rc
```

[A&DM Cube 站点样本](examples/adm-cube/) 包含已清空凭据的配置、Logo 原图和宿主机 Nginx 映射示例。

可对照 [variables.env 样本](lib/config-seed/variables.env) 配置中文界面、模板、SMTP、TeX Live、Pandoc、GitHub、Zotero 和 AI 配额。[overleaf.rc 样本](lib/config-seed/overleaf.rc) 保留离线拉取开关。已有站点请按需合并，保留原有邀请密钥、令牌加密口令和站点专用设置。

编辑已有键，每个键只保留一份。默认不设置 OVERLEAF_IMAGE_NAME 与 GIT_BRIDGE_IMAGE。同一台机器上的其他实例须使用不同的 PROJECT_NAME、端口和数据目录。容器名为项目名加组件后缀，内部服务仍叫 sharelatex、git-bridge、mongo、redis 和 nginx。

```ini
SERVER_PRO=true
PROJECT_NAME=cube-ayakaleaf
OVERLEAF_LISTEN_IP=127.0.0.1
OVERLEAF_PORT=8081
SIBLING_CONTAINERS_ENABLED=true
GIT_BRIDGE_ENABLED=true
MONGO_ENABLED=true
REDIS_ENABLED=true
NGINX_ENABLED=false
```

启用沙箱时在 config/variables.env 指定 TEX_LIVE_DOCKER_IMAGE 和 ALL_TEX_LIVE_DOCKER_IMAGES，可参考文件里的上游镜像示例。仅在所有使用者均可信且接受编译进程可访问应用环境时，才设 SIBLING_CONTAINERS_ENABLED=false。

需要自行构建独立版时，按 [server-pro 说明](https://github.com/adm-cube-infra/Ayakaleaf/blob/server-pro/Deploy.md) 构建配套镜像，再配置 `OVERLEAF_IMAGE_NAME=local/leaf-standalone` 和 `GIT_BRIDGE_IMAGE=local/leaf-bridge`。两个名称均不写标签，工具会追加 config/version。

在 `config/variables.env` 保留 bin/init 已生成的密钥，设置 `OVERLEAF_SITE_URL=https://你的域名`、`OVERLEAF_BEHIND_PROXY=true`、`OVERLEAF_SECURE_COOKIE=true`、`OVERLEAF_CONFIG_SERVER_PRO=true` 和 `GIT_BRIDGE_USER_PASSWORD_ENABLED=false`。在独立站点按需设置 `OVERLEAF_REQUIRE_REGISTRATION_NAME=true`。

集成版将前述生成的 `/root/lab/ov/variables.env` 中的变量合并到配置，避免重复键。初装可用生成值，更新不可更换会话和邀请密钥。确保容器能解析内网认证域名。在 `config/docker-compose.override.yml` 加入以下内容，将示例地址换成实际值。

```yaml
services:
  sharelatex:
    extra_hosts: ["id-demo.internal.example.org:192.0.2.10"]
    volumes:
      - /etc/ssl/certs/ca-certificates.crt:/cube.crt:ro
    environment:
      NODE_EXTRA_CA_CERTS: /cube.crt
```

## 2. 启动、代理和验证

```bash
chmod 600 config/variables.env
bin/doctor
bin/docker-compose config --quiet
bin/up -d
bin/docker-compose ps
curl -I http://127.0.0.1:8081/login
```

独立站点在外层 HTTPS server 配置反向代理。主机名和证书路径按实际填写，执行 `nginx -t && systemctl reload nginx`。

```nginx
server {
  listen 443 ssl;
  server_name leaf.internal.example.org;
  ssl_certificate /etc/nginx/leaf.crt;
  ssl_certificate_key /etc/nginx/leaf.key;
  client_max_body_size 256m;
  location / {
    proxy_pass http://127.0.0.1:8081;
    proxy_http_version 1.1;
    proxy_set_header Host $host;
    proxy_set_header X-Forwarded-Proto https;
    proxy_set_header X-Forwarded-For $remote_addr;
    proxy_set_header Upgrade $http_upgrade;
    proxy_set_header Connection "upgrade";
    proxy_read_timeout 3600s;
  }
}
```

集成版沿用前面创建的站点代理。在 Toolkit 目录用 `docker inspect "$(bin/docker-compose ps -q sharelatex)" --format '{{json .NetworkSettings.Networks}}'` 找出容器网络，按集成指南末尾的 subnet 和两条 sed 命令启用状态接口，将 ov_default 换成实际网络名。确认 `/etc/nginx/ov-status.inc` 只被内网 IP 站点引用。测试 OIDC、项目保存、WebSocket 与 Git 访问。独立站点通过 `/launchpad` 初始化管理员。

停站执行 `bin/stop`，原配置恢复运行执行 `bin/start`，修改配置后执行 `bin/up -d`。用 `bin/logs` 检查失败容器。需要隔离编译时按 [TeX Live 指南](https://github.com/adm-cube-infra/Ayakaleaf-texlive-full/blob/main/Deploy.md) 配置。

## 3. 已有站点升级

先在旧版本目录保存配置、数据和镜像引用，用旧版 `bin/docker-compose down` 移除原容器及网络，保留数据。保留原 PROJECT_NAME 和目录。拉取新代码后检查配置，旧版已指定的自定义镜像仍优先。若要采用组织镜像，删除两个镜像覆盖项、确认 SERVER_PRO=true 和 Git Bridge 开关，检查版本与清单。备份脚本和监控任务用 `bin/docker-compose ps -q sharelatex` 等按服务查找容器。镜像清单可能在兼容版本不变时更新，先核对摘要，再执行 `bin/up -d`。

```bash
bin/docker-compose config --images
bin/docker-compose config --quiet
bin/up -d
bin/docker-compose ps
```
