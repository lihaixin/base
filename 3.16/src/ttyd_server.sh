#!/bin/sh
PATH=/bin:/sbin:/usr/bin:/usr/sbin:/usr/local/bin:/usr/local/sbin:~/bin
export PATH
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

create_ttyd
exit 0
