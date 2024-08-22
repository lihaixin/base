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
. ttyd_server.sh

. disk.sh            # Initialize disks
. display.sh         # Initialize graphics
. network.sh         # Initialize network
. proc.sh            # Initialize processor
. serial.sh          # Initialize serialport
. power.sh           # Configure shutdown
. config.sh          # Configure arguments

set +e
