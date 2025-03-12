FROM --platform=${TARGETPLATFORM}  lihaixin/softether:4.41 AS buildV
FROM --platform=${TARGETPLATFORM}  lihaixin/shc AS builder
ARG TARGETARCH
ADD vpns5/runfile.sh /usr/bin/runfile.sh

RUN shc -B -r -o /asset/usr/bin/runfile -f /usr/bin/runfile.sh \
   && chmod +x /asset/usr/bin/runfile /usr/bin/runfile.sh

COPY --from=buildV /usr/vpnserver/hamcore.se2 /asset/usr/bin/hamcore.se2
COPY --from=buildV /usr/vpnserver/vpnserver /asset/usr/bin/vpnserver
COPY --from=buildV /usr/vpncmd/vpncmd /asset/usr/bin/vpncmd
COPY --from=buildV /usr/vpnserver/vpn_server.config /asset/usr/bin/vpn_server.config

   
FROM ikuaiapp/base:3.16
LABEL org.softether.source="https://github.com/SoftEtherVPN/SoftEtherVPN_Stable"
ARG TARGETARCH

ENV TZ=Asia/Shanghai
ENV DOCKERID vpns5
ENV S5IP 6.6.6.6
ENV S5PORT 1080
ENV S5USER luser
ENV S5PASSWD lpass



RUN apk add --no-cache ca-certificates tzdata iptables gettext proxychains-ng subversion nmap
COPY --from=builder /asset/usr/bin/ /usr/bin/


ADD vpns5/.bashrc /root/.bashrc
COPY vpns5/entrypoint.sh /entrypoint.sh
RUN chmod +x /entrypoint.sh

ENTRYPOINT ["/entrypoint.sh"]
