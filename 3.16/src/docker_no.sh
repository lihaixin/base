#!/bin/sh

# 用户输入的NO变量
# 前4位用户编号，紧跟6位是到期时间，然后3位是检查设备授权编号，最后是校验位，检验位是前面17位数字除9的余数，
# https://www.calculator.io/modulo-calculator/
# 0000 21001230 128 2
read -p "请输入NO内容: " NO

# 首先检查是否为12位数字
if ! [[ $NO =~ ^[0-9]{18}$ ]]; then
    echo "错误：NO必须是18位数字。"
    exit 1
fi

# 删除可能的前导零并取前11位数字
CHECKSUM=${NO:15:1}
NO_PARTIAL=${NO:0:15}
NO_NO_LEADING_ZEROS=${NO_PARTIAL#0}
# 计算校验位，即前11位数字除以9的余数
CALCULATED_CHECKSUM=$((NO_NO_LEADING_ZEROS % 9))

# 检查计算的校验位是否与用户输入的最后一位相同
if [ "$CALCULATED_CHECKSUM" -ne "$CHECKSUM" ]; then
    echo "错误：NO的内容不正确，校验位不符。"
    exit 1
fi

# 分别赋值给各个部分
USER_ID=${NO_PARTIAL:0:4}
MUM_DATE=${NO_PARTIAL:4:8}
DEVICE_AUTH_ID=${NO_PARTIAL:12:3}
TTYD_FLAG=${NO_PARTIAL:15:1}

echo "认证NO有效。"
echo "用户编号: $USER_ID"
echo "容器名称编号: $CONTAINER_ID"
echo "检查设备授权编号: $DEVICE_AUTH_ID"
echo "是否启用ttyd编号: $TTYD_FLAG"
env | grep -v " "  > /etc/envfile
exit 0
