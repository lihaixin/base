#!/bin/sh
PATH=/bin:/sbin:/usr/bin:/usr/sbin:/usr/local/bin:/usr/local/sbin:~/bin
export PATH
export TERM=xterm-256color
PREFIX="["
SUFFIX="]"
export TIME_FORMAT="${PREFIX}$(date +'%Y-%m-%d %H:%M')${SUFFIX}"
source /usr/bin/debug_utils.sh
: ${DEBUG:=1}

if [ -f "/etc/envfile" ]; then
export $(grep -v '^#' /etc/envfile | xargs)
fi
: ${INTERVAL:=3}
#################创建用户列表#################
create_userlist() {
if [ ! -f "/etc/username.list" ]; then
cat > /etc/username.list<< TEMPEOF
# ----------------------------------------------------------------------------------------------------#
# 格式按下面调整:
# 模板类型（S5IP）订阅名称（S5PORT）订阅类型（S5USER）订阅地址（S5PASSWD）
# ----------------------------------------------------------------------------------------------------#
$S5IP $S5PORT $S5USER $S5PASSWD
TEMPEOF
fi
}
#################proxychains 配置文件 #################
create_proxychainsconf () {
cat > /etc/proxychains/proxychains.conf<< TEMPEOF
strict_chain
proxy_dns
proxy_dns_daemon 8.8.8.8:53
remote_dns_subnet 224
tcp_read_time_out 15000
tcp_connect_time_out 8000
[ProxyList]
socks5  $S5IP $S5PORT $S5USER $S5PASSWD
TEMPEOF

proxychains4 vpnserver start 1> /dev/null 2>&1 &
sleep $INTERVAL && vpncmd /server 127.0.0.1:5555  /password:softether /adminhub:DEFAULT /cmd DhcpSet /START:192.168.30.10 /END:192.168.30.250 /MASK:255.255.255.0 /EXPIRE:7200 /GW:192.168.30.1 /DNS:${MainIP} /DNS2:${MainIP} /DOMAIN:15099.net /LOG:no 1> /dev/null 2>&1
}



################# 刷新变量################# 
flushenv () {
cat /etc/username.list | grep -v ^# | head -n 1 | while read -r list
do
export S5IP=`echo $list | awk -F " " '{ print $1}'`
export S5PORT=`echo $list | awk -F " " '{ print $2}'`
export S5USER=`echo $list | awk -F " " '{ print $3}'`
export S5PASSWD=`echo $list | awk -F " " '{ print $4}'`
env | grep -v " " > /etc/envfile
done
}

################# 启动数量################# 
container_num() {
# 自动检测主要网络接口
INTERFACE=$(ip route | grep "default via" |awk '{ print $5}')
# 获取CIDR格式的网段
CIDR_FORMAT=$(ip addr show $INTERFACE | awk '/inet /{print $2}')
CONTAINER_CIDR=${CIDR_FORMAT%/*}"/"${CIDR_FORMAT##*/}
CONTAINER_MUM=`nmap -p 9090 -Pn $CONTAINER_CIDR --open | awk '/Nmap scan report for /{print $NF}' | wc -l`
HELPQQ=`cat /etc/helpqq`
if [ "$CONTAINER_MUM" -gt 2 ]; then
    echo "同一服务器运行多个实例，请联系$HELPQQ购买授权"
    killall vpnserver 1> /dev/null 2>&1
    exit 1  # 使用exit命令退出脚本，1表示非正常退出
fi
}

################# 主程序 #################
boot_main() {
create_userlist
create_proxychainsconf
flushenv
}

entry || exit 1
boot_main
DEVICEFLAG=`cat /etc/deviceflag`
if [ "$DEVICEFLAG" == "0" ]; then
        container_num
fi
