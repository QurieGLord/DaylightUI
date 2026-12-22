#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
OUT="$ROOT/dist"
mkdir -p "$OUT"

for ver_dir in "$ROOT/versions"/*; do
  [ -d "$ver_dir/DaylightUI" ] || continue
  ver="$(basename "$ver_dir")"
  zip_file="$OUT/DaylightUI-${ver}.zip"
  rm -f "$zip_file"
  # Dereference Media symlink so release archives work on Windows/macOS/Linux
  (cd "$ver_dir" && zip -qr "$zip_file" DaylightUI)
  echo "Built $zip_file ($(du -h "$zip_file" | cut -f1))"
done
