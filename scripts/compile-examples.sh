#!/usr/bin/env bash
# Compile all 5 example PDFs + Page-1 PNG previews without requiring global install.
set -euo pipefail

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
VERSION="$(sed -n 's/^version[[:space:]]*=[[:space:]]*"\([^"]*\)".*/\1/p' "$REPO_ROOT/typst.toml" | head -n 1)"
VERSION="${VERSION:-0.1.0}"

TMP_PKG="$(mktemp -d)"
trap 'rm -rf "$TMP_PKG"' EXIT

mkdir -p "$TMP_PKG/local/moye"
ln -s "$REPO_ROOT" "$TMP_PKG/local/moye/$VERSION"

mkdir -p "$REPO_ROOT/samples" "$REPO_ROOT/assets"

for demo in study_demo cheatsheet_demo paper_zh_demo paper_zh_report_demo paper_en_demo; do
  echo "Compiling $demo..."
  typst compile --package-path "$TMP_PKG" \
    "$REPO_ROOT/examples/${demo}.typ" \
    "$REPO_ROOT/samples/${demo}.pdf"
  typst compile --package-path "$TMP_PKG" \
    --pages 1 --format png --ppi 150 \
    "$REPO_ROOT/examples/${demo}.typ" \
    "$REPO_ROOT/assets/${demo}.png"
done

echo "Done! Compiled PDFs in samples/ and Page-1 previews in assets/."
