#!/usr/bin/env bash
# Minimal i3bar status line: volume, battery, and clock.
# Clock format (%I:%M%p) matches noctalia/.config/noctalia/config.toml.
# Prints plain text lines for i3bar; no i3status package required.
set -u

while true; do
    vol=""
    if command -v wpctl >/dev/null 2>&1; then
        raw="$(wpctl get-volume @DEFAULT_AUDIO_SINK@ 2>/dev/null || true)"
        if [[ -n "$raw" ]]; then
            if grep -q MUTED <<<"$raw"; then
                vol="Vol MUTED"
            else
                vol="$(awk '{printf "Vol %d%%", $2 * 100}' <<<"$raw" 2>/dev/null || true)"
            fi
        fi
    fi

    bat=""
    for b in /sys/class/power_supply/BAT*; do
        [[ -r "$b/capacity" ]] || continue
        cap="$(cat "$b/capacity" 2>/dev/null || true)"
        state="$(cat "$b/status" 2>/dev/null || true)"
        [[ -n "$cap" ]] || continue
        if [[ "$state" == "Charging" ]]; then
            bat="BAT +${cap}%"
        else
            bat="BAT ${cap}%"
        fi
        break
    done

    line="${vol:-N/A}"
    [[ -n "$bat" ]] && line="$line  |  $bat"
    printf '%s  |  %s\n' "$line" "$(date '+%I:%M%p')"
    sleep 5
done
