#!/usr/bin/env bash
# 从 android/release-key.jks 导出证书，输出 证书 MD5/SHA1/SHA256 指纹 与 公钥(PEM)
# 用法: sh scripts/print_cert_info.sh
# 密码 / 别名 自动从 android/key.properties 读取

set -e

SCRIPT_DIR="$( cd "$( dirname "${BASH_SOURCE[0]}" )" &> /dev/null && pwd )"
cd "$SCRIPT_DIR/.."

KEY_PROPERTIES="android/key.properties"
KEYSTORE_DIR="android"

if [ ! -f "$KEY_PROPERTIES" ]; then
  echo "未找到 $KEY_PROPERTIES"
  exit 1
fi

# 读取 key.properties
STORE_PASSWORD=$(grep "^storePassword=" "$KEY_PROPERTIES" | cut -d'=' -f2-)
KEY_ALIAS=$(grep "^keyAlias=" "$KEY_PROPERTIES" | cut -d'=' -f2-)
STORE_FILE=$(grep "^storeFile=" "$KEY_PROPERTIES" | cut -d'=' -f2-)
# storeFile 是相对 android/ 目录的
KEYSTORE_PATH="$KEYSTORE_DIR/${STORE_FILE#../}"

if [ ! -f "$KEYSTORE_PATH" ]; then
  echo "未找到 keystore: $KEYSTORE_PATH"
  exit 1
fi

TMP_DER=$(mktemp -t release-cert.XXXXXX.der)
trap 'rm -f "$TMP_DER"' EXIT

echo "Keystore: $KEYSTORE_PATH"
echo "Alias:    $KEY_ALIAS"
echo ""

# 导出证书 DER
keytool -exportcert \
  -keystore "$KEYSTORE_PATH" \
  -alias "$KEY_ALIAS" \
  -storepass "$STORE_PASSWORD" \
  -file "$TMP_DER" >/dev/null

# 计算证书指纹（openssl 输出格式: MD5(/xxx)= a59b...）
fmt_fingerprint() {
  # 输入一行 "MD5(path)= xxxx"，输出 "XX:XX:XX..."（大写、带冒号）
  local hash=$(echo "$1" | awk '{print $NF}')
  echo "$hash" | tr '[:lower:]' '[:upper:]' | sed 's/\(..\)/\1:/g; s/:$//'
}

MD5_RAW=$(openssl dgst -md5    "$TMP_DER")
SHA1_RAW=$(openssl dgst -sha1   "$TMP_DER")
SHA256_RAW=$(openssl dgst -sha256 "$TMP_DER")

echo "=== 证书指纹 ==="
echo "MD5:    $(echo "$MD5_RAW" | awk '{print $NF}' | tr '[:lower:]' '[:upper:]')"
echo "SHA1:   $(fmt_fingerprint "$SHA1_RAW")"
echo "SHA256: $(fmt_fingerprint "$SHA256_RAW")"
echo ""

echo "=== 公钥 (PEM) ==="
openssl x509 -inform DER -in "$TMP_DER" -pubkey -noout
echo ""

# 公钥 MD5（DER 原始公钥字节）
PUB_MD5_RAW=$(openssl x509 -inform DER -in "$TMP_DER" -pubkey -noout \
  | openssl pkey -pubin -outform DER \
  | openssl dgst -md5)
echo "=== 公钥 MD5 ==="
echo "$(echo "$PUB_MD5_RAW" | awk '{print $NF}' | tr '[:lower:]' '[:upper:]')"
