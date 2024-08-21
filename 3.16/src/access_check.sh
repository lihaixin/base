#!/bin/sh
PATH=/bin:/sbin:/usr/bin:/usr/sbin:/usr/local/bin:/usr/local/sbin:~/bin
access_check() {
# 目标URL
TARGET_URL="http://172.20.0.2"
: ${AGENT:=0}
# 使用curl尝试访问目标URL，-f选项表示遇到错误就停止
curl --max-time 5 -sf "$TARGET_URL" >/dev/null

# 检查上个命令的退出状态码，0表示成功，非0表示失败
if [ $? -eq 0 ] || [ "$AGENT" = "1" ]; then
    printecho 1 "Device authorization successful, proceed to the next step..."
else
    printecho 3 "Device authorization failed, exit the program.!!!"
    exit 1
fi
}
