#!/usr/bin/env bash
# Install @local/moye:0.1.0 into Typst's local package directory (Linux / macOS).
set -euo pipefail

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
VERSION="$(sed -n 's/^version[[:space:]]*=[[:space:]]*"\([^"]*\)".*/\1/p' "$REPO_ROOT/typst.toml" | head -n 1)"
VERSION="${VERSION:-0.1.0}"

if [[ -n "${TYPST_PACKAGE_PATH:-}" ]]; then
  BASE_DIR="$TYPST_PACKAGE_PATH/local"
elif [[ "$(uname -s)" == "Darwin" ]]; then
  BASE_DIR="$HOME/Library/Application Support/typst/packages/local"
else
  BASE_DIR="${XDG_DATA_HOME:-$HOME/.local/share}/typst/packages/local"
fi

TARGET="$BASE_DIR/moye/$VERSION"
mkdir -p "$TARGET"
cp -f "$REPO_ROOT/typst.toml" "$REPO_ROOT/lib.typ" "$TARGET/"
rm -rf "$TARGET/src"
cp -R "$REPO_ROOT/src" "$TARGET/src"

echo "Installed @local/moye:$VERSION -> $TARGET"
