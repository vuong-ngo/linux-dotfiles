# 📂 Ranger Configuration (Zero-Plugin Native Vim & Transparent Graphite)

Minimal, **zero-plugin** `ranger` configuration keeping **100% core native keybindings** (zero custom `map` remaps). Features 100% transparent terminal background (`colorschemes/graphite.py`) synced with `vim-stack` (`.vimrc`), `tmux.conf`, and `visidata`, minimal delta `rc.conf`, and clean `rifle.conf` (`$EDITOR` for text/code, `xdg-open` by default for everything else).

---

## 🛠️ Setup

Symlink into `~/.config/ranger`:

```bash
ln -sfnT ~/dotfiles/dotfiles-global/.config/ranger ~/.config/ranger
```

### Optional: Auto-`cd` into Last Visited Directory on Exit (Pure Zsh, No Plugins)

Add this function to `~/.zshrc` if you want quitting `r` to keep your shell in the visited directory:

```zsh
r() {
    local tmp="$(mktemp -t ranger-cd.XXXXXX)"
    ranger --choosedir="$tmp" "$@"
    if [[ -f "$tmp" ]]; then
        local dir="$(cat "$tmp")"
        rm -f "$tmp"
        [[ -d "$dir" && "$dir" != "$PWD" ]] && cd "$dir"
    fi
}
```

### Optional: Inline Kitty Image Previews

Disabled by default so `ranger` never fails on machines without `python-pillow`:

```bash
sudo pacman -S python-pillow
```

Then press `zi` inside `ranger` to toggle inline image previews (or set `preview_images true` in `rc.conf`).

---

## 📌 Mounted Drives & Pinned Projects (Native Core — No Sidebar Plugin Needed)

Ranger's 3-column Miller layout (`parent | current | preview`) has no persistent Nautilus-style sidebar without plugins, so the raw native workflow uses **built-in mount jumps + instant bookmark popups**:

### 1. Built-in Mounted Drives Jumps

| Key                       | Destination                 | Notes                                                                       |
| :------------------------ | :-------------------------- | :-------------------------------------------------------------------------- |
| `gi`                      | `/run/media/$USER`          | Lists all auto-mounted drives (Arch/udisks2) with live preview on the right |
| `gm`                      | `/media`                    | Standard media mounts                                                       |
| `gM`                      | `/mnt`                      | Manual mount points                                                         |
| `gh` / `gp` / `ge` / `g/` | `~` / `/tmp` / `/etc` / `/` | Core system jumps                                                           |

### 2. Native Pinned Projects & Drives (Bookmarks)

| Key            | Action                                         | Notes                                                               |
| :------------- | :--------------------------------------------- | :------------------------------------------------------------------ |
| `m<key>`       | Pin current directory to `<key>`               | e.g. `mp` (projects), `md` (dotfiles), `m1` (data drive)            |
| `'` or `` ` `` | Open pinned list popup & press `<key>` to jump | Instant overlay of all pinned projects/drives (zero screen clutter) |
| `''`           | Toggle back to previous directory              | Like `cd -`                                                         |
| `um<key>`      | Unpin bookmark `<key>`                         | Stored as plain text in `~/.local/share/ranger/bookmarks`           |

---

## ⌨️ Core Native Keybindings Reference

### Navigation & Scrolling

| Key                   | Action                                           |
| :-------------------- | :----------------------------------------------- |
| `h` / `j` / `k` / `l` | Parent Dir / Down / Up / Open Dir or File        |
| `gg` / `G`            | Jump to First / Last Entry                       |
| `Ctrl+D` / `Ctrl+U`   | Scroll Half-Page Down / Up (`J` / `K` also work) |
| `Ctrl+F` / `Ctrl+B`   | Scroll Full-Page Down / Up                       |
| `H` / `L`             | Back / Forward in Directory History              |
| `]` / `[`             | Next / Previous Sibling Directory                |

### File Operations

| Key                        | Action                                                                       |
| :------------------------- | :--------------------------------------------------------------------------- |
| `E`                        | Edit File in `$EDITOR` (`nvim`/`vim`)                                        |
| `r`                        | Open With… (e.g., `r` → type `vd` to open in VisiData)                       |
| `:mkdir <name>` / `F7`     | Create Directory                                                             |
| `:touch <name>` / `Insert` | Create Empty File                                                            |
| `cw` / `a` / `A` / `I`     | Rename (Fresh / Append / End / Start)                                        |
| `Space` / `v` / `V`        | Mark File / Invert All / Visual Select (`uv` clears)                         |
| `yy` / `dd` / `pp`         | Copy / Cut / Paste (`ud` / `uy` cancels)                                     |
| `dD`                       | Permanent Delete (with `confirm_on_delete always`)                           |
| `yp` / `yd` / `yn`         | Copy Full Path / Dir / Filename to OS Clipboard (`wl-copy`/`xclip`/`pbcopy`) |

### Search, Filter, Tabs & Toggles

| Key                       | Action                                                   |
| :------------------------ | :------------------------------------------------------- |
| `/` → `n` / `N`           | Search Filename Forward / Next / Prev                    |
| `f`                       | Instant Find & Jump                                      |
| `zf`                      | Filter Current Directory by Regex (empty `zf` clears)    |
| `zh` / `Ctrl+H`           | Toggle Hidden Files (Dotfiles)                           |
| `zi`                      | Toggle Image Preview (Kitty protocol)                    |
| `gn` / `gc` / `gt` / `gT` | New Tab / Close Tab / Next / Prev Tab (`Alt+1..9` jumps) |
| `S`                       | Spawn Subshell in Current Directory                      |
| `q` / `Q`                 | Quit Current Tab / Quit All                              |
