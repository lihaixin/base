#!/bin/sh

# 开启路由本地回路
sysctl -w net.ipv4.conf.all.route_localnet=1

# 添加 TPROXY 所需的策略路由表
ip rule add fwmark 1 lookup 100
ip route add local 0.0.0.0/0 dev lo table 100

# 跳过本地流量和 redsocks 自身流量
iptables -t mangle -N REDSOCKS

# 跳过本地流量
iptables -t mangle -A REDSOCKS -d 127.0.0.1/8 -j RETURN
iptables -t mangle -A REDSOCKS -d 224.0.0.0/4 -j RETURN
iptables -t mangle -A REDSOCKS -d 255.255.255.255/32 -j RETURN

# 跳过 redsocks 进程本身流量（假设redsocks运行在root，若用其他用户，需替换UID）
iptables -t mangle -A REDSOCKS -m owner --uid-owner 0 -j RETURN

# 透明代理 TCP
iptables -t mangle -A REDSOCKS -p tcp -j TPROXY --on-port 12345 --tproxy-mark 0x1/0x1

# 透明代理 UDP（包含DNS等UDP流量）
iptables -t mangle -A REDSOCKS -p udp --dport 53 -j TPROXY --on-port 5300 --tproxy-mark 0x1/0x1

# 应用到流量入口链
iptables -t mangle -A PREROUTING -j REDSOCKS

# 启动redsocks
exec "$@"
