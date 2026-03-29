#!/bin/bash
set -e

CERT_DIR="/etc/sing-box"
CERT_FILE="$CERT_DIR/tuic.crt"
KEY_FILE="$CERT_DIR/tuic.key"
CNF_FILE="/tmp/tuic.cnf"

# 1. 创建目录（如不存在）
mkdir -p "$CERT_DIR"

# 2. 如果证书已存在，跳过生成
if [ -f "$CERT_FILE" ]; then
  echo "✅ TUIC 证书已存在，跳过生成: $CERT_FILE"
  exit 0
fi

# 3. 获取公网 IPv4（尝试多个服务）
echo "📡 正在获取公网 IP..."
PUBLIC_IP=$(curl -s4m 5 http://ip.sb || curl -s4m 5 https://api.ipify.org || curl -s4m 5 https://ipv4.icanhazip.com)

if [ -z "$PUBLIC_IP" ] || ! [[ "$PUBLIC_IP" =~ ^[0-9]+\.[0-9]+\.[0-9]+\.[0-9]+$ ]]; then
  echo "❌ 无法获取有效的公网 IPv4 地址"
  exit 1
fi

echo "🌐 检测到公网 IP: $PUBLIC_IP"
export PUBLIC_IP=$PUBLIC_IP
# 4. 生成 OpenSSL 配置
cat > "$CNF_FILE" <<EOF
[req]
default_bits = 2048
distinguished_name = req_distinguished_name
req_extensions = v3_req
prompt = no

[req_distinguished_name]
CN = $PUBLIC_IP

[v3_req]
basicConstraints = CA:FALSE
keyUsage = nonRepudiation, digitalSignature, keyEncipherment
subjectAltName = @alt_names

[alt_names]
IP.1 = $PUBLIC_IP
EOF

# 5. 生成私钥和证书
echo "🔐 正在生成 TUIC 自签名证书..."
openssl genrsa -out "$KEY_FILE" 2048
openssl req -new -x509 -key "$KEY_FILE" -out "$CERT_FILE" -days 365 -config "$CNF_FILE" -extensions v3_req

# 6. 设置权限（仅 root 可读）
chmod 600 "$KEY_FILE" "$CERT_FILE"
chown root:root "$KEY_FILE" "$CERT_FILE"

# 7. 清理临时文件
rm -f "$CNF_FILE"

echo "✅ TUIC 证书已生成："
echo "   证书: $CERT_FILE"
echo "   私钥: $KEY_FILE"
echo "💡 请在客户端配置中启用 \"insecure\": true"
