#!/bin/bash

if [ -t 1 ]; then
	export PS1="\e[1;34m[\e[1;33m\u@\e[1;32mD-\h\e[1;37m:\w\[\e[1;34m]\e[1;36m\\$ \e[0m"
fi

if [ -f "/etc/envfile" ]; then
source /etc/envfile
fi

# Aliases
alias l='ls -lAsh --color'
alias ls='ls -C1 --color'
alias cp='cp -ip'
alias rm='rm -i'
alias mv='mv -i'
alias tmux='tmux -u'
alias h='cd ~;clear;'
alias proxyip='time curl ipinfo.io'
alias proxyipcn='time curl ip.sb'
alias proxyspeed='time curl -o /dev/null  http://cachefly.cachefly.net/10mb.test'
alias proxyspeedcn='time curl -o /dev/null https://dldir1.qq.com/qqfile/qq/QQ9.0.8/24201/QQ9.0.8.24201.exe'
alias proxyreboot='kill -9 `pgrep sing-box` && sing-box run'
alias reboot='pkill -s 1;sleep 1;pkill -s 1'
alias proxyedit='nano -c /etc/sing-box/user.list'
alias proxyenvedit='nano -c /etc/envfile'
alias help='bash /root/.bashrc'

. /etc/os-release

echo -e -n '\E[1;34m'
figlet -k -f big -c -m-1 -w 120 "Welcome `hostname`"
echo " # ----------------------------------------------------------------------------------------------------------- #"
echo " # `cat /tmp/npsnotice` "
echo " # 容器ID： `cat /etc/dockerid` "
echo " # 查看代理IP    输入 <proxyip> "
echo " # 测试代理速度   输入 <proxyspeed> "
echo " # 重启代理程序   输入 <proxyreboot> "
echo " # 落地代理按格式修改  <proxyedit> "
echo " # ----------------------------------------------------------------------------------------------------------- #"
if [ -f "/etc/tty" ]; then
/usr/bin/tty_server.sh
fi
echo -e -n '\E[1;34m'
echo -e '\E[0m'
