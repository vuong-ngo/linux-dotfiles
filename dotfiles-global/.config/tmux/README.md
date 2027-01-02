# Tmux Configuration

Tmux configuration (`~/.config/tmux`) using built-in Tmux options and `fzf` popup scripts (no tmux plugins). All UI colors use exact **Catppuccin Mocha** truecolor hex values (`bg=default`) synced with Neovim (`catppuccin-mocha`).

## Files

```text
~/.config/tmux/
├── tmux.conf
├── scripts/
│   └── sessionizer.sh   # fzf project directory picker (Prefix + f)
└── README.md
```

## Setup

Copy or symlink into `~/.config/tmux` and make scripts executable:

```bash
cp -r dotfiles-global/.config/tmux ~/.config/tmux
chmod +x ~/.config/tmux/scripts/*.sh
```

Reload a running server with `Prefix + r` (`Ctrl+b` then `r`).

## Core Options

- **Prefix:** `Ctrl+b` (default).
- **Terminal:** `default-terminal "tmux-256color"`, `allow-passthrough all`, `extended-keys on` (`csi-u`), `focus-events on`, and `terminal-features` (`RGB`, `usstyle`, `extkeys`, `clipboard`) for `xterm-kitty`, `xterm-ghostty`, `foot*`, `alacritty*`, and `xterm-256color`.
- **Behavior:** `escape-time 10`, `mode-keys vi`, `mouse on`, `set-clipboard on`, `history-limit 50000`, `display-time 2000`, `renumber-windows on`, `detach-on-destroy off`, `base-index 1`, `pane-base-index 1`.
- **Windows:** `set-titles on` (`#S:#I:#W - #T`), `visual-activity off`, `visual-bell off`, `bell-action none`, `monitor-activity on`, `allow-rename off`, `aggressive-resize on`.

## Keybindings

`Prefix` is `Ctrl+b`.

### Windows & Sessions

| Key                       | Action                                     |
| :------------------------ | :----------------------------------------- |
| `Prefix, c`               | New window in current pane directory       |
| `Prefix, C`               | New session                                |
| `Prefix, Tab`             | Switch to last window                      |
| `Alt + Shift + H` / `L`   | Previous / next window (no prefix)         |
| `Prefix, <` / `>`         | Move active window left / right (repeatable)|
| `Prefix, X`               | Confirm and kill current session           |
| `Prefix, r`               | Reload `~/.config/tmux/tmux.conf`          |

Default session/window keys remain unchanged (`Prefix, s` sessions, `Prefix, w` windows, `Prefix, (` / `)` prev/next session, `Prefix, z` zoom pane).

### Splits & Panes

Default `%` and `"` split keys are unbound.

| Key                         | Action                                                |
| :-------------------------- | :---------------------------------------------------- |
| `Prefix, \|`                | Split horizontally (left/right) in current directory  |
| `Prefix, -`                 | Split vertically (top/bottom) in current directory    |
| `Prefix, D`                 | Open 28% bottom split and keep focus on the top pane  |
| `Ctrl+w` then `h/j/k/l`     | Move across panes (`winnav` table in shells; forwarded to `vim`/`nvim`/`fzf`) |
| `Ctrl+w` then `w`           | Cycle to next pane                                    |
| `Ctrl+w` then `Ctrl+w`      | Send literal `Ctrl+w` to the shell                    |
| `Ctrl+w` then `Esc` / `q`   | Exit `winnav` table                                   |
| `Prefix, h/j/k/l`           | Select pane Left / Down / Up / Right                  |
| `Prefix, H/J/K/L`           | Resize pane by 5 cells (repeatable)                   |

### Copy Mode (`vi`)

| Key         | Mode           | Action                                   |
| :---------- | :------------- | :--------------------------------------- |
| `Prefix, v` | Prefix         | Enter copy mode                          |
| `v`         | `copy-mode-vi` | Start character selection                |
| `y`         | `copy-mode-vi` | Copy selection to clipboard and exit     |
| `u` / `d`   | `copy-mode-vi` | Scroll half-page up / down               |

Built-in vi keys (`V`, `Ctrl+v`, `h/j/k/l`, `w/b/e`, `g/G`, `Esc`) remain unchanged.

### Popup (`fzf`)

The popup sets `TMUX_POPUP=1` and uses rounded borders.

| Key         | Script                   | Behavior                                                               |
| :---------- | :----------------------- | :--------------------------------------------------------------------- |
| `Prefix, f` | `scripts/sessionizer.sh` | Pick a project directory (depth 1–2 via `fd`/`find`) and open it in a new tab after the current window. Override search paths with colon-separated `TMUX_SESSIONIZER_PATHS`, or run `sessionizer.sh <pane_id> <dir>` directly. |

## Status Bar & Styling

- **Position & bar:** `status-position top`, `status-style "bg=default,fg=#cdd6f4"`, `status-interval 5`.
- **Left:** `▍ <MODE> #S │ ` — active mode (`NORMAL` sapphire `#74c7ec`, `PREFIX` yellow `#f9e2af`, `VISUAL` mauve `#cba6f7`, `NAV` teal `#94e2d5`) and session `#S` (lavender `#b4befe`) grouped together, separated from tabs by `│` (`#585b70`).
- **Tabs:** clear `#I:#W` tabs separated by 2 spaces; active tab highlights index (`#74c7ec`) and bold white name (`#cdd6f4`, `[Z]` in `#cba6f7` when zoomed); inactive tabs use `#a6adc8` names with `#6c7086` indices, red `!` (`#f38ba8`), and yellow `*` (`#f9e2af`).
- **Right:** optional `SYNC`, pane ratio `n/m` when split, current directory basename (`#94e2d5`), optional SSH host `#h` (`#fab387`), white weekday/date (`#cdd6f4` `%A %d/%m/%Y`), bold white time (`#cdd6f4` `%H:%M`), and mode-colored right edge accent `▐`.
- **Borders:** single pane borders (`#6c7086` inactive, `#89b4fa` active) and rounded popup borders (`#89b4fa`), synced with Neovim `WinSeparator` and `FloatBorder`.
