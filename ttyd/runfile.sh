#!/bin/sh
PATH=/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin
export PATH
export TERM=xterm-256color

# 启动核心授权逻辑
if [ "$BASE" != "me" ]; then
    entry || exit 1
fi

# 使用环境变量传递子命令（由于通过后台运行启动）
COMMAND=${TTYD_CMD:-bash}

# 后台启动 ttyd 进程服务, 增加 -W 以允许网页端输入写入权限
ttyd -p 7681 -W $COMMAND &
