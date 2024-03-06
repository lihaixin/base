#!/bin/bash
sleep 2
if [ -f "/etc/expired" ]; then
  EXPIRED=`cat /etc/expired`
  if [ "$EXPIRED" == "1" ]; then
    echo "member is expired" && bash
  else
    echo "member is no expired" && bash
  fi
else
  bash
fi
