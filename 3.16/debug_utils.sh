#!/bin/sh
printecho() {
    local level="$1"
    shift
    if [[ "$DEBUG" -ge "$level" ]]; then
        local color=""
        case $level in
            0) color="\033[0;37m";; # DEBUG 白色
            1) color="\033[0;36m";; # INFO 蓝色
            2) color="\033[1;33m";; # WARNING 黄色
            3) color="\033[1;31m";; # ERROR 红色
            4) color="\033[1;35m";; # CRITICAL 紫色
        esac
        # 使用TIME_FORMAT变量动态调整时间格式
        echo -e "${color} $TIME_FORMAT $@" >&2
        tput sgr0 # 重置颜色
    fi
}
