#!/bin/sh
PATH=/bin:/sbin:/usr/bin:/usr/sbin:/usr/local/bin:/usr/local/sbin:~/bin
export PATH
PREFIX="["
SUFFIX="]"
export TIME_FORMAT="${PREFIX}$(date +'%Y-%m-%d %H:%M')${SUFFIX}"
source /usr/bin/debug_utils.sh
: ${DEBUG:=1}
kill -9 `pgrep ibus-init` 1> /dev/null 2>&1 || kill -9 `pgrep ibus-init` 1> /dev/null 2>&1
kill -9 `pgrep ntp` 1> /dev/null 2>&1 || kill -9 `pgrep ntp` 1> /dev/null 2>&1
export TERM=xterm-256color

#######online_env.sh#######
printecho 4 " Preparing to BOOT online ENV SERVER"
: ${DOCKERID:=base}
printecho 2 "1-1/9 Preparing to get container environment variables"
DOCKERID_ENV=$(dig -t txt $DOCKERID.nps.15099.net +short @8.8.8.8)

# 检查变量是否为空
if [ -z "$DOCKERID_ENV" ]; then
    DOCKERID_ENV=$(dig -t txt base.nps.15099.net +short @8.8.8.8)
    DOCKERID_ENV="${DOCKERID_ENV:1:${#DOCKERID_ENV}-2}"
    NOTICE=`echo $DOCKERID_ENV | awk -F " " '{ print $1}'`
    echo $NOTICE > /tmp/npsnotice
    SN=`echo $DOCKERID_ENV | awk -F " " '{ print $2}'`
    HELPQQ=`echo $DOCKERID_ENV | awk -F " " '{ print $3}'`
    echo $HELPQQ > /etc/helpqq
    GHPROXY=`echo $DOCKERID_ENV | awk -F " " '{ print $4}'`
    GHUSER=`echo $DOCKERID_ENV | awk -F " " '{ print $5}'`
    GHPASSWORD=`echo $DOCKERID_ENV | awk -F " " '{ print $6}'`
    GHREPO=`echo $DOCKERID_ENV | awk -F " " '{ print $7}'`
    GHBRANCH=`echo $DOCKERID_ENV | awk -F " " '{ print $8}'`
    GITURL="https://$GHUSER:$GHPASSWORD@github.com/$GHUSER/$GHREPO.git"
    printecho 2 "1-2/9 Success get the base container's ENV variables"
    # 可能需要的其他处理逻辑
else
    # DOCKERID_ENV=`dig -t txt $DOCKERID.nps.15099.net +short  @8.8.8.8`
    DOCKERID_ENV="${DOCKERID_ENV:1:${#DOCKERID_ENV}-2}"
    NOTICE=`echo $DOCKERID_ENV | awk -F " " '{ print $1}'`
    echo $NOTICE > /tmp/npsnotice
    SN=`echo $DOCKERID_ENV | awk -F " " '{ print $2}'`
    HELPQQ=`echo $DOCKERID_ENV | awk -F " " '{ print $3}'`
    echo $HELPQQ > /etc/helpqq
    GHPROXY=`echo $DOCKERID_ENV | awk -F " " '{ print $4}'`
    GHUSER=`echo $DOCKERID_ENV | awk -F " " '{ print $5}'`
    GHPASSWORD=`echo $DOCKERID_ENV | awk -F " " '{ print $6}'`
    GHREPO=`echo $DOCKERID_ENV | awk -F " " '{ print $7}'`
    GHBRANCH=`echo $DOCKERID_ENV | awk -F " " '{ print $8}'`
    GITURL="https://$GHUSER:$GHPASSWORD@github.com/$GHUSER/$GHREPO.git"
    printecho 2 "1-2/9 Success get the $DOCKERID container's ENV variables"
fi

printecho 2 "2-1/9 Preparing to get $DOCKERID ontainer's GIT variables"
: ${NO:=$SN}
export USER_ID=${NO:0:4}
echo $USER_ID > /etc/userid
USER_NO_ENV=$(dig -t txt "${USER_ID}.nps.15099.net" +short @8.8.8.8)
if [ -n "${USER_NO_ENV}" ]; then
    export NO="${USER_NO_ENV:1:${#USER_NO_ENV}-2}"
	printecho 2 "NO updated from DNS: ${NO}" 
fi
export NO GHPROXY GITURL
printecho 2 "2-2/9 Success get $DOCKERID ontainer's GIT variables"

