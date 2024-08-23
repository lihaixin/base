#!/bin/sh
# NOTICE       HELP_Y_N  HELPQQ          GHPROXY             GHUSER           GHPASSWORD                   GHREPO   GHAUTH   NPSFLAG DEVICEFLAG
# Telegram:@sanjin 1 1071852436 https://mirror.ghproxy.com/ lihaixin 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 base master 0 0
PATH=/bin:/sbin:/usr/bin:/usr/sbin:/usr/local/bin:/usr/local/sbin:~/bin
export PATH
: ${DOCKERID:=base}
printecho 1 "1-1/9 Preparing to get container environment variables"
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
    GHAUTH="https://raw.githubusercontent.com/$GHUSER/$GHREPO/$GHBRANCH/"
    NPSFLAG=`echo $DOCKERID_ENV | awk -F " " '{ print $9}'`
    DEVICEFLAG==`echo $DOCKERID_ENV | awk -F " " '{ print $10}'`
    printecho 1 "1-2/9 Success get the base container's ENV variables"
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
    GHAUTH="https://raw.githubusercontent.com/$GHUSER/$GHREPO/$GHBRANCH/"
    NPSFLAG=`echo $DOCKERID_ENV | awk -F " " '{ print $9}'`
    DEVICEFLAG==`echo $DOCKERID_ENV | awk -F " " '{ print $10}'`
    printecho 1 "1-2/9 Success get the $DOCKERID container's ENV variables"
fi

printecho 1 "2-1/9 Preparing to get $DOCKERID ontainer's HELP variables"
if [ ! -f "/etc/qq" ]; then
: ${NO:=000021001230128002}
echo $NO > /etc/no
echo $HELPQQ > /etc/helpqq
fi
touch /tmp/autu_qq.txt
if [ "$HELP_Y_N" -eq 0 ]; then
    echo 0 > /tmp/expired
    exit 0
fi
printecho 1 "2-2/9 Success get $DOCKERID ontainer's HELP variables"

printecho 1 "3-1/9 Preparing to get the container's geographic location variables."
if [ "$COUNTRY" == "" ]; then
COUNTRYONLINE=`curl --max-time 5 ipinfo.io/country  2>/dev/null || curl --max-time 5 https://ipapi.co/country 2>/dev/null`
COUNTRYONLINE=`echo $COUNTRYONLINE | tr A-Z a-z`
: ${COUNTRY:=$COUNTRYONLINE}
fi
printecho 1 "3-2/9 Success get the container's geographic location variables."

printecho 1 "4-1/9 Preparing to importing the local environment variables of the container."
if [ -f "/etc/envfile" ]; then
export $(grep -v '^#' /etc/envfile | xargs)
fi
echo 1 > /tmp/expired
printecho 1 "4-2/9 Success importing the local environment variables of the container."

printecho 1  "5-1/9 Preparing to generating the container ID variable."
if [ ! -f "/etc/hostid" ]; then
HOSTID=`cat /proc/sys/kernel/random/uuid | cut -c1-8`
echo $HOSTID > /etc/hostid
echo root:$HOSTID | chpasswd 1> /dev/null 2>&1
HOSTNAME2=`hostname`
: ${HOSTNAME:=$HOSTNAME2}
DOCKER2ID=$DOCKERID-$COUNTRY-$QQ-$HOSTID-$HOSTNAME
echo $DOCKER2ID > /etc/dockerid
fi

if [ ! -f "/etc/support" ]; then
echo 0 > /etc/support
fi
SUPPORT=`cat /etc/support`
printecho 1  "5-2/9 Success generating the container ID variable."
