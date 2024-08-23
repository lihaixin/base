#!/bin/sh
PATH=/bin:/sbin:/usr/bin:/usr/sbin:/usr/local/bin:/usr/local/sbin:~/bin
export PATH
member_server() {
ENDDATE=$(date -d $MUM_DATE +%s)
NOWDATE=$(date +%s)
if [ ${NOWDATE} -gt ${ENDDATE} ]; then
	printecho 2 "the container's NO had EXPIRED ."
 	echo 1 > /etc/expired
	exit 1
fi
}

member_server


