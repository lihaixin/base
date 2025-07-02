#!/bin/bash

# 输入前18位数字
read -p "请输入前18位数字: " NO_PARTIAL

# 检查长度和内容
if ! [[ $NO_PARTIAL =~ ^[0-9]{18}$ ]]; then
    echo "输入必须是18位数字！"
    exit 1
fi

# 去掉前导零用于计算
NO_NO_LEADING_ZEROS=$(echo "$NO_PARTIAL" | sed 's/^0*//')

# 计算校验位
CHECKSUM=$((NO_NO_LEADING_ZEROS % 9))

# 拼接合法NO
NO="${NO_PARTIAL}${CHECKSUM}"

echo "合法的19位NO为: $NO"
