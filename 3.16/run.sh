#!/bin/sh
if [ ! -f "/etc/expired" ]; then
  sleep 2
  EXPIRED=`cat /etc/expired`
  if [ "$EXPIRED" == "1" ]; then
    echo "member is expired" && ping 127.0.0.1
  else
    echo "member is no expired" && ping 127.0.0.1
  fi
fi
