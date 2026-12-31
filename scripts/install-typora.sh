#!/usr/bin/env bash
# Install the Claude-Like Typora theme CSS and its fonts.
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"
# shellcheck source-path=SCRIPTDIR
# shellcheck source=lib/common.sh
. "$SCRIPT_DIR/lib/common.sh"

DRY_RUN=0
TARGET_DIR=""

usage() {
  cat <<'EOF'
Usage: install-typora.sh [--dry-run] [THEMES_DIR]

Copies the shared base.css, the three claude-like CSS theme variants, and the
Anthropic Serif/Sans/MonoWeb fonts into the Typora themes directory. The target
defaults to the platform's Typora themes directory; TYPORA_THEMES_DIR overrides
it.

Options:
  --dry-run   Print what would be installed without writing anything.
  -h, --help  Show this help.
EOF
}

while [ $# -gt 0 ]; do
  case "$1" in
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
      [ -z "$TARGET_DIR" ] || die "only one THEMES_DIR may be given"
      TARGET_DIR="$1"
      ;;
  esac
  shift
done

if [ $# -gt 0 ]; then
  [ -z "$TARGET_DIR" ] || die "only one THEMES_DIR may be given"
  TARGET_DIR="$1"
  shift
  [ $# -eq 0 ] || die "too many arguments"
fi

export DRY_RUN
if [ -z "$TARGET_DIR" ]; then
  TARGET_DIR="${TYPORA_THEMES_DIR:-$(default_typora_themes_dir)}"
fi

THEME_SRC="$REPO_ROOT/typora/claude-like"
FONT_SRC="$REPO_ROOT/fonts/anthropic"
THEME_CSS=(
  claude-like.css
  claude-like-grey.css
  claude-like-dark.css
)
TYPORA_FONTS=(
  AnthropicSerifWebText.ttf
  AnthropicSansWebText.ttf
  AnthropicMonoWeb.ttf
)

log "Typora themes directory: $TARGET_DIR"

for css in "${THEME_CSS[@]}"; do
  copy_file "$THEME_SRC/$css" "$TARGET_DIR/$css"
done

# Variant themes import "./claude-like/base.css", which resolves fonts at "./fonts/<name>.ttf".
copy_file "$THEME_SRC/base.css" "$TARGET_DIR/claude-like/base.css"
copy_fonts "$FONT_SRC" "$TARGET_DIR/claude-like/fonts" "${TYPORA_FONTS[@]}"

if [ "$DRY_RUN" = "1" ]; then
  log "dry-run complete; nothing was written"
else
  log "done. Restart Typora and pick Claude-like / Grey / Dark from the theme menu."
fi
