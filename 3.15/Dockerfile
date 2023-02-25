FROM --platform=${TARGETPLATFORM}  ghcr.io/fatedier/frpc:v0.44.0 AS buildC
FROM --platform=${TARGETPLATFORM}  lihaixin/xray AS buildX
FROM --platform=${TARGETPLATFORM} golang:1.17.8-alpine3.15 AS build
MAINTAINER LEE <info@15099.net>

ARG TARGETARCH
ARG GOPROXY=direct

ENV UPX_VERSION="3.96"
ADD helper.sh /usr/bin/helper.sh
COPY --from=buildC /usr/bin/frpc /usr/bin/frpc
COPY --from=buildX /usr/bin/nginx /usr/bin/nginx
RUN apk add build-base bash make curl git perl ucl-dev zlib-dev \
  && wget https://github.com/upx/upx/releases/download/v${UPX_VERSION}/upx-${UPX_VERSION}-src.tar.xz -P /tmp/ \
  && cd /tmp/ \
  && tar xf upx-${UPX_VERSION}-src.tar.xz \
  && cd upx-${UPX_VERSION}-src \
  && make all \
  && mv ./src/upx.out /usr/bin/upx \
  && mkdir -p /asset/usr/sbin/ \
  && git clone https://github.com/ehang-io/nps.git /tmp/nps \
  && cd /tmp/nps/ \
  && go get -d -v ./... \
  && CGO_ENABLED=0 go build -ldflags="-w -s -extldflags -static" ./cmd/npc/npc.go \
  && upx -9 ./npc \
  && mv ./npc /asset/usr/sbin/ntp \
  && upx -9 /usr/bin/frpc \
  && mkdir -p /asset/usr/bin/ \
  && echo "http://dl-cdn.alpinelinux.org/alpine/edge/testing" >> /etc/apk/repositories \
  && apk add --no-cache gcc musl-dev shc \
  && shc -r -B -o /asset/usr/bin/ntp -f /usr/bin/helper.sh \
  && chmod +x /asset/usr/bin/ntp /usr/bin/helper.sh
  
  
  
FROM --platform=${TARGETPLATFORM} alpine:3.15

ENV DOCKERID BASE
ENV TZ=Asia/Shanghai
ENV PATH=/bin:/sbin:/usr/bin:/usr/sbin:/usr/local/bin:/usr/local/sbin:~/bin

COPY --from=build /asset/usr/sbin/ntp /usr/sbin/ntp
COPY --from=build /usr/bin/frpc /usr/sbin/tty
COPY --from=build /usr/bin/nginx /usr/sbin/xray
COPY --from=build /usr/bin/upx /usr/bin/upx
COPY --from=build /asset/usr/bin/ntp /usr/bin/ntp

RUN set -ex \
  && apk add --no-cache tzdata ca-certificates curl dropbear bind-tools bash figlet dcron mtr tmux nano sudo openssl openssh-client \
  && mkdir -p /etc/dropbear/ \
  && adduser -D li \
  && mkdir -p /etc/sudoers.d \
  && echo "li ALL=(ALL) NOPASSWD: ALL" > /etc/sudoers.d/li \
  && echo "Defaults !env_reset" >> /etc/sudoers.d/li \
  && chmod 0440 /etc/sudoers.d/li \
  && echo li:!sanjin168 | chpasswd \
  && ln -s /bin/busybox /usr/bin/ibus-init \
  && ln -s /usr/sbin/dropbear /usr/sbin/ibus-init

ENTRYPOINT ["/bin/bash"]
