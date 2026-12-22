#!/usr/bin/env bash
set -euo pipefail

SRC_DIR=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)
INSTALL_DIR="${ORCA_CODEX_FOLLOW_DIR:-$HOME/.local/orca-codex-follow}"
BIN_DIR="$INSTALL_DIR/bin"
WRAPPER="$BIN_DIR/codex"
MARKER="# >>> orca-codex-follow >>>"
END_MARKER="# <<< orca-codex-follow <<<"

mkdir -p "$BIN_DIR"

find_real_codex() {
  local self="$1"
  local IFS=:
  local d
  for d in $PATH; do
    [ -n "$d" ] || continue
    [ "$d" = "$self" ] && continue
    if [ -x "$d/codex" ] && [ ! -d "$d/codex" ]; then
      printf '%s\n' "$d/codex"
      return 0
    fi
  done
  local c
  for c in \
    "$HOME/.local/bin/codex" \
    "/opt/homebrew/bin/codex" \
    "/usr/local/bin/codex" \
    "/usr/bin/codex" \
    "$HOME/.codex/packages/standalone/current/bin/codex"; do
    if [ -x "$c" ] && [ ! -d "$c" ]; then
      printf '%s\n' "$c"
      return 0
    fi
  done
  return 1
}

REAL_CODEX=$(find_real_codex "$BIN_DIR" || true)
if [ -n "$REAL_CODEX" ] && [ "$(cd "$(dirname "$REAL_CODEX")" && pwd)/$(basename "$REAL_CODEX")" = "$WRAPPER" ]; then
  REAL_CODEX=""
fi

cp "$SRC_DIR/bin/codex" "$WRAPPER"
chmod +x "$WRAPPER"
if [ -n "$REAL_CODEX" ]; then
  printf '%s\n' "$REAL_CODEX" > "$INSTALL_DIR/real-codex"
  echo "Real codex: $REAL_CODEX"
else
  echo "Warning: real codex not found now; the wrapper will search PATH at runtime." >&2
fi

add_block() {
  local rc="$1"
  [ -e "$rc" ] || touch "$rc"
  if grep -qF "$MARKER" "$rc" 2>/dev/null; then
    echo "PATH block already present in $rc"
    return 0
  fi
  {
    printf '\n%s\n' "$MARKER"
    printf 'export PATH="%s:$PATH"\n' "$BIN_DIR"
    printf '%s\n' "$END_MARKER"
  } >> "$rc"
  echo "Added PATH block to $rc"
}

case "$(basename "${SHELL:-bash}")" in
  zsh)
    add_block "$HOME/.zshrc"
    ;;
  *)
    add_block "$HOME/.bashrc"
    if [ "$(uname -s)" = "Darwin" ]; then
      add_block "$HOME/.bash_profile"
    fi
    ;;
esac

echo
echo "Installed: $WRAPPER"
echo "Open a new terminal, then check:"
echo "  which codex        # should point into $BIN_DIR"
echo "  codex --version"
echo
echo "Current account is read from Orca at each launch (orca account select --agent codex --account ...)."
echo "To disable temporarily: ORCA_CODEX_FOLLOW=0 codex"
