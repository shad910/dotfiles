# Dotfiles — Window Manager & Desktop Environment Setup

Personal Linux dotfiles for a **Fedora** laptop environment, centered around **Hyprland** and spanning five isolated window manager profiles: **Hyprland**, **MangoWC**, and **Niri** (converted profiles), plus **i3wm** (X11) and **Sway** (Wayland). Wayland compositors are unified by the **Noctalia** shell, while **i3** uses native X11 tooling because Noctalia is Wayland-only. The configuration prioritizes battery life, keyboard-driven workflows, Bangla/English input switching (IBus + OpenBangla), and strict session isolation so no profile overwrites another.

---

## Table of Contents

- [Technologies Used](#technologies-used)
- [Repository Structure](#repository-structure)
- [Architecture & Operation](#architecture--operation)
- [Isolation & Non-Conflict Design](#isolation--non-conflict-design)
- [Installation](#installation)
- [Validation](#validation)
- [Keybindings Overview](#keybindings-overview)
- [Important Notes](#important-notes)

---

## Technologies Used

| Category | Technologies / Formats |
| :--- | :--- |
| **OS & Session** | Fedora Linux, Wayland & X11, systemd (`graphical-session.target`, UWSM), D-Bus, GDM (`gdmflexiserver`), logind |
| **Window Managers / Compositors** | Hyprland (**Lua** `hl.*` API), MangoWC (declarative `.conf`), Niri (**KDL**, scrollable tiling), Sway (Wayland `.config/sway/config`), i3wm (X11 `.config/i3/config`) |
| **Desktop Shell & Panels** | Noctalia Shell (**TOML**, IPC via `noctalia msg`), i3bar + Bash status script (i3), nwg-panel (**JSON**) |
| **Launcher & X11 Utilities** | Noctalia launcher (Wayland), Rofi / `dmenu_run` (i3 X11), `xrandr`, `xinput`, `setxkbmap` |
| **Terminal & CLI** | Kitty, Bash, Fastfetch (**JSONC**), Oh My Posh (**JSON** v4 theme), JetBrainsMonoNL Nerd Font |
| **Theming / GTK** | `adw-gtk3-dark`, Adwaita icons & fonts, GTK3/GTK4 `settings.ini` (**INI**), COSMIC palette CSS |
| **Audio & Hardware** | PipeWire / WirePlumber (`wpctl`), `brightnessctl`, DRM sysfs (`/sys/class/drm`) |
| **Input Method** | IBus + OpenBangla (`ibus-daemon`, IBus engine switching) |
| **Tooling & Scripting** | GNU Bash (`set -euo pipefail`), Git, GNU Stow-compatible layout |

---

## Repository Structure

Each top-level directory is a self-contained package that mirrors `$HOME` (for example, `kitty/.config/kitty/kitty.conf` maps to `~/.config/kitty/kitty.conf`).

```text
.
├── fastfetch/          # System info display (3-section Nerd Font layout)
│   └── .config/fastfetch/config.jsonc
├── hypr/               # Primary Hyprland profile (modular Lua configuration)
│   └── .config/hypr/
│       ├── hyprland.lua                # Entrypoint; requires all modules below
│       ├── autostart.lua               # D-Bus/systemd env, IBus, Noctalia, dark GTK
│       ├── environment_variables.lua   # IBus IM vars, cursor size, Adwaita dark
│       ├── display.lua                 # Monitor modes, F1 cycle, workspace pinning
│       ├── look_and_feel.lua           # Gaps, borders, dwindle, touchpad, gestures
│       ├── animation.lua               # Minimal battery-friendly 'snap' animations
│       ├── window_rule.lua             # Float/no-focus rules (IME popups, utilities)
│       └── keybinds.lua                # Apps, window management, media, Bangla toggle
├── i3/                 # Standalone i3wm (X11) profile + safe installer
│   ├── .config/i3/
│   │   ├── config                      # Main i3 config (v4 syntax)
│   │   └── scripts/                    # status.sh, launcher.sh, display-cycle.sh, toggle-bangla.sh
│   ├── install.sh                      # Validates with `i3 -C`, backs up, copies
│   └── README.md / i3-sway-README.md
├── kitty/              # Kitty terminal (font, opacity, clipboard binds, fastfetch on start)
│   └── .config/kitty/kitty.conf
├── mango/              # Standalone MangoWC profile + safe installer
│   ├── .config/mango/config.conf
│   ├── install.sh
│   └── README.md / mango-niri-README.md
├── niri/               # Standalone Niri scrollable-tiling profile + safe installer
│   ├── .config/niri/config.kdl
│   ├── install.sh
│   └── README.md / README-mango-niri.md
├── noctalia/           # Shared Noctalia shell settings (clock format)
│   └── .config/noctalia/config.toml
├── nwg-look/           # GTK3/GTK4 theme settings + COSMIC dark/light CSS palettes
│   └── .config/
│       ├── gtk-3.0/settings.ini
│       └── gtk-4.0/{settings.ini, cosmic/{dark.css,light.css}}
├── nwg-panel/          # Shared nwg-panel behavior (display restart, process polling)
│   └── .config/nwg-panel/common-settings.json
├── ohmyposh/           # Two-line Oh My Posh prompt (git, runtimes, battery, status)
│   └── .config/oh-my-posh/custom.omp.json
├── sway/               # Standalone Sway (Wayland) profile + safe installer
│   ├── .config/sway/
│   │   ├── config                      # Main Sway config (i3-compatible + Sway extensions)
│   │   └── scripts/                    # toggle-bangla.sh
│   ├── install.sh                      # Validates with `sway -C` (+ headless check), backs up, copies
│   └── README.md / README-i3-sway.md
└── .gitignore
```

---

## Architecture & Operation

### 1. Isolated Window Manager / Compositor Sessions
- **Hyprland** (`hypr/`) is the reference configuration, split into seven Lua modules loaded by `hyprland.lua`. It uses `dwindle` by default and switches per-workspace to `scrolling` (`Super+Shift+N`) or back (`Super+Shift+T`).
- **MangoWC** (`mango/`), **Niri** (`niri/`), and **Sway** (`sway/`) are standalone Wayland profiles derived from the Hyprland setup. Each launches Noctalia **only inside its own session**, so GNOME, Hyprland, and shared Noctalia settings remain untouched.
- **i3** (`i3/`) is a standalone X11 profile derived from the same Hyprland keybinds, appearance, and rules, adapted to X11 tooling.
- Sessions are selected at login through **GDM**.

### 2. Shell Integration: Noctalia (Wayland) vs. i3bar (i3 X11)
- **Noctalia** (v5.x IPC via `noctalia msg ...`) provides the bar, launcher, control center, lock screen, and wallpaper on Wayland compositors.
  - **Sway** has native Noctalia support (`SWAYSOCK` backend). It runs `exec $imenv noctalia` (so apps launched from Noctalia's launcher inherit IBus environment variables), leaves out any `bar {}` block so `swaybar` never overlaps Noctalia's bar, and omits wallpaper paths so Noctalia draws the wallpaper.
- **Why i3 does not run Noctalia:** Noctalia is a native Wayland shell that depends on Wayland protocols such as `zwlr_layer_shell_v1` and session lock — it does **not** run on X11. To keep i3 functional and close to the Hyprland workflow without touching shared configs, i3 uses:
  - **i3bar** with `scripts/status.sh` — volume (`wpctl`), battery (`/sys/class/power_supply`), and a 12-hour clock matching your Noctalia clock format (`%I:%M%p`). Needs no `i3status` package.
  - **`scripts/launcher.sh`** on `Super+R` — runs `rofi -show drun` if available, falls back to `dmenu_run`, or shows a notification explaining how to install one.

### 3. Display & Battery Philosophy
- **Wayland display targeting:** Internal `eDP-1` at `1920x1080@60`, scale `1.25` (logical width `1536`); external `HDMI-A-1` positioned at `1536x0`. The `HDMI-A-1` rule is commented out by default in MangoWC, Niri, and Sway pending output verification.
- **Hyprland display cycling:** `F1` / `XF86Display` cycles *Join Displays → Mirror → External only → Internal only* by reading `/sys/class/drm` hot-plug state, restarting Noctalia so bars redraw, and sending a notification.
- **i3 display cycling:** `F1` / `XF86Display` runs `scripts/display-cycle.sh`, an `xrandr` implementation of the exact same 4-state GNOME-style cycle. It stores state in `${XDG_RUNTIME_DIR}/i3-display-mode` (per-user session tmpfs, never shared with Hyprland). Positions use native X11 pixels (`HDMI-A-1` at `1920x0`).
- **Low GPU power draw:** Hyprland disables blur and shadows with ~0.2s popin/fade animations and 1px borders. Sway and i3 have no blur, shadows, or window animations at all, use solid 1px `#33ccff` borders and 1px inner gaps, and Kitty uses low blur (`1`) with dynamic opacity off.

### 4. Bangla / English Input (IBus + OpenBangla)
- All profiles use IBus with OpenBangla and pass `GTK_IM_MODULE=ibus`, `QT_IM_MODULE=ibus`, `XMODIFIERS=@im=ibus` (plus `GLFW_IM_MODULE=ibus` where supported) **scoped to that session** — never via global `~/.config/environment.d` or `~/.profile`.
  - **Hyprland, MangoWC:** native `env` directives.
  - **Sway, i3:** neither config language has an `env` directive, so IM variables are passed with an `env` wrapper (`$imenv`) on launched applications (and on `noctalia` itself in Sway), plus `dbus-update-activation-environment --systemd`.
- `Super+Space` toggles between English and OpenBangla with desktop notifications in **Hyprland, MangoWC, Sway, and i3** (`scripts/toggle-bangla.sh` in Sway/i3). In Niri, `Mod+grave` toggles input and `Mod+Space` opens the launcher.
- Window rules keep IBus suggestion popups floating and prevent focus stealing (`no_focus` on i3, floating rules on Sway).

---

## Isolation & Non-Conflict Design

The `i3` and `sway` profiles (like `mango` and `niri`) are designed so your existing Hyprland and GNOME setups cannot break:

1. **Separate config directories:** Installed only to `~/.config/i3/` or `~/.config/sway/`. They never read from, overwrite, or symlink over `~/.config/hypr/`, `~/.config/mango/`, `~/.config/niri/`, or `~/.config/noctalia/`.
2. **Self-contained configs:** No `include` of external template files is required, so `i3 -C` and `sway -C` validate cleanly without needing other packages' generated files present.
3. **Validate before copying:** Both `install.sh` scripts refuse to copy anything until the compositor's own parser accepts the config. If an existing `~/.config/i3` or `~/.config/sway` exists, it is first backed up to `<dir>.backup.YYYYMMDD-HHMMSS` (copied with `cp -a` to preserve permissions).
4. **No shared systemd target side effects:** Unlike a naive port of Hyprland's `autostart.lua`, the i3 and Sway profiles intentionally do **not** run `systemctl --user start graphical-session.target`. This prevents colliding with Hyprland's UWSM (`hyprland-uwsm.desktop`) or GNOME session units. Only `dbus-update-activation-environment --systemd` is run inside the active session to let D-Bus/systemd-activated apps find the current display and input method.
5. **Only shared dconf keys match Hyprland intentionally:** Both configs set `color-scheme 'prefer-dark'` and `gtk-theme 'adw-gtk3-dark'` via `gsettings` — the exact values your Hyprland `autostart.lua` already sets on every login. No other GNOME or dconf settings are modified.
6. **Session-only process startup:** `ibus-daemon`, Noctalia (Sway only), and dark-mode `gsettings` commands are run via `exec` inside that compositor's config only — nothing is added to `~/.config/autostart`, `~/.bashrc`, or `~/.profile`.

---

## Installation

> **Prerequisite:** Install the window manager/compositor packages themselves first. The scripts below only install user configuration and never run `dnf` or modify system files.

### 1. Install compositor packages (Fedora)

```bash
# Hyprland / MangoWC / Niri: install from their official Fedora-compatible repos/COPRs first.

# i3wm (X11) — rofi is recommended for the app launcher (dmenu_run also works)
sudo dnf install i3 rofi xorg-x11-server-Xorg xorg-x11-utils

# Sway (Wayland)
sudo dnf install sway
```

> **GDM session visibility:** Sway appears in GDM's session list via `/usr/share/wayland-sessions/sway.desktop` automatically when installed. For i3 to appear in GDM, an Xorg session package (`xorg-x11-server-Xorg`, which provides `/usr/share/xsessions/`) and GDM's X11 support must be present on your system.

### 2. Safe installers (MangoWC, Niri, i3, Sway)

Run from the repository root — install and test **one at a time**:

```bash
# MangoWC — validates with `mango -c ... -p`
bash mango/install.sh

# Niri — validates with `niri validate --config ...`
bash niri/install.sh

# i3 — validates with `i3 -C -c ...`
bash i3/install.sh

# Sway — validates with `sway -c ... -C` (with headless backend fallback and output error check)
bash sway/install.sh
```

**About Sway validation on Fedora 45 (Sway 1.12):** Sway can return exit code `0` even when a config line is invalid, and from non-graphical shells may complain about missing a seat. `sway/install.sh` checks both the exit code and Sway's output for `Error on line` / `Error(s) loading config`, and retries with `WLR_BACKENDS=headless WLR_RENDERER=pixman` if needed.

After installing, log out and choose the desired session (**GNOME**, **Hyprland**, **Mango**, **Niri**, **Sway**, or **i3**) in GDM.

### 3. Other packages (GNU Stow layout)

The directories follow a GNU Stow-compatible tree. To symlink packages into `~/.config` instead of using the copy installers:

```bash
stow hypr kitty noctalia fastfetch ohmyposh nwg-look nwg-panel
# Or for i3 / Sway (pick Stow OR install.sh for a given profile, not both):
stow i3
stow sway
```

> **Do not mix methods on the same profile:** use either `install.sh` (copies real files) or `stow` (creates symlinks) for `i3`/`sway`/`mango`/`niri`, not both, to avoid Stow conflicts on non-empty directories.

Alternatively, copy individual folders manually, e.g. `cp -r kitty/.config/kitty ~/.config/`.

To enable the Oh My Posh prompt in Bash, add to `~/.bashrc` (not tracked here):

```bash
eval "$(oh-my-posh init bash --config ~/.config/oh-my-posh/custom.omp.json)"
```

---

## Validation

Validate changes before reloading a live session:

```bash
# Hyprland (check errors via hyprctl after reload)
hyprctl reload

# MangoWC
mango -c ~/.config/mango/config.conf -p
mmsg reload

# Niri
niri validate --config ~/.config/niri/config.kdl
niri msg outputs

# i3 (works headlessly, exits non-zero on error)
i3 -C -c ~/.config/i3/config
i3-msg reload

# Sway (from inside a graphical session)
sway -c ~/.config/sway/config -C
swaymsg reload

# Sway (headless validation from TTY/SSH)
WLR_BACKENDS=headless WLR_RENDERER=pixman WLR_LIBINPUT_NO_DEVICES=1 sway -c ~/.config/sway/config -C
```

Useful inspection commands for hardware-specific rules:
- External outputs: `wlr-randr` (Mango), `swaymsg -t get_outputs` (Sway), `niri msg outputs` (Niri), `hyprctl monitors` (Hyprland), `xrandr --query` (i3)
- Window classes / app IDs: `hyprctl clients` (Hyprland), `swaymsg -t get_tree` (Sway), `xprop` (i3)
- IBus engine name: `ibus list-engine --name-only | grep -i openbangla`

---

## Keybindings Overview

Common bindings shared across profiles (`Super` = `$mod` / `Mod4`, `Mod` in Niri):

| Shortcut | Hyprland / Mango / Niri / Sway (Wayland) | i3 (X11) |
| :--- | :--- | :--- |
| `Super + T` | Kitty terminal | Kitty terminal |
| `Super + B` / `Super + H` | Brave / Helium browser | Brave / Helium browser |
| `Super + C` / `Super + E` | VS Code / Nautilus file manager | VS Code / Nautilus file manager |
| `Super + Alt + T` | GNOME Text Editor | GNOME Text Editor |
| `Super + R` | Noctalia launcher (`noctalia msg panel-toggle launcher`) | X11 launcher (`rofi` → `dmenu_run` fallback) |
| `Super + Space` | Bangla/English toggle (Hypr, Mango, Sway) · Launcher (Niri) | Bangla/English toggle |
| `Super + W` / `Super + V` / `Super + F` | Close / toggle floating / toggle fullscreen | Close / toggle floating / toggle fullscreen |
| `Super + Arrows` / `Super + Shift + Arrows` | Focus / move (swap) window | Focus / move (swap) window |
| `Super + Ctrl + Arrows` | Resize window (px in Hypr/Mango/i3/Sway, ±5% in Niri) | Resize window (20 px) |
| `Super + 1..0` / `Super + Shift + 1..0` | Switch to workspace/tag 1–10 / move window there | Switch to workspace 1–10 / move window there |
| `XF86Audio*` / `XF86MonBrightness*` | Volume & mic mute (`wpctl`), brightness (`brightnessctl`) | Same `wpctl` / `brightnessctl` commands |

**Profile-specific bindings:**

- **Hyprland:** `F1` / `XF86Display` cycle display modes · `Super+Shift+T` dwindle / `Super+Shift+N` scrolling layout · `Super+Shift+W` force-kill · `Super+Shift+R/S/L` reboot / poweroff / lock.
- **MangoWC:** `Super+N` cycle layouts (`tile → scroller → dwindle`) · `Super+Shift+C` reload config · `Super+Shift+R/S/L` reboot / poweroff / lock.
- **Niri:** `Mod+Space` launcher · `Mod+Shift+N` Noctalia control center · ``Mod+` `` Bangla toggle · `Print` screenshot · `Mod+Shift+E` quit.
- **Sway:** `Super+Shift+N` Noctalia control center · `Super+,` Noctalia settings · `Super+Shift+L` lock via Noctalia session lock · `Print` fullscreen screenshot (Noctalia) · `Super+Shift+C` reload · `Super+Shift+E` exit · `Super+N` cycle layout (`layout toggle`) / `Super+Shift+T` tiled mode (`splith`).
- **i3:** `F1` / `XF86Display` `xrandr` display-mode cycle · `Super+N` cycle layout (`layout toggle`) / `Super+Shift+T` tiled mode (`splith`) · `Super+Shift+C` reload · `Super+Shift+E` exit · `Super+Shift+R/S` reboot / poweroff · `Super+Shift+L` lock (`gdmflexiserver || loginctl lock-session`).

---

## Important Notes

- **Noctalia and X11:** Never start `noctalia` on i3. It requires Wayland layer-shell protocols. If you want a Wayland session with i3-like keybinds and full Noctalia support, use the **Sway** profile.
- **External monitor rules:** `HDMI-A-1` is commented out in MangoWC, Niri, and Sway until verified on your hardware (`wlr-randr`, `niri msg outputs`, `swaymsg -t get_outputs`). On i3, confirm `eDP-1` and `HDMI-A-1` names with `xrandr --query` before using the `F1` cycle (edit `internal`/`external` in `scripts/display-cycle.sh` if your X11 connector names differ, e.g. `eDP1`).
- **i3 display script reload note:** Because `display-cycle.sh` lives in `~/.config/i3/scripts/` and `config` references it by that path, run `bash i3/install.sh` (or Stow `i3`) so the scripts exist in `~/.config/i3/scripts/` before pressing `Super+R`, `Super+Space`, or `F1` in i3. The same applies to `Super+Space` in Sway (`~/.config/sway/scripts/toggle-bangla.sh`).
- **Noctalia templates:**
  - **Niri** uses `include "noctalia.kdl"` — enable Noctalia's Niri template in Noctalia settings so that file exists in `~/.config/niri/`.
  - **Sway** does not require a template include (it validates standalone). If you enable Noctalia's Sway template later, make sure generated files exist before adding an `include`.
  - **MangoWC** Noctalia integration works best with MangoWC 0.18.2+ and the recommended Noctalia template.
- **Layout & visual parity:** Hyprland's `dwindle`/`scrolling` layouts, persistent workspaces, rounded corners, and gradient borders do not exist in mainline i3/Sway. The profiles use native i3/Sway tree layouts (`splith`, `tabbed`, etc.) and solid `#33ccff` 1px borders rather than risking broken sessions.
