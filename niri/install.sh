#!/usr/bin/env bash
set -euo pipefail

SOURCE_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)/.config/niri"
TARGET_DIR="${XDG_CONFIG_HOME:-$HOME/.config}/niri"

if ! command -v niri >/dev/null 2>&1; then
  echo "Niri is not installed. Install Niri first; this script only installs user configuration." >&2
  exit 1
fi

if [[ ! -f "$SOURCE_DIR/config.kdl" ]]; then
  echo "Cannot find bundled config: $SOURCE_DIR/config.kdl" >&2
  exit 1
fi

if ! niri validate --config "$SOURCE_DIR/config.kdl"; then
  echo "Niri rejected the bundled config. Nothing was installed." >&2
  exit 1
fi

mkdir -p "$(dirname -- "$TARGET_DIR")"
if [[ -e "$TARGET_DIR" ]]; then
  BACKUP_DIR="${TARGET_DIR}.backup.$(date +%Y%m%d-%H%M%S)"
  cp -a -- "$TARGET_DIR" "$BACKUP_DIR"
  echo "Existing Niri config backed up to: $BACKUP_DIR"
fi

mkdir -p "$TARGET_DIR"
cp -a -- "$SOURCE_DIR/." "$TARGET_DIR/"
echo "Installed Niri config to: $TARGET_DIR"
echo "GNOME, Hyprland, MangoWC, and ~/.config/noctalia were not modified."
