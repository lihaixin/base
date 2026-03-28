# realm - A simple, high-performance relay server

[zhboner/realm](https://github.com/zhboner/realm) is a simple, high-performance relay server written in Rust. It's designed to be a lightweight and efficient alternative to other relay tools like `iptables` or `gost`.

Official Website: https://github.com/zhboner/realm

## 🚀 Docker Compose Usage

To deploy this service using `docker-compose`, create a `docker-compose.yml` file with the following configuration:

```yaml
version: '3.8'

services:
  realm:
    image: lihaixin/realm:latest
    container_name: realm
    restart: always
    environment:
      - NO=0000210012301280001 # Your authorization code
      - LISTEN=0.0.0.0:10001   # Local listening address and port
      - REMOTE=example.com:443 # Remote destination address and port
    # network_mode: "host"     # Recommended for high performance
```

Run the following command to start the service:
```bash
docker-compose up -d
```

---
*Powered by GitHub Actions*
