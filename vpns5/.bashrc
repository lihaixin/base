#!/bin/bash

if [ -t 1 ]; then
	export PS1="\e[1;34m[\e[1;33m\u@\e[1;32mD-\h\e[1;37m:\w\[\e[1;34m]\e[1;36m\\$ \e[0m"
fi

: ${MainINF:=$(ip route | grep "default via" |awk '{ print $5}')}
: ${MainIP:=$(/sbin/ifconfig $MainINF | grep 'inet' | awk '{ print $2}' | awk -F ":" '{print $2 }' | head -n 1)}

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
alias proxyip='time curl -x socks5://$S5USER:S5PASSWD@$S5IP:$S5PORT ipinfo.io && time curl -x socks5://$S5USER:S5PASSWD@$S5IP:$S5PORT ip.sb'
alias proxyipcn='time curl -x socks5://$S5USER:S5PASSWD@$S5IP:$S5PORT myip.ipip.net && time curl -x socks5://$S5USER:S5PASSWD@$S5IP:$S5PORT members.3322.org/dyndns/getip'
alias proxyspeed='time curl -o /dev/null -x socks5://$S5USER:S5PASSWD@$S5IP:$S5PORT http://cachefly.cachefly.net/10mb.test'
alias proxyspeedcn='time curl -o /dev/null -x socks5://$S5USER:S5PASSWD@$S5IP:$S5PORT https://dldir1.qq.com/qqfile/qq/QQ9.0.8/24201/QQ9.0.8.24201.exe'
alias proxyreboot='pkill -s 1;sleep 1;pkill -s 1'
alias reboot='pkill -s 1;sleep 1;pkill -s 1'
alias proxyenvedit='nano -c /etc/envfile'
alias proxyedit="nano /etc/username.list"
. /etc/os-release

echo -e -n '\E[1;34m'
figlet -k -f big -c -m-1 -w 120 "Welcome `hostname`"
echo " # --------------------------------------------------------------------------------------------------------------------------------- #"
echo " # `cat /tmp/npsnotice` 容器ID: `cat /etc/dockerid` "
echo " # "
echo " # 设备操作指南："
echo " # 1. 输入 <proxyedit> 添加clash订阅信息"
echo " # 2. 输入 <proxyreboot> 重启容器使代理生效"
echo " # 3. 输入 <proxyip> 检查是否显示的代理IP，如果不是，使用<proxylog>查看日志排查"
echo " # 4. 导航到【网络设置】【VPN客户端】添加一条L2TP连接: $MainIP 帐号: ikuai  密码: ikuai  "
echo " # 5. 导航到【流控分流】【端口分流】添加一个客户端进行分流 "
echo " # 6. 访问 <http://${MainIP}:9090/ui> 状态面板地址,选择代理或调整全局还是分流"
echo " # --------------------------------------------------------------------------------------------------------------------------------- #"
echo " # 查看代理IP：  输入 <proxyip> "
echo " # 测试代理速度: 输入 <proxyspeed> "
echo " # 落地代理修改: 输入 <proxyedit> "
echo " # 重启代理程序: 输入 <proxyreboot> "
echo " # "
echo " # 更多信息访问网页查看: https://hub.docker.com/r/ikuaiapp/vpns5 "
echo " # --------------------------------------------------------------------------------------------------------------------------------- #"
if [ -f "/etc/tty" ]; then
/usr/bin/tty_server.sh
fi
echo -e -n '\E[1;34m'
echo -e '\E[0m'
