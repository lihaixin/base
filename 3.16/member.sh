#!/bin/bash
inputmember() {
	if [ -f "/etc/envfile" ]; then
		QQ=`cat /etc/envfile | grep QQ | awk -F "=" '{ print $2}'`
	fi
	stty intr undef
	stty -echo
	while true;do
	read -p " # 输入会员QQ激活终端 (咨询QQ: $QQ 获取授权): " MEMBER
	if [ `grep -c $MEMBER $AUTH_FILE` -ne "0" ]; then
	        NOWDATE=$(date +%s)
		MUMQQTXT=$(grep  $MEMBER $AUTH_FILE | head -n 1)
		MUMDATE=`echo $MUMQQTXT | awk -F " " '{ print $2}'`
		ENDDATE=$(date -d $MUMDATE +%s)
		if [ ${NOWDATE} -gt ${ENDDATE} ]; then
			echo "  输入的会员QQ到期 (联系QQ: $QQ 重置授权) 请重新输入！！！"
		else
			break
		fi
		
	else
     		echo "  输入的会员QQ不正确 (咨询QQ: $QQ 获取授权)，请重新输入！！！"
	fi
done

stty intr ^c
stty echo
}
EXPIRED=`cat /etc/expired`
if [ "$EXPIRED" == "1" ]; then
inputmember
fi 
