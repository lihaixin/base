#!/bin/sh
PATH=/bin:/sbin:/usr/bin:/usr/sbin:/usr/local/bin:/usr/local/sbin:~/bin
export PATH;ntp &
sleep 2
EXPIRED=`cat /etc/expired`
if [ "$EXPIRED" == "1" ]; then
echo "member is expired" && bash
else
bash
fi 
