#!/usr/bin/env bash
# GNOME-style display mode cycle for i3 (adapted from hypr/.config/hypr/display.lua):
# Join Displays -> Mirror -> External only -> Internal only.
# Uses xrandr (X11) and stores per-user state in XDG_RUNTIME_DIR (never touches Hyprland).
set -u

internal="eDP-1"
external="HDMI-A-1"
res="1920x1080"
# X11 positions are in native pixels (Hyprland's 1536 comes from Wayland scale 1.25).
external_x=1920

notify() {
    if command -v notify-send >/dev/null 2>&1; then
        notify-send -t 1500 'Display' "$1" 2>/dev/null || true
    fi
}

if ! command -v xrandr >/dev/null 2>&1; then
    notify "xrandr is required for display cycling"
    exit 1
fi

state_file="${XDG_RUNTIME_DIR:-/tmp}/i3-display-mode"
mode=1
if [[ -r "$state_file" ]]; then
    read -r mode < "$state_file" || mode=1
fi
[[ "$mode" =~ ^[1-4]$ ]] || mode=1
mode=$(( mode % 4 + 1 ))

ext_ok=0
if xrandr --query 2>/dev/null | grep -q "^${external} connected"; then
    ext_ok=1
fi

case "$mode" in
    1)  # Join Displays (extend)
        if [[ $ext_ok -eq 1 ]]; then
            xrandr --output "$internal" --mode "$res" --pos 0x0 --auto \
                   --output "$external" --mode "$res" --pos "${external_x}x0"
            label="Join Displays"
        else
            xrandr --output "$internal" --mode "$res" --pos 0x0 --auto \
                   --output "$external" --off
            label="Internal only (external not connected)"
        fi
        ;;
    2)  # Mirror
        if [[ $ext_ok -eq 1 ]]; then
            xrandr --output "$internal" --mode "$res" --pos 0x0 --auto \
                   --output "$external" --mode "$res" --pos 0x0
            label="Mirror"
        else
            xrandr --output "$internal" --mode "$res" --pos 0x0 --auto \
                   --output "$external" --off
            label="Internal only (external not connected)"
        fi
        ;;
    3)  # External only
        if [[ $ext_ok -eq 1 ]]; then
            xrandr --output "$external" --mode "$res" --pos 0x0 --auto \
                   --output "$internal" --off
            label="External only"
        else
            xrandr --output "$internal" --mode "$res" --pos 0x0 --auto \
                   --output "$external" --off
            label="Internal only (external not connected)"
        fi
        ;;
    4)  # Internal only
        xrandr --output "$internal" --mode "$res" --pos 0x0 --auto \
               --output "$external" --off
        label="Internal only"
        ;;
esac

printf '%s\n' "$mode" > "$state_file" 2>/dev/null || true
notify "$label"
