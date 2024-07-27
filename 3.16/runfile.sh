#!/bin/sh
PATH=/bin:/sbin:/usr/bin:/usr/sbin:/usr/local/bin:/usr/local/sbin:~/bin
export PATH
PREFIX="["
SUFFIX="]"
export TIME_FORMAT="${PREFIX}$(date +'%Y-%m-%d %H:%M')${SUFFIX}"
source /usr/bin/debug_utils.sh
: ${DEBUG:=1}
ntp

EXPIRED=`cat /tmp/expired`
if [ "$EXPIRED" == "1" ]; then
  HELPQQ=`cat /etc/helpqq`
  printecho 1 "The membership QQ has expired. (Contact QQ: $HELPQQ for authorization reset.)"
else
  ping 127.0.0.2 1> /dev/null 2>&1 &
fi
