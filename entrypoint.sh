#!/bin/sh
set -e
UUID="${NODE_UUID:?NODE_UUID env required}"
WSPATH="${WS_PATH:-/ws}"
PORTS="8080 3000 8000 5000 80"
if [ -n "$PORT" ]; then
  case " $PORTS " in
    *" $PORT "*) ;;
    *) PORTS="$PORTS $PORT" ;;
  esac
fi
{
  echo '{ "log": { "loglevel": "warning" }, "inbounds": ['
  first=1
  for p in $PORTS; do
    if [ $first -eq 1 ]; then first=0; else echo ','; fi
    cat <<JSON
    {
      "listen": "0.0.0.0",
      "port": ${p},
      "protocol": "vless",
      "settings": { "clients": [{ "id": "${UUID}" }], "decryption": "none" },
      "streamSettings": { "network": "ws", "security": "none", "wsSettings": { "path": "${WSPATH}" } }
    }
JSON
  done
  echo '], "outbounds": [{ "protocol": "freedom", "tag": "direct" }] }'
} > /usr/local/xray/config.json
exec /usr/local/xray/xray run -config /usr/local/xray/config.json
