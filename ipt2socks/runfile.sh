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

start_realm() {
    # Check if S5IP is an IP address or a domain name
    if echo "$S5IP" | grep -q -E '^[0-9]+\.[0-9]+\.[0-9]+\.[0-9]+$'; then
        echo "S5IP is an IP address: $S5IP"
        realm -u -l 0.0.0.0:$S5PORT -r $S5IP:$S5PORT 2>&1 | tee /var/log/realm.log &
        S5IP="127.0.0.1"
        echo "S5IP is now set to: $S5IP"
    else
        echo "S5IP is a domain name: $S5IP"
        realm -u -l 0.0.0.0:$S5PORT -r $S5IP:$S5PORT 2>&1 | tee /var/log/realm.log &
        S5IP="127.0.0.1"
        echo "S5IP is now set to: $S5IP"
    fi
}

start_ipt2socks() {
    # ss-libev 3.3.5+ support `-T` option
    CPU_NUM=$(nproc)
    if [ -z "$S5USER" ]; then
        ipt2socks -4 -s $S5IP -p $S5PORT -j $CPU_NUM -r -w -W 2>&1 | tee /var/log/ipt2socks.log &
    else
        ipt2socks -4 -s $S5IP -p $S5PORT -a $S5USER -k $S5PASSWD -j $CPU_NUM -r -w -W 2>&1 | tee /var/log/ipt2socks.log &
    fi
    dns2tcp -L "0.0.0.0#5353" -R "$DNS#53" 2>&1 | tee /var/log/dns2tcp.log &
}

start_iptables() {
    ##################### SSREDIR #####################
    iptables -t mangle -N SSREDIR

    # connection-mark -> packet-mark
    iptables -t mangle -A SSREDIR -j CONNMARK --restore-mark
    iptables -t mangle -A SSREDIR -m mark --mark 0x2333 -j RETURN

    # ignore traffic to ss-server
    # iptables -t mangle -A SSREDIR -p tcp -d $S5IP --dport $S5PORT -j RETURN
    # iptables -t mangle -A SSREDIR -p udp -d $S5IP --dport $S5PORT -j RETURN
    iptables -t mangle -A SSREDIR -p tcp --dport $S5PORT -j RETURN
    iptables -t mangle -A SSREDIR -p udp --dport $S5PORT -j RETURN
    
    # ignore traffic to reserved addresses
    # can use ipset to reduce the rule count
    iptables -t mangle -A SSREDIR -d 0.0.0.0/8          -j RETURN
    iptables -t mangle -A SSREDIR -d 10.0.0.0/8         -j RETURN
    iptables -t mangle -A SSREDIR -d 100.64.0.0/10      -j RETURN
    iptables -t mangle -A SSREDIR -d 127.0.0.0/8        -j RETURN
    iptables -t mangle -A SSREDIR -d 169.254.0.0/16     -j RETURN
    iptables -t mangle -A SSREDIR -d 172.16.0.0/12      -j RETURN
    iptables -t mangle -A SSREDIR -d 192.0.0.0/24       -j RETURN
    iptables -t mangle -A SSREDIR -d 192.0.2.0/24       -j RETURN
    iptables -t mangle -A SSREDIR -d 192.88.99.0/24     -j RETURN
    iptables -t mangle -A SSREDIR -d 192.168.0.0/16     -j RETURN
    iptables -t mangle -A SSREDIR -d 198.18.0.0/15      -j RETURN
    iptables -t mangle -A SSREDIR -d 198.51.100.0/24    -j RETURN
    iptables -t mangle -A SSREDIR -d 203.0.113.0/24     -j RETURN
    iptables -t mangle -A SSREDIR -d 224.0.0.0/4        -j RETURN
    iptables -t mangle -A SSREDIR -d 240.0.0.0/4        -j RETURN
    iptables -t mangle -A SSREDIR -d 255.255.255.255/32 -j RETURN
    iptables -t mangle -A SSREDIR -p udp --dport 53 -j RETURN
    iptables -t mangle -A SSREDIR -p tcp --dport 5353 -j RETURN
    iptables -t mangle -A SSREDIR -p udp --dport 5353 -j RETURN

    # mark the first packet of the connection
    iptables -t mangle -A SSREDIR -p tcp --syn                      -j MARK --set-mark 0x2333
    iptables -t mangle -A SSREDIR -p udp -m conntrack --ctstate NEW -j MARK --set-mark 0x2333

    # packet-mark -> connection-mark
    iptables -t mangle -A SSREDIR -j CONNMARK --save-mark

    ##################### OUTPUT #####################
    # proxy outbound traffic from local host
    iptables -t mangle -A OUTPUT -p tcp -m addrtype --src-type LOCAL ! --dst-type LOCAL -j SSREDIR
    iptables -t mangle -A OUTPUT -p udp -m addrtype --src-type LOCAL ! --dst-type LOCAL -j SSREDIR

    ##################### PREROUTING #####################
    # proxy outbound traffic from other hosts (as gateway)
    iptables -t mangle -A PREROUTING -p tcp -m addrtype ! --src-type LOCAL ! --dst-type LOCAL -j SSREDIR
    iptables -t mangle -A PREROUTING -p udp -m addrtype ! --src-type LOCAL ! --dst-type LOCAL -j SSREDIR


    # marked packet -> ss-redir:60080 (via TPROXY)
    iptables -t mangle -A PREROUTING -p tcp -m mark --mark 0x2333 -j TPROXY --on-ip 127.0.0.1 --on-port 60080
    iptables -t mangle -A PREROUTING -p udp -m mark --mark 0x2333 -j TPROXY --on-ip 127.0.0.1 --on-port 60080

    # 将目标端口53/udp 的包重定向至 dns2tcp 监听端口，实现透明 udp2tcp 转换
    iptables -t nat -A PREROUTING -p udp --dport 53 -j REDIRECT --to-ports 5353
    iptables -t mangle -A FORWARD -p udp --dport 5353 -j MARK --set-mark 0x2333
    iptables -t mangle -A FORWARD -p tcp --dport $S5PORT -j MARK --set-mark 0x2333
    iptables -t mangle -A FORWARD -p udp --dport $S5PORT -j MARK --set-mark 0x2333
    
    # iptables -t nat -A OUTPUT -p udp --dport 53 -j REDIRECT --to-ports 5353
    # iptables -t mangle -A INPUT -p udp --dport 5353 -j MARK --set-mark 0x2333
}

