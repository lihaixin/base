#!/bin/sh
PATH=/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin
export PATH

# 确保 DEBUG 变量有默认值 (5 为不显示任何信息)
: ${DEBUG:=5}

printecho() {
    local level="$1"
    local LEVEL_INFO=""
    shift
    
    # 修改逻辑：只有当当前级别 level >= DEBUG 时才打印 (与 Go 逻辑一致)
    if [ "${DEBUG:-5}" -le "$level" ]; then
        local color=""
        case "$level" in
            0) color="\033[0;37m"; LEVEL_INFO="DEBUG";; # 白色
            1) color="\033[0;36m"; LEVEL_INFO="INFO";;   # 蓝色
            2) color="\033[1;33m"; LEVEL_INFO="WARNING";; # 黄色
            3) color="\033[1;31m"; LEVEL_INFO="ERROR";;   # 红色
            4) color="\033[1;35m"; LEVEL_INFO="CRITICAL";; # 紫色
            *) color="\033[0m"; LEVEL_INFO="LOG";;
        esac
        # 使用 \033[0m 替代 tput sgr0，更轻量
        printf "${color}${TIME_FORMAT:-} ${LEVEL_INFO} %s\033[0m\n" "$*" >&2
    fi
}
