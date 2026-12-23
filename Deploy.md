# 用 Toolkit 部署 Ayakaleaf

在安装了 Git、Bash、Docker Engine 与 Compose v2 的 Linux 主机执行。准备能解析到本站的域名、证书和反向代理。已有项目先备份 `config`、MongoDB、Overleaf 文件及 Git 数据，保留原版本。以下从全新目录开始。

## 1. 准备镜像与配置

独立站点按 [server-pro 构建说明](https://github.com/adm-cube-infra/Ayakaleaf/blob/server-pro/Deploy.md) 生成 `local/leaf-standalone:6.3.4`。接入 IAM 的站点按 [cube-server-pro](https://github.com/adm-cube-infra/Ayakaleaf/blob/cube-server-pro/Deploy.md) 构建 `local/leaf-cube:6.3.4`、安装实例接收端、生成 variables.env 和状态接口，跳过该文档的 Compose 启动部分。两者使用同版本的 `local/leaf-bridge:6.3.4`。

```bash
git clone https://github.com/adm-cube-infra/Ayakaleaf-toolkit.git
cd Ayakaleaf-toolkit
bin/init
cat config/version
editor config/overleaf.rc
```

编辑已有键，每个键只保留一份。示例选用独立版。集成版改为 `OVERLEAF_IMAGE_NAME=local/leaf-cube`。`config/version` 写 `6.3.4`，镜像名里不再加版本。

```ini
SERVER_PRO=true
OVERLEAF_IMAGE_NAME=local/leaf-standalone
OVERLEAF_LISTEN_IP=127.0.0.1
OVERLEAF_PORT=8081
SIBLING_CONTAINERS_ENABLED=false
GIT_BRIDGE_ENABLED=true
GIT_BRIDGE_IMAGE=local/leaf-bridge
MONGO_ENABLED=true
REDIS_ENABLED=true
NGINX_ENABLED=false
```

在 `config/variables.env` 保留 bin/init 已生成的密钥，设置 `OVERLEAF_SITE_URL=https://你的域名`、`OVERLEAF_BEHIND_PROXY=true`、`OVERLEAF_SECURE_COOKIE=true`、`OVERLEAF_CONFIG_SERVER_PRO=true` 和 `GIT_BRIDGE_USER_PASSWORD_ENABLED=false`。在独立站点按需设置 `OVERLEAF_REQUIRE_REGISTRATION_NAME=true`。

集成版将前述生成的 `/root/lab/ov/variables.env` 中的变量合并到配置，避免重复键。初装可用生成值，更新不可更换会话和邀请密钥。确保容器能解析内网认证域名。在 `config/docker-compose.override.yml` 加入以下内容，将示例地址换成实际值。

```yaml
services:
  sharelatex:
    pull_policy: never
    extra_hosts: ["id-demo.internal.example.org:192.0.2.10"]
    volumes:
      - /etc/ssl/certs/ca-certificates.crt:/cube.crt:ro
    environment:
      NODE_EXTRA_CA_CERTS: /cube.crt
  git-bridge:
    pull_policy: never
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

集成版沿用前面创建的站点代理。在 Toolkit 目录用 `docker inspect sharelatex --format '{{json .NetworkSettings.Networks}}'` 找出容器网络，按集成指南末尾的 subnet 和两条 sed 命令启用状态接口，将 ov_default 换成实际网络名。确认 `/etc/nginx/ov-status.inc` 只被内网 IP 站点引用。测试 OIDC、项目保存、WebSocket 与 Git 访问。独立站点通过 `/launchpad` 初始化管理员。

停站执行 `bin/stop`，原配置恢复运行执行 `bin/start`，修改配置后执行 `bin/up -d`。用 `bin/logs` 检查失败容器。需要隔离编译时按 [TeX Live 指南](https://github.com/adm-cube-infra/Ayakaleaf-texlive-full/blob/main/Deploy.md) 配置。
