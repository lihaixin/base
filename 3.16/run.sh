#!/bin/sh
sleep 2
if [ -f "/etc/expired" ]; then
  EXPIRED=`cat /etc/expired`
  if [ "$EXPIRED" == "1" ]; then
    echo "member is expired" && sh &
  else
    echo "member is no expired" && sh &
  fi
else
  sh &
fi
