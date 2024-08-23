
#!/bin/sh
PATH=/bin:/sbin:/usr/bin:/usr/sbin:/usr/local/bin:/usr/local/sbin:~/bin
export PATH
typeupdate() {
AUTH_FILE=/tmp/autu_qq.txt
HELPQQ=`cat /etc/helpqq`
QQ=`cat /etc/userid`
COUNTRY=`cat /etc/country`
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
}
printecho 4 " Preparing to BOOT TYPE UPDATE"
if [[ "$UPDATE" == "1" ]]; then
typeupdate
fi
unset GITURL GHPROXY USER_ID MUM_DATE DEVICE_AUTH_ID DEVICEFLAG NPSFLAG
env | grep -v " "  > /etc/envfile
