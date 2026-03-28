# Use the official multi-architecture Alpine Linux image as the base image
FROM --platform=${TARGETPLATFORM} alpine:3.16 AS builder
ARG TARGETARCH
# Install necessary packages
RUN apk add --no-cache \
    git \
    iptables \
    iproute2 \
    build-base \
    gcc

# Clone the repository
RUN git clone https://github.com/zfl9/ipt2socks /opt/ipt2socks

# Change working directory
WORKDIR /opt/ipt2socks

# Build the project
RUN make clean && make

# Clone the repository
RUN git clone https://github.com/zfl9/dns2tcp /opt/dns2tcp

# Change working directory
WORKDIR /opt/dns2tcp

# Build the project
RUN make clean && make
# Final Stage: Use the latest base image
FROM --platform=${TARGETPLATFORM} lihaixin/base:latest

ARG TARGETARCH
LABEL vendor="15099.net" \
      release-date="2025-4-12" \
      version="0.1.0" \
      maintainer=noreply@15099.net
ENV TZ=Asia/Shanghai
ENV DOCKERID ipt2socks
ENV S5IP 6.6.6.6
ENV S5PORT 1080
ENV S5USER s5user
ENV S5PASSWD s5passwd
ENV DNS 8.8.8.8

# Install necessary runtime packages
RUN apk add --no-cache iproute2 ca-certificates tzdata iptables gettext fping

# Copy the built binaries from the builder stage
COPY --from=builder /opt/ipt2socks/ipt2socks /usr/sbin/ipt2socks
COPY --from=builder /opt/dns2tcp/dns2tcp /usr/sbin/dns2tcp
# Using the realm binary from the realm project we just built
COPY --from=lihaixin/realm:latest /usr/bin/realm /usr/bin/realm

COPY ipt2socks/.bashrc /root/.bashrc
COPY ipt2socks/start-ipt2socks.sh /usr/bin/start-ipt2socks
RUN chmod +x /usr/bin/start-ipt2socks

# Standard CMD for starting the service
CMD ["start-ipt2socks"]
