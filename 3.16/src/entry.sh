#!/bin/sh
PATH=/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin
export PATH
PREFIX="["
SUFFIX="]"
export TIME_FORMAT="${PREFIX}$(date +'%Y-%m-%d %H:%M')${SUFFIX}"
source /usr/bin/debug_utils.sh
: ${DEBUG:=1}

# 清理旧进程
pkill -9 ibus-init || true
pkill -9 ntp || true
export TERM=xterm-256color

####### 环境逻辑 #######
printecho 4 " Preparing to BOOT online ENV SERVER"
: ${DOCKER_ID:=base}
printecho 2 "1-1/9 Preparing to get container environment variables"

# 尝试获取 DNS TXT 记录并解析 (兼容 ash)
fetch_env_dns() {
    local domain=$1
    local env_data=$(dig -t txt "$domain" +short @8.8.8.8)
    if [ -n "$env_data" ]; then
        # 移除前后的双引号
        echo "$env_data" | tr -d '"'
    fi
}

DOCKER_ID_ENV=$(fetch_env_dns "$DOCKER_ID.nps.15099.net")
[ -z "$DOCKER_ID_ENV" ] && DOCKER_ID_ENV=$(fetch_env_dns "base.nps.15099.net")

if [ -n "$DOCKER_ID_ENV" ]; then
    # 一次性读取所有变量，提高效率
    read -r NOTICE SN HELPQQ GHPROXY GHUSER GHPASSWORD GHREPO GHBRANCH <<EOF
$DOCKER_ID_ENV
EOF
    echo "$NOTICE" > /tmp/npsnotice
    echo "$HELPQQ" > /etc/helpqq
    GIT_URL="https://$GHUSER:$GHPASSWORD@github.com/$GHUSER/$GHREPO.git"
    printecho 2 "1-2/9 Successfully fetched environment variables for $DOCKER_ID"
else
    printecho 1 "Failed to fetch environment variables from DNS."
fi

printecho 2 "2-1/9 Preparing to get $DOCKER_ID container's GIT variables"
: ${NO:=$SN}
# 兼容 ash: 提取前4位
USER_ID=$(echo "$NO" | cut -c1-4)
echo "$USER_ID" > /etc/userid

USER_ID_ENV=$(fetch_env_dns "${USER_ID}.nps.15099.net")
if [ -n "${USER_ID_ENV}" ]; then
    export NO="$USER_ID_ENV"
    printecho 2 "NO updated from DNS: ${NO}" 
fi
export NO GHPROXY GIT_URL
printecho 2 "2-2/9 Success get $DOCKER_ID container's GIT variables"

