#!/bin/sh
# Packs a macOS release build into the files that go to GitHub Releases:
#   Kite-v<version>-macos-arm64.dmg          Kite.app from `tauri build --bundles app` and a link to /Applications
#   Kite-v<version>-macos-arm64.app.tar.gz   the same Kite.app for the updater (scripts/updater.mjs signs it)
#   SHA256SUMS.txt
# Usage: scripts/package-macos.sh [out]   (run from the repository root after `npx tauri build --bundles app`)
#
# The dmg is made with hdiutil, not Tauri's dmg bundler: that one lays out the window through Finder
# with AppleScript, which times out without automation rights (CI runners, a session over SSH).
# The app is signed ad hoc only (`signingIdentity: "-"` in tauri.conf.json), without notarization.
set -eu

root=$(cd "$(dirname "$0")/.." && pwd)
mkdir -p "${1:-release}"
out=$(cd "${1:-release}" && pwd)
version=$(node -p "require('$root/src-tauri/tauri.conf.json').version")
app="$root/src-tauri/target/release/bundle/macos/Kite.app"

[ -d "$app" ] || { echo "No $app: run npx tauri build --bundles app first" >&2; exit 1; }
codesign --verify --strict "$app"

rm -rf "$out"
mkdir -p "$out"

stage=$(mktemp -d)
trap 'rm -rf "$stage"' EXIT
# ditto keeps the bundle's signature, links and extended attributes as they are.
ditto "$app" "$stage/Kite.app"
ln -s /Applications "$stage/Applications"
hdiutil create -volname "Kite" -srcfolder "$stage" -fs HFS+ -format UDZO -ov "$out/Kite-v$version-macos-arm64.dmg" >/dev/null
# One Kite.app at the top, as the updater unpacks it in place of the installed one; no ._ AppleDouble files.
COPYFILE_DISABLE=1 tar -czf "$out/Kite-v$version-macos-arm64.app.tar.gz" -C "$stage" Kite.app

cd "$out"
shasum -a 256 Kite-* > SHA256SUMS.txt
ls -l
