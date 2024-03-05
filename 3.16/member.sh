#!/bin/bash
inputmember() {
	stty intr undef
	stty -echo
        echo $$ > /tmp/pid.log
	sleep 15 && kill `cat /tmp/pid.log` &
	while true;do
 	if [ -f "/etc/helpqq" ]; then
		HELPQQ=`cat /etc/helpqq`
  		AUTH_FILE=/tmp/autu_qq.txt
	fi
	read -p ' # 输入会员QQ激活终端: ' QMEMBER
 	if [ ${#QMEMBER} -lt 6 ]; then
		echo " # 输入的会员QQ：$QMEMBER 少于6位数 (联系QQ: $HELPQQ 拍照发给客服获取临时授权)，请重新输入！！！"
  	else
		if [ `grep -c $QMEMBER $AUTH_FILE` -ne "0" ]; then
	       		NOWDATE=$(date +%s)
			MUMQQTXT=$(grep  $QMEMBER $AUTH_FILE | head -n 1)
			MUMDATE=`echo $MUMQQTXT | awk -F " " '{ print $2}'`
			ENDDATE=$(date -d $MUMDATE +%s)
			if [ ${NOWDATE} -gt ${ENDDATE} ]; then
				echo " # 输入的会员QQ到期 (联系QQ: $HELPQQ 重置授权) 请重新输入！！！"
			else
				break
			fi
		
		else
     			echo " # 输入的会员QQ不正确 (联系QQ: $HELPQQ 拍照发给客服获取临时授权)，请重新输入！！！"
		fi
  	fi
done

stty intr ^c
stty echo
}
EXPIRED=`cat /etc/expired`
if [ "$EXPIRED" == "1" ]; then
inputmember
fi 
