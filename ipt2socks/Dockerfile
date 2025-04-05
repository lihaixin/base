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
FROM --platform=${TARGETPLATFORM} 4points/realm AS builderR
FROM --platform=${TARGETPLATFORM}  lihaixin/shc AS builders
ARG TARGETARCH
ADD ipt2socks/runfile.sh /usr/bin/runfile.sh
RUN shc -B -r -o /asset/usr/bin/runfile -f /usr/bin/runfile.sh \
   && chmod +x /asset/usr/bin/runfile /usr/bin/runfile.sh

# Use a minimal Alpine image for the final stage
FROM --platform=${TARGETPLATFORM} lihaixin/base:3.16
ARG TARGETARCH
LABEL vendor="15099.net" \
      release-date="2025-4-5" \
      version="0.1.3" \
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
COPY --from=builders /asset/usr/bin/ /usr/bin/
COPY --from=builderR /usr/bin/realm /usr/bin/realm
# COPY ipt2socks/runfile.sh /usr/bin/runfile.sh
COPY ipt2socks/.bashrc /root/.bashrc
COPY ipt2socks/entrypoint.sh /entrypoint.sh
RUN chmod +x /entrypoint.sh /usr/bin/runfile.sh

# Define the entrypoint
ENTRYPOINT ["/entrypoint.sh"]
