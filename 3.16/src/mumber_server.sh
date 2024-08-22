#!/bin/sh
PATH=/bin:/sbin:/usr/bin:/usr/sbin:/usr/local/bin:/usr/local/sbin:~/bin
export PATH

member_server() {
if [ ! -f "/tmp/member" ]; then
	echo 0 > /tmp/member
fi

AUTH_FILE=/tmp/autu_qq.txt
if [ "$COUNTRY" == "cn" ]; then
	AUTH_URL=${GHPROXY}${GHAUTH}${DOCKERID}/auth.txt
 	export GHPROXY
else
	AUTH_URL=${GHAUTH}${DOCKERID}/auth.txt
fi
printecho 4  "6-1/9 $AUTH_URL."
printecho 1  "6-1/9 Now get Authorization file 1."
wget --timeout=5 --header="Authorization: token $GHPASSWORD" -O $AUTH_FILE $AUTH_URL 1> /dev/null 2>&1
if [[ $? -ne 0 ]];then
	if [ "$COUNTRY" == "cn" ]; then
		AUTH_URL=${GHPROXY}${GHAUTH}base/auth.txt
	else
		AUTH_URL=${GHAUTH}base/auth.txt
	fi
 	printecho 4  "6-2/9 $AUTH_URL."
 	printecho 1  "6-2/9 Now get Authorization file 2."
	wget --timeout=5 --header="Authorization: token $GHPASSWORD" -O $AUTH_FILE $AUTH_URL 1> /dev/null 2>&1
fi

printecho 1  "6-3/9 Check QQ in Authorization file."
if [ `grep -c $QQ $AUTH_FILE` -ne "0" ]; then
	echo 1 > /tmp/member
fi

printecho 1  "6-4/9 Checking QQ in Authorization file Has it expired?"
MEMBER=`cat /tmp/member`
if [ ! -f "/etc/firstdate" ]; then
        FIRSTDATE=`date +%s`
	echo $FIRSTDATE > /etc/firstdate
fi


if [ `grep -c $QQ $AUTH_FILE` -ne "0" ]; then
	MUMQQTXT=$(grep  $QQ $AUTH_FILE | head -n 1)
	MUMQQ=`echo $MUMQQTXT | awk -F " " '{ print $1}'`
	MUMDATE=`echo $MUMQQTXT | awk -F " " '{ print $2}'`
	ENDDATE=$(date -d $MUMDATE +%s)
else
	FIRSTDATE=`cat /etc/firstdate`
        DAY2DATE=`date -d "@$(( $FIRSTDATE + 2 * 24 * 60 * 60 ))" +%Y-%m-%d`
	ENDDATE=$(date -d $DAY2DATE +%s)
fi

NOWDATE=$(date +%s)
if [ ${NOWDATE} -gt ${ENDDATE} ]; then
	echo 1 > /tmp/expired
else
	echo 0 > /tmp/expired
fi
printecho 1 "6-5/9 Success get the container's EXPIRED variable."
}

if [[ "$MEM_FLAG" == "1" ]] then
member_server
exit 0
fi

