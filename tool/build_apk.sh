#!/usr/bin/env bash
set -euo pipefail

# Build the release APK against a deployed PriceEye Worker.
# Usage:
#   PRICEEYE_API_BASE=https://priceeye-api.<subdomain>.workers.dev ./tool/build_apk.sh

if [[ -z "${PRICEEYE_API_BASE:-}" ]]; then
  echo "error: PRICEEYE_API_BASE is required." >&2
  echo "example: PRICEEYE_API_BASE=https://priceeye-api.example.workers.dev ./tool/build_apk.sh" >&2
  exit 1
fi

if [[ "${PRICEEYE_API_BASE}" != https://* ]]; then
  echo "error: PRICEEYE_API_BASE must start with https:// for a release build." >&2
  exit 1
fi

# Trim a trailing slash so client URLs do not contain a double slash.
API_BASE="${PRICEEYE_API_BASE%/}"

cd "$(dirname "$0")/.."

flutter pub get
flutter build apk --release \
  --dart-define=PRICEEYE_API_BASE="${API_BASE}"

echo
echo "Built build/app/outputs/flutter-apk/app-release.apk"
