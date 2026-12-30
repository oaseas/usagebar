#!/bin/bash
set -euo pipefail

if [[ $# -ne 3 ]]; then
  echo "Usage: $0 <archive.zip> <expected-version> <expected-build>" >&2
  exit 2
fi

ZIP="$1"
VERSION="$2"
BUILD="$3"
STAGED_APP="dist/UsageBar.app"

[[ "$(basename "$ZIP")" == "UsageBar-${VERSION}-macos-universal.zip" ]]
test -f "$ZIP"

TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT
ditto -x -k "$ZIP" "$TMP"
APP="$TMP/UsageBar.app"
PLIST="$APP/Contents/Info.plist"
BIN="$APP/Contents/MacOS/UsageBar"

# Validate the final ZIP, not just the staging directory.
[[ "$(/usr/libexec/PlistBuddy -c 'Print :CFBundleIdentifier' "$PLIST")" == "io.github.oaseas.usagebar" ]]
[[ "$(/usr/libexec/PlistBuddy -c 'Print :CFBundleShortVersionString' "$PLIST")" == "$VERSION" ]]
[[ "$(/usr/libexec/PlistBuddy -c 'Print :CFBundleVersion' "$PLIST")" == "$BUILD" ]]
[[ "$(/usr/libexec/PlistBuddy -c 'Print :LSMinimumSystemVersion' "$PLIST")" == "13.0" ]]
ARCHS="$(lipo -archs "$BIN")"
[[ "$ARCHS" == *arm64* && "$ARCHS" == *x86_64* ]]
codesign --verify --deep --strict --verbose=2 "$APP"
test -f "$APP/Contents/Resources/AppIcon.icns"
test -f "$APP/Contents/Resources/UsageBarLogo.png"
cmp "$BIN" "$STAGED_APP/Contents/MacOS/UsageBar"
cmp "$PLIST" "$STAGED_APP/Contents/Info.plist"
printf 'Verified final archive: version %s, build %s, architectures %s\n' "$VERSION" "$BUILD" "$ARCHS"
