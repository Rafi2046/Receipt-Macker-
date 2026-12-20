#!/usr/bin/env bash
# Builds the signed Play bundle with the real AdMob ids.
# Needs android/key.properties and config/release.json (both gitignored).
# Copy the *.example files next to them to start.
set -euo pipefail
cd "$(dirname "$0")/.."

defines=config/release.json
fail() { printf '\033[31m%s\033[0m\n' "$1" >&2; exit 1; }

[[ -f android/key.properties ]] || fail "Missing android/key.properties (see android/key.properties.example)."
[[ -f $defines ]] || fail "Missing $defines (see config/release.example.json)."
grep -q 'XXXXXXXX' "$defines" && fail "$defines still has placeholder ids."
grep -q '3940256099942544' "$defines" && fail "$defines has Google's test ad ids."
for key in ADMOB_APP_ID ADMOB_BANNER_ID ADMOB_INTERSTITIAL_ID ADMOB_REWARDED_ID; do
  grep -q "\"$key\"" "$defines" || fail "$defines is missing $key."
done

./scripts/check.sh
flutter build appbundle --release --dart-define-from-file="$defines"

printf '\n\033[32mBundle: build/app/outputs/bundle/release/app-release.aab\033[0m\n'
