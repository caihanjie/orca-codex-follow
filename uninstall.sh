#!/usr/bin/env bash
set -euo pipefail

INSTALL_DIR="${ORCA_CODEX_FOLLOW_DIR:-$HOME/.local/orca-codex-follow}"
BIN_DIR="$INSTALL_DIR/bin"
MARKER="# >>> orca-codex-follow >>>"
END_MARKER="# <<< orca-codex-follow <<<"

remove_block() {
  local rc="$1"
  [ -f "$rc" ] || return 0
  if ! grep -qF "$MARKER" "$rc"; then
    return 0
  fi
  local tmp
  tmp=$(mktemp)
  awk -v start="$MARKER" -v end="$END_MARKER" '
    $0 == start { skip=1; next }
    $0 == end { skip=0; next }
    skip != 1 { print }
  ' "$rc" > "$tmp"
  cat "$tmp" > "$rc"
  rm -f "$tmp"
  echo "Removed PATH block from $rc"
}

for rc in "$HOME/.zshrc" "$HOME/.bashrc" "$HOME/.bash_profile"; do
  remove_block "$rc"
done

rm -rf "$INSTALL_DIR"
echo "Removed $INSTALL_DIR"
echo "Open a new terminal to pick up the old PATH."
