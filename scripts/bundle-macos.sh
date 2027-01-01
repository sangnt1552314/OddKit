#!/bin/bash
# Builds dist/OddKit.app, signed for this Mac only. To share it with others, it also needs a
# Developer ID signature and notarization from Apple.
set -euo pipefail
cd "$(dirname "$0")/.."

version=$(sed -n 's/^ *version: "\(.*\)".*/\1/p' package.blood)
[ -n "$version" ] || { echo "No version found in package.blood" >&2; exit 1; }

# Assemble next to the final place, so a failed build leaves the last good app alone.
mkdir -p dist
work=$(mktemp -d dist/.bundle.XXXXXX)
trap 'rm -rf "$work"' EXIT
app="$work/OddKit.app"
mkdir -p "$app/Contents/MacOS" "$app/Contents/Resources"

blood build -o "$app/Contents/MacOS/oddkit"
cp assets/OddKit.icns "$app/Contents/Resources/OddKit.icns"
cp LICENSE "$app/Contents/Resources/LICENSE"

cat > "$app/Contents/Info.plist" <<PLIST
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
  <key>CFBundleDevelopmentRegion</key><string>en</string>
  <key>CFBundleExecutable</key><string>oddkit</string>
  <key>CFBundleIconFile</key><string>OddKit</string>
  <key>CFBundleIdentifier</key><string>io.github.sangnt1552314.oddkit</string>
  <key>CFBundleInfoDictionaryVersion</key><string>6.0</string>
  <key>CFBundleName</key><string>OddKit</string>
  <key>CFBundlePackageType</key><string>APPL</string>
  <key>CFBundleShortVersionString</key><string>$version</string>
  <key>CFBundleVersion</key><string>$version</string>
  <key>LSApplicationCategoryType</key><string>public.app-category.developer-tools</string>
  <key>LSMinimumSystemVersion</key><string>15.0</string>
  <key>NSHighResolutionCapable</key><true/>
</dict>
</plist>
PLIST
plutil -lint -s "$app/Contents/Info.plist"

codesign --force --sign - "$app"
codesign --verify --deep --strict "$app"

rm -rf dist/OddKit.app
mv "$app" dist/OddKit.app
echo "Built dist/OddKit.app ($version)"