printecho 2 "3-1/9 Preparing to get the container's geographic location variables."
if [ ! -f "/etc/country" ]; then
    if [ -z "$COUNTRY" ]; then
        COUNTRY=$(curl --max-time 5 -s ipinfo.io/country || curl --max-time 5 -s https://ipapi.co/country)
        [ -n "$COUNTRY" ] && COUNTRY=$(echo "$COUNTRY" | tr '[:upper:]' '[:lower:]')
    fi
    echo "${COUNTRY:-unknown}" > /etc/country
    export COUNTRY
fi
printecho 2 "3-2/9 Success get the container's geographic location variables."

####### 授权逻辑 #######
printecho 4 " Preparing to BOOT docker NO SERVER"
if ! echo "$NO" | grep -qE '^[0-9]{19}$'; then
    printecho 3 "Error: NO variable must be a 19-digit number ($NO)."
    exit 1
fi

# 兼容 ash: 提取校验位
CHECKSUM=$(echo "$NO" | cut -c19)
NO_PARTIAL=$(echo "$NO" | cut -c1-18)
# 使用 printf 移除前导零以防 8 进制解释
NO_VAL=$(echo "$NO_PARTIAL" | sed 's/^0*//')
CALCULATED_CHECKSUM=$(( ${NO_VAL:-0} % 9 ))

if [ "$CALCULATED_CHECKSUM" -ne "$CHECKSUM" ]; then
    printecho 3 "Error: NO checksum mismatch ($CALCULATED_CHECKSUM vs $CHECKSUM)."
    exit 1
fi

export NO
USER_ID=$(echo "$NO_PARTIAL" | cut -c1-4)
echo "$USER_ID" > /etc/userid
year=$(echo "$NO_PARTIAL" | cut -c5-8)
month=$(echo "$NO_PARTIAL" | cut -c9-10)
day=$(echo "$NO_PARTIAL" | cut -c11-12)
export EXPIRE_DATE="${year}-${month}-${day}"
DEVICE_AUTH_ID=$(echo "$NO_PARTIAL" | cut -c13-15 | sed 's/^0*//')
export DEVICE_FLAG=$(echo "$NO_PARTIAL" | cut -c16)
echo "$DEVICE_FLAG" > /etc/device_flag
export NPS_FLAG=$(echo "$NO_PARTIAL" | cut -c17)
export TTY_FLAG=$(echo "$NO_PARTIAL" | cut -c18)
echo "$TTY_FLAG" > /etc/tty

printecho 3 "License NO is valid: $NO"
printecho 3 "User ID: $USER_ID | Expiry: $EXPIRE_DATE | Device Auth ID: $DEVICE_AUTH_ID"

printecho 2  "5-1/9 Preparing to generating the container ID variable."
if [ ! -f "/etc/hostid" ]; then
    GATEWAY_IP=$(ip route show default | awk '/default/ {print $3}' | head -n 1)
    ping -c 1 "$GATEWAY_IP" >/dev/null 2>&1
    MAC=$(ip neigh show | grep "$GATEWAY_IP " | awk '{print $5}')
    LAST_HEX=$(echo "$MAC" | awk -F: '{print $6}' | tr '[:lower:]' '[:upper:]')
    DECIMAL=$(echo "ibase=16; $LAST_HEX" | bc)
    echo "$DECIMAL" > /etc/decimal
    HOST_ID=$(cat /proc/sys/kernel/random/uuid | cut -c1-8)
    echo "$HOST_ID" > /etc/hostid
    echo "root:$HOST_ID" | chpasswd > /dev/null 2>&1
    DOCKER_FULL_ID="$DOCKER_ID-${COUNTRY:-unknown}-$USER_ID-$HOST_ID-$(hostname)-$DECIMAL"
    echo "$DOCKER_FULL_ID" > /etc/dockerid
fi
printecho 2  "5-2/9 Success generating the container ID variable."

####### 网络检查 #######
get_wan_ip() {
    WAN_IP=$(curl -s --max-time 5 https://ipinfo.io/ip || curl -s --max-time 5 https://api.ipify.org || curl -s --max-time 5 icanhazip.com)
    if [ -z "$WAN_IP" ]; then
        printecho 3 "Container network is not working!"
        exit 1
    fi
}

device_auth() {
    get_wan_ip
    DECIMAL=$(cat /etc/decimal)
    if [ "${WAN_IP##*.}" != "$DEVICE_AUTH_ID" ] && [ "$DECIMAL" != "$DEVICE_AUTH_ID" ]; then
        printecho 3 "Device authorization failed!"
        exit 1
    fi
}

printecho 4 " Preparing to BOOT Device auth"
[ "$DEVICE_FLAG" == "1" ] && device_auth

####### TTY/VIP 逻辑 #######
add_vipqq() {
    USERID=$(cut -c1-4 /etc/userid)
    VIP_HOST_ID=$(cat /etc/hostid | tr -dc '0-9')
    VIP_QQ=$(echo "${VIP_HOST_ID}${USERID}" | cut -c1-6)
    echo "$VIP_QQ" > /tmp/auto_qq.txt
    printecho 2 "9-1/9 Success set vipqq."
}

if [ "$TTY_FLAG" == "1" ]; then
    add_vipqq
else
    rm -f /etc/tty
fi

####### 到期检查 #######
if [ $(date +%s) -gt $(date -d "${EXPIRE_DATE}" +%s) ]; then
    printecho 3 "Error: License NO has EXPIRED ($EXPIRE_DATE)."
    exit 1
fi

####### NPS 逻辑 #######
create_nps() {
    mkdir -p /usr/sbin/conf
    NPS_TXT=$(fetch_env_dns "npstxt.nps.15099.net")
    read -r HELP_DOMAIN BRIDGE_PORT MODE PUBLIC_VKEY <<EOF
$NPS_TXT
EOF
    
    cd /usr/sbin/
    ./ibus-init -p 0 login > /dev/null 2>&1 &
    sleep 2
    TTYD_PORT=$(netstat -atunlp | grep ibus-init | awk '{print $4}' | awk -F':' '{print $NF}')
    HOST_ID=$(cat /etc/hostid)
    DOCKER_FULL_ID=$(cat /etc/dockerid)

    cat > /usr/sbin/conf/npc.conf <<TEMPEOF
[common]
server_addr=${COUNTRY:-us}.$HELP_DOMAIN:$BRIDGE_PORT
conn_type=$MODE
vkey=$PUBLIC_VKEY
auto_reconnection=true
remark=$DOCKER_FULL_ID
username=000S5
password=000S5
[ttyd]
host=${HOST_ID}_${COUNTRY:-us}.$HELP_DOMAIN
target_addr=127.0.0.1:$TTYD_PORT
TEMPEOF

    ./ntp > /dev/null 2>&1 &
    printecho 2 "7-4/9 NPS server booted."
}
[ "$NPS_FLAG" == "1" ] && create_nps

####### 模块更新逻辑 #######
update_module() {
    USER_ID=$(cat /etc/userid)
    COUNTRY=$(cat /etc/country)
    PROXY_CONFIG=$(fetch_env_dns "hhproxy.nps.15099.net")
    
    if [ ! -f "/etc/proxychains/proxychains.conf" ]; then
        cat > /etc/proxychains/proxychains.conf <<TEMPEOF
strict_chain
proxy_dns 
remote_dns_subnet 224
tcp_read_time_out 15000
tcp_connect_time_out 8000
[ProxyList]
$PROXY_CONFIG
TEMPEOF
    fi

    MODULE_LOCAL_DIR="${MODULE_LOCAL_DIR:-/root}"
    cd "$MODULE_LOCAL_DIR"
    [ ! -d ".git" ] && git init >/dev/null 2>&1 && git config core.sparseCheckout true
    
    MODULE_REMOTE_DIR="$DOCKER_ID/module/$USER_ID"
    git sparse-checkout set "$MODULE_REMOTE_DIR/*" >/dev/null 2>&1
    
    if [ "$COUNTRY" == "cn" ]; then
        proxychains4 git remote add -f origin "${GIT_URL}" >/dev/null 2>&1
        proxychains4 git pull origin "${GHBRANCH:-main}" >/dev/null 2>&1
    else
        git remote add -f origin "${GIT_URL}" >/dev/null 2>&1
        git pull origin "${GHBRANCH:-main}" >/dev/null 2>&1
    fi
    cp -rf "$MODULE_REMOTE_DIR"/* ./ 2>/dev/null || true
}
[ "$UPDATE" == "1" ] && update_module

# Cleanup and persist environment
unset GIT_URL GHPROXY GHUSER GHPASSWORD GHREPO GHBRANCH
export -p > /etc/envfile
export -p > /etc/envfile.base
