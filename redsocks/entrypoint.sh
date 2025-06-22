#!/bin/sh

set -e

# 开启路由本地回路
sysctl -w net.ipv4.conf.all.route_localnet=1

# 添加 TPROXY 所需的策略路由表
ip rule add fwmark 1 lookup 100
ip route add local 0.0.0.0/0 dev lo table 100

# 新建 REDSOCKS 链
iptables -t mangle -N REDSOCKS || true

# 跳过本地流量
iptables -t mangle -F REDSOCKS
iptables -t mangle -A REDSOCKS -d 127.0.0.1/8 -j RETURN
iptables -t mangle -A REDSOCKS -d 224.0.0.0/4 -j RETURN
iptables -t mangle -A REDSOCKS -d 255.255.255.255/32 -j RETURN

# 跳过 redsocks 进程本身流量（如以root运行）
iptables -t mangle -A REDSOCKS -m owner --uid-owner 0 -j RETURN

# 透明代理 TCP
iptables -t mangle -A REDSOCKS -p tcp -j TPROXY --on-port 12345 --tproxy-mark 0x1/0x1

# 透明代理 UDP（DNS等流量）
# iptables -t mangle -A REDSOCKS -p udp --dport 53 -j TPROXY --on-port 5300 --tproxy-mark 0x1/0x1
iptables -t mangle -A REDSOCKS -p udp  -j TPROXY --on-port 5300 --tproxy-mark 0x1/0x1

# 应用到流量入口链
iptables -t mangle -D PREROUTING -j REDSOCKS 2>/dev/null || true
iptables -t mangle -A PREROUTING -j REDSOCKS

# 启动 redsocks
exec "$@"
