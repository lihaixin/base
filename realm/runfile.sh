#!/bin/sh
PATH=/bin:/sbin:/usr/bin:/usr/sbin:/usr/local/bin:/usr/local/sbin:~/bin
export PATH
export TERM=xterm-256color
PREFIX="["
SUFFIX="]"
export TIME_FORMAT="${PREFIX}$(date +'%Y-%m-%d %H:%M')${SUFFIX}"
source /usr/bin/debug_utils.sh
: ${DEBUG:=1}

generate_config() {
    local template="/root/module/$TYPE.toml"
    local config="/etc/realm/config.toml"
    mkdir -p /etc/realm

    if [ ! -f "$template" ]; then
        printecho 3 "Error: Template $template not found."
        exit 1
    fi

    # 提取头信息 (第一个 [[endpoints]] 之前的内容)
    local line_num=$(grep -n "^\[\[endpoints\]\]" "$template" | head -n 1 | cut -d: -f1)
    if [ -z "$line_num" ]; then
        # 如果没有 [[endpoints]]，直接 envsubst
        envsubst < "$template" > "$config"
        return
    fi

    head -n $((line_num - 1)) "$template" > "$config"
    tail -n +$line_num "$template" > /tmp/endpoint.template

    # 解析 LISTEN 和 REMOTE 地址及端口
    local l_addr=${LISTEN%:*}
    local l_ports=${LISTEN#*:}
    local r_addr=${REMOTE%:*}
    local r_ports=${REMOTE#*:}

    # 判断是否为端口范围
    if echo "$l_ports" | grep -q "-"; then
        local l_start=${l_ports%-*}
        local l_end=${l_ports#*-}
        
        local r_start=$r_ports
        local r_end=$r_ports
        if echo "$r_ports" | grep -q "-"; then
            r_start=${r_ports%-*}
            r_end=${r_ports#*-}
        fi

        printecho 2 "Generating endpoints for range $l_start-$l_end -> $r_start..."
        
        local i=0
        while [ $((l_start + i)) -le "$l_end" ]; do
            local current_l=$((l_start + i))
            local current_r=$((r_start + i))
            
            # 如果远程只有一个端口，则所有监听端口都映射到该端口
            if [ "$r_start" = "$r_end" ]; then
                current_r=$r_start
            fi
            
            # 动态设置变量供 envsubst 使用
            LISTEN="$l_addr:$current_l" REMOTE="$r_addr:$current_r" envsubst < /tmp/endpoint.template >> "$config"
            
            i=$((i + 1))
            # 防止死循环或过大范围导致的性能问题（可选安全限制）
            if [ $i -gt 10000 ]; then break; fi
        done
    else
        # 单个端口情况
        envsubst < /tmp/endpoint.template >> "$config"
    fi
}

if [ ! -f "/etc/realm/config.toml" ]; then
    generate_config
fi

entry || exit 1
realm -c /etc/realm/config.toml &
