#!/usr/bin/env bash
# Package a built macOS app into a zip that can be copied to another Mac:
#   build/bin/space-explorer-<version>-macos-<arch>.zip
# Inside: "Space Explorer.app", the TUI and a README with the Gatekeeper steps.
#
# Usage: scripts/package-macos.sh [arch]      (default: this host's arch)
#
# The app is renamed here only; its bundle is unchanged, so the ad-hoc signature
# stays valid. The zip is written with `zip -X` so it has no AppleDouble (._*) junk.
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
OUT="$ROOT/build/bin"

arch="${1:-$(go env GOARCH)}"
arch="${arch#darwin/}"
src="$OUT/darwin-$arch"
app="$src/space-explorer.app"
if [ ! -d "$app" ]; then
  echo "error: $app not found; build it first: scripts/build.sh darwin/$arch" >&2
  exit 1
fi

version="$(/usr/libexec/PlistBuddy -c 'Print :CFBundleShortVersionString' \
  "$app/Contents/Info.plist" 2>/dev/null || true)"
version="${version:-1.0.0}"
name="space-explorer-$version-macos-$arch"
zip="$OUT/$name.zip"

stage="$(mktemp -d "${TMPDIR:-/tmp}/space-explorer-dist.XXXXXX")"
trap 'rm -rf "$stage"' EXIT
trap 'exit 130' INT TERM

mkdir -p "$stage/$name"
cp -R "$app" "$stage/$name/Space Explorer.app"
if [ -f "$src/space-explorer-tui" ]; then
  cp "$src/space-explorer-tui" "$stage/$name/"
fi
# Double-clickable helper that clears the quarantine flag on the target Mac.
install -m 755 "$ROOT/scripts/fix-gatekeeper.command" "$stage/$name/fix-gatekeeper.command"
sed -e "s/@VERSION@/$version/g" -e "s/@ARCH@/$arch/g" \
  "$ROOT/scripts/dist-readme-macos.txt" > "$stage/$name/README.txt"

# Renaming a bundle does not touch its contents, but check the seal anyway.
codesign --verify --deep --strict "$stage/$name/Space Explorer.app" \
  || { echo "error: signature of the packaged app does not verify" >&2; exit 1; }

rm -f "$zip"
(cd "$stage" && zip -r -X -q "$zip" "$name")
echo "dist: $zip"
echo "sha256: $(shasum -a 256 "$zip" | cut -d' ' -f1)"
