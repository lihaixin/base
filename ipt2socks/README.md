ipt2socks

```
docker run -itd --name ipt2socks lihaixin/ipt2socks
```

```
version: "2"
services:
  toolbox:
    image: lihaixin/ipt2socks
    restart: unless-stopped
    privileged: true
    stdin_open: true                                          # -i interactive
    tty: true                                                 # -t tty
    networks:
      vlan:
        ipv4_address: "${IP:-172.19.0.211}"                   # 修改不同的IP【*】
networks:
  vlan:
    external: true
```
