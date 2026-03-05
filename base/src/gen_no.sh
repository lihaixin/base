#!/bin/sh
PATH=/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin
export PATH

# Input must be 18 digits
printf "Please enter the first 18 digits: "
read -r NO_PARTIAL

# Check if input is 18 digits
case "$NO_PARTIAL" in
    *[!0-9]*|"" )
        echo "Input must be digits!"
        exit 1
        ;;
esac

if [ "${#NO_PARTIAL}" -ne 18 ]; then
    echo "Input must be 18 digits!"
    exit 1
fi

# 去掉前导零用于计算，如果全是 0 则设为 0
NO_VAL=$(echo "$NO_PARTIAL" | sed 's/^0*//')
[ -z "$NO_VAL" ] && NO_VAL=0

# 计算校验位
CHECKSUM=$(( NO_VAL % 9 ))

# Concatenate valid NO
echo "Valid 19-digit NO: ${NO_PARTIAL}${CHECKSUM}"
