#!/usr/bin/env bash
set -Eeuo pipefail

APP="BASE"


cd /run

. no.sh              # Initialize system
. access_check.sh    # Run installation
. disk.sh            # Initialize disks
. display.sh         # Initialize graphics
. network.sh         # Initialize network
. proc.sh            # Initialize processor
. serial.sh          # Initialize serialport
. power.sh           # Configure shutdown
. config.sh          # Configure arguments
