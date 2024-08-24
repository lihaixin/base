#!/bin/sh
PATH=/bin:/sbin:/usr/bin:/usr/sbin:/usr/local/bin:/usr/local/sbin:~/bin
export PATH
export TERM=xterm-256color
PREFIX="["
SUFFIX="]"
export TIME_FORMAT="${PREFIX}$(date +'%Y-%m-%d %H:%M')${SUFFIX}"
source /usr/bin/debug_utils.sh
add_vipqq() {
USERID=`cat /etc/userid | cut -c1-5`
VIPHOSTID=`cat /etc/hostid | sed 's/[^0-9]//g'`
VIPQQ=`echo $VIPHOSTID$USERID | cut -c1-6`
echo $VIPQQ > /tmp/autu_qq.txt
echo $TTYFLAG >/etc/tty
printecho 1 "9-1/9 Success get the container's vipqq variable."
PATH=/bin:/sbin:/usr/bin:/usr/sbin:/usr/local/bin:/usr/local/sbin:~/bin
export PATH
}

printecho 4 " Preparing to BOOT ADD VIPQQ"
if [[ "$TTYFLAG" == "1" ]]; then
add_vipqq
else
rm -rf /etc/tty
fi
