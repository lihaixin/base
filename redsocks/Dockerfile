FROM alpine:latest

RUN apk add --no-cache redsocks iptables iproute2

COPY redsocks.conf /etc/redsocks.conf

CMD ["redsocks", "-c", "/etc/redsocks.conf", "-p", "/var/run/redsocks.pid"]
