#!/bin/sh
# preflight.sh — local sanity check before pushing to `test` /
# `beta` / `main`. Mirrors what Xcode Cloud's ci_pre_xcodebuild.sh
# enforces so the dev finds the issue at their desk instead of after
# triggering an Xcode Cloud build.
#
# Run with:    sh scripts/preflight.sh
#
# Exit codes:
#   0  everything OK
#   1  at least one ship-blocker

set -euo pipefail
REPO_ROOT="$(cd "$(dirname "$0")/.." && pwd)"
status=0

red()    { printf '\033[31m%s\033[0m\n' "$1"; }
yellow() { printf '\033[33m%s\033[0m\n' "$1"; }
green()  { printf '\033[32m%s\033[0m\n' "$1"; }

echo "Bucketeer preflight"
echo "==================="

sh "$REPO_ROOT/ci_scripts/ci_pre_xcodebuild.sh"

# Entitlements files and privacy manifests exist for host + extension
for plist in \
  "Bucketeer/Bucketeer.entitlements" \
  "Bucketeer File Provider/BucketeerFileProvider.entitlements" \
  "Bucketeer/Resources/PrivacyInfo.xcprivacy" \
  "Bucketeer File Provider/PrivacyInfo.xcprivacy"; do
  if [ ! -f "$REPO_ROOT/$plist" ]; then
    red "Missing file: $plist"
    status=1
  elif ! plutil -lint "$REPO_ROOT/$plist" >/dev/null 2>&1; then
    red "Invalid plist: $plist"
    status=1
  fi
done

# Run the package suite for the release check. Pass --filter for focused checks.
echo "Running BucketeerCore tests…"
if swift test --package-path "$REPO_ROOT/BucketeerCore" "$@"; then
  green "BucketeerCore tests passed"
else
  red "BucketeerCore tests failed"
  status=1
fi

# Local edits are not part of a push.
if [ -n "$(git -C "$REPO_ROOT" status --porcelain)" ]; then
  yellow "Working tree has uncommitted changes — push will not include them."
  git -C "$REPO_ROOT" status --short
fi

if [ "$status" -eq 0 ]; then
  green "Preflight passed — ready to push."
else
  red "Preflight failed — fix the issues above before pushing to test/beta/main."
fi
exit "$status"
