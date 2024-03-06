#!/bin/sh
sleep 2
if [ -f "/etc/expired" ]; then
  EXPIRED=`cat /etc/expired`
  if [ "$EXPIRED" == "1" ]; then
    echo "member is expired" && ping 127.0.0.1 1> /dev/null 2>&1 &
  else
    echo "member is no expired" && ping 127.0.0.2 1> /dev/null 2>&1 &
  fi
else
  echo "expired is no find" && ping 127.0.0.2 1> /dev/null 2>&1 &
fi
