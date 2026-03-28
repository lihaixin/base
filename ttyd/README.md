# ttyd - Share your terminal over the web

Automated Docker build for [tsl0922/ttyd](https://github.com/tsl0922/ttyd). It provides a fully-featured terminal with CJK and IME support, accessible via any modern web browser.

Official Website: https://github.com/tsl0922/ttyd

## 🚀 Docker Compose Usage

To deploy this service using `docker-compose`, create a `docker-compose.yml` file with the following configuration:

```yaml
version: '3.8'

services:
  ttyd:
    image: lihaixin/ttyd:latest
    container_name: ttyd
    restart: always
    ports:
      - "7681:7681"
    environment:
      - NO="" # Authorization code (Leave empty for automatic online fetching)
      # Optional: Set TTYD_CMD to run a specific command
      # - TTYD_CMD=tmux
```

Run the following command to start the service:
```bash
docker-compose up -d
```

---
*Powered by GitHub Actions*
