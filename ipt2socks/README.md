# ipt2socks - Redirect iptables traffic to SOCKS5 proxy

[ipt2socks](https://github.com/zfl9/ipt2socks) is a utility to redirect network traffic from `iptables` or `nftables` to a SOCKS5 proxy. It's useful for building a transparent proxy server.

Official Website: https://github.com/zfl9/ipt2socks

## 🚀 Docker Compose Usage

To deploy this service using `docker-compose` with VLAN network support:

```yaml
version: '3.8'

services:
  ipt2socks:
    image: lihaixin/ipt2socks:latest
    container_name: ipt2socks
    restart: always
    privileged: true
    environment:
      - NO="" # Authorization code (Leave empty for automatic online fetching)
      - S5IP=6.6.6.6       # SOCKS5 proxy IP
      - S5PORT=1080       # SOCKS5 proxy port
      - S5USER=user       # SOCKS5 proxy username
      - S5PASSWD=password # SOCKS5 proxy password
      - DNS=8.8.8.8       # DNS address for redirection
    networks:
      vlan:
        ipv4_address: 172.19.0.2

networks:
  vlan:
    external: true
```

Run the following command to start the service:
```bash
docker-compose up -d
```

---
*Powered by GitHub Actions*
