#!/bin/sh
echo $$ > /tmp/pid.log
sleep 15 && kill `cat /tmp/pid.log` &

if [ -t 1 ]; then
	export PS1="\e[1;34m[\e[1;33m\u@\e[1;32mD-\h\e[1;37m:\w\[\e[1;34m]\e[1;36m\\$ \e[0m"
fi

if [ -f "/etc/envfile" ]; then
export $(grep -v '^#' /etc/envfile | xargs)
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
alias proxyipcn='time ip.io'
alias proxyspeed='time curl -o /dev/null  http://cachefly.cachefly.net/10mb.test'
alias proxyspeedcn='time curl -o /dev/null  https://dldir1.qq.com/qqfile/qq/QQ9.0.8/24201/QQ9.0.8.24201.exe'
alias proxyreboot='pkill -s 1;sleep 1;pkill -s 1'
alias reboot='pkill -s 1;sleep 1;pkill -s 1'
. /etc/os-release

echo -e -n '\E[1;34m'
figlet -k -f big -c -m-1 -w 120 "Welcome `hostname`"
echo " # ------------------------------------------------------------------------------------------------ #"
if [ -f "/etc/member" ]; then
MEMBER=`cat /etc/member`
if [ "$MEMBER" == "0" ]; then
echo " # `cat /etc/npsnotice` "
echo " # 容器ID： `cat /etc/dockerid` "
else
echo " # 容器ID： `cat /etc/dockerid` "
fi
fi
echo " # 查看代理IP    输入 <proxyip> "
echo " # 测试代理速度   输入 <proxyspeed> "
echo " # 重启代理程序   输入 <proxyreboot> "
echo " # ------------------------------------------------------------------------------------------------ #"
if [ -f "/etc/expired" ]; then
/usr/bin/member
fi

echo -e -n '\E[1;34m'
echo -e '\E[0m'
