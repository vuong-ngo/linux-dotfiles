# Tmux Configuration

Configuration files for Tmux (`~/.config/tmux`), using zero Tmux plugins (no TPM) and Catppuccin Mocha transparent styling (`bg=default`).

## Files

```text
~/.config/tmux/
├── tmux.conf
├── scripts/
│   ├── sessionizer.sh   # fzf session/project switcher (Prefix + f)
│   └── open-url.sh      # fzf URL extractor/opener from pane history (Prefix + u)
└── README.md
```

## Setup

Copy or symlink into `~/.config/tmux` and ensure scripts are executable:

```bash
cp -r dotfiles-global/.config/tmux ~/.config/tmux
chmod +x ~/.config/tmux/scripts/*.sh
```

Reload an existing Tmux server with `Prefix + r` (`Ctrl+b` then `r`).

## Prefix & Core Options

- **Prefix:** `Ctrl+b` (Tmux default, not remapped).
- **Terminal capabilities:** `default-terminal "tmux-256color"`, `allow-passthrough all`, `extended-keys on` (`csi-u`), `focus-events on`, and `terminal-features` (`RGB`, `usstyle`, `extkeys`) for `xterm-kitty`, `xterm-ghostty`, `foot*`, and `xterm-256color`.
- **Behavior:** `escape-time 0`, `mode-keys vi`, `mouse on`, `set-clipboard on`, `history-limit 10000`, `display-time 2000`, `renumber-windows on`, `detach-on-destroy off`, `base-index 1`, `pane-base-index 1`.

## Keybindings

`Prefix` refers to `Ctrl+b`.

### Windows & Sessions

| Key                       | Binding                                | Behavior                                        |
| :------------------------ | :------------------------------------- | :---------------------------------------------- |
| `Prefix, c`               | `new-window -c "#{pane_current_path}"` | Open a new window in the current pane directory |
| `Prefix, C`               | `new-session`                          | Create a new session                            |
| `Prefix, Tab`             | `last-window`                          | Switch to the previously active window          |
| `Alt + Shift + H`         | `previous-window`                      | Switch to previous window (no prefix)           |
| `Alt + Shift + L`         | `next-window`                          | Switch to next window (no prefix)               |
| `Prefix, <` / `Prefix, >` | `swap-window -d -t -1` / `+1`          | Move active window left / right (repeatable)    |
| `Prefix, X`               | `confirm-before ... kill-session`      | Confirm and kill the current session            |
| `Prefix, r`               | `source-file ~/.config/tmux/tmux.conf` | Reload config and display confirmation message  |

Built-in Tmux session/window commands remain default (`Prefix, s` session tree, `Prefix, w` window tree, `Prefix, (` / `)` previous/next session, `Prefix, z` toggle pane zoom).

### Splits & Layout

Default `%` and `"` split bindings are unbound.

| Key          | Binding                                          | Behavior                                                  |
| :----------- | :----------------------------------------------- | :-------------------------------------------------------- |
| `Prefix, \|` | `split-window -h -c "#{pane_current_path}"`      | Split pane horizontally (left/right) in current directory |
| `Prefix, -`  | `split-window -v -c "#{pane_current_path}"`      | Split pane vertically (top/bottom) in current directory   |
| `Prefix, D`  | `split-window -v -l 28% -c ... ; select-pane -U` | Create a 28% bottom split and keep focus on the top pane  |

### Pane Navigation & Resizing

| Key                                 | Behavior                                                                                                                                                                                                      |
| :---------------------------------- | :------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------ |
| `Ctrl+w` then `h` / `j` / `k` / `l` | Navigate panes via `winnav` table in shell panes; when running `vim`, `nvim`, `view`, or `fzf`, `Ctrl+w` is forwarded directly to the application (paired with Neovim `lua/config/tmux.lua` and Vim `.vimrc`) |
| `Ctrl+w` then `w`                   | Cycle to the next pane in shell panes                                                                                                                                                                         |
| `Ctrl+w` then `Ctrl+w`              | Send literal `Ctrl+w` to the shell (`backward-kill-word`)                                                                                                                                                     |
| `Prefix, h` / `j` / `k` / `l`       | Select pane Left / Down / Up / Right                                                                                                                                                                          |
| `Prefix, H` / `J` / `K` / `L`       | Resize pane Left / Down / Up / Right by 5 cells (repeatable)                                                                                                                                                  |

### Copy Mode (`vi`)

| Key         | Mode           | Behavior                                                            |
| :---------- | :------------- | :------------------------------------------------------------------ |
| `Prefix, v` | Prefix         | Enter copy mode                                                     |
| `v`         | `copy-mode-vi` | Begin character selection                                           |
| `y`         | `copy-mode-vi` | Copy selection to clipboard (`set-clipboard on`) and exit copy mode |
| `u` / `d`   | `copy-mode-vi` | Scroll half-page up / down                                          |

Built-in `copy-mode-vi` keys (`V`, `Ctrl+v`, `h/j/k/l`, `w/b/e`, `g/G`, `Esc`) are unchanged.

### Native `fzf` Popups

Both popups set `TMUX_POPUP=1` (used by `.zshrc` to skip the `fastfetch` banner) and require `fzf`.

| Key         | Script                   | Behavior                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                       |
| :---------- | :----------------------- | :------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| `Prefix, f` | `scripts/sessionizer.sh` | Opens an 82% x 78% popup listing active Tmux sessions and project directories (depth 1-2 via `fd`, fallback `find`) with window / `git status` preview. Switches to an existing session or creates a named session in the selected directory. Default search roots: `~/Documents/Projects`, `~/Documents/projects`, `/run/media/$USER/data/home/Documents/projects`, `~/.config` (override with colon-separated `TMUX_SESSIONIZER_PATHS`). Also accepts a directory argument directly: `sessionizer.sh <dir>`. |
| `Prefix, u` | `scripts/open-url.sh`    | Opens an 80% x 55% popup capturing the last 500 lines of the current pane (`capture-pane -p -J` to join wrapped lines), extracts `http://` and `https://` URLs, strips trailing punctuation, and opens the selected URL via `xdg-open` (or `open` on macOS).                                                                                                                                                                                                                                                   |

## Status Bar & Styling

- **Position & refresh:** `status-position bottom`, `status-interval 60`, `status-justify left`, `bg=default` across the entire status bar.
- **Left (`status-left`):** Displays active state followed by session name (`#S` in `#cdd6f4`):
  - `NAV` (`#89dceb`) when `client_key_table == winnav` (`Ctrl+w`)
  - `PREFIX` (`#f9e2af`) when `client_prefix` is active (`Ctrl+b`)
  - `VISUAL` (`#cba6f7`) when `pane_in_mode` is active (copy mode)
  - `TMUX` (`#89b4fa`) in normal state
- **Window list:**
  - Active: `#I` (`#89b4fa`) + `#W` (`#cdd6f4`) with `bold,underscore`, plus `[Z]` (`#f9e2af`) when `window_zoomed_flag` is set.
  - Inactive: `#I` (`#585b70`) + `#W` (`#6c7086`), separated by 3 spaces.
- **Right (`status-right`):** `%a %d/%m/%Y` (`#6c7086`) and `%H:%M` (`#89dceb`, bold).
- **Borders & overlays:** Inactive pane border `#313244`, active pane border `#89b4fa`, popup border `#45475a` (`rounded`), popup body `bg=default fg=#cdd6f4`, copy selection `bg=#cba6f7 fg=#11111b`, messages `bg=default fg=#f9e2af`.
