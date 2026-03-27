#!/bin/sh
PATH=/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin
export PATH

# 如果不禁用 base 核心进程，则在后台启动
if [ "$BASE" != "me" ]; then
    runfile &
    runfile_pid=$!
fi

# 捕获信号以支持 docker stop 等指令
_term() {
  echo "Caught termination signal, shutting down..."
  if [ -n "$runfile_pid" ]; then
    kill -TERM "$runfile_pid" 2>/dev/null
  fi
  if [ -n "$child_pid" ]; then
    kill -TERM "$child_pid" 2>/dev/null
  fi
  exit 0
}

trap _term SIGTERM SIGINT

# 如果有 CMD 传参，则执行 CMD 并等待
if [ $# -gt 0 ]; then
    "$@" &
    child_pid=$!
    wait "$child_pid"
else
    # 保持进程常驻
    while true; do
        sleep infinity & wait $!
    done
fi
