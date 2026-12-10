# ==============================================================================
# VisiData Configuration — Portable, Zero-Plugin, Vim Keybinds & Transparent UI
# Drop anywhere: ~/.config/visidata/config.py (XDG) or ~/.visidatarc (legacy)
# Works across VisiData 2.x & 3.x, Linux (Wayland/X11), macOS, WSL & SSH.
# ==============================================================================

import os
import shutil
from visidata import BaseSheet, TableSheet, options, vd


def _opt(name, value):
    """Set option only if supported by the current VisiData version (zero warnings)."""
    if name in getattr(options, '_opts', {}):
        setattr(options, name, value)


def _bind(cls, key, longname):
    """Bind keystroke silently across VisiData 2.x and 3.x."""
    try:
        vd.bindkey(key, longname, cls)
    except TypeError:
        cls.bindkey(key, longname)


# ------------------------------------------------------------------------------
# 1. CORE BEHAVIOR & PORTABLE SYSTEM CLIPBOARD
# ------------------------------------------------------------------------------
_opt('undo', True)              # Enable undo/redo history (u / Ctrl+R)
_opt('regex_flags', 'I')        # Case-insensitive search by default (Vim ignorecase)
_opt('disp_menu', False)        # Hide top menu bar (open anytime via Ctrl+H or Space)
_opt('disp_sidebar', False)     # Clean raw viewport (toggle anytime via b)

# Auto-detect OS clipboard for Y (row), zY (cell), gY (selected rows)
if os.environ.get('WAYLAND_DISPLAY') and shutil.which('wl-copy'):
    _opt('clipboard_copy_cmd', 'wl-copy')
    if shutil.which('wl-paste'):
        _opt('clipboard_paste_cmd', 'wl-paste --no-newline')
elif os.environ.get('DISPLAY') and shutil.which('xclip'):
    _opt('clipboard_copy_cmd', 'xclip -selection clipboard -in')
    _opt('clipboard_paste_cmd', 'xclip -selection clipboard -out')
elif os.environ.get('DISPLAY') and shutil.which('xsel'):
    _opt('clipboard_copy_cmd', 'xsel --clipboard --input')
    _opt('clipboard_paste_cmd', 'xsel --clipboard --output')
elif shutil.which('pbcopy'):
    _opt('clipboard_copy_cmd', 'pbcopy')
    _opt('clipboard_paste_cmd', 'pbpaste')
elif shutil.which('clip.exe'):
    _opt('clipboard_copy_cmd', 'clip.exe')

# ------------------------------------------------------------------------------
# 2. TRANSPARENT BACKGROUND & GRAPHITE / CATPPUCCIN MOCHA PALETTE
#    Synced with vim-stack (.vimrc) & tmux.conf; includes 8-color SSH fallbacks
# ------------------------------------------------------------------------------
# Empty color_default inherits terminal background & opacity (100% transparent)
_opt('color_default', '')
_opt('color_default_hdr', 'bold 254 white')         # Graphite white headers
_opt('color_bottom_hdr', 'underline 243 white')     # Bottom header separator
_opt('color_current_hdr', 'bold 255 white on 238')  # Active column header
_opt('color_current_row', 'on 235')                 # Soft gray veil (.vimrc CursorLine)
_opt('color_current_col', 'bold')                   # Bold active column (transparent bg)
_opt('color_current_cell', 'bold 255 white on 238') # Focused cell highlight
_opt('color_column_sep', '238 white')               # Subtle vertical separators
_opt('color_key_col', '117 cyan')                   # Sky cyan pinned key columns (!)
_opt('color_hidden_col', '243 white')               # Muted hidden columns
_opt('color_readonly', '243 white')                 # Muted read-only cols (no harsh red)
_opt('color_selected_row', '223 yellow')            # Soft yellow selected rows
_opt('color_aggregator', 'bold 117 cyan on 235')    # Aggregator summary row
_opt('color_highlight_search', '223 yellow on 238') # Search match highlight
_opt('color_edit_cell', 'bold 255 white on 238')    # Inline cell editor
_opt('color_edit_unfocused', '243 white on 235')    # Unfocused editor input

# Status bars (100% transparent background)
_opt('color_status', 'bold 254 white')
_opt('color_top_status', '243 white')
_opt('color_active_status', 'bold 255 white')
_opt('color_inactive_status', '243 white')
_opt('color_highlight_status', 'bold 150 green')
_opt('color_longname_status', '243 white')
_opt('color_status_replay', '183 magenta')

# Menu, command palette & sidebar (graphite wash when manually opened)
_opt('color_menu', '253 white on 235')
_opt('color_menu_active', 'bold 255 white on 238')
_opt('color_menu_spec', '150 green on 235')
_opt('color_menu_help', 'italic 243 white on 235')
_opt('color_cmdpalette', '253 white on 235')
_opt('color_sidebar', '253 white on 235')
_opt('color_sidebar_title', 'bold 117 cyan on 235')
_opt('color_heading', 'bold 255 white on 238')
_opt('color_guide_unwritten', '243 white')

