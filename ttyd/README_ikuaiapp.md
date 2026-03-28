# ttyd - 在浏览器上共享终端

[tsl0922/ttyd](https://github.com/tsl0922/ttyd) 自动化镜像。它提供了一个功能齐全的终端，支持 CJK（中日韩）字符和 IME（输入法），允许您通过任何现代 Web 浏览器直接访问并操作终端。

官方项目地址：https://github.com/tsl0922/ttyd

## 🚀 Docker Compose 使用示例

推荐使用 `docker-compose` 进行部署和管理。创建一个 `docker-compose.yml` 文件并填入以下配置：

```yaml
version: '3.8'

services:
  ttyd:
    image: ikuaiapp/ttyd:latest
    container_name: ttyd
    restart: always
    ports:
      - "7681:7681"
    environment:
      - NO=0000210012301280002 # 您的授权码
      # 可选：通过 TTYD_CMD 指定启动时运行的命令
      # - TTYD_CMD=tmux
```

在文件所在目录下执行以下命令启动服务：
```bash
docker-compose up -d
```

---
*Powered by GitHub Actions*
