# ============================================================================
# OpenClaw Docker Image (with extra packages + browser)
# ============================================================================
# Base image : ghcr.io/openclaw/openclaw:latest
# Reference  : https://github.com/openclaw/openclaw/blob/main/Dockerfile
# DockerHub  : https://hub.docker.com/r/ikuaiapp/openclaw
#
# ---------- Quick Start ----------
#
# 拉取镜像:
#   docker pull ikuaiapp/openclaw:latest
#
# 运行容器:
#   docker run -d --name openclaw \
#     -p 18789:18789 \
#     ikuaiapp/openclaw:latest
#
# ---------- 本地构建 ----------
#
# 默认构建 (包含 python3 curl net-tools + Chromium 浏览器):
#   docker build -t ikuaiapp/openclaw:latest -f openclaw/Dockerfile .
#
# 自定义 APT 包:
#   docker build --build-arg OPENCLAW_DOCKER_APT_PACKAGES="python3 wget vim" \
#     -t ikuaiapp/openclaw:latest -f openclaw/Dockerfile .
#
# 不安装浏览器 (减小镜像体积):
#   docker build --build-arg OPENCLAW_INSTALL_BROWSER="" \
#     -t ikuaiapp/openclaw:latest -f openclaw/Dockerfile .
#
# ---------- 功能说明 ----------
#
# OPENCLAW_DOCKER_APT_PACKAGES : 额外安装的 APT 包 (默认: python3 curl net-tools)
# OPENCLAW_INSTALL_BROWSER     : 设为 "1" 安装 Chromium 浏览器 (Playwright), 用于
#                                 computer-use / browser 工具. 留空则跳过安装.
#                                 注意: 安装浏览器会使镜像增大约 ~1GB
# ============================================================================

ARG OPENCLAW_DOCKER_APT_PACKAGES="python3 curl net-tools"
ARG OPENCLAW_INSTALL_BROWSER="1"

FROM ghcr.io/openclaw/openclaw:latest

ARG OPENCLAW_DOCKER_APT_PACKAGES
ARG OPENCLAW_INSTALL_BROWSER

USER root

# Install extra APT packages
RUN --mount=type=cache,id=openclaw-bookworm-apt-cache,target=/var/cache/apt,sharing=locked \
    --mount=type=cache,id=openclaw-bookworm-apt-lists,target=/var/lib/apt,sharing=locked \
    if [ -n "$OPENCLAW_DOCKER_APT_PACKAGES" ]; then \
      apt-get update && \
      DEBIAN_FRONTEND=noninteractive apt-get install -y --no-install-recommends $OPENCLAW_DOCKER_APT_PACKAGES; \
    fi

# Install Chromium browser via Playwright (for computer-use / browser tool)
RUN --mount=type=cache,id=openclaw-bookworm-apt-cache,target=/var/cache/apt,sharing=locked \
    --mount=type=cache,id=openclaw-bookworm-apt-lists,target=/var/lib/apt,sharing=locked \
    if [ -n "$OPENCLAW_INSTALL_BROWSER" ]; then \
      apt-get update && \
      DEBIAN_FRONTEND=noninteractive apt-get install -y --no-install-recommends xvfb && \
      mkdir -p /home/node/.cache/ms-playwright && \
      PLAYWRIGHT_BROWSERS_PATH=/home/node/.cache/ms-playwright \
      node /app/node_modules/playwright-core/cli.js install --with-deps chromium && \
      chown -R node:node /home/node/.cache/ms-playwright; \
    fi

USER node
