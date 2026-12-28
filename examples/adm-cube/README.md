# A&DM Cube 的 Overleaf 6.3.4 配置样本

这是独立站点的配置参考。保留站点域名、邮箱、OAuth 客户端 ID、模型、模板和镜像列表。SMTP 密码、邀请令牌密钥、GitHub 与 Zotero 的加密口令和客户端密钥、AI API Key 已留空。新装先运行 `bin/init`，合并所需配置，保留生成的邀请密钥。已有站点继续使用原密钥，避免已保存的令牌失效。

样本沿用原站点的注册范围、匿名编辑、代理网段、SMTP 和编译选项。请按本机环境复核，尤其是邮件 TLS 校验、调试日志和 `-shell-escape`。Cube Toolkit 接入的站点只按需合并内层 `config/variables.env`，由外层管理认证和注册。不要直接覆盖托管的 `overleaf.rc`。

## 用宿主机 Nginx 提供 Logo

在本样本目录执行以下命令。多站点共用主机时，给每个站点选择不同的图片路径，并同步修改对应的 `alias`。

```sh
sudo install -D -m 0644 logo.png /var/www/html/logo.png
sudo install -D -m 0644 logo.nginx.inc /etc/nginx/snippets/overleaf-logo.inc
```

在独立站点的 HTTPS `server` 块中加入以下指令。只开放图片，配置目录保留在 Web 根目录之外。

```nginx
include /etc/nginx/snippets/overleaf-logo.inc;
```

核对 `OVERLEAF_HEADER_IMAGE_URL` 指向本站的 `/logo`。检查后重新加载并比对内容。

```sh
sudo nginx -t && sudo systemctl reload nginx
curl -fsS https://overleaf.adm-cube.online/logo | cmp - logo.png
```

Cube Toolkit 生成的 Nginx 站点由外层校验，请勿直接修改生成文件。上述片段适用于自行维护的反向代理。
