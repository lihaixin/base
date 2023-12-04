#!/bin/sh
PATH=/bin:/sbin:/usr/bin:/usr/sbin:/usr/local/bin:/usr/local/sbin:~/bin
export PATH

AUTH_FILE=/tmp/autu_qq.txt
HELPQQ=`cat /etc/helpqq`

rm -rf /lighttpd/module/.svn

if [ `grep -c $QQ $AUTH_FILE` -ne "0" ]; then
  if [ "$COUNTRY" == "cn" ]; then
    HHPROXY=`dig -t txt hhproxy.nps.15099.net +short`
    HHPROXY="${HHPROXY:1:${#HHPROXY}-2}"
    export http_proxy=$HHPROXY
    export https_proxy=$http_proxy
    svn co https://github.com/lihaixin/dockerfile/trunk/stacks/openvpn/module/$QQ /lighttpd/module 1> /dev/null 2>&1
  else
    svn co https://github.com/lihaixin/dockerfile/trunk/stacks/openvpn/module/$QQ /lighttpd/module 1> /dev/null 2>&1
  echo " # 成功更新类型，使用<proxytype> 查看新支持类型"
else 
  echo " # 未授权的QQ，请联系：$HELPQQ 添加更多类型"
  QQ=$HELPQQ
  # timeout 30 svn co https://github.com/lihaixin/dockerfile/trunk/stacks/openvpn/module/$QQ /lighttpd/module 1> /dev/null 2>&1 || \
  # export http_proxy=http://127.0.0.1:$LHPORT; \
  # export https_proxy=$http_proxy; \
  svn co https://github.com/lihaixin/dockerfile/trunk/stacks/openvpn/module/$QQ /lighttpd/module 1> /dev/null 2>&1
fi 

rm -rf  $AUTH_FILE
