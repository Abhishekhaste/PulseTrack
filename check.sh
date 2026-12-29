#!/usr/bin/env bash
set -euo pipefail

HEALTH_URL="${HEALTH_URL:-http://127.0.0.1:8080/health}"
REQUIRE_HTTP="${REQUIRE_HTTP:-0}"
OUT_FILE="${OUT_FILE:-health.txt}"

TIMESTAMP="$(date -u '+%Y-%m-%dT%H:%M:%SZ')"
HOSTNAME_VAL="$(hostname)"
UPTIME_VAL="$(uptime -p 2>/dev/null || uptime)"
DISK_VAL="$(df -h / | awk 'NR==2 {print $5 " used (" $3 "/" $2 ")"}')"
MEM_VAL="$(free -m | awk 'NR==2 {print $3 "/" $2 " MiB"}')"

HTTP_STATUS="SKIPPED"
HTTP_BODY=""

if command -v curl >/dev/null 2>&1; then
  TMP_BODY="$(mktemp)"
  if CODE="$(curl -fsS -m 3 -w '%{http_code}' -o "$TMP_BODY" "$HEALTH_URL" 2>/dev/null)"; then
    HTTP_STATUS="OK ($CODE)"
    HTTP_BODY="$(cat "$TMP_BODY")"
  else
    HTTP_STATUS="FAIL"
  fi
  rm -f "$TMP_BODY"
else
  HTTP_STATUS="NO_CURL"
fi

{
  echo "timestamp=$TIMESTAMP"
  echo "host=$HOSTNAME_VAL"
  echo "uptime=$UPTIME_VAL"
  echo "disk_root=$DISK_VAL"
  echo "memory=$MEM_VAL"
  echo "health_url=$HEALTH_URL"
  echo "http_check=$HTTP_STATUS"
  [ -n "$HTTP_BODY" ] && echo "http_payload=$HTTP_BODY"
} > "$OUT_FILE"

cat "$OUT_FILE"

if [ "$REQUIRE_HTTP" = "1" ] && [[ "$HTTP_STATUS" != OK* ]]; then
  echo "ERROR: Health endpoint check failed for $HEALTH_URL" >&2
  exit 1
fi
