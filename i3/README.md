# i3wm profile

Standalone i3 (X11) configuration derived from `hypr/.config/hypr/*.lua`. It installs only to `~/.config/i3` and never reads or modifies GNOME, Hyprland, MangoWC, Niri, or the shared `~/.config/noctalia` configuration.

**Note on Noctalia:** Noctalia is a Wayland-only shell and cannot run on X11. This profile therefore starts Noctalia nowhere and instead uses i3bar (with a built-in status script) plus an X11 launcher (`rofi` or `dmenu_run`) on `Super+R`.

Validate with `i3 -C -c .config/i3/config` before use, or install safely with `bash i3/install.sh` (validates, backs up any existing `~/.config/i3`, then copies). See the root README and `i3-sway-README.md` for full details.
