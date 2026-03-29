#!/bin/sh
PATH=/bin:/sbin:/usr/bin:/usr/sbin:/usr/local/bin:/usr/local/sbin:~/bin
export PATH
export TERM=xterm-256color
PREFIX="["
SUFFIX="]"
export TIME_FORMAT="${PREFIX}$(date +'%Y-%m-%d %H:%M')${SUFFIX}"
source /usr/bin/debug_utils.sh
: ${DEBUG:=1}

if [ -f "/etc/envfile" ]; then
source /etc/envfile
fi

# 根据环境变量选择日志输出目标
case "${LOG_OUTPUT:-2}" in
    none)
        LOG_TARGET="/dev/null"
        ;;
	stderr)
        LOG_TARGET="/dev/stdout"
        ;;
	stdout)
        LOG_TARGET="/dev/stdout"
        ;;
    *)
        LOG_TARGET="/etc/sing-box/gost.log"
        # 确保日志文件存在并可写
	      rm -rf $LOG_TARGET
        touch $LOG_TARGET && chmod 666 $LOG_TARGET
        ;;
esac

# 根据规则确实国内外分流

case "$MODE_RULE" in
    direct)
        export CRULE=direct
        export WRULE=direct
        ;;
    rule)
        export CRULE=direct
        export WRULE=proxy
        ;;
    proxy)
        export CRULE=proxy
        export WRULE=proxy
                ;;
    *)
        export CRULE=direct
        export WRULE=proxy
        ;;
esac

