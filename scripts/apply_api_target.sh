#!/usr/bin/env bash
# Point a production-flavor build at the dev backend.
# Usage: scripts/apply_api_target.sh <production|dev>
# For "dev", reads DEV_API_BASE_URL, DEV_REVERB_HOST and DEV_REVERB_APP_KEY
# (repository variables, not secrets) and merges them into
# dart_defines/production.json. "production" leaves the file untouched.
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
TARGET="${1:-production}"
FILE="$ROOT/dart_defines/production.json"

case "$TARGET" in
  production)
    echo "API target: production (no override)"
    ;;
  dev)
    for name in DEV_API_BASE_URL DEV_REVERB_HOST DEV_REVERB_APP_KEY; do
      if [[ -z "${!name:-}" ]]; then
        echo "Missing repository variable: $name" >&2
        exit 1
      fi
    done
    tmp="$(mktemp)"
    jq --arg api "$DEV_API_BASE_URL" \
       --arg host "$DEV_REVERB_HOST" \
       --arg key "$DEV_REVERB_APP_KEY" \
       '.API_BASE_URL = $api | .REVERB_HOST = $host | .REVERB_APP_KEY = $key' \
       "$FILE" > "$tmp"
    mv "$tmp" "$FILE"
    echo "API target: dev ($DEV_API_BASE_URL)"
    ;;
  *)
    echo "Unknown API target: $TARGET (use production or dev)" >&2
    exit 1
    ;;
esac
