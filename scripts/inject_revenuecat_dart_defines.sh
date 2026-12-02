#!/usr/bin/env bash
# Inject RevenueCat public SDK keys into dart_defines/*.json for CI builds.
# Usage:
#   scripts/inject_revenuecat_dart_defines.sh production
#   scripts/inject_revenuecat_dart_defines.sh staging-ios
#   scripts/inject_revenuecat_dart_defines.sh staging-android
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
MODE="${1:-}"

require_secret() {
  local name="$1"
  if [[ -z "${!name:-}" ]]; then
    echo "Missing required secret/env: $name" >&2
    exit 1
  fi
}

inject_json() {
  local file="$1"
  local ios_key="$2"
  local android_key="$3"
  python3 - "$file" "$ios_key" "$android_key" <<'PY'
import json, sys
path, ios_key, android_key = sys.argv[1], sys.argv[2], sys.argv[3]
with open(path, encoding="utf-8") as f:
    raw = f.read().strip()
data = json.loads(raw) if raw else {}
data["REVENUECAT_API_KEY_IOS"] = ios_key
data["REVENUECAT_API_KEY_ANDROID"] = android_key
with open(path, "w", encoding="utf-8") as f:
    json.dump(data, f, indent=2)
    f.write("\n")
print(f"Updated {path}")
PY
}

case "$MODE" in
  production)
    require_secret REVENUECAT_API_KEY_IOS_PRODUCTION
    require_secret REVENUECAT_API_KEY_ANDROID_PRODUCTION
    inject_json \
      "$ROOT/dart_defines/production.json" \
      "$REVENUECAT_API_KEY_IOS_PRODUCTION" \
      "$REVENUECAT_API_KEY_ANDROID_PRODUCTION"
    ;;
  staging-ios)
    require_secret REVENUECAT_API_KEY_IOS_STAGING
    # Android key unused for iOS builds; prefer staging Android if present.
    ANDROID_KEY="${REVENUECAT_API_KEY_ANDROID_STAGING:-test_tVXUfclFaVatXHjhAjKCCqrlepH}"
    inject_json \
      "$ROOT/dart_defines/staging.json" \
      "$REVENUECAT_API_KEY_IOS_STAGING" \
      "$ANDROID_KEY"
    ;;
  staging-android)
    # Staging App Distribution is for release QA, not Play Billing.
    # Real Play purchases are tested on the prod package via Play Internal
    # (goog_ production key). Keep Test Store keys here.
    echo "staging-android: using Test Store keys in dart_defines/staging.json"
    ;;
  *)
    echo "Usage: $0 production|staging-ios|staging-android" >&2
    exit 2
    ;;
esac
