#!/bin/sh
PATH=/bin:/sbin:/usr/bin:/usr/sbin:/usr/local/bin:/usr/local/sbin:~/bin
export PATH
export TERM=xterm-256color
PREFIX="["
SUFFIX="]"
export TIME_FORMAT="${PREFIX}$(date +'%Y-%m-%d %H:%M')${SUFFIX}"
source /usr/bin/debug_utils.sh
# 用户输入的NO变量
# 前4位用户编号，紧跟6位是到期时间，然后3位是检查设备授权编号， DIVICEFLAG NPSFLASG 最后是校验位，检验位是前面17位数字除9的余数，
# https://www.calculator.io/modulo-calculator/
# USER_ID   MEM_DATE   DEVICE_AUTH_ID    DEVICEFLAG        NPSFLAG     TTYFLLAG CALCULATED_CHECKSUM
# 0000      21001230       128               0                1             0              2
# 0000210012301280002
# 0000210012301280114
# 0000210012300461114
# 首先检查是否为18位数字
if ! [[ $NO =~ ^[0-9]{19}$ ]]; then
    printecho 1 "The content of the NO variable must be a 19-digit number."
    exit 1
fi

# 删除可能的前导零并取前11位数字
CHECKSUM=${NO:18:1}
NO_PARTIAL=${NO:0:18}
NO_NO_LEADING_ZEROS=$(echo "$NO_PARTIAL" | sed 's/^0*//')
# 计算校验位，即前18位数字除以9的余数
CALCULATED_CHECKSUM=$((NO_NO_LEADING_ZEROS % 9))

# 检查计算的校验位是否与用户输入的最后一位相同
if [ "$CALCULATED_CHECKSUM" -ne "$CHECKSUM" ]; then
    printecho 1 "The content of the NO variable is incorrect."
    exit 1
fi

# 分别赋值给各个部分
export NO
export USER_ID=${NO_PARTIAL:0:4}
echo $USER_ID > /etc/userid
year=${NO_PARTIAL:4:4}
month=${NO_PARTIAL:8:2}
day=${NO_PARTIAL:10:2}
export MUM_DATE="${year}-${month}-${day}"
DEVICE_ID=${NO_PARTIAL:12:3}
export DEVICE_AUTH_ID=$(echo "$DEVICE_ID" | sed 's/^0*//')
export DEVICEFLAG=${NO_PARTIAL:15:1}
export NPSFLAG=${NO_PARTIAL:16:1}
export TTYFLAG=${NO_PARTIAL:17:1}
printecho 2 "认证NO有效: $NO"
printecho 2 "用户编号: $USER_ID"
printecho 2 "用户到期时间: $MUM_DATE"
printecho 2 "检查设备授权编号: $DEVICE_AUTH_ID"
printecho 2 "是否启用DEVICEFLAG: $DEVICEFLAG"
printecho 2 "是否启用NPSFLAG: $NPSFLAG"
printecho 2 "是否启用TTYFLAG: $TTYFLAG"


