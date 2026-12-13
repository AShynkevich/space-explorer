#!/bin/bash
# Space Explorer - macOS Gatekeeper fix.
#
# macOS refuses to start an ad-hoc signed app ("app is damaged", "cannot be
# verified") as soon as it carries the download (quarantine) flag, which browsers,
# Mail, AirDrop and messengers set on every file they save. The app itself is fine.
# This script clears the flag, checks that the bundle is intact, optionally copies
# the app into /Applications and starts it.
#
# Run it by double-clicking, or from Terminal (no Gatekeeper dialog that way):
#   bash fix-gatekeeper.command
#
# INSTALL_DIR sets the destination (default /Applications); used by the tests.
set -euo pipefail

install_dir="${INSTALL_DIR:-/Applications}"
here="$(cd "$(dirname "$0")" && pwd)"

say() { printf '%s\n' "$*"; }
ask() { # question -> 0 = yes; non-interactive runs answer yes
  [ -t 0 ] || return 0
  local answer=""
  read -r -p "$1 [Y/n] " answer || true
  case "$answer" in [nN]*) return 1 ;; *) return 0 ;; esac
}

app=""
for candidate in "$here"/*.app; do
  if [ -d "$candidate" ]; then app="$candidate"; break; fi
done
# Fallback: the app was already moved, and only this script is left in Downloads.
if [ -z "$app" ] && [ -d "$install_dir/Space Explorer.app" ]; then
  app="$install_dir/Space Explorer.app"
fi
name=""
if [ -n "$app" ]; then name="$(basename "$app")"; fi

say "Space Explorer - macOS Gatekeeper fix"
say "Folder: $here"
say

# 1. Clear the download flag: the whole folder, so the TUI is cleared too.
xattr -dr com.apple.quarantine "$here" 2>/dev/null || true
say "Quarantine flag cleared for this folder."
if [ -n "$name" ] && [ -d "$install_dir/$name" ]; then
  xattr -dr com.apple.quarantine "$install_dir/$name" 2>/dev/null || true
  say "Cleared it for $install_dir/$name as well."
fi

if [ -z "$app" ]; then
  say "No .app in this folder. Run the script from the unzipped archive."
  exit 1
fi

# 2. Is the bundle really intact? Ad-hoc signatures verify, they are just not trusted.
if codesign --verify --deep --strict "$app" 2>/dev/null; then
  say "Signature: intact (ad-hoc and not notarized - expected, not a problem)."
else
  say "Signature: does NOT verify, so this copy may really be broken."
  say "Delete the folder, unzip the archive again and rerun this script."
  exit 1
fi

# 3. Offer to install it next to the other apps.
app_dir="$(cd "$(dirname "$app")" && pwd -P)"
dest="$(cd "$install_dir" 2>/dev/null && pwd -P || printf '%s' "$install_dir")"
if [ "$app_dir" != "$dest" ] && [ -w "$install_dir" ]; then
  if ask "Copy \"$name\" to $install_dir?"; then
    rm -rf "${install_dir:?}/$name"
    cp -R "$app" "$install_dir/$name"
    xattr -dr com.apple.quarantine "$install_dir/$name" 2>/dev/null || true
    app="$install_dir/$name"
    say "Installed: $app"
  fi
fi

# 4. Start it.
say "Starting $(basename "$app")..."
open "$app"
say
say "Done. This is needed once per copy of the app; quitting or rebooting"
say "does not bring the block back."
