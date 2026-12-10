#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "$0")" && pwd)"
APP_DIR="$ROOT_DIR/NotchChargeBorder.app"
MACOS_DIR="$APP_DIR/Contents/MacOS"
DIST_DIR="$ROOT_DIR/dist"
BUILD_TMP="$(mktemp -d)"
trap 'rm -rf "$BUILD_TMP"' EXIT

VERSION="1.1.1"
ARCHIVE="$DIST_DIR/NotchChargeBorder-${VERSION}.zip"

mkdir -p "$MACOS_DIR" "$DIST_DIR"
cp "$ROOT_DIR/Info.plist" "$APP_DIR/Contents/Info.plist"

FRAMEWORKS=(
  -framework AppKit
  -framework CoreGraphics
  -framework QuartzCore
  -framework IOKit
)

echo "Compiling arm64..."
swiftc -O -target arm64-apple-macosx13.0 "${FRAMEWORKS[@]}" \
  "$ROOT_DIR/Sources/main.swift" -o "$BUILD_TMP/NotchChargeBorder-arm64"

echo "Compiling x86_64..."
swiftc -O -target x86_64-apple-macosx13.0 "${FRAMEWORKS[@]}" \
  "$ROOT_DIR/Sources/main.swift" -o "$BUILD_TMP/NotchChargeBorder-x86_64"

echo "Creating universal binary..."
lipo -create -output "$MACOS_DIR/NotchChargeBorder" \
  "$BUILD_TMP/NotchChargeBorder-arm64" \
  "$BUILD_TMP/NotchChargeBorder-x86_64"
chmod +x "$MACOS_DIR/NotchChargeBorder"

find "$APP_DIR" -name '.DS_Store' -delete

echo "Creating release archive: $ARCHIVE"
rm -f "$ARCHIVE"
ditto -c -k --keepParent "$APP_DIR" "$ARCHIVE"

echo ""
echo "Universal binary architectures:"
lipo -info "$MACOS_DIR/NotchChargeBorder"
echo ""
echo "Archive SHA-256:"
shasum -a 256 "$ARCHIVE"
