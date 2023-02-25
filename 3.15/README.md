## 构建镜像

```
docker buildx build --platform linux/arm64,linux/amd64 -t lihaixin/base:3.15 . --push

docker buildx build --platform linux/amd64  -t lihaixin/base:3.15 . --push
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
      - DOMAIN=testsanjin.ga
      - HOSTNAME=kr
      - PUBLIC_VKEY=12345678
      - WEB_PASSWORD=lihxlinux
volumes:
  npsconf:
```
#### frps

[frp-kr](https://kr.testsanjin.gq:7500/)

```
version: "3.7"
services:
  frps:
    image: lihaixin/frp:s
    container_name: frps
    hostname: frps
    restart: unless-stopped
    network_mode: "host"
    privileged: true
    volumes:
      - /etc/cert:/etc/cert                       # 调用和自签证书存放位置
    environment: 
      - QQ=15050999                               # 终端界面显示的联系方式
      - DOMAIN=testsanjin.gq                      # 你主机域名
      - HOSTNAME=kr                               # 你主机对应的主机名（标记用）
      - WEB_PORT=7500                             # 网页管理端口
      - WEB_PASSWORD=lihxlinux                    # 网页管理密码
      - TOKEN=87654321                            # 公共KEY
      - FRP_PORT=7000                             # FRP连接端口
      - FRPC=1                                    # 是否开启本机客户端连接
      - V_HTTP_PORT=87                            # http代理端口
      - V_HTTPS_PORT=447                          # https代理端口
      - ALLOW_POSTS=31001-32000                   # 程序可容许访问的端口
      - MAX_POOL_COUNT=100                        # 最大连接数
      
```
### 客户端设置

```
域名解析：
txt:qq.15099.net  开启联系QQ
txt: $DOCKERID.15099.net  显示容器通知信息

NFC 服务从 npstxt.15099.net 获取，使用testsanjin.ga域名 默认所有的容器开启NFC服务（自动连接），开启SSH服务（端口：22622 ，密码：`hostid`）
FRPC服务从 frptxt.15099.net 获取，使用testsanjin.gq域名 非中国容器开启FRPC代理服务（连接3次失败就断开）自动开启S5（账户/密码：000S5，端口动态）
XRAY服务从 proxytxt.15099.net获取，会员和中国容器且BASHPROXY开启才能给bash开启代理服务


```
