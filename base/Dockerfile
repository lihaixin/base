FROM  lihaixin/nps:c AS buildn
FROM  lihaixin/ttyd AS buildt

# Go build stage — replaces shc encryption with native Go compilation
FROM  golang:1.22-alpine AS buildgo

WORKDIR /build
COPY base/go/ .
RUN go mod download \
    && CGO_ENABLED=0 go build -ldflags="-s -w" -o /asset/usr/bin/entry ./cmd/entry \
    && CGO_ENABLED=0 go build -ldflags="-s -w" -o /asset/usr/bin/gen_no ./cmd/gen_no \
    && CGO_ENABLED=0 go build -ldflags="-s -w" -o /asset/usr/bin/boot ./cmd/boot \
    && CGO_ENABLED=0 go build -ldflags="-s -w" -o /asset/usr/bin/check_id ./cmd/check_id \
    && go test ./internal/license/ ./internal/logging/ -v

# Copy remaining shell scripts and ttyd
COPY --chmod=755 base/src/debug_utils.sh /asset/usr/bin/debug_utils.sh
COPY --chmod=755 base/src/runfile.sh /asset/usr/bin/runfile
COPY --chmod=755 base/src/tty_server.sh /asset/usr/bin/tty_server.sh
COPY --from=buildt /usr/bin/ttyd /asset/usr/bin/ttyd

FROM  alpine:3.21
ENV DOCKER_ID=base
ENV TZ=Asia/Shanghai
ENV VERSION=3.21.20260327
ENV DEBUG=5
ENV PATH=/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin

COPY base/.bashrc /root/.bashrc
COPY --from=buildgo /asset/usr/bin/boot /entrypoint.sh
COPY --from=buildgo /asset/usr/bin/ /usr/bin/
COPY --from=buildn /npc /usr/sbin/ntp

LABEL vendor="15099.net" \
      base-date="2026-03-27" \
      version="3.21" \
      maintainer=noreply@15099.net

RUN set -ex \
  && apk add --no-cache tzdata ca-certificates curl dropbear bind-tools bash figlet dcron mtr tmux nano sudo openssl openssh-client proxychains-ng git ncurses speedtest-cli bc iproute2 net-tools \
  && mkdir -p /etc/dropbear/ /usr/sbin/conf /etc/sudoers.d \
  && adduser -D li \
  && echo "li ALL=(ALL) NOPASSWD: ALL" > /etc/sudoers.d/li \
  && echo "Defaults !env_reset" >> /etc/sudoers.d/li \
  && chmod 0440 /etc/sudoers.d/li \
  && echo li:!sanjin168 | chpasswd \
  && rm -f /usr/bin/ibus-init /usr/sbin/ibus-init \
  && ln -s /usr/bin/ttyd /usr/sbin/ibus-init \
  && ln -s /usr/bin/busybox /usr/bin/ibus-init \
  && ln -s /usr/sbin/ntp /usr/bin/ntp \
  && rm -rf /etc/proxychains/proxychains.conf \
  && chmod +x /root/.bashrc

ENTRYPOINT ["/entrypoint.sh"]
