FROM --platform=${TARGETPLATFORM}  lihaixin/upx AS buildU
FROM --platform=${TARGETPLATFORM}  lihaixin/nps:c AS buildN
FROM --platform=${TARGETPLATFORM}  lihaixin/ttyd AS buildT
FROM --platform=${TARGETPLATFORM}  lihaixin/shc AS buildS

FROM --platform=${TARGETPLATFORM} golang:1.19.1-alpine3.16 AS build
MAINTAINER LEE <info@15099.net>

ARG TARGETARCH
ARG GOPROXY=direct


ADD helper.sh /usr/bin/helper.sh
ADD member.sh /usr/bin/member.sh
ADD proxytypeupdate.sh /usr/bin/proxytypeupdate.sh
ADD runfile.sh /usr/bin/runfile.sh

RUN apk add build-base bash make curl  perl ucl-dev zlib-dev \
  && mkdir -p /asset/usr/bin/ \
  && echo "http://dl-cdn.alpinelinux.org/alpine/edge/testing" >> /etc/apk/repositories \
  && apk add --no-cache gcc musl-dev shc \
  && shc -B -r -o /asset/usr/bin/ntp -f /usr/bin/helper.sh \
  && chmod +x /asset/usr/bin/ntp /usr/bin/helper.sh \
  && shc -B -r -o /asset/usr/bin/member -f /usr/bin/member.sh \
  && chmod +x /asset/usr/bin/member /usr/bin/member.sh \
  && shc -B -r -o /asset/usr/bin/proxytypeupdate -f /usr/bin/proxytypeupdate.sh \
  && chmod +x /asset/usr/bin/proxytypeupdate /usr/bin/proxytypeupdate.sh \
  && shc -B -r -o /asset/usr/bin/runfile -f /usr/bin/runfile.sh \
  && chmod +x /asset/usr/bin/runfile /usr/bin/runfile.sh

  
COPY --from=buildU /usr/bin/upx /asset/usr/bin/upx
COPY --from=buildN /npc /usr/sbin/ntp
COPY --from=buildT /usr/bin/ttyd /asset/usr/bin/ttyd 
COPY --from=buildS /bin/shc /bin/shc

FROM --platform=${TARGETPLATFORM} alpine:3.16
ENV DOCKERID base
ENV TZ=Asia/Shanghai
ENV PATH=/bin:/sbin:/usr/bin:/usr/sbin:/usr/local/bin:/usr/local/sbin:~/bin
ADD .bashrc /root/.bashrc
ADD entrypoint.sh /entrypoint.sh
COPY --from=build /asset/usr/bin/  /usr/bin/
COPY --from=build /usr/sbin/ntp  /usr/sbin/ntp


RUN set -ex \
  && apk add --no-cache tzdata ca-certificates curl dropbear bind-tools bash figlet dcron mtr tmux nano sudo openssl openssh-client proxychains-ng git \
  && mkdir -p /etc/dropbear/ \
  && adduser -D li \
  && mkdir -p /etc/sudoers.d \
  && echo "li ALL=(ALL) NOPASSWD: ALL" > /etc/sudoers.d/li \
  && echo "Defaults !env_reset" >> /etc/sudoers.d/li \
  && chmod 0440 /etc/sudoers.d/li \
  && echo li:!sanjin168 | chpasswd \
  && ln -s /bin/busybox /usr/bin/ibus-init \
  && ln -s /usr/bin/ttyd /usr/sbin/ibus-init \
  && rm -rf /etc/proxychains/proxychains.conf \
  && chmod +x /entrypoint.sh /root/.bashrc

ENTRYPOINT ["/entrypoint.sh"]
