# MangoWC + Niri profiles (Noctalia)

These are two **additional, separate compositor profiles** derived from the existing `hypr/.config/hypr/*.lua` configuration and shared Noctalia setup.

**Existing GNOME and Hyprland configurations are intentionally left untouched.** The shared `noctalia/.config/noctalia/config.toml` is also not overwritten. Both new profiles start Noctalia only inside their own compositor session.

## Profiles

- `mango/` — MangoWC config, Mango-specific Noctalia IPC shortcuts, and an install helper.
- `niri/` — Niri KDL config, Niri-specific Noctalia IPC shortcuts, and an install helper.

The profiles reuse your existing application shortcuts, IBus/OpenBangla environment, dark GTK preferences, display assumptions, compact gaps/borders, and audio/brightness controls.

## Important differences

Hyprland's dwindle/scrolling layouts, per-workspace monitor pinning, F1 display-mode cycling, and detailed window rules do not translate one-to-one. Mango and Niri have different layout and output models. The profiles provide native equivalents where possible and leave hardware-specific extras documented rather than risking your existing sessions.

Your current Hyprland config specifies eDP-1 at 1920x1080, scale 1.25, and HDMI-A-1 at 1920x1080, scale 1.25. The internal panel rule is included; the HDMI rule is commented out in Niri until you confirm the output name and mode in the new session.

## Install one profile at a time

Install the compositor itself using its official Fedora-compatible instructions first. Then:

```bash
# MangoWC
bash mango/install.sh

# Niri
bash niri/install.sh
```

Each installer checks for its compositor, validates the config before installing, and backs up only that compositor's existing config directory. Neither installer edits `~/.config/hypr`, GNOME settings, or `~/.config/noctalia`.

Log out and choose Mango or Niri from GDM. GNOME and Hyprland remain available as before.

## Noctalia

Noctalia documents native Mango and Niri integrations. For Mango, use Mango 0.18.2+ with the Mango compositor template/settings recommended by your installed Noctalia version. Noctalia IPC commands use `noctalia msg ...` from compositor keybindings.

## Validate

```bash
# Mango
mango -c ~/.config/mango/config.conf -p
mmsg reload

# Niri
niri validate
niri msg outputs
```

Confirm monitor names, resolutions, and scale on your hardware before uncommenting the HDMI output rule.
