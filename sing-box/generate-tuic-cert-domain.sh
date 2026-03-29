#!/bin/bash
set -e

# ========== 配置区域 ==========
DOMAINS=(
  "game.15099.net"
  "us23-1.15099.net"
  "us23-2.15099.net"
  "us23-3.15099.net"
  "de23-1.15099.net"
  "de23-2.15099.net"
  "de23-3.15099.net"
  "us45-1.15099.net"
  "us45-2.15099.net"
  "de45-1.15099.net"
  "de45-1.15099.net"
  "us47-1.15099.net"
  "us47-2.15099.net"
  "us47-3.15099.net"
  "us47-4.15099.net"
  "us47-5.15099.net"
  "us47-6.15099.net"
  "us47-7.15099.net" 
  "ou.15099.net"
  "us.15099.net"
  "kr.15099.net"
)
# 公网 IP（留空则不包含）
PUBLIC_IP=""

CERT_DIR="/etc/sing-box"
CERT_FILE="$CERT_DIR/tuic.crt"
KEY_FILE="$CERT_DIR/tuic.key"
CNF_FILE="/tmp/tuic.cnf"

# ========== 脚本开始 ==========
echo "🔧 正在生成 TUIC 自签名证书（含 ${#DOMAINS[@]} 个域名）..."

# 创建证书目录
mkdir -p "$CERT_DIR"

# 如果证书已存在，询问是否覆盖
if [ -f "$CERT_FILE" ]; then
  read -p "⚠️ 证书已存在，是否覆盖？(y/N): " -n 1 -r
  echo
  if [[ ! $REPLY =~ ^[Yy]$ ]]; then
    echo "✅ 跳过生成，保留现有证书。"
    exit 0
  fi
fi

# 生成 OpenSSL 配置
echo "[req]" > "$CNF_FILE"
echo "default_bits = 2048" >> "$CNF_FILE"
echo "distinguished_name = req_distinguished_name" >> "$CNF_FILE"
echo "req_extensions = v3_req" >> "$CNF_FILE"
echo "prompt = no" >> "$CNF_FILE"
echo "" >> "$CNF_FILE"
echo "[req_distinguished_name]" >> "$CNF_FILE"
echo "CN = ${DOMAINS[0]}" >> "$CNF_FILE"
echo "" >> "$CNF_FILE"
echo "[v3_req]" >> "$CNF_FILE"
echo "basicConstraints = CA:FALSE" >> "$CNF_FILE"
echo "keyUsage = nonRepudiation, digitalSignature, keyEncipherment" >> "$CNF_FILE"
echo "subjectAltName = @alt_names" >> "$CNF_FILE"
echo "" >> "$CNF_FILE"
echo "[alt_names]" >> "$CNF_FILE"

# 添加 SAN 域名
for i in "${!DOMAINS[@]}"; do
  echo "DNS.$((i+1)) = ${DOMAINS[i]}" >> "$CNF_FILE"
done

# 可选：添加 IP
if [ -n "$PUBLIC_IP" ] && [[ "$PUBLIC_IP" =~ ^[0-9]+\.[0-9]+\.[0-9]+\.[0-9]+$ ]]; then
  echo "IP.$(( ${#DOMAINS[@]} + 1 )) = $PUBLIC_IP" >> "$CNF_FILE"
  echo "✅ 包含 IP: $PUBLIC_IP"
fi

# 生成证书和私钥
openssl req -x509 \
  -newkey rsa:2048 \
  -keyout "$KEY_FILE" \
  -out "$CERT_FILE" \
  -days 365 \
  -nodes \
  -config "$CNF_FILE" \
  -extensions v3_req

# 设置权限
chmod 600 "$KEY_FILE" "$CERT_FILE"
chown root:root "$KEY_FILE" "$CERT_FILE"

# 清理临时文件
rm -f "$CNF_FILE"

# 输出结果
echo
echo "✅ TUIC 证书生成成功！"
echo "   证书: $CERT_FILE"
echo "   私钥: $KEY_FILE"
echo
echo "💡 服务端配置示例:"
echo '  "tls": {'
echo '    "enabled": true,'
echo '    "server_name": "game.15099.net",'
echo '    "certificate_path": "/etc/sing-box/tuic.crt",'
echo '    "key_path": "/etc/sing-box/tuic.key"'
echo '  }'
