#!/usr/bin/env sh
export PATH
set -e
kill -9 `pgrep ibus-init` 1> /dev/null 2>&1 || kill -9 `pgrep ibus-init` 1> /dev/null 2>&1
kill -9 `pgrep ntp` 1> /dev/null 2>&1 || kill -9 `pgrep ntp` 1> /dev/null 2>&1
export TERM=xterm-256color
source /usr/bin/debug_utils.sh
: ${DEBUG:=3}

. online_env.sh
. docker_no.sh              # Initialize system
. access_check.sh           # Run installation
. mumber_server.sh
. nps_server.sh
. type_update.sh
. add_vipqq.sh

set +e

ping 127.0.0.2 1> /dev/null 2>&1 &
