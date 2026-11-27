#!/usr/bin/env bash
# Nagios plugin to check Coffee Auction backend health and MongoDB connectivity.

set -u

HOST="127.0.0.1"
PORT="5000"
ENDPOINT="/api/health"
TIMEOUT="5"

while getopts "H:p:u:t:" opt; do
  case "$opt" in
    H) HOST="$OPTARG" ;;
    p) PORT="$OPTARG" ;;
    u) ENDPOINT="$OPTARG" ;;
    t) TIMEOUT="$OPTARG" ;;
    *)
      echo "UNKNOWN - Usage: $0 [-H host] [-p port] [-u path] [-t timeout]"
      exit 3
      ;;
  esac
done

URL="http://${HOST}:${PORT}${ENDPOINT}"
TMP_BODY="$(mktemp)"
trap 'rm -f "$TMP_BODY"' EXIT

METRICS="$(curl -sS -m "$TIMEOUT" -o "$TMP_BODY" -w "%{http_code} %{time_total}" "$URL" 2>/dev/null)" || {
  echo "CRITICAL - Coffee Auction health endpoint unreachable at ${URL}"
  exit 2
}

HTTP_CODE="${METRICS%% *}"
RESP_TIME="${METRICS##* }"
BODY="$(cat "$TMP_BODY")"

if [ "$HTTP_CODE" != "200" ]; then
  echo "CRITICAL - Coffee Auction health check returned HTTP ${HTTP_CODE}: ${BODY} | response_time=${RESP_TIME}s;2;5;0;"
  exit 2
fi

if command -v jq >/dev/null 2>&1; then
  STATUS="$(printf '%s' "$BODY" | jq -r '.status // empty' 2>/dev/null)"
  DATABASE="$(printf '%s' "$BODY" | jq -r '.database // empty' 2>/dev/null)"
  UPTIME="$(printf '%s' "$BODY" | jq -r '.uptimeSeconds // "unknown"' 2>/dev/null)"
else
  STATUS="$(printf '%s' "$BODY" | grep -o '"status":"[^"]*"' | cut -d'"' -f4)"
  DATABASE="$(printf '%s' "$BODY" | grep -o '"database":"[^"]*"' | cut -d'"' -f4)"
  UPTIME="unknown"
fi

if [ "$STATUS" = "ok" ] && [ "$DATABASE" = "connected" ]; then
  echo "OK - Coffee Auction API healthy (db=${DATABASE}, uptime=${UPTIME}s) | response_time=${RESP_TIME}s;2;5;0;"
  exit 0
fi

echo "WARNING - Coffee Auction API degraded (status=${STATUS:-unknown}, db=${DATABASE:-unknown}) | response_time=${RESP_TIME}s;2;5;0;"
exit 1
