#!/usr/bin/env bash

# ============================================================
# Script: Rofi Application Launcher
# Platform: Arch Linux x Niri (Wayland)
# ============================================================

set -euo pipefail

THEME="${XDG_CONFIG_HOME:-$HOME/.config}/rofi/scripts/app-launcher/app-launcher.rasi"
WALLPAPER="${XDG_CACHE_HOME:-$HOME/.cache}/current_wallpaper"

if [ ! -f "$THEME" ]; then
    exec rofi -normal-window -show drun -theme "${XDG_CONFIG_HOME:-$HOME/.config}/rofi/config.rasi"
fi

EXTRA_ARGS=()
if [ -f "$WALLPAPER" ]; then
    EXTRA_ARGS+=(-theme-str "box-header { background-image: url(\"${WALLPAPER}\", width); }")
fi

exec rofi -normal-window -show drun -theme "$THEME" "${EXTRA_ARGS[@]}"
