#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
OUT="$ROOT/dist"
mkdir -p "$OUT"

for ver_dir in "$ROOT/versions"/*; do
  [ -d "$ver_dir/QurieUI" ] || continue
  ver="$(basename "$ver_dir")"
  zip_file="$OUT/QurieUI-${ver}.zip"
  rm -f "$zip_file"
  # Dereference Media symlink so release archives work on Windows/macOS/Linux
  (cd "$ver_dir" && zip -qr "$zip_file" QurieUI)
  echo "Built $zip_file ($(du -h "$zip_file" | cut -f1))"
done
