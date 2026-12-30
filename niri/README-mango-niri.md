# Additional compositor profiles

This branch adds **MangoWC** and **Niri** profiles derived from the existing Hyprland Lua files.

- `mango/.config/mango/config.conf`
- `mango/install.sh`
- `niri/.config/niri/config.kdl`
- `niri/install.sh`

Your existing GNOME, Hyprland, and shared Noctalia settings are not modified. Each compositor launches Noctalia from its own session startup. Both installers back up only their target compositor config directory and validate before copying.

Install the compositor first, then run the relevant installer from the repository root:

```bash
bash mango/install.sh
bash niri/install.sh
```

Install and test one at a time. Choose the new session in GDM; GNOME and Hyprland remain available.

## Validation

```bash
mango -c mango/.config/mango/config.conf -p
niri validate --config niri/.config/niri/config.kdl
```

The configs are starting profiles, not a byte-for-byte port: Hyprland-specific rules, workspace-to-monitor pinning, and the F1 mirror/extend cycle need compositor-native implementations and hardware testing. Confirm output names using `wlr-randr` (Mango) and `niri msg outputs` (Niri) before enabling HDMI rules.

Noctalia's compositor templates are maintained separately. Enable the relevant Mango template through Noctalia's template settings where supported by the installed Noctalia version. For Niri, keep Noctalia's existing settings and use the Niri integration documented by Noctalia.
