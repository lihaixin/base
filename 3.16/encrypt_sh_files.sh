#!/bin/bash

# 检查是否有参数传入，如果没有则提示并退出
if [ "$#" -ne 1 ]; then
    echo "Usage: $0 <directory>"
    exit 1
fi

# 获取并验证目录路径
DIRECTORY="$1"
if [ ! -d "$DIRECTORY" ]; then
    echo "Error: Directory '$DIRECTORY' not found."
    exit 1
fi

# 遍历目录中的.sh文件
for file in "$DIRECTORY"/*.sh; do
    if [ -f "$file" ]; then
        # 移除.sh扩展名得到加密后的文件名
        encrypted_file="${file%.sh}"
        
        # 使用shc进行加密
        shc -B -r -o "$encrypted_file" -f "$file"
        
        # 根据需求决定是否删除原始.sh文件
        # rm "$file"
    fi
done
