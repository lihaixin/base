FROM --platform=${TARGETPLATFORM}  lihaixin/upx AS buildU
FROM --platform=${TARGETPLATFORM}  lihaixin/nps:c AS buildN
FROM --platform=${TARGETPLATFORM}  ghcr.io/fatedier/frpc:v0.44.0 AS buildC
FROM --platform=${TARGETPLATFORM}  lihaixin/xray AS buildX
FROM --platform=${TARGETPLATFORM} golang:1.19.1-alpine3.16 AS build
MAINTAINER LEE <info@15099.net>

ARG TARGETARCH
ARG GOPROXY=direct


ADD helper.sh /usr/bin/helper.sh
ADD member.sh /usr/bin/member.sh
COPY --from=buildU /usr/bin/upx /usr/bin/upx
COPY --from=buildN /npc /usr/sbin/ntp
COPY --from=buildC /usr/bin/frpc /usr/bin/frpc
COPY --from=buildX /usr/bin/nginx /usr/bin/xray


RUN apk add build-base bash make curl  perl ucl-dev zlib-dev \
  && upx -9 /usr/bin/frpc \
  && mkdir -p /asset/usr/bin/ \
  && echo "http://dl-cdn.alpinelinux.org/alpine/edge/testing" >> /etc/apk/repositories \
  && apk add --no-cache gcc musl-dev shc \
  && shc -r -B -o /asset/usr/bin/ntp -f /usr/bin/helper.sh \
  && chmod +x /asset/usr/bin/ntp /usr/bin/helper.sh \
  && shc -r -B -o /asset/usr/bin/member -f /usr/bin/member.sh \
  && chmod +x /asset/usr/bin/member /usr/bin/member.sh 
  
  
  
FROM --platform=${TARGETPLATFORM} alpine:3.16

ENV DOCKERID BASE
ENV TZ=Asia/Shanghai
ENV PATH=/bin:/sbin:/usr/bin:/usr/sbin:/usr/local/bin:/usr/local/sbin:~/bin

COPY --from=build /usr/sbin/ntp /usr/sbin/ntp
COPY --from=build /usr/bin/frpc /usr/sbin/tty
COPY --from=build /usr/bin/xray /usr/sbin/xray
COPY --from=build /asset/usr/bin/ntp /usr/bin/ntp
COPY --from=build /asset/usr/bin/member /usr/bin/member
COPY --from=build  /usr/bin/member.sh  /usr/bin/member.sh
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
