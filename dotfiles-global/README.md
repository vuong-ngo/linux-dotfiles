# 🌐 Global Dotfiles Configuration (`dotfiles-global`)

This directory contains portable, system-agnostic CLI and GUI application configurations used across all desktop environments and terminal sessions.

---

## 📁 Included Component Configurations

| Component                | Path                                                  | Description                                                                                                                                               |
| :----------------------- | :---------------------------------------------------- | :-------------------------------------------------------------------------------------------------------------------------------------------------------- |
| **Zsh Shell**            | `.zshrc`                                              | Zsh profile with single-pass cached `compinit`, Vim mode, Autosuggestions, Syntax Highlighting, and Starship prompt.                                      |
| **Terminal Suite**       | `.config/terminal/`                                   | Unified Catppuccin Mocha Black configs for Foot, Ghostty, Kitty, and Alacritty (`JetBrainsMono Nerd Font`).                                               |
| **Tmux**                 | `.config/tmux/`                                       | Zero-plugin multiplexer with default `Ctrl+b` prefix, `Ctrl+w hjkl` Neovim/Vim bridge, `fzf` Sessionizer & URL opener, and transparent bottom status bar. |
| **VisiData**             | `.config/visidata/config.py`                          | Zero-plugin terminal spreadsheet/table viewer with Vim keybinds and transparent Graphite theme.                                                           |
| **Ranger**               | `.config/ranger/`                                     | Zero-plugin terminal file manager with pure native Vim keybinds and transparent Graphite theme.                                                           |
| **PipeWire Audio**       | `.config/pipewire/`                                   | High-precision resampling (`quality = 10`), multi-rate clock (`44.1–96 kHz`), low-crackling buffers, and AEC mic filter (AGC disabled).                   |
| **WirePlumber Rules**    | `.config/wireplumber/wireplumber.conf.d/`             | Disables ALSA/Bluetooth idle suspend (no audio pops) and prioritizes high-bitrate Bluetooth codecs (`LDAC HQ`, `aptX HD`, `AAC`, `SBC-XQ`).               |
| **EasyEffects 8 Presets**| `.local/share/easyeffects/{output,input}/`            | Windows-grade DSP presets: `speaker-laptop-dts`, `headphone-hifi-warm`, `microphone-deepfilternet-studio`, and `microphone-rnnoise-light`.                |
| **Fcitx5**               | `.config/fcitx5/`                                     | Vietnamese input method configuration (Unikey / Wayland).                                                                                                 |
| **VS Code**              | `.config/Code/User/`                                  | User `settings.json` and `keybindings.json` with absolute line numbers & Vim mode.                                                                        |
| **Starship**             | `.config/starship.toml`                               | Fast, customizable prompt theme for Zsh/Bash.                                                                                                             |
| **Fastfetch**            | `.config/fastfetch/`                                  | Lightweight system information fetch styling.                                                                                                             |
| **Wayland & Game Flags** | `.config/{brave,electron}-flags.conf`, `gamemode.ini` | Native Wayland flags for Brave/Electron and GameMode configuration.                                                                                       |

---

## 🛠️ Usage & Setup

Link these configuration files to your home directory:

```bash
# Link config folders into ~/.config/
cp -rs ~/dotfiles/dotfiles-global/.config/* ~/.config/

# Link EasyEffects 8 presets into ~/.local/share/easyeffects/
mkdir -p ~/.local/share/easyeffects
cp -rs ~/dotfiles/dotfiles-global/.local/share/easyeffects/* ~/.local/share/easyeffects/

# Link .zshrc profile
cp -s ~/dotfiles/dotfiles-global/.zshrc ~/.zshrc

# Clone Neovim & Vim Stack configuration repository
git clone https://github.com/vuong-ngo/vim-stack.git ~/.config/nvim
```
