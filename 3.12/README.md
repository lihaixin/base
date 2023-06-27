## 构建镜像

```
docker buildx build --platform linux/arm64,linux/amd64 -t lihaixin/base:3.12 . --push

docker buildx build --platform linux/amd64  -t lihaixin/base:3.12 .
docker buildx build --platform linux/arm64  -t lihaixin/base:3.12 .
```


```
docker pull lihaixin/base:3.12
docker stop base  && docker rm base 
docker run -itd \
--name base \
--restart=always \
--net=host \
lihaixin/base:3.12
```

```
判断在base文件夹是否有授权文件，如果授权QQ有包含15050999就不启用nps服务，同时判断是否到期，到期就提醒输入QQ文件
```
