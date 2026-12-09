#!/usr/bin/env bash
set -euo pipefail

binary="${1:?usage: bundle_macos.sh <binary> <output-dir>}"
output_dir="${2:?usage: bundle_macos.sh <binary> <output-dir>}"

repo_root="$(cd "$(dirname "$0")/.." && pwd)"
version="${APP_VERSION:-$(sed -n 's/^version = "\(.*\)"/\1/p' "$repo_root/Cargo.toml" | head -n 1)}"
version="${version#v}"
app="$output_dir/LISTEN.moe.app"
iconset="$(mktemp -d)/AppIcon.iconset"

rm -rf "$app"
mkdir -p "$app/Contents/MacOS" "$app/Contents/Resources" "$iconset"
cp "$binary" "$app/Contents/MacOS/listen-moe"

for entry in 16x16:16 16x16@2x:32 32x32:32 32x32@2x:64 128x128:128 128x128@2x:256 256x256:256; do
    name="${entry%%:*}"
    size="${entry##*:}"
    sips -z "$size" "$size" "$repo_root/assets/app-icon.png" --out "$iconset/icon_${name}.png" >/dev/null
done
iconutil -c icns "$iconset" -o "$app/Contents/Resources/AppIcon.icns"

cat >"$app/Contents/Info.plist" <<PLIST
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
    <key>CFBundleName</key>
    <string>LISTEN.moe</string>
    <key>CFBundleDisplayName</key>
    <string>LISTEN.moe</string>
    <key>CFBundleIdentifier</key>
    <string>moe.listen.desktop</string>
    <key>CFBundleExecutable</key>
    <string>listen-moe</string>
    <key>CFBundleIconFile</key>
    <string>AppIcon</string>
    <key>CFBundlePackageType</key>
    <string>APPL</string>
    <key>CFBundleShortVersionString</key>
    <string>$version</string>
    <key>CFBundleVersion</key>
    <string>$version</string>
    <key>LSMinimumSystemVersion</key>
    <string>11.0</string>
    <key>NSHighResolutionCapable</key>
    <true/>
</dict>
</plist>
PLIST

codesign --force --deep --sign - "$app"
