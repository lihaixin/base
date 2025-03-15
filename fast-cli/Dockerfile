# 使用官方Node.js镜像作为基础镜像
FROM node:20

# 安装git和依赖库
RUN apt-get update && apt-get install -y git libnss3 libatk1.0-0 libatk-bridge2.0-0 libcups2 libxcomposite1 libxrandr2 libxdamage1 libgbm1 libasound2 libpangocairo-1.0-0 libpango1.0-0 libpangoft2-1.0-0 libpangoxft-1.0-0 libcairo2 libxfixes3 libxcursor1 libxinerama1 libxrender1 libxext6 libxi6

# 克隆仓库
RUN git clone https://github.com/sindresorhus/fast-cli.git /app

# 设置工作目录
WORKDIR /app

# 安装项目依赖
RUN npm install

# 安装fast-cli
RUN npm install -g fast-cli

# 定义容器启动时的默认命令
ENTRYPOINT ["fast"]
