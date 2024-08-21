#!/bin/sh
PATH=/bin:/sbin:/usr/bin:/usr/sbin:/usr/local/bin:/usr/local/sbin:~/bin
RED='\033[0;31m'
NONE='\033[0m'

# 设定设备授权码变量
AUTHORIZATION_CODE=80

get_ip() {
    WANIP=""
    [[ -z $WANIP ]] &&ip=$(curl --max-time 5 -s https://ipinfo.io/ip)
    [[ -z $WANIP ]] &&ip=$(curl --max-time 5 -s https://api.ipify.org)
    [[ -z $WANIP ]] &&ip=$(curl --max-time 5 -s https://ifconfig.co/ip)
    [[ -z $WANIP ]] &&ip=$(curl --max-time 5 -s https://api.myip.com | grep -oE "([0-9]{1,3}\.){3}[0-9]{1,3}")
    [[ -z $WANIP ]] &&ip=$(curl --max-time 5 -s icanhazip.com)
    [[ -z $WANIP ]] &&ip=$(curl --max-time 5 -s myip.ipip.net | grep -oE "([0-9]{1,3}\.){3}[0-9]{1,3}")
    [[ -z $WANIP ]] &&echo -e "\n$RED 这垃圾网络小鸡扔了吧！$NONE\n" &&exit
}

get_ip
LAST_DIGIT_EXTERNAL_IP=${ip##*.}

if [ "$LAST_DIGIT_EXTERNAL_IP" != "$AUTHORIZATION_CODE" ]; then
    # 尝试与局域网地址通信
    if ! curl --max-time 5 -sf http://172.20.0.${AUTHORIZATION_CODE} > /dev/null; then
        echo "设备未授权，退出程序"
        printecho 1 "Device authorization successful, proceed to the next step..."
        exit 1
    fi
fi

printecho 3 "Device authorization failed, exit the program.!!!"

