FROM lihaixin/base:latest

ENV VERSION=latest

LABEL org.opencontainers.image.source="https://github.com/tsl0922/ttyd"
LABEL org.opencontainers.image.description="ttyd - Share your terminal over the web"

ARG TARGETARCH

RUN set -x && \
    if [ "$TARGETARCH" = "amd64" ]; then ARCH="x86_64"; \
    elif [ "$TARGETARCH" = "arm64" ]; then ARCH="aarch64"; \
    else ARCH="x86_64"; fi && \
    (apt-get update && apt-get install -y curl ca-certificates bash tini || apk add --no-cache curl ca-certificates bash tini || true) && \
    curl -sLo /usr/local/bin/ttyd "https://github.com/tsl0922/ttyd/releases/latest/download/ttyd.${ARCH}" && \
    chmod +x /usr/local/bin/ttyd

ENV TERM=xterm-256color
EXPOSE 7681

CMD ["sh", "-c", "ttyd -p 7681 -W ${TTYD_CMD:-bash}"]
