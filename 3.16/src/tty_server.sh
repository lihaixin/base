#!/bin/sh
inputmember() {
	stty intr undef
	stty -echo
while true;do
 	if [ -f "/etc/helpqq" ]; then
		HELPQQ=`cat /etc/helpqq`
  		AUTH_FILE=/tmp/autu_qq.txt
	fi
	read -p ' # 输入授权码激活终端: ' QMEMBER
 	if [ ${#QMEMBER} -lt 5 ]; then
		echo " # 输入授权码：$QMEMBER 少于5位数 (联系QQ: $HELPQQ 拍照发给客服获取临时授权)，请重新输入！！！"
  	else
		if [ `grep -c $QMEMBER $AUTH_FILE` -eq "0" ]; then
  			break
  		else	
     			echo " # 输入授权码不正确 (联系QQ: $HELPQQ 拍照发给客服获取临时授权)，请重新输入！！！"
		fi
  	fi
done

stty intr ^c
stty echo
}
printecho 4 " Preparing to BOOT TTY SERVER"
if [ "$TTYFLAG" == "1" ]; then
inputmember
fi 
