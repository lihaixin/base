#!/bin/sh
PATH=/bin:/sbin:/usr/bin:/usr/sbin:/usr/local/bin:/usr/local/sbin:~/bin
export PATH
export TERM=xterm-256color
PREFIX="["
SUFFIX="]"
export TIME_FORMAT="${PREFIX}$(date +'%Y-%m-%d %H:%M')${SUFFIX}"
source /usr/bin/debug_utils.sh
: ${DEBUG:=1}
: ${SLEEPTIME:=300}

# 初始IP地址
local ip_or_domain="$1"

# Check if the input is already an IP address
if [[ ! "$ip_or_domain" =~ ^[0-9]+\.[0-9]+\.[0-9]+\.[0-9]+$ ]]; then
    LAST_IP=$(getent hosts "$ip_or_domain" | awk '{ print $1 }')
    while true; do
        # 获取当前IP地址
        CURRENT_IP=$(getent hosts "$S5IP" | awk '{ print $1 }')
    
        # 检查IP地址是否有变化
        if [ "$CURRENT_IP" != "$LAST_IP" ]; then
            printecho 1 "IP address has changed from $LAST_IP to $CURRENT_IP"
    
            # 重启容器
            pkill -s 1;sleep 1;pkill -s 1
        fi
    
        # 等待5分钟
        sleep $SLEEPTIME
    done
fi
