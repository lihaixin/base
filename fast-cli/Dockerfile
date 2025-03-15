# 使用官方Node.js镜像作为基础镜像
FROM node:20

# 安装git
RUN apt-get update && apt-get install -y git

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
