#!/bin/sh
PATH=/bin:/sbin:/usr/bin:/usr/sbin:/usr/local/bin:/usr/local/sbin:~/bin
export PATH
printecho() {
    local level="$1"
    local LEVEL_INFO=""
    shift
    if [[ "$DEBUG" -ge "$level" ]]; then
        local color=""
        case $level in
            0) color="\033[0;37m"; LEVEL_INFO="DEBUG";; # 白色
            1) color="\033[0;36m"; LEVEL_INFO="INFO";;   # 蓝色
            2) color="\033[1;33m"; LEVEL_INFO="WARNING";; # 黄色
            3) color="\033[1;31m"; LEVEL_INFO="ERROR";;   # 红色
            4) color="\033[1;35m"; LEVEL_INFO="CRITICAL";; # 紫色
        esac
        echo -e "${color} $TIME_FORMAT ${LEVEL_INFO} $@ " >&2
        tput sgr0 # 重置颜色
    fi
}