# Semantic accents (transparent background)
_opt('color_note_row', '150 green')                 # Green notes
_opt('color_note_pending', '183 magenta')           # Mauve pending changes
_opt('color_note_type', '243 white')                # Muted type tags (#, %, $, @)
_opt('color_working', '150 green')                  # Progress indicator
_opt('color_warning', 'bold 214 yellow')            # Amber warning
_opt('color_error', 'bold 203 red')                 # Rose error

# ------------------------------------------------------------------------------
# 3. VIM KEYBINDINGS (ZERO PLUGINS — PRESERVES ALL CORE VISIDATA WORKFLOWS)
#    Native VisiData preserved untouched:
#      Move/Slide : h/j/k/l, H/J/K/L, Ctrl+F/B, zz, gh/gj/gk/gl
#      Analyze    : [/] sort, |/\ filter, " dup-selected, F freq, I describe,
#                   + aggregate, ! key-col, _/- width/hide, ^ rename, = expr,
#                   (/) expand/collapse JSON, Enter dive, C cols, S sheets
#      Edit/Clip  : e edit, d/gd del, y/gy/zy yank, p/P paste, Y/zY/gY sysclip
#      General    : / ? n N search, Space commands, Ctrl+^ prev sheet, q/gq quit
# ------------------------------------------------------------------------------

# --- Vertical & Horizontal Jumps (gg / G / 0 / $) ---
_bind(TableSheet, 'gg', 'go-top')               # First row (built-in 3.x, ensured on 2.x)
_bind(TableSheet, 'Shift+G', 'go-bottom')       # Last row (built-in 3.x, ensured on 2.x)
_bind(TableSheet, '0', 'go-leftmost')           # First column (gh still works)
_bind(TableSheet, 'z$', 'type-currency')        # Relocate currency type from $
_bind(TableSheet, '$', 'go-rightmost')          # Last column (gl still works)

# --- Half-Page Scrolling (Ctrl+D / Ctrl+U) ---
_bind(BaseSheet, 'gCtrl+D', 'save-cmdlog')      # Relocate save-cmdlog from Ctrl+D
if not vd.commands._get('go-pagedown-half', TableSheet):
    TableSheet.addCommand(
        '',
        'go-pagedown-half',
        'n = max(1, nScreenRows // 2); cursorDown(n); sheet.topRowIndex += n',
        'scroll half page down',
    )
if not vd.commands._get('go-pageup-half', TableSheet):
    TableSheet.addCommand(
        '',
        'go-pageup-half',
        'n = -max(1, nScreenRows // 2); cursorDown(n); sheet.topRowIndex += n',
        'scroll half page up',
    )
_bind(TableSheet, 'Ctrl+D', 'go-pagedown-half')
_bind(TableSheet, 'Ctrl+U', 'go-pageup-half')

# --- Viewport Scrolling (Ctrl+E / Ctrl+Y / zt / zb; zz is native) ---
# Note: gCtrl+E (errors-all) & zCtrl+E (error-cell) remain untouched
TableSheet.addCommand(
    '',
    'vim-scroll-line-down',
    'sheet.topRowIndex = min(max(0, sheet.nRows - 1), sheet.topRowIndex + 1); '
    'sheet.cursorRowIndex = max(sheet.cursorRowIndex, sheet.topRowIndex)',
    'scroll viewport down one line (Vim Ctrl+E)',
)
TableSheet.addCommand(
    '',
    'vim-scroll-line-up',
    'sheet.topRowIndex = max(0, sheet.topRowIndex - 1); '
    'sheet.cursorRowIndex = min(sheet.cursorRowIndex, sheet.bottomRowIndex)',
    'scroll viewport up one line (Vim Ctrl+Y)',
)
_bind(TableSheet, 'Ctrl+E', 'vim-scroll-line-down')
_bind(TableSheet, 'Ctrl+Y', 'vim-scroll-line-up')

TableSheet.addCommand(
    '',
    'vim-scroll-top',
    'sheet.topRowIndex = cursorRowIndex',
    'scroll current row to top of screen (Vim zt)',
)
TableSheet.addCommand(
    '',
    'vim-scroll-bottom',
    'sheet.bottomRowIndex = cursorRowIndex',
    'scroll current row to bottom of screen (Vim zb)',
)
_bind(TableSheet, 'gzt', 'stoggle-before')      # Relocate stoggle-before from zt
_bind(TableSheet, 'zt', 'vim-scroll-top')
_bind(TableSheet, 'zb', 'vim-scroll-bottom')

# --- Editing (i or e to edit cell) ---
# Note: zi (addcol-incr-step) & gi (setcol-incr) stay native; addcol-incr via Space
_bind(TableSheet, 'i', 'edit-cell')

# --- Undo / Redo (u / Ctrl+R) ---
_bind(TableSheet, 'Shift+U', 'unselect-row')    # Relocate unselect-row from u (gu still works)
_bind(BaseSheet, 'u', 'undo-last')
_bind(TableSheet, 'u', 'undo-last')
_bind(BaseSheet, 'Shift+R', 'reload-sheet')     # Relocate reload-sheet from Ctrl+R
_bind(BaseSheet, 'gCtrl+R', 'reload-sheet')
_bind(BaseSheet, 'Ctrl+R', 'redo-last')
_bind(TableSheet, 'Ctrl+R', 'redo-last')
