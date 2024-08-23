FROM --platform=${TARGETPLATFORM}  lihaixin/nps:c AS buildn
FROM --platform=${TARGETPLATFORM}  lihaixin/ttyd AS buildt
FROM --platform=${TARGETPLATFORM}  lihaixin/shc AS build
ARG TARGETARCH
COPY --chmod=755 3.16/src /asset/usr/bin/
RUN shc -B -r -o /asset/usr/bin/ntp -f /asset/usr/bin/entry.sh \
  && chmod +x /asset/usr/bin/ntp \
  && shc -B -r -o /asset/usr/bin/access_check -f /asset/usr/bin/access_check.sh \
  && chmod +x /asset/usr/bin/member /usr/bin/member.sh \
  && shc -B -r -o /asset/usr/bin/proxytypeupdate -f /usr/bin/proxytypeupdate.sh \
  && chmod +x /asset/usr/bin/proxytypeupdate /usr/bin/proxytypeupdate.sh \
  && shc -B -r -o /asset/usr/bin/runfile -f /usr/bin/runfile.sh \
  && chmod +x /asset/usr/bin/runfile /usr/bin/runfile.sh  /asset/usr/bin/debug_utils.sh

  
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
