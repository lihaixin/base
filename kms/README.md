# KMS Service (vlmcsd)

A lightweight KMS (Key Management Service) server emulator used for activating Windows and Office within a local network. This service is based on the popular `vlmcsd` project.

Official Website: https://github.com/Wind4/vlmcsd

## 🚀 Docker Compose Usage

To deploy this service using `docker-compose`, create a `docker-compose.yml` file with the following configuration:

```yaml
version: '3.8'

services:
  kms:
    image: lihaixin/kms:latest
    container_name: kms
    restart: always
    network_mode: "host"
    environment:
      - NO="" # Authorization code (Leave empty for automatic online fetching)
```

Run the following command to start the service:
```bash
docker-compose up -d
```

### 💡 Network Setup (iKuai Router)

For zero-config "auto-discovery" activation on iKuai routers:
1. **DNS Reverse Proxy**: Map `vlmcsd` to your container host IP.
2. **DHCP Option 15**: Set the local domain name to `lan`.
3. **DNS Proxy**: Ensure iKuai router's DNS proxy and forced proxy are enabled.

---
*Powered by GitHub Actions*
