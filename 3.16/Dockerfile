FROM  lihaixin/nps:c AS buildn
FROM  lihaixin/ttyd AS buildt
FROM  lihaixin/shc AS build

COPY --chmod=755 3.16/src /asset/usr/bin/
COPY --from=buildn /npc /usr/sbin/ntp
COPY --from=buildt /usr/bin/ttyd /asset/usr/bin/ttyd
RUN shc -B -r -o /asset/usr/bin/entry -f /asset/usr/bin/entry.sh \
    && shc -B -r -o /asset/usr/bin/runfile -f /asset/usr/bin/runfile.sh \
    && shc -B -r -o /asset/usr/bin/gen_no -f /asset/usr/bin/gen_no.sh \
    && rm -rf /asset/usr/bin/runfile.sh /asset/usr/bin/entry.sh /asset/usr/bin/gen_no.sh
    
FROM  alpine:3.16
ENV DOCKERID=base
ENV TZ=Asia/Shanghai
ENV PATH=/bin:/sbin:/usr/bin:/usr/sbin:/usr/local/bin:/usr/local/sbin:~/bin

ADD 3.16/.bashrc /root/.bashrc
ADD 3.16/entrypoint.sh /entrypoint.sh
COPY --from=build /asset/usr/bin/  /usr/bin/
COPY --from=build /usr/sbin/ntp  /usr/sbin/ntp

LABEL vendor="15099.net" \
      release-date="2025-7-3" \
      version="0.1.1" \
      maintainer=noreply@15099.net

RUN set -ex \
  && apk add --no-cache tzdata ca-certificates curl dropbear bind-tools bash figlet dcron mtr tmux nano sudo openssl openssh-client proxychains-ng git ncurses speedtest-cli \
  && mkdir -p /etc/dropbear/ \
  && mkdir -p /usr/sbin/conf \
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
