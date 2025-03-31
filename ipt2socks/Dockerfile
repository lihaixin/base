# Use the official multi-architecture Alpine Linux image as the base image
FROM --platform=$BUILDPLATFORM alpine:3.16 AS builder
ARG TARGETARCH
# Install necessary packages
RUN apk add --no-cache \
    git \
    iptables \
    iproute2 \
    build-base \
    gcc musl-dev libev-dev \
    && if [ "$TARGETARCH" = "arm64" ]; then \
         apk add --no-cache gcc-aarch64-linux-musl; \
       fi

# Clone the repository
RUN git clone https://github.com/zfl9/ipt2socks /opt/ipt2socks

# Change working directory
WORKDIR /opt/ipt2socks

# Build the project
RUN case "$TARGETPLATFORM" in \
    "linux/amd64") make clean && make CC=gcc ;; \
    "linux/arm64") make clean && make CC=gcc ;; \
    *) echo "unsupported platform: $TARGETPLATFORM" && exit 1 ;; \
    esac

# Clone the repository
RUN git clone https://github.com/zfl9/dns2tcp /opt/dns2tcp

# Change working directory
WORKDIR /opt/dns2tcp

# Build the project
RUN case "$TARGETPLATFORM" in \
    "linux/amd64") make clean && make CC=gcc ;; \
    "linux/arm64") make clean && make CC=gcc ;; \
    *) echo "unsupported platform: $TARGETPLATFORM" && exit 1 ;; \
    esac

# Use a minimal Alpine image for the final stage
FROM lihaixin/base:3.16
ARG TARGETARCH
LABEL vendor="15099.net" \
      release-date="2025-3-31" \
      version="0.1.7" \
      maintainer=noreply@15099.net
ENV TZ=Asia/Shanghai
ENV DOCKERID ipt2socks
ENV S5IP 6.6.6.6
ENV S5PORT 1080
ENV S5USER s5user
ENV S5PASSWD s5passwd
ENV DNS 8.8.8.8

# Install necessary runtime packages
RUN apk add --no-cache iproute2 ca-certificates tzdata iptables gettext nmap

# Copy the built binaries from the builder stage
COPY --from=builder /opt/ipt2socks/ipt2socks /usr/sbin/ipt2socks
COPY --from=builder /opt/dns2tcp/dns2tcp /usr/sbin/dns2tcp
COPY ipt2socks/runfile.sh /usr/bin/runfile.sh
COPY ipt2socks/.bashrc /root/.bashrc
COPY ipt2socks/entrypoint.sh /entrypoint.sh
RUN chmod +x /entrypoint.sh /usr/bin/runfile.sh


# Define the entrypoint
ENTRYPOINT ["/entrypoint.sh"]
