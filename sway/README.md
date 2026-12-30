# Sway profile

This is a standalone Sway (Wayland) profile converted from the existing Hyprland Lua setup. It launches Noctalia only inside the Sway session (Noctalia has native Sway support via `SWAYSOCK` and `noctalia msg`) and does not modify GNOME, Hyprland, MangoWC, Niri, or the shared `~/.config/noctalia` settings.

Validate with `sway -c .config/sway/config -C` before use (see `install.sh` for headless validation on Sway 1.12), or install safely with `bash sway/install.sh` (validates, backs up any existing `~/.config/sway`, then copies). See the root README and `README-i3-sway.md` for full details.
