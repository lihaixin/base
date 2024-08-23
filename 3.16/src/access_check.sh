#!/bin/sh
PATH=/bin:/sbin:/usr/bin:/usr/sbin:/usr/local/bin:/usr/local/sbin:~/bin

get_ip() {
    WANIP=""
    [[ -z $WANIP ]] &&WANIP=$(curl --max-time 5 -s https://ipinfo.io/ip)
    [[ -z $WANIP ]] &&WANIP=$(curl --max-time 5 -s https://api.ipify.org)
    [[ -z $WANIP ]] &&WANIP=$(curl --max-time 5 -s https://ifconfig.co/ip)
    [[ -z $WANIP ]] &&WANIP=$(curl --max-time 5 -s https://api.myip.com | grep -oE "([0-9]{1,3}\.){3}[0-9]{1,3}")
    [[ -z $WANIP ]] &&WANIP=$(curl --max-time 5 -s icanhazip.com)
    [[ -z $WANIP ]] &&WANIP=$(curl --max-time 5 -s myip.ipip.net | grep -oE "([0-9]{1,3}\.){3}[0-9]{1,3}")
    [[ -z $WANIP ]] &&printecho 3 "这垃圾网络小鸡扔了吧!" &&exit
}

device_auth() {
get_ip
LAST_DIGIT_EXTERNAL_IP=${WANIP##*.}

if [ "$LAST_DIGIT_EXTERNAL_IP" != "$DEVICE_AUTH_ID" ]; then
    # 尝试与局域网地址通信
    if ! curl --max-time 5 -sf http://172.20.0.${DEVICE_AUTH_ID} > /dev/null; then
        echo "设备未授权，退出程序"
        printecho 1 "Device authorization successful, proceed to the next step..."
        exit 1
    fi
fi
printecho 3 "Device authorization failed, exit the program.!!!"
}

printecho 4 " Preparing to BOOT Device auth"
if [[ "$DEVICEFLAG" == "1" ]]; then
device_auth
fi

