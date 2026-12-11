# ==============================================================================
# Ranger Colorscheme: Graphite (100% Transparent Background)
# Path: ~/.config/ranger/colorschemes/graphite.py
# ==============================================================================
# Synced with vim-stack (.vimrc), tmux.conf, and visidata/config.py.
# Uses 256-color Catppuccin Mocha / Graphite accents on modern terminals and
# degrades gracefully to 8/16 colors on bare SSH/TTY sessions.

from __future__ import absolute_import, division, print_function

import curses

from ranger.gui.color import (
    BRIGHT,
    blue,
    bold,
    cyan,
    default,
    default_colors,
    dim,
    green,
    magenta,
    normal,
    red,
    reverse,
    white,
    yellow,
)
from ranger.gui.colorscheme import ColorScheme

HAS_256 = curses.tigetnum('colors') >= 256

# Palette (256-color Graphite/Catppuccin Mocha with 8/16-color fallback)
C_TEXT = 253 if HAS_256 else white
C_BRIGHT = 255 if HAS_256 else white
C_WHITE = 254 if HAS_256 else white
C_MUTED = 243 if HAS_256 else default
C_BORDER = 238 if HAS_256 else default
C_SEL_BG = 238 if HAS_256 else default
C_VEIL_BG = 235 if HAS_256 else default
C_DIR = 117 if HAS_256 else cyan
C_EXEC = 150 if HAS_256 else green
C_LINK = 117 if HAS_256 else cyan
C_ARCHIVE = 214 if HAS_256 else yellow
C_MEDIA = 183 if HAS_256 else magenta
C_IMAGE = 223 if HAS_256 else yellow
C_MARK = 223 if HAS_256 else yellow
C_ERR = 203 if HAS_256 else red


class Graphite(ColorScheme):
    progress_bar_color = C_SEL_BG if HAS_256 else blue

    def use(self, context):  # pylint: disable=too-many-branches,too-many-statements
        fg, bg, attr = default_colors

        if context.reset:
            return default_colors

        elif context.in_browser:
            if context.selected:
                if HAS_256:
                    bg = C_SEL_BG if context.main_column else C_VEIL_BG
                    attr = bold if context.main_column else normal
                else:
                    attr = reverse
            else:
                attr = normal

            if context.empty or context.error:
                fg = C_ERR
                bg = default
            if context.border:
                fg = C_BORDER
                bg = default
            if context.media:
                fg = C_IMAGE if context.image else C_MEDIA
            if context.container:
                fg = C_ARCHIVE
            if context.directory:
                attr |= bold
                fg = C_DIR
            elif context.executable and not any(
                (context.media, context.container, context.fifo, context.socket)
            ):
                attr |= bold
                fg = C_EXEC
            if context.socket:
                attr |= bold
                fg = C_MEDIA
            if context.fifo or context.device:
                fg = C_ARCHIVE
                if context.device:
                    attr |= bold
            if context.link:
                fg = C_LINK if context.good else C_ERR
            if context.tag_marker and not context.selected:
                attr |= bold
                fg = C_ERR
            if not context.selected and (context.cut or context.copied):
                attr |= dim
                fg = C_MUTED
            if context.main_column:
                if context.selected:
                    attr |= bold
                if context.marked:
                    attr |= bold
                    fg = C_MARK
            if context.badinfo:
                fg = C_ERR
            if context.inactive_pane:
                fg = C_MUTED

        elif context.in_titlebar:
            bg = default
            attr |= bold
            if context.hostname:
                fg = C_ERR if context.bad else C_EXEC
            elif context.directory:
                fg = C_DIR
            elif context.tab:
                if context.good:
                    fg = C_BRIGHT
                    bg = C_SEL_BG if HAS_256 else default
                    if not HAS_256:
                        attr |= reverse
                else:
                    fg = C_MUTED
            elif context.link:
                fg = C_LINK
            else:
                fg = C_WHITE

        elif context.in_statusbar:
            bg = default
            if context.permissions:
                fg = C_DIR if context.good else C_ERR
            if context.marked:
                attr |= bold
                fg = C_MARK
            if context.frozen:
                attr |= bold
                fg = C_DIR
            if context.message:
                if context.bad:
                    attr |= bold
                    fg = C_ERR
                else:
                    fg = C_WHITE
            if context.loaded:
                bg = self.progress_bar_color
            if context.vcsinfo:
                fg = C_DIR
                attr &= ~bold
            if context.vcscommit:
                fg = C_MARK
                attr &= ~bold
            if context.vcsdate:
                fg = C_MUTED
                attr &= ~bold

        if context.text:
            if context.highlight:
                if HAS_256:
                    fg = C_MARK
                    bg = C_SEL_BG
                else:
                    attr |= reverse

        if context.in_taskview:
            bg = default
            if context.title:
                fg = C_DIR
                attr |= bold
            if context.selected:
                if HAS_256:
                    bg = C_SEL_BG
                    fg = C_BRIGHT
                else:
                    attr |= reverse
            if context.loaded:
                if context.selected:
                    fg = C_DIR
                else:
                    bg = self.progress_bar_color

        if context.vcsfile and not context.selected:
            attr &= ~bold
            if context.vcsconflict:
                fg = C_ERR
            elif context.vcsuntracked:
                fg = C_DIR
            elif context.vcschanged:
                fg = C_ARCHIVE
            elif context.vcsunknown:
                fg = C_ERR
            elif context.vcsstaged:
                fg = C_EXEC
            elif context.vcssync:
                fg = C_EXEC
            elif context.vcsignored:
                fg = C_MUTED

        elif context.vcsremote and not context.selected:
            attr &= ~bold
            if context.vcssync or context.vcsnone:
                fg = C_EXEC
            elif context.vcsbehind:
                fg = C_ERR
            elif context.vcsahead:
                fg = C_DIR
            elif context.vcsdiverged:
                fg = C_MEDIA
            elif context.vcsunknown:
                fg = C_ERR

        return fg, bg, attr
