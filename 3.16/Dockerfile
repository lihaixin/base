FROM  lihaixin/nps:c AS buildn
FROM  lihaixin/ttyd AS buildt
FROM  lihaixin/shc AS build

COPY --chmod=755 3.16/src /asset/usr/bin/
COPY --chmod=755 3.16/encrypt_sh_files.sh /usr/bin
COPY --from=buildn /npc /usr/sbin/ntp
COPY --from=buildt /usr/bin/ttyd /asset/usr/bin/ttyd
#RUN shc -B -r -o /asset/usr/bin/entry.sh -f /asset/usr/bin/entry.sh 
RUN shc -B -r -o /asset/usr/bin/online_env.sh -f /asset/usr/bin/online_env.sh
RUN shc -B -r -o /asset/usr/bin/docker_no.sh -f /asset/usr/bin/docker_no.sh
RUN shc -B -r -o /asset/usr/bin/access_check.sh -f /asset/usr/bin/access_check.sh
# RUN shc -B -r -o /asset/usr/bin/member_server.sh -f /asset/usr/bin/member_server.sh
RUN shc -B -r -o /asset/usr/bin/nps_server.sh -f /asset/usr/bin/nps_server.sh
RUN shc -B -r -o /asset/usr/bin/add_vipqq.sh -f /asset/usr/bin/add_vipqq.sh
RUN shc -B -r -o /asset/usr/bin/tty_server.sh -f /asset/usr/bin/tty_server.sh
RUN shc -B -r -o /asset/usr/bin/type_update.sh -f /asset/usr/bin/type_update.sh
    
FROM  alpine:3.16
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
