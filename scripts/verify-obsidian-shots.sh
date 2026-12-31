#!/usr/bin/env bash
# Capture on-demand visual verification screenshots of SHOWCASE.md inside a
# running Obsidian instance using the Obsidian CLI (`obsidian dev:screenshot`).
# Copies SHOWCASE.md into a temporary note, captures Light (Reading/Source) and
# Dark (Reading/Source) frames, optionally crops out sidebar/chrome for public
# sharing, and always removes the temp note and restores the original theme.
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"
# shellcheck source-path=SCRIPTDIR
# shellcheck source=lib/common.sh
. "$SCRIPT_DIR/lib/common.sh"

PUBLIC_CROP=0
OUT_DIR=""
VAULT_DIR=""
TMP_NOTE="_sw_theme_SHOWCASE_tmp.md"

usage() {
  cat <<'EOF'
Usage: verify-obsidian-shots.sh [--public] [--out DIR] [VAULT_DIR]

Opens a temporary copy of SHOWCASE.md in a running Obsidian window, captures
Light (Reading top/table/code/mermaid + Source top/code) and Dark (Reading
top/code + Source top) screenshots via `obsidian dev:screenshot`, cleans up
the temporary note, and restores the original Obsidian color mode.

Options:
  --public     Crop out sidebar, top tab bar, and bottom status bar so vault
               folders and note titles are not exposed (uses Swift on macOS).
  --out DIR    Directory to write PNG screenshots (required or defaults to
               a timestamped temp directory under /tmp).
  -h, --help   Show this help.
EOF
}

while [ $# -gt 0 ]; do
  case "$1" in
    --public) PUBLIC_CROP=1 ;;
    --out)
      shift
      [ $# -gt 0 ] || die "--out requires a directory path"
      OUT_DIR="$1"
      ;;
    -h | --help)
      usage
      exit 0
      ;;
    --)
      shift
      break
      ;;
    -*) die "unknown option: $1 (try --help)" ;;
    *)
      [ -z "$VAULT_DIR" ] || die "only one VAULT_DIR may be given"
      VAULT_DIR="$1"
      ;;
  esac
  shift
done

if [ $# -gt 0 ]; then
  [ -z "$VAULT_DIR" ] || die "only one VAULT_DIR may be given"
  VAULT_DIR="$1"
  shift
  [ $# -eq 0 ] || die "too many arguments"
fi

command -v obsidian >/dev/null 2>&1 || die "obsidian CLI not found in PATH"
[ -f "$REPO_ROOT/SHOWCASE.md" ] || die "missing $REPO_ROOT/SHOWCASE.md"

if [ -z "$VAULT_DIR" ]; then
  if [ -n "${OBSIDIAN_VAULT:-}" ]; then
    VAULT_DIR="$OBSIDIAN_VAULT"
  else
    VAULT_DIR="$(obsidian vault info=path 2>/dev/null || true)"
  fi
fi
[ -n "$VAULT_DIR" ] && [ -d "$VAULT_DIR" ] || die "cannot determine Obsidian vault path; pass VAULT_DIR or ensure Obsidian is running"

if [ -z "$OUT_DIR" ]; then
  OUT_DIR="/tmp/sw-theme-shots-$(date +%Y%m%d-%H%M%S)"
fi
mkdir -p "$OUT_DIR"

TMP_PATH="$VAULT_DIR/$TMP_NOTE"
RAW_DIR="$OUT_DIR"
if [ "$PUBLIC_CROP" = "1" ]; then
  RAW_DIR="$(mktemp -d)"
fi

ORIG_THEME="$(obsidian eval code='document.body.classList.contains("theme-dark") ? "obsidian" : "moonstone"' 2>/dev/null | sed 's/^=> //' | tr -d '"' | tr -d '[:space:]' || true)"
case "$ORIG_THEME" in
  moonstone | obsidian) ;;
  *) ORIG_THEME="moonstone" ;;
esac

cleanup() {
  rm -f "$TMP_PATH"
  if [ "$PUBLIC_CROP" = "1" ] && [ -d "$RAW_DIR" ]; then
    rm -rf "$RAW_DIR"
  fi
  obsidian eval code="(() => { app.changeTheme(\"$ORIG_THEME\"); for (const l of app.workspace.getLeavesOfType(\"markdown\")) { if (l.view?.file?.path === \"$TMP_NOTE\") l.detach(); } })()" >/dev/null 2>&1 || true
}
trap cleanup EXIT

log "Vault: $VAULT_DIR (original theme: $ORIG_THEME)"
log "Output: $OUT_DIR (public crop: $PUBLIC_CROP)"

cp "$REPO_ROOT/SHOWCASE.md" "$TMP_PATH"

