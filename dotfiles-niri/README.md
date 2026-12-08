# 🖥️ Niri Wayland Environment (`dotfiles-niri`)

This directory contains the desktop environment configurations for the **Niri Wayland Scrollable Window Manager** on Arch Linux.

---

## 📁 Included Component Configurations

| Component           | Path                          | Description                                                                            |
| :------------------ | :---------------------------- | :------------------------------------------------------------------------------------- |
| **Niri Compositor** | `.config/niri/`               | Modular `config.kdl`, window rules, keybindings, and system management scripts.        |
| **Rofi Rasi Menus** | `.config/rofi/`               | Custom Rofi scripts for Clipboard Manager, Power Menu, and Wallpaper Selector.         |
| **SwayNC**          | `.config/swaync/`             | Sway Notification Center style definitions and control center layout.                  |
| **Hyprlock**        | `.config/hypr/hyprlock.conf`  | Fast, GPU-accelerated lock screen with current wallpaper background.                   |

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
`Mod + Shift + A` runs `nvidia-launcher.sh`, which launches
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

### Launcher and Clipboard tabs

App Launcher keeps Apps / Run / Windows. Clipboard opens History / Pinned.
Use Tab or Alt+L for the next tab, Shift+Tab or Alt+H for the previous tab.
Ctrl+N / Ctrl+P and Alt+J / Alt+K move down / up through entries.
All Rofi menus import the single `rofi/keybinds.rasi` through `global.rasi`.
Left / Right move between columns; Ctrl+B / Ctrl+F move the text cursor.
Tab shortcuts switch modes only in menus that have multiple modes.

In Clipboard, Enter copies the selected item, Alt+P pins a history item, and
Alt+D or Alt+X deletes a history item or removes a pin. Clearing history preserves
pins. Existing files in `~/.cache/clipboard_pins` remain supported.

Deploy `rofi/keybinds.rasi` and the complete `clipboard-launcher` directory
alongside the updated app launcher theme. The clipboard manager requires Python 3,
`cliphist` and `wl-copy`. History displays the latest 50 entries. Each backend
invocation reuses its history listing when pinning, and subprocesses have a
5-second timeout. Copying does not wait for the background clipboard owner to exit.
