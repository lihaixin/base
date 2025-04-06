#!/bin/sh
PATH=/bin:/sbin:/usr/bin:/usr/sbin:/usr/local/bin:/usr/local/sbin:~/bin
export PATH
export TERM=xterm-256color
PREFIX="["
SUFFIX="]"
export TIME_FORMAT="${PREFIX}$(date +'%Y-%m-%d %H:%M')${SUFFIX}"
source /usr/bin/debug_utils.sh
: ${DEBUG:=1}

if [ ! -f "/etc/realm/config.toml" ]; then
mkdir -p /etc/realm
envsubst < /root/module/$TYPE.toml > /etc/realm/config.toml
fi
entry || exit 1
realm -c /etc/realm/config.toml &
