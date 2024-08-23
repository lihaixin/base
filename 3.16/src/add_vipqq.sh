#!/bin/sh
PATH=/bin:/sbin:/usr/bin:/usr/sbin:/usr/local/bin:/usr/local/sbin:~/bin
export PATH

add_vipqq() {
AUTU_QQ=`cat /tmp/autu_qq.txt  | grep $QQ`
echo $AUTU_QQ > /tmp/autu_qq.txt
printecho 1 "8-1/9 Success save AUTU_QQ variable."
VIPQQ=`cat /etc/qq | cut -c1-5`
VIPQQQ=`cat /etc/hostid | sed 's/[^0-9]//g'`
echo $VIPQQQ$VIPQQ 2100-12-30 > /tmp/autu_qq.txt
printecho 1 "9-1/9 Success get the container's vipqq variable."
PATH=/bin:/sbin:/usr/bin:/usr/sbin:/usr/local/bin:/usr/local/sbin:~/bin
export PATH
sleep 2

}

if [[ "$TTYFLAG" == "1" ]] then
add_vipqq
exit 0
fi

