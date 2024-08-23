
#!/bin/sh
PATH=/bin:/sbin:/usr/bin:/usr/sbin:/usr/local/bin:/usr/local/sbin:~/bin
export PATH
source /usr/bin/debug_utils.sh
: ${DEBUG:=4}

: ${DOCKERID:=base}
# 获取环境变量值
DOCKERID_ENV=$(dig -t txt $DOCKERID.nps.15099.net +short)

# 检查变量是否为空
if [ -z "$DOCKERID_ENV" ]; then
    DOCKERID_ENV=$(dig -t txt base.nps.15099.net +short)
    DOCKERID_ENV="${DOCKERID_ENV:1:${#DOCKERID_ENV}-2}"
    NOTICE=`echo $DOCKERID_ENV | awk -F " " '{ print $1}'`
    echo $NOTICE > /tmp/npsnotice
    HELP_Y_N=`echo $DOCKERID_ENV | awk -F " " '{ print $2}'`
    HELPQQ=`echo $DOCKERID_ENV | awk -F " " '{ print $3}'`
    GHPROXY=`echo $DOCKERID_ENV | awk -F " " '{ print $4}'`
    GHUSER=`echo $DOCKERID_ENV | awk -F " " '{ print $5}'`
    GHPASSWORD=`echo $DOCKERID_ENV | awk -F " " '{ print $6}'`
    GHREPO=`echo $DOCKERID_ENV | awk -F " " '{ print $7}'`
    GHBRANCH=`echo $DOCKERID_ENV | awk -F " " '{ print $8}'`
    # 可能需要的其他处理逻辑
else
    # DOCKERID_ENV=`dig -t txt $DOCKERID.nps.15099.net +short`
    DOCKERID_ENV="${DOCKERID_ENV:1:${#DOCKERID_ENV}-2}"
    NOTICE=`echo $DOCKERID_ENV | awk -F " " '{ print $1}'`
    echo $NOTICE > /tmp/npsnotice
    HELP_Y_N=`echo $DOCKERID_ENV | awk -F " " '{ print $2}'`
    HELPQQ=`echo $DOCKERID_ENV | awk -F " " '{ print $3}'`
    GHPROXY=`echo $DOCKERID_ENV | awk -F " " '{ print $4}'`
    GHUSER=`echo $DOCKERID_ENV | awk -F " " '{ print $5}'`
    GHPASSWORD=`echo $DOCKERID_ENV | awk -F " " '{ print $6}'`
    GHREPO=`echo $DOCKERID_ENV | awk -F " " '{ print $7}'`
    GHBRANCH=`echo $DOCKERID_ENV | awk -F " " '{ print $8}'`
fi

AUTH_FILE=/tmp/autu_qq.txt
HELPQQ=`cat /etc/helpqq`
QQ=`cat /etc/qq`

if [ "$COUNTRY" == "" ]; then
COUNTRYONLINE=`curl --max-time 5 ipinfo.io/country  2>/dev/null || curl --max-time 5 https://ipapi.co/country 2>/dev/null`
COUNTRYONLINE=`echo $COUNTRYONLINE | tr A-Z a-z`
: ${COUNTRY:=$COUNTRYONLINE}
fi

GITURL="https://$GHUSER:$GHPASSWORD@github.com/$GHUSER/$GHREPO.git"

: ${MODULEGITURL:=$GITURL}

: ${MODULELDIR:=/root}


#############生成代理文件################
HHPROXY=`dig -t txt hhproxy.nps.15099.net +short`
HHPROXY="${HHPROXY:1:${#HHPROXY}-2}"
echo $HHPROXY > /tmp/hhproxy
if sudo bash -c '[ ! -f "/etc/proxychains/proxychains.conf" ]'
then
sudo bash -c 'cat > /etc/proxychains/proxychains.conf<< TEMPEOF
strict_chain
proxy_dns 
remote_dns_subnet 224
tcp_read_time_out 15000
tcp_connect_time_out 8000
[ProxyList]
$HHPROXY
TEMPEOF'
sudo bash -c 'cat /tmp/hhproxy >> /etc/proxychains/proxychains.conf'
fi

############## 初始化git ###############
cd $MODULELDIR
if [ ! -d "$MODULELDIR/.git" ]; then
git init 1> /dev/null 2>&1
git config core.sparseCheckout true
fi

if [ `grep -c $QQ $AUTH_FILE` -ne "0" ]; then
  MODULERDIR=$DOCKERID/module/$QQ
  : ${MODULEGITDIR:=$MODULERDIR}
  git sparse-checkout set "$MODULEGITDIR/*" 1> /dev/null 2>&1
  # cat .git/info/sparse-checkout
  if [ "$COUNTRY" == "cn" ]; then
    proxychains4 git remote add -f origin $MODULEGITURL 1> /dev/null 2>&1
    proxychains4 git pull origin master 1> /dev/null 2>&1
  else
    git remote add -f origin $MODULEGITURL 1> /dev/null 2>&1
    git pull origin master 1> /dev/null 2>&1
  fi
  printecho 1 "1/2 Success in updating types, use <proxytype> to view the newly supported types."
fi

if [ `grep -c $QQ $AUTH_FILE` -eq "0" ]; then
  QQ=$HELPQQ
  MODULERDIR=$DOCKERID/module/$QQ
  : ${MODULEGITDIR:=$MODULERDIR}
  git sparse-checkout set "$MODULEGITDIR/*" 1> /dev/null 2>&1
  # cat .git/info/sparse-checkout
  if [ "$COUNTRY" == "cn" ]; then
    proxychains4 git remote add -f origin $MODULEGITURL 1> /dev/null 2>&1
    proxychains4 git pull origin master 1> /dev/null 2>&1
  else
    git remote add -f origin $MODULEGITURL 1> /dev/null 2>&1
    git pull origin master 1> /dev/null 2>&1
  fi
   printecho 3  "1/2 Unauthorized QQ, please contact: $HELPQQ to add more types."
fi 

mv -f $MODULEGITDIR/* $MODULELDIR 1> /dev/null 2>&1
cd - 
exit
