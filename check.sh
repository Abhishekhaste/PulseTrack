#!/bin/bash

TARGET_URL="${1:-https://example.com}"

echo "Running PulseTrack endpoint check on: $TARGET_URL"
STATUS_CODE=$(curl -s -o /dev/null -w "%{http_code}" "$TARGET_URL")

if [ "$STATUS_CODE" -eq 200 ]; then
  echo "HEALTHY: $TARGET_URL returned HTTP $STATUS_CODE"
  exit 0
else
  echo "UNHEALTHY: $TARGET_URL returned HTTP $STATUS_CODE"
  exit 1
fi
