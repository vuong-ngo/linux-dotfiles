# 🖥️ Niri Wayland Environment (`dotfiles-niri`)

This directory contains the desktop environment configurations for the **Niri Wayland Scrollable Window Manager** on Arch Linux.

---

## 📁 Included Component Configurations

| Component | Path | Description |
| :--- | :--- | :--- |
| **Niri Compositor** | `.config/niri/` | Modular `config.kdl`, window rules, keybindings, and system management scripts. |
| **Rofi Rasi Menus** | `.config/rofi/` | Custom Rofi scripts for Clipboard Manager, Power Menu, and Wallpaper Selector. |
| **SwayNC** | `.config/swaync/` | Sway Notification Center style definitions and control center layout. |
| **Hyprlock** | `.config/hypr/hyprlock.conf` | Fast, GPU-accelerated lock screen with current wallpaper background. |

---

## ⚡ Helper Scripts in `.config/niri/scripts/`

- `volume.sh`: Volume control with OSD notifications via `wireplumber` / `wpctl`.
- `brightness.sh`: Display brightness control with OSD via `brightnessctl`.
- `airplane_mode.sh`: Toggles Wi-Fi and Bluetooth radio interfaces via `nmcli` & `rfkill`.
- `night_light.sh`: Toggles blue light filter / color temperature via `wlsunset` or `gammastep`.
- `power_mode.sh`: Toggles CPU power profiles (`performance`, `balanced`, `power-saver`).
- `power_saved.sh`: Extreme power saver mode (20% brightness + CPU throttle).
- `keep_awake.sh`: Inhibits system idle / sleep during long tasks.
- `show_pin.sh`: Battery percentage and power status inspector.
- `toggle_keybinds.sh`: Toggles Niri keybindings between Normal and Passthrough modes.

The NVIDIA app launcher lives at `.config/rofi/scripts/nvidia-launcher/`.
Both `Mod + Shift + A` and Control Center use `nvidia-launcher.sh`, which runs
applications through `prime-run` and shares the app launcher layout.

---

## 🛠️ Usage & Setup

Link desktop environment configurations to your home directory:

```bash
# Link Wayland desktop configs into ~/.config/
cp -rs ~/dotfiles/dotfiles-niri/.config/* ~/.config/

# Reload Niri live configuration
niri msg action load-config-file
```

### Rofi and SwayNC colors

Both use the Night palette by default. For Light, change the import in
`~/.config/rofi/colors.rasi` to `color-light.rasi` and the import in
`~/.config/swaync/colors.css` to `color-light.css`. Change both imports back to
`color-night` with the corresponding extension to restore Night.

The palette files hold color values. Rofi keeps its per-menu layouts in
`.config/rofi/scripts/`, with shared typography and corner sizes in
`global.rasi`. SwayNC keeps its widget styles and corner sizes in `style.css`.

Both launchers read the Wallpaper Picker selection directly from the absolute
path in `rofi/launcher-layout.rasi`. For a different Linux username, update that
path to point to your `~/.cache/current_wallpaper`.

Rofi reloads its configuration each time it opens. After updating the files in
`~/.config`, reload SwayNC with this command.

```bash
swaync-client --reload-config --reload-css
```
