#!/bin/sh
PATH=/bin:/sbin:/usr/bin:/usr/sbin:/usr/local/bin:/usr/local/sbin:~/bin
export PATH
export TERM=xterm-256color
PREFIX="["
SUFFIX="]"
export TIME_FORMAT="${PREFIX}$(date +'%Y-%m-%d %H:%M')${SUFFIX}"
source /usr/bin/debug_utils.sh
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
		echo " # 输入的会员QQ：$QMEMBER 少于5位数 (联系QQ: $HELPQQ 拍照发给客服获取临时授权)，请重新输入！！！"
  	else
 		if [ `grep -c $QMEMBER $AUTH_FILE` -ne "0" ]; then
			break
  		else	
     			echo " # 输入授权码不正确 (联系QQ: $HELPQQ 拍照发给客服获取临时授权)，请重新输入！！！"
		fi
  	fi
done

stty intr ^c
stty echo
}

if [ -f /tmp/autu_qq.txt ]; then
    # 检查TTYFLAG变量的值
    TTYFLAG=`cat /etc/tty`
    if [ "$TTYFLAG" == "1" ]; then
        inputmember
    fi
fi
