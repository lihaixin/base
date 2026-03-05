#!/bin/sh
PATH=/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin
export PATH

# 启动核心逻辑进程（runfile 已经由 Dockerfile 加密编译为二进制）
runfile &

# 捕获信号以支持 docker stop 等指令
_term() {
  echo "Caught termination signal, shutting down..."
  pkill -TERM runfile
  exit 0
}

trap _term SIGTERM SIGINT

# 保持进程常驻
while true; do
  sleep infinity & wait $!
done
