#!/bin/bash
# Build the Muse Boot standalone macOS launcher (own window, own video, own voice).
# Needs macOS + Xcode Command Line Tools (swiftc). Run on the Mac:
#   ./scripts/build-macos.sh
# Output: build/macos/Muse Boot.app
set -euo pipefail

repo_root="$(cd "$(dirname "$0")" && pwd)"
build_dir="$repo_root/build/macos"
app="$build_dir/Muse Boot.app"
source_dir="$repo_root/src/macos"
module_cache="$build_dir/module-cache"

if [[ "$(uname -s)" != Darwin ]]; then
  printf 'This build requires macOS and Xcode Command Line Tools.\n' >&2
  exit 1
fi
test -s "$repo_root/media/muse-boot.mp4"
mkdir -p "$app/Contents/MacOS" "$app/Contents/Resources" "$module_cache" "$build_dir/AppIcon.iconset"
cp "$source_dir/Info.plist" "$app/Contents/Info.plist"
version="$(tr -d '\r\n' < "$repo_root/VERSION")"
/usr/libexec/PlistBuddy -c "Set CFBundleShortVersionString $version" "$app/Contents/Info.plist"
xcrun swiftc -swift-version 5 -O -target arm64-apple-macosx13.0 \
  -module-cache-path "$module_cache" \
  -framework AppKit -framework AVFoundation -framework QuartzCore \
  "$source_dir/PlaybackProgressWatchdog.swift" "$source_dir/main.swift" -o "$app/Contents/MacOS/MuseBoot"
xcrun swift -module-cache-path "$module_cache" "$source_dir/icon.swift" "$build_dir/AppIcon.iconset"
cp "$build_dir/AppIcon.iconset.icns" "$app/Contents/Resources/AppIcon.icns"
cp "$repo_root/media/muse-boot.mp4" "$app/Contents/Resources/muse-boot.mp4"
codesign --force --sign - "$app"
codesign --verify --strict "$app"
printf 'Built: %s\n' "$app"
