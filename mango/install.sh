#!/usr/bin/env bash
set -euo pipefail
SOURCE_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)/.config/mango"
TARGET_DIR="${XDG_CONFIG_HOME:-$HOME/.config}/mango"

command -v mango >/dev/null 2>&1 || {
  echo "MangoWC is not installed. Install it first; this script only installs user config." >&2
  exit 1
}
[[ -f "$SOURCE_DIR/config.conf" ]] || { echo "Missing config.conf" >&2; exit 1; }

mango -c "$SOURCE_DIR/config.conf" -p || {
  echo "Mango config validation failed; nothing was installed." >&2
  exit 1
}

mkdir -p "$(dirname -- "$TARGET_DIR")"
if [[ -e "$TARGET_DIR" ]]; then
  BACKUP_DIR="${TARGET_DIR}.backup.$(date +%Y%m%d-%H%M%S)"
  cp -a -- "$TARGET_DIR" "$BACKUP_DIR"
  echo "Backup: $BACKUP_DIR"
fi
mkdir -p "$TARGET_DIR"
cp -a -- "$SOURCE_DIR/." "$TARGET_DIR/"
echo "Installed Mango config to $TARGET_DIR"
echo "Noctalia starts only in Mango; GNOME, Hyprland and ~/.config/noctalia are untouched."