indexed=0
for _ in 1 2 3 4 5 6 7 8 9 10 11 12; do
  if [ "$(obsidian eval code="!!app.vault.getAbstractFileByPath(\"$TMP_NOTE\")" 2>/dev/null | sed 's/^=> //' | tr -d '[:space:]')" = "true" ]; then
    indexed=1
    break
  fi
  sleep 0.5
done
[ "$indexed" = "1" ] || die "Obsidian did not index $TMP_NOTE in time"

obsidian open path="$TMP_NOTE" newtab >/dev/null
sleep 0.8

if [ "$(detect_platform)" = "macos" ] && command -v osascript >/dev/null 2>&1; then
  osascript -e 'tell application "Obsidian" to activate' >/dev/null 2>&1 || true
fi

wait_paint() {
  obsidian eval code='new Promise(r => requestAnimationFrame(() => requestAnimationFrame(() => setTimeout(() => r("ok"), 180))))' >/dev/null
}

set_mode() {
  local theme="$1" mode="$2" source="$3"
  obsidian eval code="(async () => { await app.customCss.readSnippets(); app.customCss.setCssEnabledStatus(\"Claude for Minimal\", true); app.changeTheme(\"$theme\"); const leaf = app.workspace.activeLeaf; await leaf.setViewState({ ...leaf.getViewState(), state: { ...leaf.getViewState().state, mode: \"$mode\", source: $source } }); return \"ok\"; })()" >/dev/null
  sleep 0.7
}

snap_scroll() {
  local sel="$1" ratio="$2" file="$3"
  obsidian eval code="(() => { const sc = activeDocument.querySelector(\"$sel\"); if (sc) sc.scrollTop = Math.floor(sc.scrollHeight * $ratio); return sc ? sc.scrollTop : -1; })()" >/dev/null
  wait_paint
  obsidian dev:screenshot path="$RAW_DIR/$file" >/dev/null
  log "captured: $file"
}

# Light mode (Reading + Source)
set_mode "moonstone" "preview" "false"
snap_scroll ".workspace-leaf.mod-active .markdown-preview-view" "0" "light-reading-top.png"
snap_scroll ".workspace-leaf.mod-active .markdown-preview-view" "0.52" "light-reading-table.png"
snap_scroll ".workspace-leaf.mod-active .markdown-preview-view" "0.62" "light-reading-code.png"
snap_scroll ".workspace-leaf.mod-active .markdown-preview-view" "0.90" "light-reading-mermaid.png"

set_mode "moonstone" "source" "true"
snap_scroll ".workspace-leaf.mod-active .cm-scroller" "0" "light-source-top.png"
snap_scroll ".workspace-leaf.mod-active .cm-scroller" "0.62" "light-source-code.png"

# Dark mode (Reading + Source)
set_mode "obsidian" "preview" "false"
snap_scroll ".workspace-leaf.mod-active .markdown-preview-view" "0" "dark-reading-top.png"
snap_scroll ".workspace-leaf.mod-active .markdown-preview-view" "0.62" "dark-reading-code.png"

set_mode "obsidian" "source" "true"
snap_scroll ".workspace-leaf.mod-active .cm-scroller" "0" "dark-source-top.png"

if [ "$PUBLIC_CROP" = "1" ]; then
  if command -v swift >/dev/null 2>&1; then
    swift - "$RAW_DIR" "$OUT_DIR" <<'SWIFT'
import AppKit
import Foundation

let srcDir = CommandLine.arguments[1]
let dstDir = CommandLine.arguments[2]
let files = try FileManager.default.contentsOfDirectory(atPath: srcDir)
  .filter { $0.hasSuffix(".png") }
  .sorted()
for name in files {
  let src = URL(fileURLWithPath: "\(srcDir)/\(name)")
  guard let img = NSImage(contentsOf: src),
        let tiff = img.tiffRepresentation,
        let rep = NSBitmapImageRep(data: tiff) else { continue }
  let w = rep.pixelsWide
  let h = rep.pixelsHigh
  let cx = Int(Double(w) * 0.24)
  let cy = Int(Double(h) * 0.175)
  let cw = w - cx
  let ch = Int(Double(h) * 0.785)
  guard let cg = rep.cgImage?.cropping(to: CGRect(x: cx, y: cy, width: cw, height: ch)) else { continue }
  guard let png = NSBitmapImageRep(cgImage: cg).representation(using: .png, properties: [:]) else { continue }
  try png.write(to: URL(fileURLWithPath: "\(dstDir)/\(name)"))
}
SWIFT
    log "cropped screenshots for public sharing"
  else
    warn "swift not found; copying uncropped screenshots instead"
    cp "$RAW_DIR"/*.png "$OUT_DIR"/
  fi
fi

log "done. Saved 9 screenshots to $OUT_DIR"
