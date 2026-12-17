# Tmux Configuration

Tmux configuration (`~/.config/tmux`) using built-in Tmux options, `fzf` popup scripts, and a minimal Catppuccin Mocha truecolor UI with a terminal-matched status bar and ASCII separators (zero tmux plugins).

## Files

```text
~/.config/tmux/
├── tmux.conf
├── scripts/
│   ├── sessionizer.sh   # fzf project directory picker (Prefix + f)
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
- **Behavior:** `escape-time 0`, `mode-keys vi`, `mouse on`, `set-clipboard on`, `history-limit 50000`, `display-time 2000`, `renumber-windows on`, `detach-on-destroy off`, `base-index 1`, `pane-base-index 1`.
- **Window management:** `set-titles on` (window title `#S:#I:#W - #T`), `visual-activity off`, `visual-bell off`, `monitor-activity on`, `allow-rename off`, and `aggressive-resize on`.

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
| `Ctrl+w` then `Ctrl+w`              | Send literal `Ctrl+w` to the shell (`backward-kill-word`) and return to the root key table                                                                                                                    |
| `Ctrl+w` then `Esc` / `q`           | Leave the `winnav` key table without sending anything                                                                                                                                                         |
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
| `Prefix, f` | `scripts/sessionizer.sh` | Opens an 82% x 78% popup listing project directories (depth 1-2 via `fd`, fallback `find`) with `git status` / `ls` preview. `Enter` opens the selected directory in a new tmux window (tab) right after the current tab in the current session, named after the directory; `Ctrl-Y` inserts `cd -- <path>` into the invoking shell pane without running it (or copies the path to the tmux buffer when the pane is not a shell). Default search roots: `~/Documents/Projects`, `~/Documents/projects`, `/run/media/$USER/data/home/Documents/projects`, `~/.config` (override with colon-separated `TMUX_SESSIONIZER_PATHS`). Direct path mode: `sessionizer.sh <pane_id> <dir>` opens a new tab directly. |
| `Prefix, u` | `scripts/open-url.sh`    | Opens an 80% x 55% popup capturing the last 500 lines of the current pane (`capture-pane -p -J` to join wrapped lines), extracts `http://` and `https://` URLs, strips trailing punctuation, and opens the selected URL via `xdg-open` (or `open` on macOS).                                                                                                                                                                                                                                                   |

## Status Bar & Styling

Minimal Catppuccin Mocha UI using truecolor hex values. The status bar keeps `bg=default` so it matches the terminal background, the only special glyph is the diamond `◆`, and sections are separated with plain ASCII `|`. Palette values live in `@cat_*` tmux user options:

- **Status bar:** `status-style "bg=default,fg=#cdd6f4"`, `status-position bottom`, `status-interval 5`, `status-justify left`.
- **Left status:** diamond `◆`, state label, `|`, and session name (`#S`):
  - `NORMAL` — blue (`#89b4fa`)
  - `PREFIX` (`Ctrl+b`) — yellow (`#f9e2af`)
  - `VISUAL` (`pane_in_mode` / copy mode) — mauve (`#cba6f7`)
  - `NAV` (`winnav`) — teal (`#94e2d5`)
- **Window tabs:** `#I:#W` separated by `|`; active window is bold blue on the default background, inactive windows are muted, `[Z]` marks a zoomed window, `!` marks a bell, and `*` marks activity. Windows opened from Project Finder are named after the selected directory and keep that name (`automatic-rename off`).
- **Right status:** optional `SYNC`, pane count `n/m` when split, current directory basename, optional SSH host `#h`, date, and bold blue time, all separated by `|`.
- **Borders & overlays:** single pane borders in `#45475a` with bold blue active border `#89b4fa`; single blue popup border with `#1e1e2e` background; copy mode visual selection uses dark text on blue (`#89b4fa`), marked text dark on green (`#a6e3a1`), search matches yellow on surface (`#313244`), current match dark on yellow (`#f9e2af`), and the copy position/mode accent is mauve (`#cba6f7`); messages green (`#a6e3a1`) and command prompt blue (`#89b4fa`); pane-number overlay and clock use blue/surface1.
- **Requirements:** truecolor terminal (`RGB` terminal features are enabled for kitty, ghostty, foot, and xterm-256color). No Nerd Font is required; the only non-ASCII status glyph is `◆`.
