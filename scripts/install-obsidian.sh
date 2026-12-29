#!/usr/bin/env bash
# Install the Claude for Minimal snippet into an Obsidian vault, and optionally
# install the Obsidian fonts into the user's font directory.
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"
# shellcheck source=lib/common.sh
. "$SCRIPT_DIR/lib/common.sh"

DRY_RUN=0
FONTS_MODE="" # "", "yes" or "no"
VAULT_DIR=""

usage() {
  cat <<'EOF'
Usage: install-obsidian.sh [--with-fonts | --no-fonts] [--dry-run] [VAULT_DIR]

Copies "Claude for Minimal.css" into VAULT_DIR/.obsidian/snippets/.
VAULT_DIR defaults to OBSIDIAN_VAULT, or the current directory when it contains
.obsidian/.

Fonts are installed to ~/Library/Fonts/ on macOS and
~/.local/share/fonts/claude-for-minimal/ on Linux. On Windows the script
prints manual installation instructions instead. Without --with-fonts or
--no-fonts, an interactive terminal is asked whether to install fonts;
non-interactive runs skip them.

Options:
  --with-fonts   Also install the Obsidian fonts into the user font directory.
  --no-fonts     Skip font installation.
  --dry-run      Print what would be installed without writing anything.
  -h, --help     Show this help.
EOF
}

while [ $# -gt 0 ]; do
  case "$1" in
    --with-fonts) FONTS_MODE="yes" ;;
    --no-fonts) FONTS_MODE="no" ;;
    --dry-run) DRY_RUN=1 ;;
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

export DRY_RUN

if [ -z "$VAULT_DIR" ]; then
  if [ -n "${OBSIDIAN_VAULT:-}" ]; then
    VAULT_DIR="$OBSIDIAN_VAULT"
  elif [ -d "$PWD/.obsidian" ]; then
    VAULT_DIR="$PWD"
  else
    die "no Obsidian vault given; pass VAULT_DIR, set OBSIDIAN_VAULT, or run inside a vault"
  fi
fi

if [ "$DRY_RUN" != "1" ] && [ ! -d "$VAULT_DIR" ]; then
  die "vault directory does not exist: $VAULT_DIR"
fi
if [ "$DRY_RUN" = "1" ] && [ ! -d "$VAULT_DIR" ]; then
  log "[dry-run] vault directory does not exist yet (would be checked): $VAULT_DIR"
fi

SNIPPET_SRC="$REPO_ROOT/obsidian/claude-minimal/Claude for Minimal.css"
SNIPPET_DIR="$VAULT_DIR/.obsidian/snippets"
ANTHROPIC_FONT_SRC="$REPO_ROOT/fonts/anthropic"
NOTO_FONT_SRC="$REPO_ROOT/fonts/noto-serif-sc"
OBSIDIAN_ANTHROPIC_FONTS=(
  AnthropicSerifWebText.ttf
  AnthropicSansWebText.ttf
  AnthropicMonoVariable.ttf
)

log "Obsidian vault: $VAULT_DIR"
copy_file "$SNIPPET_SRC" "$SNIPPET_DIR/Claude for Minimal.css"

install_fonts() {
  local platform font_dir
  platform="$(detect_platform)"
  font_dir="$(default_obsidian_font_dir)"

  if [ -z "$font_dir" ]; then
    warn "font installation is manual on this platform ($platform)."
    warn "Install these files from repository fonts/ via the OS font installer:"
    warn "  $ANTHROPIC_FONT_SRC/AnthropicSerifWebText.ttf"
    warn "  $ANTHROPIC_FONT_SRC/AnthropicSansWebText.ttf"
    warn "  $ANTHROPIC_FONT_SRC/AnthropicMonoVariable.ttf"
    warn "  $NOTO_FONT_SRC/NotoSerifSC-*.ttf"
    return 0
  fi

  log "Installing Obsidian fonts into: $font_dir"
  copy_fonts "$ANTHROPIC_FONT_SRC" "$font_dir" "${OBSIDIAN_ANTHROPIC_FONTS[@]}"

  local noto_files=()
  local file
  for file in "$NOTO_FONT_SRC"/*.ttf; do
    [ -f "$file" ] || die "no Noto Serif SC fonts found in $NOTO_FONT_SRC"
    noto_files+=("$(basename "$file")")
  done
  copy_fonts "$NOTO_FONT_SRC" "$font_dir" "${noto_files[@]}"

  if [ "$platform" = "linux" ] && [ "$DRY_RUN" != "1" ]; then
    if command -v fc-cache >/dev/null 2>&1; then
      if fc-cache -f "$font_dir" >/dev/null 2>&1; then
        log "Refreshed the font cache"
      else
        warn "fc-cache failed; run 'fc-cache -f' manually"
      fi
    else
      warn "fc-cache not found; install fontconfig or run 'fc-cache -f' manually"
    fi
  fi
}

case "$FONTS_MODE" in
  yes) install_fonts ;;
  no) log "Skipping font installation (--no-fonts)" ;;
  *)
    if [ -t 0 ]; then
      read -r -p "[sw-theme] Install Obsidian fonts into the user font directory? [y/N] " answer
      case "$answer" in
        y | Y | yes | YES) install_fonts ;;
        *) log "Skipping font installation (enable with --with-fonts later)" ;;
      esac
    else
      log "Skipping font installation (non-interactive; pass --with-fonts to install)"
    fi
    ;;
esac

if [ "$DRY_RUN" = "1" ]; then
  log "dry-run complete; nothing was written"
else
  log "done. In Obsidian, open Settings -> Appearance -> CSS snippets, refresh and enable 'Claude for Minimal'."
  log "Keep the Minimal theme active and fully restart Obsidian if fonts were just installed."
fi
