#!/bin/sh

# 用户输入的NO变量
# 前4位用户编号，紧跟3位是容器名称编号，然后3位是检查设备授权编号，然后是1是否启用ttyd编号，最后是校验位，检验位是前面11位数字除9的余数，
# 0000 000 128 1 3
read -p "请输入NO内容: " NO

# 首先检查是否为12位数字
if ! [[ $NO =~ ^[0-9]{12}$ ]]; then
    echo "错误：NO必须是12位数字。"
    exit 1
fi

# 删除可能的前导零并取前11位数字
CHECKSUM=${NO:11:1}
NO_PARTIAL=${NO:0:11}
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
CONTAINER_ID=${NO_PARTIAL:4:3}
DEVICE_AUTH_ID=${NO_PARTIAL:7:3}
TTYD_FLAG=${NO_PARTIAL:10:1}

echo "认证NO有效。"
echo "用户编号: $USER_ID"
echo "容器名称编号: $CONTAINER_ID"
echo "检查设备授权编号: $DEVICE_AUTH_ID"
echo "是否启用ttyd编号: $TTYD_FLAG"

exit 0
