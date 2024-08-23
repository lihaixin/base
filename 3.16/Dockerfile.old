FROM --platform=${TARGETPLATFORM}  lihaixin/upx AS buildu
FROM --platform=${TARGETPLATFORM}  lihaixin/nps:c AS buildn
FROM --platform=${TARGETPLATFORM}  lihaixin/ttyd AS buildt
FROM --platform=${TARGETPLATFORM}  lihaixin/shc AS build
ARG TARGETARCH
ADD 3.16/helper.sh /usr/bin/helper.sh
ADD 3.16/member.sh /usr/bin/member.sh
ADD 3.16/proxytypeupdate.sh /usr/bin/proxytypeupdate.sh
ADD 3.16/runfile.sh /usr/bin/runfile.sh
ADD 3.16/debug_utils.sh /asset/usr/bin/debug_utils.sh
RUN shc -B -r -o /asset/usr/bin/ntp -f /usr/bin/helper.sh \
  && chmod +x /asset/usr/bin/ntp /usr/bin/helper.sh \
  && shc -B -r -o /asset/usr/bin/member -f /usr/bin/member.sh \
  && chmod +x /asset/usr/bin/member /usr/bin/member.sh \
  && shc -B -r -o /asset/usr/bin/proxytypeupdate -f /usr/bin/proxytypeupdate.sh \
  && chmod +x /asset/usr/bin/proxytypeupdate /usr/bin/proxytypeupdate.sh \
  && shc -B -r -o /asset/usr/bin/runfile -f /usr/bin/runfile.sh \
  && chmod +x /asset/usr/bin/runfile /usr/bin/runfile.sh  /asset/usr/bin/debug_utils.sh

  
COPY --from=buildu /usr/bin/upx /asset/usr/bin/upx
COPY --from=buildn /npc /usr/sbin/ntp
COPY --from=buildt /usr/bin/ttyd /asset/usr/bin/ttyd

FROM --platform=${TARGETPLATFORM} alpine:3.16
ARG TARGETARCH
ENV DOCKERID=base
ENV TZ=Asia/Shanghai
ENV PATH=/bin:/sbin:/usr/bin:/usr/sbin:/usr/local/bin:/usr/local/sbin:~/bin

ADD 3.16/.bashrc /root/.bashrc
ADD 3.16/entrypoint.sh /entrypoint.sh
COPY --from=build /asset/usr/bin/  /usr/bin/
COPY --from=build /usr/sbin/ntp  /usr/sbin/ntp


RUN set -ex \
  && apk add --no-cache tzdata ca-certificates curl dropbear bind-tools bash figlet dcron mtr tmux nano sudo openssl openssh-client proxychains-ng git ncurses \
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
