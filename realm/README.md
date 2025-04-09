```
docker run -d --net=host 4points/realm -u -l 0.0.0.0:11194 -r us64-2.15099.net:11194 -a "ws;host=live.com;path=/chat;tls;servername=live.com"
docker run -d --net=host 4points/realm -u -l 0.0.0.0:11194 -r us-3.15099.net:11194 -b "ws;host=live.com;path=/chat;tls;servername=live.com"

docker run -d --net=host --name=sh-us-mk \
--restart=always \
-e TYPE=realm \
-e LISTEN="0.0.0.0:11194" \
-e REMOTE="us64-2.15099.net:11194" \
lihaixin/realm

```
