## 修改日志
2025-6-22 
1. 添加按照cpu线程数启动进程
2. 修改 realm/ipt2socks/dns2tcp 的本地流量不会被再次代理
3. 配置代理IP为数字时，也通过realm转发udp数据到本地，减少链接数，降低cpu占用率

![image.png](https://raw.githubusercontent.com/lihaixin/dockerfile/master/stacks/ipt2socks/ipt2socks.jpg)
