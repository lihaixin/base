# ttyd Docker Image (iKuaiApp)

Share your terminal over the web.

This Docker image is maintained for the iKuaiApp ecosystem, providing an automated build of [tsl0922/ttyd](https://github.com/tsl0922/ttyd).

## Usage

```bash
docker run -d --name ttyd -p 7681:7681 ikuaiapp/ttyd:latest
```

Visit `http://localhost:7681` in your browser.

## 默认执行逻辑 (Base Entrypoint Behavior)

所有的独立服务镜像，默认都会调用 `base` 镜像里的 `entry` 程序。如果需要关闭该基础 `entry` 程序的默认调用，可以通过设置环境变量 `BASE=me` 来实现：

```bash
docker run -d --name ttyd -p 7681:7681 -e BASE="me" ikuaiapp/ttyd:latest
```

## Built With
- Base Image: `lihaixin/base`
- GitHub Actions automated multi-architecture pipeline (`amd64`, `arm64`).
