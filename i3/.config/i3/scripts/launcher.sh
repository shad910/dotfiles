#!/usr/bin/env bash
# X11 application launcher for i3.
# Noctalia is Wayland-only and is not started on i3, so use an X11 launcher instead.
set -u

if command -v rofi >/dev/null 2>&1; then
    exec rofi -show drun
elif command -v dmenu_run >/dev/null 2>&1; then
    exec dmenu_run
else
    if command -v notify-send >/dev/null 2>&1; then
        notify-send -t 4000 'Launcher' 'Install rofi or dmenu for the i3 X11 launcher (Noctalia is Wayland-only).' 2>/dev/null || true
    fi
    printf '%s\n' "i3 launcher: install 'rofi' or 'dmenu' (Noctalia is Wayland-only)." >&2
    exit 1
fi
