#!/bin/sh

flushenv () {
  cat /etc/username.list | grep -v ^# | head -n 1 | while read -r list
  do
    export S5IP=`echo $list | awk -F " " '{ print $1}'`
    export S5PORT=`echo $list | awk -F " " '{ print $2}'`
    export S5USER=`echo $list | awk -F " " '{ print $3}'`
    export S5PASSWD=`echo $list | awk -F " " '{ print $4}'`
    env | grep -v " " > /etc/envfile
  done
}

runfile &
ip_change $S5IP &
trap 'flushenv; exit' TERM INT
sleep infinity &
wait $!
