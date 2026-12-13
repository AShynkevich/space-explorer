Space Explorer @VERSION@ - macOS (@ARCH@)
==================================================

Contents
  fix-gatekeeper.command  one-time helper, see "Install"
  Space Explorer.app      desktop app
  space-explorer-tui      terminal version (same features, no window)

Install
  1. Unzip the archive.
  2. Double-click "fix-gatekeeper.command".
     It clears the download flag that makes macOS claim the app is "damaged",
     checks the signature, copies the app to /Applications and starts it.

     If macOS refuses to open the helper, either right-click it and choose
     Open, or start it from Terminal (Gatekeeper never blocks that):

       bash ~/Downloads/space-explorer-@VERSION@-macos-@ARCH@/fix-gatekeeper.command

  3. By hand, without the helper: clear the flag, then drag the app over.

       xattr -dr com.apple.quarantine ~/Downloads/space-explorer-@VERSION@-macos-@ARCH@

     Drag the unzipped folder into Terminal after "com.apple.quarantine" to
     type its path for you. If the app is already installed and macOS keeps
     saying "app is damaged", clear the installed copy instead:

       xattr -dr com.apple.quarantine "/Applications/Space Explorer.app"

  Why: the app is signed only ad-hoc, not notarized by Apple, so macOS blocks it
  as soon as it carries the download flag. Right-click > Open usually does NOT
  help with the "damaged" message; the command above does. One-time per copy.
  Copies made over USB, from an SMB share or with scp carry no flag at all.

Terminal version
  Run ./space-explorer-tui in Terminal, optionally with a folder to scan.
  The helper already cleared it; otherwise:
       xattr -d com.apple.quarantine ./space-explorer-tui

Requirements
  - This build is for @ARCH@ Macs: arm64 = Apple Silicon, amd64 = Intel.
  - macOS 11 Big Sur or newer for the desktop app; macOS 13 for the TUI.
  - For protected folders (Desktop, Documents, Photos, Mail) grant Full Disk
    Access in System Settings > Privacy & Security; otherwise those folders
    show up as unreadable instead of being scanned.

Usage
  Pick a disk or folder, start a scan, then click folders to expand them.
  Sizes are allocated size on disk (like "du"); the colored bar is a folder's
  share of the scanned root.
