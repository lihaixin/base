#!/bin/bash
inputmember() {
	stty intr undef
	stty -echo
	while true;do
	read -p ' # 输入会员QQ激活终端: ' MEMBER
	if [ `grep -c $MEMBER $AUTH_FILE` -ne "0" ]; then
	        NOWDATE=$(date +%s)
		MUMQQTXT=$(grep  $MEMBER $AUTH_FILE | head -n 1)
		MUMDATE=`echo $MUMQQTXT | awk -F " " '{ print $2}'`
		ENDDATE=$(date -d $MUMDATE +%s)
		if [ ${NOWDATE} -gt ${ENDDATE} ]; then
			echo "  输入的会员QQ到期，请重新输入！！！"
		else
			break
		fi
		
	else
     		echo "  输入的会员QQ不正确，请重新输入！！！"
	fi
done

stty intr ^c
stty echo
}
if [ "$EXPIRED" == "1" ]; then
inputmember
fi 
