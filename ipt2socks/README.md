## 修改日志
2025-6-22 
1. 添加按照cpu线程数启动进程
2. 修改 realm/ipt2socks/dns2tcp 的本地流量不会被再次代理
3. 配置代理IP为数字时，也通过realm转发udp数据到本地，减少链接数，降低cpu占用率
2025-6-25
1. 调整日志输出到docker logs里，不在写入文件，减少大量容器时，磁盘读写性能

![image.png](https://raw.githubusercontent.com/lihaixin/dockerfile/master/stacks/ipt2socks/ipt2socks.jpg)

## compose部署

```
services:                                                                     
 vwan:                                                                        
    image: "lihaixin/ipt2socks"                                                
    restart: unless-stopped                                                                
    privileged: true                                                           
    environment:
      "NO": "9999202703300022001"
      "S5IP": "6.6.6.6"                                                          # 落地socks5代理IP 【*】
      "S5PORT": "10800"                                                          # 落地socks5代理端口【*】
      "S5USER": "user"                                                           # 落地socks5代理账号【*】
      "S5PASSWD": "password"                                                     # 落地socks5代理密码【*】
      "DNS": "8.8.8.8"                                                           # 代理DNS地址，国内代理填写223.5.5.5 海外代理填写8.8.8.8
      
    networks:
      vlan:
        ipv4_address: "172.19.0.2"                                               # 修改不同的IP【*】
networks:
  vlan:
    external: true
```
