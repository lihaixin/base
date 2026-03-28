# Build Stage: Get SoftEther binaries
FROM --platform=${TARGETPLATFORM} lihaixin/softether:4.41 AS buildV

# Final Stage: Use the latest base image
FROM lihaixin/base:latest

# Install necessary runtime packages, including support for legacy OpenSSL 1.1 needed by SoftEther binaries
RUN echo "http://dl-cdn.alpinelinux.org/alpine/v3.16/main" >> /etc/apk/repositories && \
    apk add --no-cache ca-certificates tzdata iptables gettext nmap proxychains-ng \
    readline ncurses-libs openssl libcap libcrypto1.1 libssl1.1

ENV S5IP=6.6.6.6
ENV S5PORT=1080
ENV S5USER=s5user
ENV S5PASSWD=s5passwd

COPY --from=buildV /usr/vpnserver/hamcore.se2 /usr/bin/hamcore.se2
COPY --from=buildV /usr/vpnserver/vpnserver /usr/bin/vpnserver
COPY --from=buildV /usr/vpncmd/vpncmd /usr/bin/vpncmd
COPY vpns5/vpn_server.config /usr/bin/vpn_server.config

ADD vpns5/.bashrc /root/.bashrc
COPY vpns5/start-vpns5.sh /usr/bin/start-vpns5
COPY vpns5/ip_change.sh /usr/bin/ip_change
RUN chmod +x /usr/bin/start-vpns5 /usr/bin/ip_change /usr/bin/vpnserver /usr/bin/vpncmd

# Standard CMD for starting the service
CMD ["start-vpns5"]
