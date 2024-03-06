#!/bin/sh
PATH=/bin:/sbin:/usr/bin:/usr/sbin:/usr/local/bin:/usr/local/sbin:~/bin
export PATH;ntp &
while [ ! -f "/etc/expiredfile" ]
do
  echo "expired file is no find sleep 2" && sleep 2
done
rm -rf /etc/expiredfile
EXPIRED=`cat /etc/expired`
if [ "$EXPIRED" == "1" ]; then
  HELPQQ=`cat /etc/helpqq`
  echo "输入的会员QQ到期 (联系QQ: $HELPQQ 重置授权)"
else
  ping 127.0.0.2 1> /dev/null 2>&1 &
fi
