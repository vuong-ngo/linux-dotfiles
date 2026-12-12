# Ranger Configuration (Zero-Plugin Native Vim & Transparent Graphite)

Minimal, **zero-plugin** `ranger` configuration keeping **100% core native keybindings** (zero custom `map` remaps, zero custom scripts). Features 100% transparent terminal background (`colorschemes/graphite.py`) synced with `vim-stack` (`.vimrc` / Neovim) and `tmux.conf`, minimal delta `rc.conf`, and clean `rifle.conf`.

---

## Directory Structure

```text
~/.config/ranger/
├── rc.conf                   # Minimal settings over stock defaults (zero custom key remaps)
├── rifle.conf                # File opener ($EDITOR for text/code, xdg-open for desktop media)
├── colorschemes/
│   └── graphite.py           # 100% transparent Graphite theme synced with Tmux & Neovim
└── README.md                 # Documentation and keybindings reference
```

---

## Setup & Dependencies

### 1. Symlink or Copy Config

```bash
ln -sfnT ~/dotfiles/dotfiles-global/.config/ranger ~/.config/ranger
```

### 2. Recommended Dependencies (Arch Linux)

```bash
sudo pacman -S --needed ranger file tar libarchive zip unzip 7zip zstd xz gzip bzip2 python-pillow wl-clipboard
```

| Category          | Packages (Arch Linux)                                                                 | Role                                                      |
| :---------------- | :------------------------------------------------------------------------------------ | :-------------------------------------------------------- |
| **Core**          | `ranger`, `file`                                                                      | File manager and MIME type detection                      |
| **Archives**      | `tar`, `libarchive` (`bsdtar`), `zip`, `unzip`, `7zip`, `zstd`, `xz`, `gzip`, `bzip2` | Manual archiving & extraction via Ranger's `!` (`:shell`) |
| **Clipboard**     | `wl-clipboard` (Wayland) / `xclip` (X11)                                              | System clipboard copy (`yp`, `yd`, `yn`)                  |
| **Image Preview** | `python-pillow`                                                                       | Inline Kitty image previews (toggle with `zi`)            |

### Optional: Auto-`cd` into Last Visited Directory on Exit (Pure Zsh)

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

---

## Manual Archiving & Extraction (`!` / `:shell`)

Mark files with `Space` (or `V` for visual selection), press **`!`** (opens `:shell `), and use Ranger's built-in macros (**`%s`** = all marked items, **`%f`** = item under cursor):

### Compress

| Format         | Command after pressing `!`           | Notes                               |
| :------------- | :----------------------------------- | :---------------------------------- |
| **`.zip`**     | `zip -r archive.zip %s`              | Universal format                    |
| **`.tar.gz`**  | `tar -czvf archive.tar.gz %s`        | Standard Linux tarball              |
| **`.tar.zst`** | `tar --zstd -cvf archive.tar.zst %s` | Fastest compression & decompression |
| **`.tar.xz`**  | `tar -cJvf archive.tar.xz %s`        | Highest compression ratio           |
| **`.tar.bz2`** | `tar -cjvf archive.tar.bz2 %s`       | Classic bzip2 tarball               |
| **`.7z`**      | `7z a archive.7z %s`                 | High-ratio 7-Zip archive            |

### Extract

| Format          | Command after pressing `!` | Notes                                                |
| :-------------- | :------------------------- | :--------------------------------------------------- |
| **`.tar.*`**    | `tar -xvf %f`              | GNU `tar` auto-detects `.gz`, `.zst`, `.xz`, `.bz2`  |
| **`.zip`**      | `unzip %f`                 | Or `unzip %f -d folder/` to extract into a subfolder |
| **`.7z`**       | `7z x %f`                  | Extracts preserving paths                            |
| **Any archive** | `bsdtar -xvf %f`           | Handles `.zip`, `.tar.*`, `.7z`, `.iso`, etc.        |

---

## Mounted Drives & Pinned Projects (Native Core)

Ranger's 3-column Miller layout (`parent | current | preview`) uses built-in mount jumps and instant bookmark overlays:

### 1. Built-in Mounted Drives Jumps

| Key                       | Destination                 | Notes                                                          |
| :------------------------ | :-------------------------- | :------------------------------------------------------------- |
| `gi`                      | `/run/media/$USER`          | Lists all auto-mounted drives (Arch/udisks2) with live preview |
| `gm`                      | `/media`                    | Standard media mounts                                          |
| `gM`                      | `/mnt`                      | Manual mount points                                            |
| `gh` / `gp` / `ge` / `g/` | `~` / `/tmp` / `/etc` / `/` | Core system jumps                                              |

### 2. Native Pinned Projects & Drives (Bookmarks)

| Key            | Action                                         | Notes                                                     |
| :------------- | :--------------------------------------------- | :-------------------------------------------------------- |
| `m<key>`       | Pin current directory to `<key>`               | e.g. `mp` (projects), `md` (dotfiles), `m1` (data drive)  |
| `'` or `` ` `` | Open pinned list popup & press `<key>` to jump | Instant overlay of all pinned projects/drives             |
| `''`           | Toggle back to previous directory              | Like `cd -`                                               |
| `um<key>`      | Unpin bookmark `<key>`                         | Stored as plain text in `~/.local/share/ranger/bookmarks` |

---

## Core Native Keybindings Reference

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

| Key                        | Action                                                           |
| :------------------------- | :--------------------------------------------------------------- |
| `E`                        | Edit File in `$EDITOR` (`nvim`/`vim`)                            |
| `r`                        | Open With... (e.g., `r` → type `vd` to open in VisiData)         |
| `:mkdir <name>` / `F7`     | Create Directory                                                 |
| `:touch <name>` / `Insert` | Create Empty File                                                |
| `cw` / `a` / `A` / `I`     | Rename (Fresh / Append / End / Start)                            |
| `Space` / `v` / `V`        | Mark File / Invert All / Visual Select (`uv` clears)             |
| `yy` / `dd` / `pp`         | Copy / Cut / Paste (`ud` / `uy` cancels)                         |
| `dD`                       | Permanent Delete (with `confirm_on_delete always`)               |
| `yp` / `yd` / `yn`         | Copy Full Path / Dir / Filename to OS Clipboard                  |
| `!`                        | Run shell command with `%s` (marked files) / `%f` (current file) |

### Search, Filter, Tabs & Toggles

| Key                       | Action                                                   |
| :------------------------ | :------------------------------------------------------- |
| `/` → `n` / `N`           | Search Filename Forward / Next / Prev                    |
| `f`                       | Instant Find & Jump                                      |
| `zf`                      | Filter Current Directory by Regex (empty `zf` clears)    |
| `zh` / `Ctrl+H`           | Toggle Hidden Files (Dotfiles)                           |
| `zi`                      | Toggle Image Preview (Kitty protocol)                    |
| `w`                       | View Background Task Queue                               |
| `gn` / `gc` / `gt` / `gT` | New Tab / Close Tab / Next / Prev Tab (`Alt+1..9` jumps) |
| `S`                       | Spawn Subshell in Current Directory                      |
| `q` / `Q`                 | Quit Current Tab / Quit All                              |
