#!/usr/bin/env bash
# Shared helpers for sw-theme install scripts. Source this file; do not run it.

SW_THEME_TAG="[sw-theme]"

log() {
  printf '%s %s\n' "$SW_THEME_TAG" "$*"
}

warn() {
  printf '%s warning: %s\n' "$SW_THEME_TAG" "$*" >&2
}

die() {
  printf '%s error: %s\n' "$SW_THEME_TAG" "$*" >&2
  exit 1
}

# Platform override is only intended for tests (e.g. SW_THEME_PLATFORM=linux).
detect_platform() {
  if [ -n "${SW_THEME_PLATFORM:-}" ]; then
    printf '%s\n' "$SW_THEME_PLATFORM"
    return 0
  fi
  case "$(uname -s)" in
    Darwin) printf 'macos\n' ;;
    Linux) printf 'linux\n' ;;
    MINGW* | MSYS* | CYGWIN*) printf 'windows\n' ;;
    *) printf 'other\n' ;;
  esac
}

# Print the default Typora themes directory for the current platform.
default_typora_themes_dir() {
  case "$(detect_platform)" in
    macos) printf '%s\n' "${HOME:?HOME is not set}/Library/Application Support/abnerworks.Typora/themes" ;;
    linux) printf '%s\n' "${XDG_CONFIG_HOME:-${HOME:?HOME is not set}/.config}/Typora/themes" ;;
    windows)
      [ -n "${APPDATA:-}" ] || die "APPDATA is not set; pass the Typora themes directory explicitly"
      printf '%s\n' "$APPDATA/Typora/themes"
      ;;
    *) die "unsupported platform: $(uname -s); pass the Typora themes directory explicitly" ;;
  esac
}

# Print the default user font directory for Obsidian fonts, or nothing when
# fonts must be installed manually (Windows).
default_obsidian_font_dir() {
  case "$(detect_platform)" in
    macos) printf '%s\n' "${HOME:?HOME is not set}/Library/Fonts" ;;
    linux) printf '%s\n' "${XDG_DATA_HOME:-${HOME:?HOME is not set}/.local/share}/fonts/claude-for-minimal" ;;
    *) printf '\n' ;;
  esac
}

# copy_file SRC DEST [MODE]
# Copies SRC to DEST, skipping the write when the content is already identical.
copy_file() {
  local src="$1" dest="$2" mode="${3:-0644}"

  [ -f "$src" ] || die "missing source file: $src"

  if [ "${DRY_RUN:-0}" = "1" ]; then
    log "[dry-run] would install: $dest"
    return 0
  fi

  if [ -f "$dest" ] && cmp -s "$src" "$dest"; then
    log "unchanged: $dest"
    return 0
  fi

  mkdir -p "$(dirname "$dest")" || die "cannot create directory: $(dirname "$dest")"
  cp "$src" "$dest" || die "failed to copy $src -> $dest"
  chmod "$mode" "$dest" || die "failed to chmod $dest"
  log "installed: $dest"
}

# copy_fonts SRC_DIR DEST_DIR FILE...
copy_fonts() {
  local src_dir="$1" dest_dir="$2"
  shift 2
  local name
  for name in "$@"; do
    copy_file "$src_dir/$name" "$dest_dir/$name"
  done
}
