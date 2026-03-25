# OpenClaw Docker Image

基于官方 [OpenClaw](https://github.com/openclaw/openclaw) 镜像，额外安装常用工具和 Chromium 浏览器。

**DockerHub**: [ikuaiapp/openclaw](https://hub.docker.com/r/ikuaiapp/openclaw)

**参考**: https://github.com/openclaw/openclaw/blob/main/Dockerfile

## 功能特性

| 构建参数 | 默认值 | 说明 |
|---------|--------|------|
| `OPENCLAW_DOCKER_APT_PACKAGES` | `python3 curl net-tools` | 额外安装的 APT 包 |
| `OPENCLAW_INSTALL_BROWSER` | `1` | 安装 Chromium 浏览器 (Playwright)，用于 computer-use / browser 工具 |

## 快速使用

```bash
# 拉取镜像
docker pull ikuaiapp/openclaw:latest

# 运行容器
docker run -d --name openclaw \
  -p 18789:18789 \
  ikuaiapp/openclaw:latest
```

## 本地构建

```bash
# 默认构建 (包含所有功能)
docker build -t ikuaiapp/openclaw:latest -f openclaw/Dockerfile .

# 自定义 APT 包
docker build --build-arg OPENCLAW_DOCKER_APT_PACKAGES="python3 wget vim" \
  -t ikuaiapp/openclaw:latest -f openclaw/Dockerfile .

# 不安装浏览器 (减小镜像体积约 ~1GB)
docker build --build-arg OPENCLAW_INSTALL_BROWSER="" \
  -t ikuaiapp/openclaw:latest -f openclaw/Dockerfile .
```

## 自动构建

推送到 `main` 分支时，GitHub Actions 会自动构建并推送到 DockerHub：
- 触发文件: `openclaw/Dockerfile`, `openclaw/README.md`
- 工作流: `.github/workflows/Auto-docker-Build-openclaw.yml`
- 支持平台: `linux/amd64`, `linux/arm64`
