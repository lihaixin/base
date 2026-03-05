# 使用官方Node.js镜像作为基础镜像 (Slim版本以减小体积)
FROM node:20-slim

# 安装运行Puppeteer所需的依赖库
RUN apt-get update && apt-get install -y --no-install-recommends \
    libnss3 \
    libatk1.0-0 \
    libatk-bridge2.0-0 \
    libcups2 \
    libxcomposite1 \
    libxrandr2 \
    libxdamage1 \
    libgbm1 \
    libasound2 \
    libpangocairo-1.0-0 \
    libpango1.0-0 \
    libpangoft2-1.0-0 \
    libpangoxft-1.0-0 \
    libcairo2 \
    libxfixes3 \
    libxcursor1 \
    libxinerama1 \
    libxrender1 \
    libxext6 \
    libxi6 \
    ca-certificates \
    fonts-liberation \
    libdbus-1-3 \
    libexpat1 \
    libfontconfig1 \
    libgcc1 \
    libgdk-pixbuf2.0-0 \
    libglib2.0-0 \
    libgtk-3-0 \
    libnspr4 \
    libstdc++6 \
    libx11-6 \
    libx11-xcb1 \
    libxcb1 \
    libxkbcommon0 \
    libxshmfence1 \
    libxtst6 \
    lsb-release \
    wget \
    xdg-utils \
    && rm -rf /var/lib/apt/lists/*

# 全局安装 fast-cli
RUN npm install -g fast-cli --unsafe-perm

# 设置工作目录
WORKDIR /app

# 定义容器启动时的默认命令
ENTRYPOINT ["fast"]