# 获取服务器接口
: ${INTERFACE:=$(ip route | grep "default via" |awk '{ print $5}')}
: ${SERVER:=$(curl -s4m 5 http://ip.sb || curl -s4m 5 https://api.ipify.org || curl -s4m 5 https://ipv4.icanhazip.com)}
export INTERFACE SERVER

################  创建用户 ############################
createuserlist () {
if [ ! -f "/etc/sing-box/user.list" ]; then
cat > /etc/sing-box/user.list<< TEMPEOF
# TYPE SERVER PORT USER PASSWD RTYPE INTERFACE RSERVER RPORT RUSER RPASSWD WGADDR
$TYPE $SERVER $PORT $USER $PASSWD $RTYPE $INTERFACE $RSERVER $RPORT $RUSER $RPASSWD $WGADDR
TEMPEOF
fi
}
################# 创建server配置文件################
create_server_json() {
/usr/local/bin/generate-tuic-cert.sh
cat > /etc/sing-box/config.json<< TEMPEOF
{
  "log": { "level": "$LOG_LEVEL", "timestamp": true },
  "inbounds": [
TEMPEOF
cat /etc/sing-box/user.list | grep -v ^# | while read -r list
do
export TYPE=`echo $list | awk -F " " '{ print $1}'`
export SERVER=`echo $list | awk -F " " '{ print $2}'`
export PORT=`echo $list | awk -F " " '{ print $3}'`
export USER=`echo $list | awk -F " " '{ print $4}'`
export PASSWD=`echo $list | awk -F " " '{ print $5}'`
export UUID=$(echo -n "$PASSWD" | md5sum | sed -r 's/([0-9a-f]{8})([0-9a-f]{4})([0-9a-f]{4})([0-9a-f]{4})([0-9a-f]{12}).*/\1-\2-\3-\4-\5/')
export RTYPE=`echo $list | awk -F " " '{ print $6}'`
export INTERFACE=`echo $list | awk -F " " '{ print $7}'`
export RSERVER=`echo $list | awk -F " " '{ print $8}'`
export RPORT=`echo $list | awk -F " " '{ print $9}'`
export RUSER=`echo $list | awk -F " " '{ print $10}'`
export RPASSWD=`echo $list | awk -F " " '{ print $11}'`
export WGADDR=`echo $list | awk -F " " '{ print $12}'`
envsubst < /root/module/$TYPE.inbound >> /etc/sing-box/config.json
done
sed -i '$d' /etc/sing-box/config.json
cat >> /etc/sing-box/config.json<< TEMPEOF
  ],
  "outbounds": [
TEMPEOF
cat /etc/sing-box/user.list | grep -v ^# | while read -r list
do
export TYPE=`echo $list | awk -F " " '{ print $1}'`
export SERVER=`echo $list | awk -F " " '{ print $2}'`
export PORT=`echo $list | awk -F " " '{ print $3}'`
export USER=`echo $list | awk -F " " '{ print $4}'`
export PASSWD=`echo $list | awk -F " " '{ print $5}'`
export UUID=$(echo -n "$PASSWD" | md5sum | sed -r 's/([0-9a-f]{8})([0-9a-f]{4})([0-9a-f]{4})([0-9a-f]{4})([0-9a-f]{12}).*/\1-\2-\3-\4-\5/')
export RTYPE=`echo $list | awk -F " " '{ print $6}'`
export INTERFACE=`echo $list | awk -F " " '{ print $7}'`
export RSERVER=`echo $list | awk -F " " '{ print $8}'`
export RPORT=`echo $list | awk -F " " '{ print $9}'`
export RUSER=`echo $list | awk -F " " '{ print $10}'`
export RPASSWD=`echo $list | awk -F " " '{ print $11}'`
export WGADDR=`echo $list | awk -F " " '{ print $12}'`
envsubst < /root/module/server_$RTYPE.outbound >> /etc/sing-box/config.json
done
sed -i '$d' /etc/sing-box/config.json
cat >> /etc/sing-box/config.json<< TEMPEOF
 ],
  "route": {
    "rules": [
TEMPEOF
cat /etc/sing-box/user.list | grep -v ^# | while read -r list
do
export TYPE=`echo $list | awk -F " " '{ print $1}'`
export PORT=`echo $list | awk -F " " '{ print $3}'`
envsubst < /root/module/server_$RTYPE.route >> /etc/sing-box/config.json
done
sed -i '$d' /etc/sing-box/config.json
cat >> /etc/sing-box/config.json<< TEMPEOF
    ],
    "auto_detect_interface": true
  }
}
TEMPEOF
}

################# 创建endpoint配置文件################
create_endpoint_json() {
cat > /etc/sing-box/config.json<< TEMPEOF
{
  "log": { "level": "$LOG_LEVEL", "timestamp": true },
  "endpoints": [
TEMPEOF
cat /etc/sing-box/user.list | grep -v ^# | while read -r list
do
export TYPE=`echo $list | awk -F " " '{ print $1}'`
export SERVER=`echo $list | awk -F " " '{ print $2}'`
export PORT=`echo $list | awk -F " " '{ print $3}'`
export USER=`echo $list | awk -F " " '{ print $4}'`
export PASSWD=`echo $list | awk -F " " '{ print $5}'`
export RTYPE=`echo $list | awk -F " " '{ print $6}'`
export INTERFACE=`echo $list | awk -F " " '{ print $7}'`
export RSERVER=`echo $list | awk -F " " '{ print $8}'`
export RPORT=`echo $list | awk -F " " '{ print $9}'`
export RUSER=`echo $list | awk -F " " '{ print $10}'`
export RPASSWD=`echo $list | awk -F " " '{ print $11}'`
export WGADDR=`echo $list | awk -F " " '{ print $12}'`
envsubst < /root/module/$TYPE.inbound >> /etc/sing-box/config.json
done
sed -i '$d' /etc/sing-box/config.json
cat >> /etc/sing-box/config.json<< TEMPEOF
  ],
  "outbounds": [
TEMPEOF
cat /etc/sing-box/user.list | grep -v ^# | while read -r list
do
export TYPE=`echo $list | awk -F " " '{ print $1}'`
export SERVER=`echo $list | awk -F " " '{ print $2}'`
export PORT=`echo $list | awk -F " " '{ print $3}'`
export USER=`echo $list | awk -F " " '{ print $4}'`
export PASSWD=`echo $list | awk -F " " '{ print $5}'`
export RTYPE=`echo $list | awk -F " " '{ print $6}'`
export INTERFACE=`echo $list | awk -F " " '{ print $7}'`
export RSERVER=`echo $list | awk -F " " '{ print $8}'`
export RPORT=`echo $list | awk -F " " '{ print $9}'`
export RUSER=`echo $list | awk -F " " '{ print $10}'`
export RPASSWD=`echo $list | awk -F " " '{ print $11}'`
export WGADDR=`echo $list | awk -F " " '{ print $12}'`
envsubst < /root/module/server_$RTYPE.outbound >> /etc/sing-box/config.json
done
sed -i '$d' /etc/sing-box/config.json
cat >> /etc/sing-box/config.json<< TEMPEOF
 ],
  "route": {
    "rules": [
TEMPEOF
cat /etc/sing-box/user.list | grep -v ^# | while read -r list
do
export TYPE=`echo $list | awk -F " " '{ print $1}'`
export PORT=`echo $list | awk -F " " '{ print $3}'`
envsubst < /root/module/server_$RTYPE.route >> /etc/sing-box/config.json
done
sed -i '$d' /etc/sing-box/config.json
cat >> /etc/sing-box/config.json<< TEMPEOF
    ],
    "auto_detect_interface": true
  }
}
TEMPEOF
}
################# 创建client配置文件################
create_client_json() {
envsubst < /root/module/client_$MODE_RULE.dns > /etc/sing-box/config.json
envsubst < /root/module/$TYPE.outbound >> /etc/sing-box/config.json
envsubst < /root/module/client_$MODE_RULE.route >> /etc/sing-box/config.json
}
################# 刷新变量 ########################
flushenv () {
cat /etc/sing-box/user.list | grep -v ^# | head -n 1 | while read -r list
do
export TYPE=`echo $list | awk -F " " '{ print $1}'`
export SERVER=`echo $list | awk -F " " '{ print $2}'`
export PORT=`echo $list | awk -F " " '{ print $3}'`
export USER=`echo $list | awk -F " " '{ print $4}'`
export PASSWD=`echo $list | awk -F " " '{ print $5}'`
export RTYPE=`echo $list | awk -F " " '{ print $6}'`
export INTERFACE=`echo $list | awk -F " " '{ print $7}'`
export RSERVER=`echo $list | awk -F " " '{ print $8}'`
export RPORT=`echo $list | awk -F " " '{ print $9}'`
export RUSER=`echo $list | awk -F " " '{ print $10}'`
export RPASSWD=`echo $list | awk -F " " '{ print $11}'`
export WGADDR=`echo $list | awk -F " " '{ print $12}'`
env | grep -v " " > /etc/envfile
done
}

################# 主程序 ########################
boot_main () {
createuserlist
flushenv
case "$TYPE" in
    server*)
        create_server_json
        ;;
    endpoint*)
        create_endpoint_json
        ;;
    client*)
        create_client_json
        ;;
    *)
        echo "错误：TYPE 必须包含 'server' 或 'client'"
        sleep infinity &
		wait $!
        ;;
esac

# 重定向标准输出和错误输出到目标
exec sing-box run -c /etc/sing-box/config.json >& "$LOG_TARGET"
}
boot_main


