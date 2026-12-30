# i3wm + Sway profiles

These are two **additional, separate window manager profiles** derived from `hypr/.config/hypr/*.lua`, structured like the existing `mango/` and `niri/` packages.

- `i3/.config/i3/config` — i3 (X11) configuration (i3 config v4 syntax)
- `i3/.config/i3/scripts/` — `status.sh` (i3bar), `launcher.sh` (X11 launcher), `display-cycle.sh` (xrandr), `toggle-bangla.sh`
- `sway/.config/sway/config` — Sway (Wayland) configuration (i3-compatible syntax + Sway extensions)
- `sway/.config/sway/scripts/` — `toggle-bangla.sh`

**Existing GNOME, Hyprland, MangoWC, Niri, and shared Noctalia configurations are intentionally left untouched.** Both configs live in their own `~/.config/<wm>/` directories, start session processes only from their own compositor startup, and never write to `~/.config/hypr`, systemd user targets, `~/.config/environment.d`, or `~/.config/noctalia`.

## i3 vs. Sway shell integration

- **Sway (Wayland):** Natively supported by Noctalia (`SWAYSOCK` backend and `noctalia msg ...` IPC). Sway starts `noctalia` at session startup, uses `noctalia msg` for the launcher (`Super+R`), control center (`Super+Shift+N`), settings (`Super+,`), session lock (`Super+Shift+L`), and screenshots (`Print`). No `bar {}` block is defined so `swaybar` never competes with Noctalia's bar, and no `output ... bg` is set so Noctalia draws the wallpaper.
- **i3 (X11):** **Noctalia is a Wayland-only shell and does not run on X11**, so this profile intentionally does **not** start Noctalia. Instead it uses:
  - `i3bar` with `scripts/status.sh` (volume, battery, and 12-hour clock — no `i3status` dependency)
  - `scripts/launcher.sh` on `Super+R` (uses `rofi -show drun` if installed, falls back to `dmenu_run`)
  - `scripts/display-cycle.sh` on `F1` / `XF86Display` (`xrandr` equivalent of Hyprland's `Join Displays → Mirror → External only → Internal only` cycle)

## Install one profile at a time

Install the packages first (Fedora example):

```bash
# i3 (X11) + optional X11 launcher / utilities
sudo dnf install i3 rofi xorg-x11-utils xorg-x11-server-Xorg

# Sway (Wayland)
sudo dnf install sway
```

Then run the relevant installer from the repository root:

```bash
# i3 (validates with `i3 -C -c ...`)
bash i3/install.sh

# Sway (validates with `sway -c ... -C`, headless fallback + output check for Sway 1.12)
bash sway/install.sh
```

Each installer:
1. Checks that its compositor binary is installed and the bundled config exists.
2. **Validates the config before installing anything.** Sway validation also falls back to `WLR_BACKENDS=headless` if no seat is available and checks Sway's error output (Sway 1.12 may exit `0` despite config errors).
3. Backs up **only that compositor's** existing config directory to `~/.config/<wm>.backup.YYYYMMDD-HHMMSS`.
4. Copies files into `~/.config/<wm>/` and ensures scripts are executable.

Log out and choose **i3** (listed under X11 sessions, if enabled in GDM) or **Sway** from the GDM session menu. GNOME, Hyprland, MangoWC, and Niri remain available as before.

## Noctalia notes (Sway)

- Sway's `config` is self-contained and does not `include` Noctalia template files, so validation passes even before Noctalia generates templates. If you later enable Noctalia's Sway template, you can add an `include` after generating it.
- Noctalia writes its own settings to `~/.local/state/noctalia/settings.toml` and reads shared settings from `~/.config/noctalia/*.toml`. The installers never touch either location.

## Important differences from Hyprland

- **Layouts:** Neither i3 nor Sway has Hyprland's `dwindle` or `scrolling` layouts natively. Equivalents provided:
  - `Super+Shift+T`: tiled mode (`floating disable, layout splith`)
  - `Super+N`: cycle container layout (`layout toggle`)
  - Standard i3/Sway `layout splith|splitv|tabbed|stacking` commands work as usual.
- **Visuals:** Rounded corners, gradient borders, blur, shadows, animations, and touchpad swipe gestures are not available in mainline i3/Sway. Borders are solid `#33ccff` (from your gradient) with 1px size and 1px inner gaps.
- **Workspaces:** i3/Sway workspaces are numbered dynamically (no Hyprland `persistent` flag); `workspace_auto_back_and_forth yes` matches your Hyprland setting.
- **Displays:**
  - On i3, `xrandr` positions are in native pixels (`HDMI-A-1` at `1920x0`), not Hyprland's scaled `1536`. Scale is left at 1.0 on X11. Verify output names with `xrandr --query` (`xorg-x11-utils`).
  - On Sway, `HDMI-A-1` is commented out until confirmed with `swaymsg -t get_outputs`.
- **Environment variables:** Sway/i3 do not have Hyprland's `env` config directive. IM variables (`GTK_IM_MODULE`, `QT_IM_MODULE`, `XMODIFIERS`) are passed via `$imenv` on application launches (and `noctalia` on Sway, so apps launched from its launcher inherit them), plus `dbus-update-activation-environment --systemd`. This avoids modifying global `environment.d` or `~/.profile` files that could affect Hyprland or GNOME.
- **`graphical-session.target`:** Intentionally not started from i3 or Sway configs so they never pull in or collide with Hyprland (UWSM) or GNOME systemd user session targets.

## Validate & reload

```bash
# i3
i3 -C -c ~/.config/i3/config
i3-msg reload
xrandr --query

# Sway
sway -c ~/.config/sway/config -C
swaymsg reload
swaymsg -t get_outputs
```
