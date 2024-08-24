#!/bin/sh
PATH=/bin:/sbin:/usr/bin:/usr/sbin:/usr/local/bin:/usr/local/sbin:~/bin
export PATH
export TERM=xterm-256color
PREFIX="["
SUFFIX="]"
export TIME_FORMAT="${PREFIX}$(date +'%Y-%m-%d %H:%M')${SUFFIX}"
source /usr/bin/debug_utils.sh
member_server() {
ENDDATE=$(date -d ${MUM_DATE} +%s)
NOWDATE=$(date +%s)
if [ ${NOWDATE} -gt ${ENDDATE} ]; then
	printecho 1 "the container's NO had EXPIRED ."
	exit 1
fi
}
printecho 4 " Preparing to BOOT member SERVER"
member_server


