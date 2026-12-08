#!/usr/bin/env bash

# ============================================================
# Script: Rofi NVIDIA App Launcher (PRIME offload)
# Platform: Arch Linux x Niri (Wayland)
# ============================================================

set -euo pipefail

THEME="${XDG_CONFIG_HOME:-$HOME/.config}/rofi/scripts/nvidia-launcher/nvidia-launcher.rasi"
WALLPAPER="${XDG_CACHE_HOME:-$HOME/.cache}/current_wallpaper"

if ! command -v prime-run &> /dev/null; then
    notify-send -e -a "NVIDIA" -u normal -t 3000 -i dialog-error-symbolic "NVIDIA Error" "prime-run tool not found"
    exit 1
fi

EXTRA_ARGS=()
if [ -f "$WALLPAPER" ]; then
    EXTRA_ARGS+=(-theme-str "box-header { background-image: url(\"${WALLPAPER}\", width); }")
fi

exec rofi -normal-window -show drun \
    -theme "$THEME" \
    "${EXTRA_ARGS[@]}" \
    -run-command "prime-run {cmd}"
