#!/bin/sh
PATH=/bin:/sbin:/usr/bin:/usr/sbin:/usr/local/bin:/usr/local/sbin:~/bin
export PATH

AUTH_FILE=/tmp/autu_qq.txt
HELPQQ=`cat /etc/helpqq`

COUNTRY=`curl ipinfo.io/country  2>/dev/null || curl https://ipapi.co/country 2>/dev/null`
COUNTRY=`echo $COUNTRY | tr A-Z a-z`

SVNURL=`dig -t txt svnurl.nps.15099.net +short`
SVNURL="${SVNURL:1:${#SVNURL}-2}"

: ${MODULEDIR:=/root}

if [ ! -f "/etc/proxychains/proxychains.conf" ]; then
HHPROXY=`dig -t txt hhproxy.nps.15099.net +short`
HHPROXY="${HHPROXY:1:${#HHPROXY}-2}"
sudo cat > /etc/proxychains/proxychains.conf<< TEMPEOF
strict_chain
proxy_dns 
remote_dns_subnet 224
tcp_read_time_out 15000
tcp_connect_time_out 8000
[ProxyList]
$HHPROXY
TEMPEOF
fi

if [ `grep -c $QQ $AUTH_FILE` -ne "0" ]; then
  if [ "$COUNTRY" == "cn" ]; then
    proxychains4 svn co $SVNURL/$DOCKERID/module/$QQ $MODULEDIR 1> /dev/null 2>&1
  else
    svn co $SVNURL/$DOCKERID/module/$QQ $MODULEDIR 1> /dev/null 2>&1
  fi
  echo " # 成功更新类型，使用<proxytype> 查看新支持类型"
fi

if [ `grep -c $QQ $AUTH_FILE` -eq "0" ]; then
  QQ=$HELPQQ
  if [ "$COUNTRY" == "cn" ]; then
    proxychains4 svn co $SVNURL/$DOCKERID/module/$QQ $MODULEDIR 1> /dev/null 2>&1
  else
    svn co $SVNURL/$DOCKERID/module/$QQ $MODULEDIR 1> /dev/null 2>&1
  fi
   echo " # 未授权的QQ，请联系：$HELPQQ 添加更多类型"
fi 

