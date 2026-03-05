#!/bin/sh
PATH=/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin
export PATH
export TERM=xterm-256color
PREFIX="["
SUFFIX="]"
export TIME_FORMAT="${PREFIX}$(date +'%Y-%m-%d %H:%M')${SUFFIX}"
source /usr/bin/debug_utils.sh

input_auth_code() {
    local HELP_QQ=""
    local AUTH_FILE="/tmp/auto_qq.txt"
    [ -f "/etc/helpqq" ] && HELP_QQ=$(cat /etc/helpqq)
    
    stty intr undef
    stty -echo
    while true; do
        printf " # Enter activation code: "
        read -r AUTH_CODE
        
        if [ "${#AUTH_CODE}" -lt 5 ]; then
            printf "\n # Activation code: %s is less than 5 digits (Contact QQ: %s to get auth), please try again!!!\n" "$AUTH_CODE" "${HELP_QQ:-1505099}"
        elif grep -q "$AUTH_CODE" "$AUTH_FILE" 2>/dev/null; then
            printf "\n # Authorization successful!\n"
            break
        else
            printf "\n # Incorrect activation code (Contact QQ: %s to get auth), please try again!!!\n" "${HELP_QQ:-1505099}"
        fi
    done
    stty intr ^c
    stty echo
}

if [ -f /tmp/auto_qq.txt ]; then
    # 检查 TTY_FLAG 变量的值
    TTY_FLAG=$(cat /etc/tty 2>/dev/null)
    if [ "$TTY_FLAG" = "1" ]; then
        input_auth_code
    fi
fi
