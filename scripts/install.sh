#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
VER="${1:-}"
CLIENT="${2:-}"
MODE="${3:-copy}"

case "$VER" in
  3.3.5|3.3.5a|wotlk) SRC="$ROOT/versions/3.3.5-wotlk/DaylightUI" ;;
  5.4.8|mop)          SRC="$ROOT/versions/5.4.8-mop/DaylightUI" ;;
  7.3.5|legion)       SRC="$ROOT/versions/7.3.5-legion/DaylightUI" ;;
  12.0|midnight)      SRC="$ROOT/versions/12.0-midnight/DaylightUI" ;;
  *)
    echo "Usage: $0 <3.3.5|5.4.8|7.3.5|midnight> <WoW_Client_Dir> [--symlink]"
    exit 1
    ;;
esac

if [ -z "$CLIENT" ] || [ ! -d "$CLIENT" ]; then
  echo "Error: WoW client directory not found: $CLIENT" >&2
  exit 1
fi
if [ ! -d "$SRC" ]; then
  echo "Error: version not yet implemented: $SRC" >&2
  exit 1
fi

DEST="$CLIENT/Interface/AddOns/DaylightUI"
mkdir -p "$CLIENT/Interface/AddOns"
rm -rf "$DEST"

if [ "$MODE" = "--symlink" ]; then
  ln -s "$SRC" "$DEST"
  echo "Symlinked $DEST -> $SRC"
else
  cp -RL "$SRC" "$DEST"
  echo "Installed copy to $DEST"
fi
