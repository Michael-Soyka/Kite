#!/bin/sh
# Packs a Linux release build into the files that go to GitHub Releases:
#   Kite-v<version>-amd64.AppImage  AppImage built by `tauri build --bundles deb appimage`
#   Kite-v<version>-amd64.deb       Debian package from the same build
#   SHA256SUMS.txt
# Usage: scripts/package.sh [out]   (run from the repository root after `npx tauri build --bundles deb appimage`)
set -eu

root=$(cd "$(dirname "$0")/.." && pwd)
out=$(realpath -m "${1:-release}")
version=$(node -p "require('$root/src-tauri/tauri.conf.json').version")
bundle="$root/src-tauri/target/release/bundle"

rm -rf "$out"
mkdir -p "$out"
cp "$bundle/appimage/Kite_${version}_amd64.AppImage" "$out/Kite-v$version-amd64.AppImage"
cp "$bundle/deb/Kite_${version}_amd64.deb" "$out/Kite-v$version-amd64.deb"

cd "$out"
sha256sum Kite-* > SHA256SUMS.txt
ls -l
