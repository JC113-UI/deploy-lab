#!/bin/sh
set -e
PORT="${PORT:-8080}"
UUID="${NODE_UUID:?NODE_UUID env required}"
WSPATH="${WS_PATH:-/ws}"
cat > /usr/local/xray/config.json <<JSON
{
  "log": { "loglevel": "warning" },
  "inbounds": [{
    "listen": "0.0.0.0",
    "port": ${PORT},
    "protocol": "vless",
    "settings": {
      "clients": [{ "id": "${UUID}" }],
      "decryption": "none"
    },
    "streamSettings": {
      "network": "ws",
      "security": "none",
      "wsSettings": { "path": "${WSPATH}" }
    }
  }],
  "outbounds": [{ "protocol": "freedom", "tag": "direct" }]
}
JSON
exec /usr/local/xray/xray run -config /usr/local/xray/config.json
