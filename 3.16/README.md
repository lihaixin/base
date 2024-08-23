## 构建镜像

```
docker buildx build --platform linux/arm64,linux/amd64  -t lihaixin/base:3.16 . --push
docker buildx build --platform linux/amd64 -t lihaixin/base:3.16 . 
docker buildx build --platform linux/arm64 -t lihaixin/base:3.16 . 
docker buildx build --platform linux/arm -t lihaixin/base:3.16 .
docker buildx build --platform linux/386 -t lihaixin/base:3.16 . 
```
## 版本

3.16.04 大更新
## 运行

```
docker pull lihaixin/base:3.16
docker stop base  && docker rm base 
docker run -itd \
--name base \
--restart=always \
lihaixin/base:3.16.03


docker pull lihaixin/base:3.16
docker stop base  && docker rm base 
docker run -itd \
--privileged \
--pid=host \
--name base \
--restart=always \
--net=host \
lihaixin/base:3.16

docker pull ikuaiapp/base:3.16.03
docker stop base  && docker rm base 
docker run -itd \
--name base \
--restart=always \
ikuaiapp/base:3.16.03


docker pull ikuaiapp/base:3.16.03
docker stop base  && docker rm base 
docker run -itd \
--privileged \
--pid=host \
--name base \
--restart=always \
--net=host \
ikuaiapp/base:3.16.03

```

## 测试

### 会员

```
TTYD=0
QQ=1505099
export QQ
ntp

TTYD=1
QQ=1505099
export TTYD QQ 
ntp
```
### 非会员
```
ntp


```
