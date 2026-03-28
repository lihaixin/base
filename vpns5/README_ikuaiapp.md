# vpns5 - SOCKS5 转 L2TP VPN 网关

默认爱快提供多种传统 VPN 客户端方式接入、扩充落地 IP 数量、但不提供 socks5 客户端、此容器通过 socks5 转 L2TP 协议转化、实现爱快也能用 socks5、容器里提供详细指引。

官方项目地址：https://hub.docker.com/r/ikuaiapp/vpns5

## 🚀 Docker Compose 使用示例

推荐使用 `docker-compose` 进行部署和管理：

```yaml
version: '3.8'

services:
  vpns5:
    image: ikuaiapp/vpns5:latest
    container_name: vpns5
    restart: always
    privileged: true
    environment:
      - NO="" # 授权码 (留空则由系统在线自动获取)
      - S5IP=6.6.6.6       # 落地 SOCKS5 代理 IP
      - S5PORT=1080       # 落地 SOCKS5 代理端口
      - S5USER=user       # 落地 SOCKS5 代理账号
      - S5PASSWD=password # 落地 SOCKS5 代理密码
    # networks:
    #   vlan:
    #     ipv4_address: 172.19.0.10
```

---

## 📖 详细操作指南
