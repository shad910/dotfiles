#!/usr/bin/env bash
# Toggle between English and OpenBangla via IBus (adapted from hypr/.config/hypr/keybinds.lua).
set -u

notify() {
    if command -v notify-send >/dev/null 2>&1; then
        notify-send "$@" 2>/dev/null || true
    fi
}

bn="$(ibus list-engine --name-only 2>/dev/null | grep -im1 openbangla || true)"
if [[ -z "$bn" ]]; then
    notify 'Keyboard' 'OpenBangla not found. Is ibus-daemon running?'
elif [[ "$(ibus engine 2>/dev/null || true)" == "$bn" ]]; then
    ibus engine xkb:us::eng && notify -t 1000 'Keyboard' 'English'
else
    ibus engine "$bn" && notify -t 1000 'Keyboard' 'Bangla'
fi
