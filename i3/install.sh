#!/usr/bin/env bash
set -euo pipefail

SOURCE_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)/.config/i3"
TARGET_DIR="${XDG_CONFIG_HOME:-$HOME/.config}/i3"

if ! command -v i3 >/dev/null 2>&1; then
  echo "i3 is not installed. Install i3 first; this script only installs user configuration." >&2
  exit 1
fi

if [[ ! -f "$SOURCE_DIR/config" ]]; then
  echo "Cannot find bundled config: $SOURCE_DIR/config" >&2
  exit 1
fi

if ! i3 -C -c "$SOURCE_DIR/config"; then
  echo "i3 rejected the bundled config. Nothing was installed." >&2
  exit 1
fi

mkdir -p "$(dirname -- "$TARGET_DIR")"
if [[ -e "$TARGET_DIR" ]]; then
  BACKUP_DIR="${TARGET_DIR}.backup.$(date +%Y%m%d-%H%M%S)"
  cp -a -- "$TARGET_DIR" "$BACKUP_DIR"
  echo "Existing i3 config backed up to: $BACKUP_DIR"
fi

mkdir -p "$TARGET_DIR"
cp -a -- "$SOURCE_DIR/." "$TARGET_DIR/"
chmod +x "$TARGET_DIR"/scripts/*.sh
echo "Installed i3 config to: $TARGET_DIR"
echo "Hyprland, GNOME, MangoWC, Niri, and ~/.config/noctalia were not modified."
