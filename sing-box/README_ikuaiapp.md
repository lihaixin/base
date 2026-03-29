# sing-box for iKuai

该镜像基于 `sing-box` 官方二进制构建，集成了多种代理协议（TUIC, Hysteria2, Shadowsocks, VLESS, NaiveProxy 等），专门为 iKuai 路由器的 Docker 环境优化。

## 🚀 快速开始

推荐使用 `docker-compose` 进行部署。

### 1. 创建 docker-compose.yml

```yaml
version: '3.8'

services:
  sing-box:
    image: ikuaiapp/sing-box:latest
    container_name: sing-box
    restart: always
    privileged: true
    network_mode: "host"
    environment:
      - TYPE=server_game     # 运行模式：server_game, server_tuic5, client_rule 等
      - PORT=1080            # 监听端口
      - USER=admin           # 用户名
      - PASSWD=password      # 密码/UUID
      - LOG_LEVEL=warn       # 日志等级
```

### 2. 启动服务

```bash
docker-compose up -d
```

## ⚙️ 环境变量说明

| 变量名 | 默认值 | 说明 |
| :--- | :--- | :--- |
| `TYPE` | `server_game` | 运行模式，对应 `/root/module` 下的模板文件 |
| `PORT` | `1080` | 服务监听端口 |
| `USER` | `user` | 认证用户名 |
| `PASSWD` | `pass` | 认证密码或 UUID |
| `LOG_LEVEL` | `warn` | 日志级别：debug, info, warn, error |
| `MODE_RULE` | `rule` | 路由规则：rule, proxy, direct |

## 📂 配置说明

- 配置文件目录：`/etc/sing-box`
- 模板目录：`/root/module`

---
*Powered by GitHub Actions*
