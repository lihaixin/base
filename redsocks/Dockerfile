FROM alpine:latest

RUN apk add --no-cache redsocks iptables iproute2

COPY redsocks.conf /etc/redsocks.conf
COPY entrypoint.sh /entrypoint.sh

RUN chmod +x /entrypoint.sh

ENTRYPOINT ["/entrypoint.sh"]
CMD ["redsocks", "-c", "/etc/redsocks.conf", "-p", "/var/run/redsocks.pid"]
