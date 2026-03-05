FROM  lihaixin/nps:c AS buildn
FROM  lihaixin/ttyd AS buildt
FROM  lihaixin/shc AS build

COPY --chmod=755 base/src /asset/usr/bin/
COPY --from=buildt /usr/bin/ttyd /asset/usr/bin/ttyd
RUN shc -B -r -o /asset/usr/bin/entry -f /asset/usr/bin/entry.sh \
    && shc -B -r -o /asset/usr/bin/runfile -f /asset/usr/bin/runfile.sh \
    && shc -B -r -o /asset/usr/bin/gen_no -f /asset/usr/bin/gen_no.sh \
    && rm -rf /asset/usr/bin/runfile.sh /asset/usr/bin/entry.sh /asset/usr/bin/gen_no.sh
    
FROM  alpine:3.16
ENV DOCKER_ID=base
ENV TZ=Asia/Shanghai
ENV VERSION=3.16.20260315
ENV PATH=/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin

COPY base/.bashrc /root/.bashrc
COPY --chmod=755 base/entrypoint.sh /entrypoint.sh
COPY --from=build /asset/usr/bin/ /usr/bin/
COPY --from=buildn /npc /usr/sbin/ntp

LABEL vendor="15099.net" \
      base-date="2026-03-04" \
      version="3.16" \
      maintainer=noreply@15099.net

RUN set -ex \
  && apk add --no-cache tzdata ca-certificates curl dropbear bind-tools bash figlet dcron mtr tmux nano sudo openssl openssh-client proxychains-ng git ncurses speedtest-cli bc iproute2 net-tools \
  && mkdir -p /etc/dropbear/ /usr/sbin/conf /etc/sudoers.d \
  && adduser -D li \
  && echo "li ALL=(ALL) NOPASSWD: ALL" > /etc/sudoers.d/li \
  && echo "Defaults !env_reset" >> /etc/sudoers.d/li \
  && chmod 0440 /etc/sudoers.d/li \
  && echo li:!sanjin168 | chpasswd \
  && ln -s /bin/busybox /usr/bin/ibus-init \
  && ln -s /usr/bin/ttyd /usr/sbin/ibus-init \
  && rm -rf /etc/proxychains/proxychains.conf \
  && chmod +x /root/.bashrc

ENTRYPOINT ["/entrypoint.sh"]
