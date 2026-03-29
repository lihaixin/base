## 官方网站

https://sing-box.sagernet.org/zh/configuration/

## 运行

```
docker run -d --cap-add=NET_ADMIN --device /dev/net/tun \
  -e DNS_ADDR=8.8.8.8 \
  -e SOCKS5_SERVER=your.socks5.proxy.com \
  -e SOCKS5_PORT=1080 \
  -e SOCKS5_USERNAME=youruser \
  -e SOCKS5_PASSWORD=yourpass \
  lihaixin/sing-box
```

```
services:
  singbox:
    image: lihaixin/sing-box
    restart: unless-stopped
    cap_add:
      - NET_ADMIN
    devices:
      - /dev/net/tun
    environment:
      DNS_ADDR: 8.8.8.8
      SOCKS5_SERVER: xz12.fgui.xyz
      SOCKS5_PORT: 12205
      SOCKS5_USERNAME: CX-US-161CC
      SOCKS5_PASSWORD: tiktok666888

    networks:
      vlan:
        ipv4_address: 172.19.0.14                                               # 修改不同的IP【*】
networks:
  vlan:
    external: true
```

```
version: '3.8'
services:
  sing-box:
    image: lihaixin/sing-box:latest
    container_name: sing-box
    network_mode: "host"
    volumes:
      - singbox:/etc/sing-box
      - /etc/cert:/etc/cert
    entrypoint: ["/bin/sh", "-c", "tail -f /dev/null"]
```

```
sing-box generate reality-keypair  <--生成keypair
PrivateKey: eHFIEfiCNma0kkEStcPFqzg_Ie1Vu5gQxBhvezZVRUY
PublicKey: 2Wc5syTQ0hTZo-9yVf2RX_N_h2hTj2JiBhur_IlUBH0

WG服务器：
PrivateKey: gHUctecALk/5f18O+V7Suh/g9NG8XdYBDGuM+EHixnM=
PublicKey: DqoieDk7radoOFsql4RedJ4USWWL3MiHYV/oPhaleDo=

WG客户端：
PrivateKey: yHdMUKZy7HBw5uYeDb8f9YVaJXn/mY5+yCzcrUv0Pko=
PublicKey: 1gtAfHkSLiyfZmVRXlx7ExyzXMfnMnBI8mZ5DYiJRC0=

python3 -c 'import uuid; print(uuid.uuid4())'  <--生成UUID
server_vless_grpc 0.0.0.0 443 000S5 81bb71d4-971f-406b-9bf1-a8bff852d4dc wan1 10.8.1.1/24


0.在服务器上运行以下命令快速转换：

wget   raw.githubusercontent.com/lihaixin/sing-box/refs/heads/main/generate-tuic-cert-domain.sh -O generate-tuic-cert-domain.sh 
bash -x ./generate-tuic-cert-domain.sh 
sudo openssl x509 -in /etc/sing-box/tuic.crt -text -noout | grep -A 10 "Subject Alternative Name"

1. 转换证书（tuic.crt）
awk 'NR > 1 {printf "\\n"} {printf "%s", $0}' /etc/sing-box/tuic.crt

2. 转换私钥（tuic.key）
awk 'NR > 1 {printf "\\n"} {printf "%s", $0}' /etc/sing-box/tuic.key
```
