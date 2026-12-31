#!/usr/bin/env bash
# Usage: ANDROID_SIGNING_KEY=<password>:<base64 PKCS12> sign-apk.sh unsigned.apk signed.apk
set -euo pipefail

# Public fingerprint of the release certificate. A wrong or damaged key must
# never publish, because phones would refuse it as an update.
EXPECTED="${EXPECTED_CERT:-66f9ac47ce95707d7f227521f8dfc7fa7e5944082f9b6818fbf7fa2ca0281ca6}"

APKSIGNER="$(command -v apksigner || ls -d "${ANDROID_HOME:?}"/build-tools/*/apksigner | sort -V | tail -1)"
key="$(printf %s "${ANDROID_SIGNING_KEY:?missing}" | tr -d '[:space:]')"
export KS_PASS="${key%%:*}"
[ -n "${GITHUB_ACTIONS:-}" ] && echo "::add-mask::$KS_PASS"

ks="$(mktemp)"
trap 'rm -f "$ks"' EXIT
printf %s "${key#*:}" | base64 -d > "$ks"

"$APKSIGNER" sign --ks "$ks" --ks-type PKCS12 --ks-key-alias spent \
  --ks-pass env:KS_PASS --out "$2" "$1"

got="$("$APKSIGNER" verify --print-certs "$2" | sed -n 's/.*certificate SHA-256 digest: //p' | head -1)"
if [ "$got" != "$EXPECTED" ]; then
  rm -f "$2"
  echo "::error::ANDROID_SIGNING_KEY is not the Spent release key" >&2
  exit 1
fi
echo "Signed with the Spent release key"
