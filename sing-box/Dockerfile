FROM lihaixin/base:3.21.20260327
ENV VERSION=1.13.2
RUN apk add --no-cache wget gettext
# 安装 sing-box 二进制
RUN ARCH="$(uname -m)" && \
    if [ "$ARCH" = "x86_64" ]; then \
      SB_ARCH="amd64"; \
    elif [ "$ARCH" = "aarch64" ]; then \
      SB_ARCH="arm64"; \
    else \
      echo "Unsupported architecture: $ARCH"; exit 1; \
    fi && \
    wget -O /tmp/sing-box.tar.gz https://github.com/SagerNet/sing-box/releases/download/v${VERSION}/sing-box-${VERSION}-linux-${SB_ARCH}-musl.tar.gz && \
    tar -xzf /tmp/sing-box.tar.gz -C /tmp && \
    mv /tmp/sing-box-${VERSION}-linux-${SB_ARCH}-musl/sing-box /usr/local/bin/sing-box && \
    chmod +x /usr/local/bin/sing-box && \
    rm -rf /tmp/sing-box*

WORKDIR /etc/sing-box

ADD module /root/module 
ADD generate-tuic-cert.sh  /usr/local/bin/generate-tuic-cert.sh
ADD generate-tuic-cert-domain.sh  /usr/local/bin/generate-tuic-cert-domain.sh
ADD .bashrc /root/.bashrc
COPY run.sh /usr/local/bin/run.sh
RUN chmod +x /usr/local/bin/run.sh /usr/local/bin/generate-tuic-cert.sh

LABEL vendor="15099.net" \
      base-date="2026-3-27" \
      version="1.13.2" \
      maintainer=noreply@15099.net \
      DOCKERID=sing-box
      
ENV TZ=Asia/Shanghai
ENV DOCKERID=sing-box
ENV MODULELDIR=/root/module
ENV LOG_OUTPUT=stderr
ENV LOG_LEVEL=warn
ENV MODE_RULE=rule
ENV LDNS_ADDR=223.6.6.6 \
    DNS_ADDR=8.8.8.8 \
    DOMAIN=sg-1.15099.net \
    TYPE=server_game \
    SERVER= \
    PORT=1080 \
    USER=user \
    PASSWD=pass \
    RTYPE=direct \
    INTERFACE= \
    RSERVER=127.0.0.1 \
    RPORT=1080 \
    RUSER=ruser \
    RPASSWD=rpass \
    WGADDR=10.8.1.1/24

CMD ["/usr/local/bin/run.sh"]
