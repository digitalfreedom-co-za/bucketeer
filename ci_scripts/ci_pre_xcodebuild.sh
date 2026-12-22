#!/bin/sh
# ci_pre_xcodebuild.sh — runs in Xcode Cloud right before
# `xcodebuild` fires. Use it to guard against ship-blockers that
# Xcode itself won't catch (missing icon source, dead entitlements
# left enabled, etc.).
#
# Anything we want to enforce per-build lives here so the build
# fails fast at Apple's expense, not after the App Store reviewer
# has to point it out.

set -euo pipefail

REPO_ROOT="$(cd "$(dirname "$0")/.." && pwd)"

echo "Bucketeer CI — pre-xcodebuild preflight"
echo "========================================"

# The Composer layers and the classic fallback ship together.
check_asset() {
  if [ ! -s "$REPO_ROOT/Bucketeer/$1" ]; then
    echo "::error::Missing or empty icon asset: $1"
    exit 1
  fi
}
check_asset "AppIcon.icon/icon.json"
for layer in cloud bucket handle; do
  check_asset "AppIcon.icon/Assets/$layer.svg"
done
catalog="Assets.xcassets/AppIcon.appiconset"
check_asset "$catalog/Contents.json"
for size in 16 32 128 256 512; do
  check_asset "$catalog/icon_${size}x${size}.png"
  check_asset "$catalog/icon_${size}x${size}@2x.png"
done

# 2. Surface any TODO-blocker markers the team uses for stop-the-ship
#    work-in-progress notes. Adjust the pattern when your team picks
#    a different convention; we look for the exact string `SHIP_BLOCKER`.
if grep -RIn --include='*.swift' 'SHIP_BLOCKER' "$REPO_ROOT/Bucketeer" "$REPO_ROOT/BucketeerCore" >/dev/null 2>&1; then
  echo "::error::SHIP_BLOCKER markers still present in source — refusing to build."
  grep -RIn --include='*.swift' 'SHIP_BLOCKER' "$REPO_ROOT/Bucketeer" "$REPO_ROOT/BucketeerCore"
  exit 1
fi

# 3. Production builds must keep the file-provider entitlement
#    consistent with the host. Quick existence check — Xcode will
#    surface signature mismatches itself.
if [ ! -f "$REPO_ROOT/Bucketeer/Bucketeer.entitlements" ]; then
  echo "::error::Bucketeer.entitlements is missing."
  exit 1
fi

echo "Preflight passed."