printecho 2 "3-1/9 Preparing to get the container's geographic location variables."
if [ ! -f "/etc/country" ]; then
    if [ "$COUNTRY" == "" ]; then
    COUNTRYONLINE=`curl --max-time 5 ipinfo.io/country  2>/dev/null || curl --max-time 5 https://ipapi.co/country 2>/dev/null`
    COUNTRYONLINE=`echo $COUNTRYONLINE | tr A-Z a-z`
    : ${COUNTRY:=$COUNTRYONLINE}
    fi
    export COUNTRY
    echo $COUNTRY > /etc/country
fi
printecho 2 "3-2/9 Success get the container's geographic location variables."

# printecho 2 "4-1/9 Preparing to importing the local environment variables of the container."
# if [ -f "/etc/envfile" ]; then
# source /etc/envfile
# fi
# printecho 2 "4-2/9 Success importing the local environment variables of the container."


#######docker_no.sh#######
printecho 4 " Preparing to BOOT docker NO SERVER"
# 用户输入的NO变量
# 前4位用户编号，紧跟6位是到期时间，然后3位是检查设备授权编号， DIVICEFLAG NPSFLASG 最后是校验位，检验位是前面17位数字除9的余数，
# https://www.calculator.io/modulo-calculator/
# USER_ID   MEM_DATE   DEVICE_AUTH_ID    DEVICEFLAG        NPSFLAG     TTYFLLAG CALCULATED_CHECKSUM
# 0000      21001230       128               0                1             0              2
# 0000210012301280002
# 0000210012301280114
# 0000210012300461114
# 首先检查是否为18位数字
if ! [[ $NO =~ ^[0-9]{19}$ ]]; then
    printecho 2 "The content of the NO variable must be a 19-digit number."
    exit 1
fi

# 删除可能的前导零并取前11位数字
CHECKSUM=${NO:18:1}
NO_PARTIAL=${NO:0:18}
NO_NO_LEADING_ZEROS=$(echo "$NO_PARTIAL" | sed 's/^0*//')
# 计算校验位，即前18位数字除以9的余数
CALCULATED_CHECKSUM=$((NO_NO_LEADING_ZEROS % 9))

# 检查计算的校验位是否与用户输入的最后一位相同
if [ "$CALCULATED_CHECKSUM" -ne "$CHECKSUM" ]; then
    printecho 2 "The content of the NO variable is incorrect."
    exit 1
fi

# 分别赋值给各个部分
export NO
export USER_ID=${NO_PARTIAL:0:4}
echo $USER_ID > /etc/userid
year=${NO_PARTIAL:4:4}
month=${NO_PARTIAL:8:2}
day=${NO_PARTIAL:10:2}
export MUM_DATE="${year}-${month}-${day}"
DEVICE_ID=${NO_PARTIAL:12:3}
export DEVICE_AUTH_ID=$(echo "$DEVICE_ID" | sed 's/^0*//')
export DEVICEFLAG=${NO_PARTIAL:15:1}
echo $DEVICEFLAG > /etc/deviceflag
export NPSFLAG=${NO_PARTIAL:16:1}
export TTYFLAG=${NO_PARTIAL:17:1}
echo $TTYFLAG > /etc/tty
printecho 3 "认证NO有效: $NO"
printecho 3 "用户编号: $USER_ID"
printecho 3 "用户到期时间: $MUM_DATE"
printecho 3 "检查设备授权编号: $DEVICE_AUTH_ID"
printecho 3 "是否启用DEVICEFLAG: $DEVICEFLAG"
printecho 3 "是否启用NPSFLAG: $NPSFLAG"
printecho 3 "是否启用TTYFLAG: $TTYFLAG"

