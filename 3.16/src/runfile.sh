#!/bin/sh
PATH=/bin:/sbin:/usr/bin:/usr/sbin:/usr/local/bin:/usr/local/sbin:~/bin
export PATH
entry || exit 1
ping 127.0.0.2 1> /dev/null 2>&1 &
