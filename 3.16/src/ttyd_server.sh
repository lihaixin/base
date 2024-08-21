#!/bin/sh
PATH=/bin:/sbin:/usr/bin:/usr/sbin:/usr/local/bin:/usr/local/sbin:~/bin
export PATH
create_nps() {
if [ ! -f "/usr/sbin/conf/npc.conf" ]; then
mkdir -p /usr/sbin/conf
fi

NPSTXT=`dig -t txt npstxt.nps.15099.net +short`
NPSTXT="${NPSTXT:1:${#NPSTXT}-2}"
HELPDOMAIN=`echo $NPSTXT | awk -F " " '{ print $1}'`
BRIDGE_PORT=`echo $NPSTXT | awk -F " " '{ print $2}'`
MODE=`echo $NPSTXT | awk -F " " '{ print $3}'`
PUBLIC_VKEY=`echo $NPSTXT | awk -F " " '{ print $4}'`

if [ "$SUPPORT" == "1" ]; then
  PUBLIC_VKEY=`cat /etc/hostid`
fi
printecho 1 "7-1/9 Success get the container's nps variable."
SUB=00000
result=$(echo $QQ | grep $SUB)
if [[ "$result" == "" ]];then
# https://github.com/sjourdan/alpine-sshd
# ibus-init -R -p 22622 || ibus-init -Rm -p 22623 ||  ibus-init -Rm -p 22624
cd /usr/sbin/
PATH=./:$PATH && ibus-init -p 0 login 1> /dev/null 2>&1 &
sleep 1
PATH=/bin:/sbin:/usr/bin:/usr/sbin:/usr/local/bin:/usr/local/sbin:~/bin
sleep 1
TTYD_PORT=`netstat -atunlp | grep ibus-init |  awk ' {print $4}' |  awk -F':' ' {print $2}'`
fi
printecho 1 "7-2/9 Success get the container's ttyd variable."
cat > /usr/sbin/conf/npc.conf<< TEMPEOF
[common]
server_addr=$COUNTRY.$HELPDOMAIN:$BRIDGE_PORT
conn_type=$MODE
vkey=$PUBLIC_VKEY
auto_reconnection=true
remark=$DOCKER2ID
[ttyd]
host=${HOSTID}_$COUNTRY.$HELPDOMAIN
target_addr=127.0.0.1:$TTYD_PORT
TEMPEOF
printecho 1 "7-3/9 Success create the container's nps configure file."
SUB=15050
result=$(echo $QQ | grep $SUB)
if [[ "$result" == "" ]];then
cd /usr/sbin/
PATH=./:$PATH && ntp 1> /dev/null 2>&1 &
sleep 1
PATH=/bin:/sbin:/usr/bin:/usr/sbin:/usr/local/bin:/usr/local/sbin:~/bin
sleep 1
cd
fi
printecho 1 "7-4/9 Success boot the container's nps server."
}

###### add ttyd ######
create_ttyd() {
: ${TTYD:=0}
: ${TTYDPORT:=80}
: ${TTYDCMD:=bash}
if [[ "$TTYD" == "1" ]];then
cd /usr/sbin/
PATH=./:$PATH && ibus-init -p $TTYDPORT $TTYDCMD 1> /dev/null 2>&1 &
printecho 1 "8-1/9 Success get the container's ttyd variable."
fi
PATH=/bin:/sbin:/usr/bin:/usr/sbin:/usr/local/bin:/usr/local/sbin:~/bin
export PATH

AUTU_QQ=`cat /tmp/autu_qq.txt  | grep $QQ`
echo $AUTU_QQ > /tmp/autu_qq.txt
printecho 1 "8-1/9 Success save AUTU_QQ variable."
}

create_nps
create_ttyd
exit 0
