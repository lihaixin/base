#!/bin/sh
PATH=/bin:/sbin:/usr/bin:/usr/sbin:/usr/local/bin:/usr/local/sbin:~/bin
export PATH
export TERM=xterm-256color
PREFIX="["
SUFFIX="]"
export TIME_FORMAT="${PREFIX}$(date +'%Y-%m-%d %H:%M')${SUFFIX}"
source /usr/bin/debug_utils.sh
: ${DEBUG:=1}
: ${INTERVAL:=3}

case "${LOGFILE:-0}" in
    0)
        LOG_TARGET="/dev/null"
        ;;
    1)
        LOG_TARGET="/home/softether.log"
        # 确保日志文件存在并可写
	rm -rf $LOG_TARGET
        touch $LOG_TARGET && chmod 666 $LOG_TARGET
        ;;
    *)
        LOG_TARGET="/dev/stdout"
        ;;
esac

################# 域名解析到IP函数#################
resolve_ip() {
    local ip_or_domain="$1"

    # Check if the input is already an IP address
    if [[ "$ip_or_domain" =~ ^[0-9]+\.[0-9]+\.[0-9]+\.[0-9]+$ ]]; then
        echo "$ip_or_domain"
    else
        # Resolve the domain to an IP address
        local resolved_ip
        resolved_ip=$(getent hosts "$ip_or_domain" | awk '{ print $1 }')
        
        if [[ -z "$resolved_ip" ]]; then
            echo "Error: Unable to resolve domain $ip_or_domain"
            return 1
        else
	    echo "$resolved_ip" > /tmp/s5ip
     	    eval "echo '*/5 * * * * /usr/bin/ip_change 1> \"$LOG_TARGET\" 2>&1'" > /var/spool/cron/crontabs/root
	    /usr/sbin/crond
            echo "$resolved_ip"
        fi
    fi
}

#################创建用户列表#################
create_userlist() {
if [ ! -f "/etc/username.list" ]; then
cat > /etc/username.list<< TEMPEOF
# ----------------------------------------------------------------------------------------------------#
# 格式按下面调整,使用空格隔开:
# 代理IP（S5IP）代理端口（S5PORT）代理用户名（S5USER）代理密码（S5PASSWD）
# ----------------------------------------------------------------------------------------------------#
$S5IP $S5PORT $S5USER $S5PASSWD
TEMPEOF
fi
}

################# 刷新变量################# 
flushenv () {
if [ -f "/etc/envfile" ]; then
export $(grep -v '^#' /etc/envfile | xargs)
sleep $INTERVAL
cat /etc/username.list | grep -v ^# | head -n 1 | while read -r list
do
export S5IP=`echo $list | awk -F " " '{ print $1}'`
export S5PORT=`echo $list | awk -F " " '{ print $2}'`
export S5USER=`echo $list | awk -F " " '{ print $3}'`
export S5PASSWD=`echo $list | awk -F " " '{ print $4}'`
env | grep -v " " > /etc/envfile
done
fi
}

#################proxychains 配置文件 #################
create_proxychainsconf () {
S5IPONLY=$(resolve_ip "$S5IP")
printecho 1 "$S5IP resolve_ip $S5IPONLY"
cat > /etc/proxychains/proxychains.conf<< TEMPEOF
strict_chain
proxy_dns
remote_dns_subnet 224
tcp_read_time_out 20000
tcp_connect_time_out 10000
[ProxyList]
socks5  $S5IPONLY $S5PORT $S5USER $S5PASSWD
TEMPEOF

proxychains4 vpnserver start 1> "$LOG_TARGET" 2>&1 &
# sleep $INTERVAL && vpncmd /server 127.0.0.1:5555 /password:softether /adminhub:DEFAULT /cmd DhcpSet /START:192.168.30.10 /END:192.168.30.250 /MASK:255.255.255.0 /EXPIRE:7200 /GW:192.168.30.1 /DNS:8.8.8.8 /DNS2:1.1.1.1 /DOMAIN:15099.net /LOG:no 1> /dev/null 2>&1
sleep $INTERVAL && vpncmd /server 127.0.0.1:5555 /password:softether /adminhub:DEFAULT /cmd UserCreate ${S5USER} /GROUP:none /REALNAME:none /NOTE:none 1> /dev/null 2>&1
sleep $INTERVAL && vpncmd /server 127.0.0.1:5555 /password:softether /adminhub:DEFAULT /cmd UserPasswordSet ${S5USER} /PASSWORD:${S5PASSWD} 1> /dev/null 2>&1
sleep $INTERVAL && vpncmd /server 127.0.0.1:5555 /password:softether /adminhub:DEFAULT /cmd UserPasswordSet ikuai /PASSWORD:${S5PASSWD} 1> /dev/null 2>&1
}

################# 启动数量################# 
container_num() {
    # 自动检测主要网络接口
    INTERFACE=$(ip route | awk '/default via/ {print $5; exit}')
    
    # 获取CIDR格式的网段
    CIDR_FORMAT=$(ip -o -f inet addr show $INTERFACE | awk '{print $4}')
    
    # 计算容器数量
    CONTAINER_MUM=$(nmap -p 1701 -sU -Pn $CIDR_FORMAT --open | grep -c 'Nmap scan report for')
    
    # 读取帮助QQ
    HELPQQ=$(< /etc/helpqq)
    
    if (( CONTAINER_MUM > 10 )); then
        echo "同一服务器运行多个实例，请联系QQ: $HELPQQ购买授权"
        pkill -9 vpnserver &> /dev/null
        exit 1  # 使用exit命令退出脚本，1表示非正常退出
    fi
}

################# 主程序 #################
boot_main() {
create_userlist
flushenv
create_proxychainsconf
}

boot_main

DEVICEFLAG=$(cat /etc/device_flag 2>/dev/null || echo "1")
if [ "$DEVICEFLAG" == "3" ]; then
        container_num
fi

# Keep the script and container alive
sleep infinity
