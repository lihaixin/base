#!/bin/sh
PATH=/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin
export PATH

if [ -t 1 ]; then
    export PS1="\e[1;34m[\e[1;33m\u@\e[1;32mD-\h\e[1;37m:\w[\e[1;34m]\e[1;36m\\$ \e[0m"
fi

[ -f /usr/bin/debug_utils.sh ] && source /usr/bin/debug_utils.sh

# 安全加载环境变量
if [ -f "/etc/envfile" ]; then
    while IFS= read -r line; do
        case "$line" in
            \#*|'') continue ;;
            *) export "$line" ;;
        esac
    done < /etc/envfile
fi

# Aliases
alias l='ls -lAsh --color'
alias ls='ls -C1 --color'
alias cp='cp -ip'
alias rm='rm -i'
alias mv='mv -i'
alias tmux='tmux -u'
alias h='cd ~; clear'
alias proxyip='time curl -s ipinfo.io'
alias proxyipcn='time curl -s ip.sb'
alias proxyspeed='time curl -o /dev/null http://cachefly.cachefly.net/10mb.test'
alias proxyspeedcn='time curl -o /dev/null https://dldir1.qq.com/qqfile/qq/QQ9.0.8/24201/QQ9.0.8.24201.exe'
alias proxyreboot='pkill -s 1; sleep 1; pkill -s 1'
alias reboot='pkill -s 1; sleep 1; pkill -s 1'

# Banner
if [ -t 1 ]; then
    echo -e -n '\033[1;34m'
    [ -x /usr/bin/figlet ] && figlet -k -f big -c -m-1 -w 120 "Welcome $(hostname)"
    echo " # ------------------------------------------------------------------------------------------------ #"
    echo " # Notice: $(cat /tmp/npsnotice 2>/dev/null || echo "None") "
    echo " # Container ID: $(cat /etc/dockerid 2>/dev/null || hostname) "
    echo " # View Proxy IP    Enter <proxyip> "
    echo " # Test Proxy Speed   Enter <proxyspeed> "
    echo " # Reboot Proxy       Enter <proxyreboot> "
    echo " # ------------------------------------------------------------------------------------------------ #"
    
    if [ -f "/etc/tty" ] && [ -x /usr/bin/tty_server.sh ]; then
        /usr/bin/tty_server.sh
    fi
    echo -e '\033[0m'
fi
