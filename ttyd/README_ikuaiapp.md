# ttyd Docker Image (iKuaiApp)

Share your terminal over the web.

This Docker image is maintained for the iKuaiApp ecosystem, providing an automated build of [tsl0922/ttyd](https://github.com/tsl0922/ttyd).

## Usage

```bash
docker run -d --name ttyd -p 7681:7681 ikuaiapp/ttyd:latest
```

Visit `http://localhost:7681` in your browser.

## Built With
- Base Image: `lihaixin/base`
- GitHub Actions automated multi-architecture pipeline (`amd64`, `arm64`).
