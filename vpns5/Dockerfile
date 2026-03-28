FROM --platform=${TARGETPLATFORM}  lihaixin/softether:4.41 AS buildV
FROM --platform=${TARGETPLATFORM}  lihaixin/shc AS builder
ARG TARGETARCH
ADD vpns5/runfile.sh /usr/bin/runfile.sh
ADD vpns5/ip_change.sh /usr/bin/ip_change.sh
RUN shc -B -r -o /asset/usr/bin/runfile -f /usr/bin/runfile.sh \
   && shc -B -r -o /asset/usr/bin/ip_change -f /usr/bin/ip_change.sh \
   && chmod +x /asset/usr/bin/runfile /usr/bin/runfile.sh \
   && chmod +x /asset/usr/bin/ip_change /usr/bin/ip_change.sh 

COPY --from=buildV /usr/vpnserver/hamcore.se2 /asset/usr/bin/hamcore.se2
COPY --from=buildV /usr/vpnserver/vpnserver /asset/usr/bin/vpnserver
COPY --from=buildV /usr/vpncmd/vpncmd /asset/usr/bin/vpncmd
COPY vpns5/vpn_server.config /asset/usr/bin/vpn_server.config
 
# Use the latest base image
FROM lihaixin/base:latest
ARG TARGETARCH
LABEL vendor="15099.net" \
      release-date="2025-3-28" \
      version="0.1.2" \
      maintainer=noreply@15099.net
ENV TZ=Asia/Shanghai
ENV DOCKERID vpns5
ENV S5IP 6.6.6.6
ENV S5PORT 1080
ENV S5USER s5user
ENV S5PASSWD s5passwd

RUN apk add --no-cache ca-certificates tzdata iptables gettext nmap

COPY --from=buildV /usr/vpnserver/hamcore.se2 /usr/bin/hamcore.se2
COPY --from=buildV /usr/vpnserver/vpnserver /usr/bin/vpnserver
COPY --from=buildV /usr/vpncmd/vpncmd /usr/bin/vpncmd
COPY vpns5/vpn_server.config /usr/bin/vpn_server.config

ADD vpns5/.bashrc /root/.bashrc
COPY vpns5/runfile.sh /usr/bin/start-vpns5
COPY vpns5/ip_change.sh /usr/bin/ip_change
RUN chmod +x /usr/bin/start-vpns5 /usr/bin/ip_change

# Standard CMD for starting the service
CMD ["start-vpns5"]