start_iproute2() {
    ip route add local default dev lo table 100
    ip rule  add fwmark 0x2333        table 100
}

start_resolvconf() {
    echo "nameserver $DNS" >/etc/resolv.conf
}

start_container_num() {
DEVICEFLAG=`cat /etc/deviceflag`
if [ "$DEVICEFLAG" == "0" ]; then
    # 自动检测主要网络接口
    INTERFACE=$(ip route | awk '/default via/ {print $5; exit}')
    
    # 获取CIDR格式的网段
    CIDR_FORMAT=$(ip -o -f inet addr show $INTERFACE | awk '{print $4}')
    
    # 使用 fping 扫描网段所有 IP
    fping -a -q -g $CIDR_FORMAT > /tmp/ips.txt
    
    # 统计开放 UDP 5353 端口的 IP 数量
    CONTAINER_NUM=0
    export CONTAINER_NUM
    while read -r ip; do
        if nc -z -u -v -w 1 $ip 5353 2>&1 | grep -q "open"; then
            CONTAINER_NUM=$((CONTAINER_NUM + 1))
        fi
    done < /tmp/ips.txt
    export CONTAINER_NUM
    echo "当前主机运行实例数：$CONTAINER_NUM "
    # 读取帮助QQ
    HELPQQ=$(< /etc/helpqq)
    case $CONTAINER_NUM in
        [6-9]|[1-9][0-9]*)
            echo "同一服务器运行多个实例，请联系QQ: $HELPQQ购买授权"
            pkill -9 ipt2socks &> /dev/null
            pkill -9 dns2tcp &> /dev/null
            pkill -9 realm &> /dev/null
            ;;
    esac
fi
}

start() {
echo "start ..."
start_realm
start_ipt2socks
start_iptables
start_iproute2
start_resolvconf
start_container_num
}
entry || exit 1
start
