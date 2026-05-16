#!/bin/zsh
set -euo pipefail

PROJECT_ROOT="$(cd "$(dirname "$0")/.." && pwd)"
BUILD_ROOT="/tmp/MacMedicBuild"

rm -rf "$BUILD_ROOT"
mkdir -p "$BUILD_ROOT"

rsync -a --delete \
  --exclude BuildProducts \
  --exclude BuildProductsAppStore \
  --exclude BuildProductsAppStoreTarget \
  --exclude Builds \
  --exclude '*.xcuserdata' \
  "$PROJECT_ROOT/" "$BUILD_ROOT/"

cd "$BUILD_ROOT"
xcodegen generate
rm -rf BuildProducts

xcodebuild \
  -project MacMedic.xcodeproj \
  -scheme MacMedicAppStore \
  -configuration Debug \
  -destination 'platform=macOS,arch=arm64' \
  -derivedDataPath BuildProducts \
  CODE_SIGNING_ALLOWED=NO \
  build

APP="$BUILD_ROOT/BuildProducts/Build/Products/Debug/MacMedic.app"

if find "$APP" -iname '*.pkg' -print | grep -q .; then
  echo "ERROR: App Store build contains a package file." >&2
  find "$APP" -iname '*.pkg' -print >&2
  exit 1
fi

rm -rf "$PROJECT_ROOT/Builds/MacMedic App Store.app"
mkdir -p "$PROJECT_ROOT/Builds"
ditto "$APP" "$PROJECT_ROOT/Builds/MacMedic App Store.app"
xattr -dr com.apple.quarantine "$PROJECT_ROOT/Builds/MacMedic App Store.app" 2>/dev/null || true

echo "Built: $PROJECT_ROOT/Builds/MacMedic App Store.app"
echo "Verified: no bundled package files in App Store build."

