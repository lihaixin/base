## 构建镜像

```
docker buildx build --platform linux/arm64,linux/amd64 -t lihaixin/base:3.15 . --push

docker buildx build --platform linux/amd64  -t lihaixin/base:3.15 .
docker buildx build --platform linux/arm64  -t lihaixin/base:3.15 .
```


```
docker pull lihaixin/base:3.15
docker stop base  && docker rm base 
docker run -itd \
--name base \
--restart=always \
--net=host \
lihaixin/base:3.15
```

## 用法

### 服务器端

#### nps

[nps-us](https://us.testsanjin.ga:8086)  [nps-hk](https://hk.testsanjin.ga:8086)  [nps-kr](https://kr.testsanjin.ga:8086) [nps-jp](https://jp.testsanjin.ga:8086) [nps-ru](https://ru.testsanjin.ga:8086)

```
version: "3.7"
services:
  nps:
    image: lihaixin/nps:latest
    container_name: nps
    hostname: nps
    restart: unless-stopped
    network_mode: "host"
    privileged: true
    volumes:
      - npsconf:/conf
      - /etc/cert:/etc/cert
    environment:
      - QQ=15050999
      - MODE=tcp
      - NPC=0
      - HTTP_PROXY_PORT=86
      - HTTPS_PROXY_PORT=446
      - WEB_PORT=8086
      - BRIDGE_PORT=8024
      - ALLOW_POSTS=53,21001-22000,11001-12000
      - DOMAIN=15099.net
      - HOSTNAME=kr2
      - PUBLIC_VKEY=12345678
      - WEB_PASSWORD=lihxlinux
volumes:
  npsconf:
```

### 客户端设置

```
域名解析：
txt:qq.15099.net  开启联系QQ
txt: $DOCKERID.15099.net  显示容器通知信息

NFC 服务从 npstxt.15099.net 获取，使用testsanjin.ga域名 默认所有的容器开启NFC服务（自动连接），开启SSH服务（端口：22622 ，密码：`hostid`）



```
