#!/bin/sh
PATH=/bin:/sbin:/usr/bin:/usr/sbin:/usr/local/bin:/usr/local/sbin:~/bin
export PATH

AUTH_FILE=/tmp/autu_qq.txt
HELPQQ=`cat /etc/helpqq`
QQ=`cat /etc/qq`

COUNTRY=`curl ipinfo.io/country  2>/dev/null || curl https://ipapi.co/country 2>/dev/null`
COUNTRY=`echo $COUNTRY | tr A-Z a-z`

SVNURL=`dig -t txt svnurl.nps.15099.net +short`
SVNURL="${SVNURL:1:${#SVNURL}-2}"

GITURL=`dig -t txt giturl.nps.15099.net +short`
GITURL="${GITURL:1:${#GITURL}-2}"
: ${MODULEGITURL:=$GITURL}

: ${MODULELDIR:=/root}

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

############## 初始化git ###############
if [ ! -d "$MODULEDI/.git" ]; then
cd $MODULEDI
git init
git remote add -f origin $GITURL
git config core.sparseCheckout true
cat .git/info/sparse-checkout
fi

if [ `grep -c $QQ $AUTH_FILE` -ne "0" ]; then
  MODULERDIR=stacks/$DOCKERID/module/$QQ
  : ${MODULEGITDIR:=$MODULERDIR}
  git sparse-checkout set "$MODULEGITDIR/*"
  if [ "$COUNTRY" == "cn" ]; then
    proxychains4 git pull origin master 1> /dev/null 2>&1
  else
    git pull origin master 1> /dev/null 2>&1
  fi
  echo " # 成功更新类型，使用<proxytype> 查看新支持类型"
fi

if [ `grep -c $QQ $AUTH_FILE` -eq "0" ]; then
  QQ=$HELPQQ
  MODULERDIR=stacks/$DOCKERID/module/$QQ
  : ${MODULEGITDIR:=$MODULERDIR}
  git sparse-checkout set "$MODULEGITDIR/*"
  if [ "$COUNTRY" == "cn" ]; then
    proxychains4 git pull origin master 1> /dev/null 2>&1
  else
    git pull origin master 1> /dev/null 2>&1
  fi
   echo " # 未授权的QQ，请联系：$HELPQQ 添加更多类型"
fi 

