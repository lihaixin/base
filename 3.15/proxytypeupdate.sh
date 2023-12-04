#!/bin/sh
PATH=/bin:/sbin:/usr/bin:/usr/sbin:/usr/local/bin:/usr/local/sbin:~/bin
export PATH

AUTH_FILE=/tmp/autu_qq.txt
HELPQQ=`cat /etc/helpqq`

COUNTRY=`curl ipinfo.io/country  2>/dev/null || curl https://ipapi.co/country 2>/dev/null`
COUNTRY=`echo $COUNTRY | tr A-Z a-z`

: ${MODULEDIR:=/root}

if [ "$COUNTRY" == "cn" ]; then
HHPROXY=`dig -t txt hhproxy.nps.15099.net +short`
HHPROXY="${HHPROXY:1:${#HHPROXY}-2}"
if [ ! -f "/etc/proxychains/proxychains.conf" ]; then
cat > /etc/proxychains/proxychains.conf<< TEMPEOF
strict_chain
proxy_dns 
remote_dns_subnet 224
tcp_read_time_out 15000
tcp_connect_time_out 8000
[ProxyList]
$HHPROXY
TEMPEOF
fi
fi

if [ `grep -c $QQ $AUTH_FILE` -ne "0" ]; then
  if [ "$COUNTRY" == "cn" ]; then
    proxychains4 svn co https://github.com/lihaixin/dockerfile/trunk/stacks/$DOCKERID/module/$QQ /lighttpd/module 1> /dev/null 2>&1
  else
    svn co https://github.com/lihaixin/dockerfile/trunk/stacks/$DOCKERID/module/$QQ /lighttpd/module 1> /dev/null 2>&1
  echo " # 成功更新类型，使用<proxytype> 查看新支持类型"
else 
  echo " # 未授权的QQ，请联系：$HELPQQ 添加更多类型"
  QQ=$HELPQQ
  if [ "$COUNTRY" == "cn" ]; then
    proxychains4 svn co https://github.com/lihaixin/dockerfile/trunk/stacks/$DOCKERID/module/$QQ $MODULEDIR 1> /dev/null 2>&1
  else
    svn co https://github.com/lihaixin/dockerfile/trunk/stacks/$DOCKERID/module/$QQ $MODULEDIR 1> /dev/null 2>&1
  fi
fi 

rm -rf  $AUTH_FILE
