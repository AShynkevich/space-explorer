# Space Explorer

A small desktop disk-usage analyser (in the spirit of WinDirStat / ncdu) for macOS,
Windows and Linux. Pick a disk or folder, scan it, then browse a lazy tree of folders
and files with sizes (B / KB / MB / GB) and a colored bar showing each row's share of
the scanned root.

Built for slow machines: Go scanner with 2-4 workers, only the biggest items are kept
in memory, and the UI uses the system webview (Wails) instead of a bundled browser.

## Using it

- Click a disk card (shows used space) or press **Choose folder...**; the scan starts immediately and **Cancel** stops it.
- Click a folder (or press Enter / Space / Right) to expand it, Left to collapse.
  Arrows, Home and End move the selection.
- Click the **Name** or **Size** column header to change the sort order.
- Select a folder and press **Rescan** to refresh just that folder; parent sizes update.
- **Reveal** shows the selected item in Finder / Explorer / your file manager.
- The footer shows "N unreadable" when some paths could not be read; click it for the list.
  On macOS, grant the app **Full Disk Access** (System Settings > Privacy & Security) to scan
  protected folders.

Sizes are allocated disk space (like `du`), symlinks are never followed and hard links are
counted once. Each folder lists its 200 largest entries plus an "N other items" row; files
under 1 MB are folded into that row.

## Terminal version

`space-explorer-tui [folder]` runs the same scanner in a terminal (SSH sessions, servers
without a desktop). Arrow keys or `j`/`k` move, Right/Left (or `l`/`h`) expand and collapse,
`s` sorts, `r` rescans the selected folder, `o` reveals it, `e` lists unreadable paths,
`b` switches between the disk list and the tree, `q` quits.

To pick a folder interactively (like Midnight Commander or Far), press `f` on the disk list: Enter or Right
opens a folder, Backspace or Left goes up, Space scans the highlighted folder, `c` scans the folder you are
in, `~` jumps home and `/` lets you type a path.

## Building

Requirements: Go, Node.js, and the [Wails v2 CLI](https://wails.io/docs/gettingstarted/installation)
(`go install github.com/wailsapp/wails/v2/cmd/wails@latest`).

```
wails dev                          # live-reload development
wails build                        # release build into build/bin
scripts/build.sh                   # every platform, collected per target
scripts/build.sh linux/amd64       # explicit targets (os/arch)
scripts/package-macos.sh [arch]    # zip of an already built macOS target
```

`scripts/build.sh` builds the app, `space-explorer-tui` and the `scantool` CLI into
`build/bin/<os>-<arch>/`, by default for darwin/{arm64,amd64}, windows/{amd64,arm64} and
linux/{amd64,arm64}. The Linux GUI needs GTK3 and WebKitGTK, so off Linux it is built in Docker
(`scripts/linux-builder.Dockerfile`); without Docker that GUI is skipped with a warning and the
CLIs are still built. The first emulated run (e.g. linux/amd64 on Apple Silicon) takes several
minutes; later runs reuse the image and Go caches.

Every macOS target also gets a ready-to-copy archive:
`build/bin/space-explorer-<version>-macos-<arch>.zip`, containing `Space Explorer.app`,
`space-explorer-tui`, a short README, and `fix-gatekeeper.command`. Double-clicking that helper
clears the download flag, checks the signature, offers to copy the app to `/Applications` and
starts it. The app is ad-hoc signed, not notarized by Apple, so macOS blocks it as soon as it
carries the download flag and may even call it "damaged" — the app itself is fine. By hand:

```
xattr -dr com.apple.quarantine ~/Downloads/space-explorer-<version>-macos-<arch>
xattr -dr com.apple.quarantine "/Applications/Space Explorer.app"
```

Right-click → Open usually does not help for the "damaged" variant; these commands do. Copies
made from a USB stick, an SMB share or with `scp` carry no flag at all. For Desktop, Documents or
Mail, grant Full Disk Access, otherwise those folders are reported as unreadable.

| Platform | Notes |
|---|---|
| macOS | Uses the built-in WebKit; builds for arm64 and amd64 from any Mac. `scripts/build.sh` also writes the zip above. |
| Windows | Needs WebView2 (included in Windows 10/11). Cross-compiles from macOS with `wails build -platform windows/amd64`; add `-nsis` on Windows for an installer. Not yet run on a real Windows machine. |
| Linux | Needs GTK3 and WebKitGTK (`libwebkit2gtk-4.1`); built in Docker when the host is not Linux. Not yet run on a real Linux machine. |

## Development

```
go test -race ./...          # Go unit tests
go vet ./... && gofmt -l .   # must print nothing
(cd frontend && npm test)    # JS unit tests
go build -o /tmp/scantool ./cmd/scantool && /tmp/scantool -depth 2 <folder>   # CLI scanner
```

Layout and conventions (source files stay under 200 lines, one package per responsibility)
are described in `CLAUDE.md`; the original plan is in `doc/PLAN.md`.

## Measured resource use (Apple M4 Pro, SSD)

| Scan | Time | Retained nodes | Scanner peak RSS |
|---|---|---|---|
| Home folder, 200 GB, 1.4M files | 15 s | 23k | 20 MB |
| `/`, 274 GB, 2.3M files | 23 s | 44k | 29 MB |

Whole app idle on macOS (Go process + WebKit helpers): about 160 MB. Totals match `du`.

## License

Space Explorer is free software, released under the GNU General Public License v3.0.
See [LICENSE](LICENSE) for the full text.
