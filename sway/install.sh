#!/usr/bin/env bash
set -euo pipefail

SOURCE_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)/.config/sway"
TARGET_DIR="${XDG_CONFIG_HOME:-$HOME/.config}/sway"

if ! command -v sway >/dev/null 2>&1; then
  echo "Sway is not installed. Install Sway first; this script only installs user configuration." >&2
  exit 1
fi

if [[ ! -f "$SOURCE_DIR/config" ]]; then
  echo "Cannot find bundled config: $SOURCE_DIR/config" >&2
  exit 1
fi

# Sway 1.12 can exit 0 even with config errors, and needs a backend/seat when run
# outside a graphical session. Fall back to the headless backend and also check output.
OUT="$(sway -c "$SOURCE_DIR/config" -C 2>&1)" && RC=0 || RC=$?
if [[ $RC -ne 0 ]] && grep -q "No backend was able to open a seat" <<<"$OUT"; then
  OUT="$(WLR_BACKENDS=headless WLR_RENDERER=pixman WLR_LIBINPUT_NO_DEVICES=1 sway -c "$SOURCE_DIR/config" -C 2>&1)" && RC=0 || RC=$?
fi
printf '%s\n' "$OUT"

if [[ $RC -ne 0 ]] || grep -Eq "Error on line|Error\(s\) loading config" <<<"$OUT"; then
  echo "Sway rejected the bundled config. Nothing was installed." >&2
  exit 1
fi

mkdir -p "$(dirname -- "$TARGET_DIR")"
if [[ -e "$TARGET_DIR" ]]; then
  BACKUP_DIR="${TARGET_DIR}.backup.$(date +%Y%m%d-%H%M%S)"
  cp -a -- "$TARGET_DIR" "$BACKUP_DIR"
  echo "Existing Sway config backed up to: $BACKUP_DIR"
fi

mkdir -p "$TARGET_DIR"
cp -a -- "$SOURCE_DIR/." "$TARGET_DIR/"
chmod +x "$TARGET_DIR"/scripts/*.sh
echo "Installed Sway config to: $TARGET_DIR"
echo "Hyprland, GNOME, MangoWC, Niri, and ~/.config/noctalia were not modified."
