FROM --platform=${TARGETPLATFORM} alpine:3.16 AS builder
ENV VERSION=2.7.0
ARG TARGETARCH

WORKDIR /realm

RUN apk add --no-cache curl && \
    if [ "$TARGETARCH" = "arm64" ]; then \
        ARCH="aarch64"; \
    else \
        ARCH="x86_64"; \
    fi && \
    curl -L https://github.com/zhboner/realm/releases/download/v${VERSION}/realm-${ARCH}-unknown-linux-musl.tar.gz | tar xz -C /usr/bin && \
    chmod +x /usr/bin/realm

# Use a minimal Alpine image for the final stage
FROM --platform=${TARGETPLATFORM} lihaixin/base:3.16
ARG TARGETARCH
LABEL vendor="15099.net" \
      release-date="2025-4-6" \
      version="0.1.8" \
      maintainer=noreply@15099.net
ENV TZ=Asia/Shanghai
ENV DOCKERID realm
ENV TYPE realm
ENV LISTEN "0.0.0.0:10001"
ENV REMOTE "www.google.com:10001"
ENV REMOTE_TRANSPORT "ws;host=live.com;path=/chat;tls;sni=live.com;insecure"
ENV LISTEN_TRANSPORT "ws;host=live.com;path=/chat;tls;servername=live.com"

RUN apk add --no-cache iproute2 ca-certificates tzdata iptables gettext fping

COPY --from=builder /usr/bin/realm /usr/bin/realm
COPY realm/.bashrc /root/.bashrc
COPY realm/module /root/module
COPY realm/runfile.sh /usr/bin/runfile.sh
COPY realm/entrypoint.sh /entrypoint.sh
RUN chmod +x /entrypoint.sh /usr/bin/runfile.sh

# Define the entrypoint
ENTRYPOINT ["/entrypoint.sh"]
