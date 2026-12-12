# 🌌 Arch Linux x Niri Wayland Dotfiles

A modular, keyboard-driven, high-performance dotfiles configuration built for **Arch Linux**, featuring the **Niri Wayland Scrollable Window Manager**, **Foot / Ghostty / Kitty / Alacritty Terminals**, **Tmux**, **Rofi Rasi Menus**, **Neovim IDE (`vim-stack`)**, and **Catppuccin Mocha / Graphite Minimalist Aesthetics**.

![Arch Linux](https://img.shields.io/badge/OS-Arch_Linux-blue?logo=arch-linux)
![Compositor-Niri_Wayland-cyan](https://img.shields.io/badge/Compositor-Niri_Wayland-cyan)
![Theme-Catppuccin_Mocha-purple](https://img.shields.io/badge/Theme-Catppuccin_Mocha-purple)
![Editor-Neovim_v0.10+-green?logo=neovim](https://img.shields.io/badge/Editor-Neovim_v0.10+-green?logo=neovim)
![Terminals-Foot_%7C_Ghostty-black](https://img.shields.io/badge/Terminals-Foot_%7C_Ghostty-black)
![License-MIT-yellow](https://img.shields.io/badge/License-MIT-yellow)

---

## 📐 Repository Structure & Architecture

The repository is modularly structured into core configuration buckets (`dotfiles-global`, `dotfiles-niri`, and `install-arch`) for clean deployment via symlinking:

```text
linux-dotfiles/
├── README.md                              # Main repository documentation & guide
├── LICENSE                                # MIT License
├── dotfiles-global/                       # Portable global CLI/GUI configurations
│   ├── README.md                          # Global tools overview & details
│   ├── .zshrc                             # Zsh profile, vi-mode, aliases & plugins
│   └── .config/
│       ├── terminal/                      # Unified Catppuccin Mocha Black terminal configs
│       │   ├── foot/                      # Foot terminal config (foot.ini)
│       │   ├── ghostty/                   # Ghostty config + subtle cursor_trail.glsl shader
│       │   ├── kitty/                     # Kitty config
│       │   └── alacritty/                 # Alacritty config
│       ├── Code/                          # VS Code user settings & keybindings
│       ├── fastfetch/                     # Lightweight Arch system fetch theme
│       ├── fcitx5/                        # Vietnamese input method config
│       ├── pipewire/                      # PipeWire audio configuration
│       ├── tmux/                          # Tmux multiplexer config & guide
│       ├── ranger/                        # Zero-plugin Ranger file manager & transparent Graphite theme
│       ├── visidata/                      # Zero-plugin VisiData Vim keybinds & transparent theme
│       ├── zsh/                           # Zsh plugins directory
│       ├── brave-flags.conf               # Wayland flags for Brave
│       ├── electron-flags.conf            # Wayland flags for Electron apps
│       ├── gamemode.ini                   # GameMode optimization config
│       └── starship.toml                  # Starship prompt theme
├── dotfiles-niri/                         # Wayland desktop environment configurations
│   ├── README.md                          # Desktop environment setup guide
│   └── .config/
│       ├── hypr/                          # Hyprlock screen locker configuration
│       ├── niri/                          # Niri compositor config & helper scripts
│       ├── rofi/                          # Rofi launchers (App, NVIDIA, Clipboard, Power, Wallpaper)
│       └── swaync/                        # Sway Notification Center (Volume, Backlight, MPRIS, DND)
└── install-arch/                          # Automated Arch Linux installer scripts
    ├── README.md                          # Installer scripts guide & manifest
    ├── install_grub.sh                    # UEFI GRUB bootloader installer & verifier
    ├── install_yay_AUR.sh                 # Bootstraps yay AUR helper from source
    ├── install_WM_niri.sh                 # Full Niri Wayland ecosystem installer
    ├── install_WM_hyprland.sh             # Full Hyprland ecosystem installer
    ├── install_DE_gnome.sh                # Minimal GNOME desktop installer
    ├── install_DE_KDE.sh                  # Minimal KDE Plasma desktop installer
    ├── install_driver_acer_nitro_...sh    # Intel + NVIDIA hybrid drivers
    ├── install_fcitx5_bamboo.sh           # Vietnamese input method (Bamboo)
    ├── install_fcitx5_unikey.sh           # Vietnamese input method (Unikey)
    ├── install_package_gtk.sh             # GTK tools & system monitors installer
    ├── install_shell_zsh.sh               # Zsh, Starship & plugins installer
    └── install_zram.sh                    # ZRAM compressed memory optimizer
```

---

## ✨ Core Features & Technical Highlights

### 1. Niri Wayland Window Manager (`dotfiles-niri`)

- **Scrollable Tiling Layout**: Unlimited horizontal workspace scrolling with dynamic column sizing.
- **Physics-Based Animations**: Smooth spring curve physics for window switching and workspace scrolling.
- **Glassmorphism & Transparency**: Transparent terminal backgrounds (`0.9` opacity) with rounded geometry.
- **Automated Helper Scripts**: Scripts in `dotfiles-niri/.config/niri/scripts/` for volume, brightness, power modes, airplane mode, night light, and wallpaper switching.

### 2. Unified Terminal Suite (`dotfiles-global/.config/terminal`)

- **Consistent Aesthetics**: All 4 terminals (**Foot**, **Ghostty**, **Kitty**, **Alacritty**) share `JetBrainsMono Nerd Font` (12pt), Catppuccin Mocha Black (`#08080c`), `0.9` opacity, and block cursor.
- **Ghostty Cursor Trail Shader**: Custom single-pass GLSL shader (`shaders/cursor_trail.glsl`) providing a smooth, VS Code-style cursor glide (`0.26s`, soft Lavender fade) without distracting bloom.
- **Tmux-First Philosophy**: Terminal tab bars and redundant split shortcuts are disabled so **Tmux** owns panes, tabs, and scrollback history (`10,000` lines).

### 3. Neovim & Vim Stack (`vim-stack` External Repository)

- **Dedicated Repository**: Neovim and Vim configurations are modularly managed in **[vuong-ngo/vim-stack](https://github.com/vuong-ngo/vim-stack.git)**.
- **Neovim IDE**: Pure `lazy.nvim` setup (zero LazyVim distro overhead) with `blink.cmp`, Mason LSP, Treesitter + sticky context, `snacks.nvim` (explorer/pickers/zen/scratch), `conform.nvim`, `nvim-lint`, `diffview.nvim`, `grug-far.nvim`, and `<C-w>hjkl` Tmux integration.
- **Zero-Plugin Native Vim**: Pure stock Vimscript setup (`vim/.vimrc`) with native `gcc`/`gc` commenting, Catppuccin Mocha transparent theme, and `<Space>` leader key parity.

### 4. Tmux Multiplexer (`dotfiles-global/.config/tmux`)

- **Vi Copy Mode & System Clipboard**: Integrated Vi selection (`v`, `V`, `Ctrl+v`, `y`) with OSC 52 clipboard (`set-clipboard on`).
- **Default Prefix & Vim Navigation**: Uses stock `Ctrl+b` prefix, `Ctrl+w h/j/k/l` pane navigation synced with Neovim/Vim, `Alt + Shift + H / L` window switching, and `fzf` popups (`Prefix, f` Sessionizer, `Prefix, u` Open URL).
- **Transparent Bottom Status Bar**: Bottom-anchored Catppuccin Mocha bar (`bg=default`) showing state (`TMUX`, `PREFIX`, `VISUAL`, `NAV`), session name, underlined active window tab, and date/time.

### 5. Rofi Launchers (`dotfiles-niri/.config/rofi`)

- **App & NVIDIA Launchers (`app-launcher`, `nvidia-launcher`)**: Top wallpaper banner + 2-column app grid, unified `JetBrainsMono Nerd Font`, click-outside-to-close, `Tab`/`Shift+Tab` tab switching, and `Alt+H/J/K/L` 4-way navigation.
- **Clipboard Launcher (`clipboard-launcher`)**: Text-only `cliphist` manager (capped at 50 items in `autostart.kdl`) with permanent pinning (`Alt+P`), item deletion/unpinning (`Alt+D` / `Alt+X`), and `Clear all history`.
- **Power & Wallpaper Launchers (`power-launcher`, `wallpaper-launcher`)**: Minimalist launchers for lock/suspend/hibernate/logout/reboot/poweroff and live wallpaper switching with `swaybg`.

---

## ⌨️ Global Keybindings Reference

### 🖥️ Niri Window Manager

| Shortcut                        | Action                                            |
| :------------------------------ | :------------------------------------------------ |
| `Super + Return`                | Open Terminal (`kitty --single-instance`)         |
| `Super + A`                     | Launch Rofi App Launcher                          |
| `Super + Shift + A`             | Launch Rofi NVIDIA GPU App Launcher (`prime-run`) |
| `Super + V`                     | Open Rofi Clipboard Launcher                      |
| `Super + N`                     | Toggle SwayNC Notification Center                 |
| `Super + Ctrl + Alt + Pause`    | Open Rofi Power Launcher                          |
| `Super + Ctrl + Alt + Insert`   | Open Rofi Wallpaper Launcher                      |
| `Super + Q`                     | Close Active Window                               |
| `Super + H / J / K / L`         | Move Window Focus (Left / Down / Up / Right)      |
| `Super + Shift + H / J / K / L` | Move Window Position                              |
| `Super + R`                     | Resize Window Columns                             |
| `Super + F`                     | Toggle Window Fullscreen                          |
| `Super + Shift + F`             | Toggle Window Floating State                      |

### ⚡ Neovim (`vim-stack`)

| Shortcut                   | Action                                |
| :------------------------- | :------------------------------------ |
| `<Space>`                  | Leader Key                            |
| `H` / `L`                  | Switch to Previous / Next Buffer      |
| `<leader>e` / `:Lex`       | Toggle Sidebar Explorer               |
| `Ctrl + P` / `<leader>ff`  | Find Files                            |
| `<leader>fg`               | Search Text in Project (Grep)         |
| `<leader>sr`               | Project Search & Replace (`grug-far`) |
| `<leader>gv`               | Open Git Diffview                     |
| `<leader>ca`               | LSP Code Action                       |
| `<leader>cr`               | LSP Rename Symbol                     |
| `<leader>cf`               | Format Document                       |
| `<leader>.` / `<leader>uz` | Scratch Buffer / Zen Mode             |
| `gcc` / `gc`               | Toggle Line / Visual Comment          |
| `Ctrl + /`                 | Toggle Integrated Floating Terminal   |

### 📟 Tmux Terminal Multiplexer

| Shortcut                        | Action                                   |
| :------------------------------ | :--------------------------------------- |
| `Ctrl + b`                      | Prefix Key (default)                     |
| `Ctrl + w` then `h / j / k / l` | Navigate Neovim splits & Tmux panes      |
| `Prefix, h / j / k / l`         | Focus Left / Down / Up / Right Pane      |
| `Alt + Shift + H / L`           | Switch to Previous / Next Window         |
| `Prefix, \|` / `Prefix, -`      | Split Window Horizontally / Vertically   |
| `Prefix, D`                     | Create 28% Bottom Terminal Split         |
| `Prefix, Shift + H / J / K / L` | Resize Active Pane (5 cells, repeatable) |
| `Prefix, f`                     | Open `fzf` Sessionizer Popup             |
| `Prefix, u`                     | Open `fzf` URL Picker Popup              |
| `Prefix, v`                     | Enter Vim-Style Copy Mode                |
| `Prefix, r`                     | Reload Tmux Configuration                |

### 📋 Rofi Clipboard Manager

| Shortcut                | Action                                                  |
| :---------------------- | :------------------------------------------------------ |
| `Enter`                 | Copy selected item to clipboard & exit                  |
| `Alt + P`               | Pin selected item permanently (preserves across clears) |
| `Alt + D` / `Alt + X`   | Delete item from history / Unpin pinned item            |
| `Row 0 (Red Highlight)` | `🚨 CLEAR ALL HISTORY` (Clears unpinned history)        |

---

## 🛠️ Automated Setup & Installation

### Option 1: Automated Installation via `install-arch/`

If you are setting up a fresh Arch Linux system, use the modular scripts in [`install-arch/`](./install-arch/README.md):

```bash
# 1. Clone dotfiles & vim-stack repositories
git clone https://github.com/vuong-ngo/dotfiles.git ~/dotfiles
git clone https://github.com/vuong-ngo/vim-stack.git ~/vim-stack

# 2. Install AUR helper (yay)
cd ~/dotfiles/install-arch
chmod +x install_yay_AUR.sh
./install_yay_AUR.sh

# 3. Install Niri Wayland Environment & Shell
chmod +x install_WM_niri.sh install_shell_zsh.sh
./install_WM_niri.sh
./install_shell_zsh.sh
```

---

### Option 2: Manual Symlinking Deployment

```bash
# 1. Symlink Global Configurations
ln -sfn ~/dotfiles/dotfiles-global/.config/terminal/foot ~/.config/foot
ln -sfn ~/dotfiles/dotfiles-global/.config/terminal/ghostty ~/.config/ghostty
ln -sfnT ~/dotfiles/dotfiles-global/.config/terminal/kitty ~/.config/kitty
ln -sfnT ~/dotfiles/dotfiles-global/.config/tmux ~/.config/tmux
ln -sfnT ~/dotfiles/dotfiles-global/.config/ranger ~/.config/ranger
ln -sfnT ~/dotfiles/dotfiles-global/.config/visidata ~/.config/visidata
ln -sfn ~/dotfiles/dotfiles-global/.zshrc ~/.zshrc

# 2. Symlink Niri Desktop Configurations
cp -rs ~/dotfiles/dotfiles-niri/.config/* ~/.config/

# 3. Symlink Vim & Neovim Stack
ln -sfn ~/vim-stack/nvim ~/.config/nvim
ln -sfn ~/vim-stack/vim/.vimrc ~/.vimrc

# 4. Reload Shell & Niri Compositor
source ~/.zshrc
niri msg action load-config-file
```

---

## 📜 License

This repository is licensed under the [MIT License](./LICENSE). Free to use, modify, and distribute.