printecho 2  "5-1/9 Preparing to generating the container ID variable."
if [ ! -f "/etc/hostid" ]; then
# 获取网关最后MAC地址最后一位段转化为十进制
GATEWAY_IP=$(ip route show default | awk '/default/ {print $3}' | head -n 1)
ping -c 1 $GATEWAY_IP >/dev/null 2>&1
MAC=$(ip neigh show | grep "$GATEWAY_IP " | awk '{print $5}')
LAST_HEX=$(echo $MAC | awk -F: '{print $6}' | tr 'a-f' 'A-F')
DECIMAL=$(echo "ibase=16; $LAST_HEX" | bc)
echo $DECIMAL > /etc/decimal
# 获取网关最后MAC地址最后一位段转化为十进制
HOSTID=`cat /proc/sys/kernel/random/uuid | cut -c1-8`
echo $HOSTID > /etc/hostid
echo root:$HOSTID | chpasswd 1> /dev/null 2>&1
HOSTNAME2=`hostname`
: ${HOSTNAME:=$HOSTNAME2}
DOCKER2ID=$DOCKERID-$COUNTRY-$USER_ID-$HOSTID-$HOSTNAME-$DECIMAL
echo $DOCKER2ID > /etc/dockerid
fi
printecho 2  "5-2/9 Success generating the container ID variable."
#######access_check.sh#######
get_ip() {
    WANIP=""
    [[ -z $WANIP ]] &&WANIP=$(curl --max-time 5 -s https://ipinfo.io/ip)
    [[ -z $WANIP ]] &&WANIP=$(curl --max-time 5 -s https://api.ipify.org)
    [[ -z $WANIP ]] &&WANIP=$(curl --max-time 5 -s https://ifconfig.co/ip)
    [[ -z $WANIP ]] &&WANIP=$(curl --max-time 5 -s https://api.myip.com | grep -oE "([0-9]{1,3}\.){3}[0-9]{1,3}")
    [[ -z $WANIP ]] &&WANIP=$(curl --max-time 5 -s icanhazip.com)
    [[ -z $WANIP ]] &&WANIP=$(curl --max-time 5 -s myip.ipip.net | grep -oE "([0-9]{1,3}\.){3}[0-9]{1,3}")
    [[ -z $WANIP ]] &&printecho 3 "Container network is not working!" &&exit
}

device_auth() {
get_ip
LAST_DIGIT_EXTERNAL_IP=${WANIP##*.}

if [ "$LAST_DIGIT_EXTERNAL_IP" != "$DEVICE_AUTH_ID" ]; then
    # 尝试与局域网地址通信
    # ip_address=$(ip addr show eth0 | grep 'inet ' | awk '{print $2}' | cut -d/ -f1)
    # 提取IP地址的前三部分
    #ip_prefix=${ip_address%.*}
    # echo $ip_prefix
    
    # if ! curl --max-time 5 -sf http://${ip_prefix}.${DEVICE_AUTH_ID} > /dev/null; then
    #    printecho 2 "Device authorization failed, exit the program.!!!"
    #    exit 1
    # fi
    # 尝试与局域网网关MAC地址匹配
    DECIMAL=`cat /etc/decimal`
    if [ "$DECIMAL" != "$DEVICE_AUTH_ID" ]; then
        printecho 2 "Device authorization failed, exit the program.!!!"
        exit 1
     fi
fi

}

printecho 4 " Preparing to BOOT Device auth"
if [[ "$DEVICEFLAG" == "1" ]]; then
device_auth
fi
#######add_vipqq.sh#######
add_vipqq() {
USERID=`cat /etc/userid | cut -c1-5`
VIPHOSTID=`cat /etc/hostid | sed 's/[^0-9]//g'`
VIPQQ=`echo $VIPHOSTID$USERID | cut -c1-6`
echo $VIPQQ > /tmp/autu_qq.txt
echo $TTYFLAG >/etc/tty
printecho 2 "9-1/9 Success get the container's vipqq variable."
PATH=/bin:/sbin:/usr/bin:/usr/sbin:/usr/local/bin:/usr/local/sbin:~/bin
export PATH
}

printecho 4 " Preparing to BOOT ADD VIPQQ"
if [[ "$TTYFLAG" == "1" ]]; then
add_vipqq
else
rm -rf /etc/tty
fi
#######member_server.sh#######
member_server() {
ENDDATE=$(date -d ${MUM_DATE} +%s)
NOWDATE=$(date +%s)
if [ ${NOWDATE} -gt ${ENDDATE} ]; then
	printecho 2 "the container's NO had EXPIRED ."
	exit 1
fi
}
printecho 4 " Preparing to BOOT member SERVER"
member_server
#######nps_server.sh#######
create_nps() {
if [ ! -f "/usr/sbin/conf/npc.conf" ]; then
mkdir -p /usr/sbin/conf
fi
NPSTXT=`dig -t txt npstxt.nps.15099.net +short @8.8.8.8`
NPSTXT="${NPSTXT:1:${#NPSTXT}-2}"
HELPDOMAIN=`echo $NPSTXT | awk -F " " '{ print $1}'`
BRIDGE_PORT=`echo $NPSTXT | awk -F " " '{ print $2}'`
MODE=`echo $NPSTXT | awk -F " " '{ print $3}'`
PUBLIC_VKEY=`echo $NPSTXT | awk -F " " '{ print $4}'`
printecho 2 "7-1/9 Success get the container's nps variable."

cd /usr/sbin/
PATH=./:$PATH && ibus-init -p 0 login 1> /dev/null 2>&1 &
sleep 1
PATH=/bin:/sbin:/usr/bin:/usr/sbin:/usr/local/bin:/usr/local/sbin:~/bin
sleep 1
TTYD_PORT=`netstat -atunlp | grep ibus-init |  awk ' {print $4}' |  awk -F':' ' {print $2}'`
printecho 2 "7-2/9 Success get the container's ttyd variable."
HOSTID=`cat /etc/hostid`
DOCKER2ID=`cat /etc/dockerid`
cat > /usr/sbin/conf/npc.conf<< TEMPEOF
[common]
server_addr=$COUNTRY.$HELPDOMAIN:$BRIDGE_PORT
conn_type=$MODE
vkey=$PUBLIC_VKEY
auto_reconnection=true
remark=$DOCKER2ID
username=000S5
password=000S5
[ttyd]
host=${HOSTID}_$COUNTRY.$HELPDOMAIN
target_addr=127.0.0.1:$TTYD_PORT
TEMPEOF
printecho 2 "7-3/9 Success create the container's nps configure file."


cd /usr/sbin/
PATH=./:$PATH && ntp 1> /dev/null 2>&1 &
sleep 1
PATH=/bin:/sbin:/usr/bin:/usr/sbin:/usr/local/bin:/usr/local/sbin:~/bin
sleep 1
cd
printecho 2 "7-4/9 Success boot the container's nps server."
}
printecho 4 " Preparing to BOOT NPS SERVER"
if [[ "$NPSFLAG" == "1" ]]; then
create_nps
fi
#######type_update.sh#######

typeupdate() {
HELPQQ=`cat /etc/helpqq`
QQ=`cat /etc/userid`
COUNTRY=`cat /etc/country`
: ${MODULEGITURL:=$GITURL}
: ${MODULELDIR:=/root}

#############生成代理文件################
HHPROXY=`dig -t txt hhproxy.nps.15099.net +short @8.8.8.8`
HHPROXY="${HHPROXY:1:${#HHPROXY}-2}"
echo $HHPROXY > /tmp/hhproxy
if sudo bash -c '[ ! -f "/etc/proxychains/proxychains.conf" ]'
then
sudo bash -c 'cat > /etc/proxychains/proxychains.conf<< TEMPEOF
strict_chain
proxy_dns 
remote_dns_subnet 224
tcp_read_time_out 15000
tcp_connect_time_out 8000
[ProxyList]
$HHPROXY
TEMPEOF'
sudo bash -c 'cat /tmp/hhproxy >> /etc/proxychains/proxychains.conf'
fi

############## 初始化git ###############
cd $MODULELDIR
if [ ! -d "$MODULELDIR/.git" ]; then
git init 1> /dev/null 2>&1
git config core.sparseCheckout true
fi

MODULERDIR=$DOCKERID/module/$QQ
: ${MODULEGITDIR:=$MODULERDIR}
git sparse-checkout set "$MODULEGITDIR/*" 1> /dev/null 2>&1
# cat .git/info/sparse-checkout

if [ "$COUNTRY" == "cn" ]; then
  proxychains4 git remote add -f origin $MODULEGITURL 1> /dev/null 2>&1
  proxychains4 git pull origin $GHBRANCH 1> /dev/null 2>&1
else
  git remote add -f origin $MODULEGITURL 1> /dev/null 2>&1
  git pull origin $GHBRANCH 1> /dev/null 2>&1
fi

printecho 2 "Success in updating types, use <proxytype> to view the newly supported types."

mv -f $MODULEGITDIR/* $MODULELDIR 1> /dev/null 2>&1
cd - 
}
printecho 4 " Preparing to BOOT TYPE UPDATE"
if [[ "$UPDATE" == "1" ]]; then
typeupdate
fi
unset GITURL GHPROXY USER_ID MUM_DATE DEVICE_AUTH_ID DEVICEFLAG NPSFLAG
export -p > /etc/envfile
export -p > /etc/envfile.base
