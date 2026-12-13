# 📊 VisiData Configuration (Portable, Zero-Plugin, Vim + Native Workflow)

Single-file, **zero-plugin** VisiData (`vd`) configuration built to preserve **100% of VisiData's native data-analysis workflow** while adding natural Vim muscle memory, transparent Graphite styling, and effortless portability across Linux (Wayland/X11), macOS, WSL, and remote SSH servers (VisiData 2.x & 3.x).

---

## 🛠️ Setup & Portability

### Local Machine (XDG — Recommended)

VisiData natively reads `~/.config/visidata/config.py` before `~/.visidatarc`:

```bash
rm -f ~/.visidatarc
ln -sfnT ~/dotfiles/dotfiles-global/.config/visidata ~/.config/visidata
```

### Carry to Any Remote Server / SSH Box (Single File)

Zero external libraries or plugins needed — copy the single file to either `~/.config/visidata/config.py` (VisiData 3.x) or `~/.visidatarc` (VisiData 2.x/3.x):

```bash
scp ~/dotfiles/dotfiles-global/.config/visidata/config.py user@server:~/.visidatarc
```

---

## ⌨️ Complete Workflow Reference

### 1. Vim Navigation & Viewport

| Key                   | Action                                     | Notes                            |
| :-------------------- | :----------------------------------------- | :------------------------------- |
| `h` / `j` / `k` / `l` | Move Left / Down / Up / Right              | Native                           |
| `gg` / `G`            | Jump to First / Last Row                   | `gk` / `gj` also work            |
| `0` / `$`             | Jump to First / Last Column                | `gh` / `gl` also work            |
| `Ctrl+D` / `Ctrl+U`   | Scroll Half-Page Down / Up                 | Built-in 3.x + 2.x fallback      |
| `Ctrl+F` / `Ctrl+B`   | Scroll Full-Page Down / Up                 | Native                           |
| `Ctrl+E` / `Ctrl+Y`   | Scroll Viewport Down / Up 1 Row            | Keeps cursor row in place        |
| `zt` / `zz` / `zb`    | Scroll Cursor Row to Top / Middle / Bottom | `zz` native; `zt`/`zb` Vim-exact |
| `H` / `J` / `K` / `L` | Slide Column / Row Position                | Native                           |

### 2. Editing, Selection & Clipboard

| Key               | Action                                     | Notes                                                     |
| :---------------- | :----------------------------------------- | :-------------------------------------------------------- |
| `i` / `e`         | Edit Current Cell                          | `Enter` confirm, `Ctrl+C` cancel                          |
| `u` / `Ctrl+R`    | Undo / Redo Last Action                    | `options.undo = True`                                     |
| `d` / `gd`        | Delete Row / Selected Rows                 | Native                                                    |
| `y` / `gy` / `zy` | Internal Yank Row / Selected / Cell        | Native                                                    |
| `p` / `P`         | Paste After / Before Cursor Row            | Native                                                    |
| `Y` / `gY` / `zY` | Copy Row / Selected / Cell to OS Clipboard | Auto-detects `wl-copy`/`xclip`/`xsel`/`pbcopy`/`clip.exe` |
| `s` / `t` / `U`   | Select / Toggle / Unselect Row             | `gs` / `gt` / `gu` for all rows                           |

### 3. Native VisiData Data-Analysis Power (100% Preserved)

| Key                          | Action                                    | Description                                     |
| :--------------------------- | :---------------------------------------- | :---------------------------------------------- |
| `[` / `]`                    | Sort Ascending / Descending               | `g[` / `g]` sorts by pinned key columns         |
| `/` / `?` / `n` / `N`        | Search Column (Regex, Case-Insensitive)   | `g/` / `g?` searches across all columns         |
| `\|` / `\`                   | Select / Unselect Rows by Regex           | Follow with `"` to open filtered subset sheet   |
| `"`                          | Duplicate Sheet (Selected Rows Only)      | Non-destructive filtering                       |
| `F` (`Shift+F`)              | Frequency Table (Group By + Histogram)    | Press `Enter` on a group to drill down          |
| `I` (`Shift+I`)              | Describe Sheet                            | Summary stats (nulls, min, max, mean, median)   |
| `+`                          | Add Column Aggregator                     | `sum`, `avg`, `min`, `max`, `count`, `distinct` |
| `!`                          | Toggle Pinned Key Column                  | Pins column left; used for `F`, `g[`, joins     |
| `_` / `-`                    | Auto-Fit Width / Hide Column              | `g_` fits all columns; `C` manages all columns  |
| `~` / `#` / `%` / `@` / `z$` | Set Column Type                           | str / int / float / date / currency             |
| `^` / `=`                    | Rename Column / Add Computed Column       | Python expression using column names            |
| `(` / `)` / `Enter`          | Expand / Collapse / Dive Nested JSON      | Navigate nested dicts & arrays effortlessly     |
| `C` / `S` / `Ctrl+^`         | Columns Sheet / Sheets Stack / Prev Sheet | Fast multi-sheet workflow                       |
| `Space`                      | Command Palette (`exec-longname`)         | Matches `<Space>` leader key                    |
| `Ctrl+S` / `q` / `gq`        | Save Sheet / Quit Sheet / Quit All        | `Ctrl+H` menu, `b` sidebar                      |

### 4. Relocated VisiData Defaults (Nothing Lost)

| Original Key | New Key                     | Command                               |
| :----------- | :-------------------------- | :------------------------------------ |
| `$`          | `z$`                        | `type-currency`                       |
| `i`          | `Space` → `addcol-incr`     | `addcol-incr` (`zi` / `gi` preserved) |
| `u`          | `U` (`Shift+U`)             | `unselect-row`                        |
| `Ctrl+D`     | `gCtrl+D`                   | `save-cmdlog`                         |
| `Ctrl+E`     | `gCtrl+E` / `zCtrl+E`       | `errors-all` / `error-cell`           |
| `Ctrl+R`     | `R` (`Shift+R`) / `gCtrl+R` | `reload-sheet`                        |
| `zt`         | `gzt`                       | `stoggle-before`                      |
