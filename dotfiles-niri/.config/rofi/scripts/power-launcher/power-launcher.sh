#!/usr/bin/env bash

# ============================================================
# Script: Rofi Power Menu (Graphite Glass & JetBrainsMono Icons)
# Platform: Arch Linux x Niri (Wayland)
# Tools: hyprlock / gtklock, swaync, systemctl
# ============================================================

lock_screen() {
    if command -v hyprlock >/dev/null 2>&1; then
        hyprlock
    elif command -v gtklock >/dev/null 2>&1; then
        gtklock
    fi
}

# JetBrainsMono Nerd Font v3 Icons
lock="󰌾"
logout="󰍃"
sleep_opt="󰤄"
hibernate="󰒲"
reboot="󰑓"
shutdown="󰐥"

escape_rasi_string() {
    local value=${1//$'\n'/ }
    value=${value//\\/\\\\}
    printf '%s' "${value//\"/\\\"}"
}

theme="${XDG_CONFIG_HOME:-$HOME/.config}/rofi/scripts/power-launcher/power-launcher.rasi"
title="Power menu"
if username=$(id -un); then
    title="Goodbye $username"
fi

override="textbox-power-title { content: \"$(escape_rasi_string "$title")\"; }"
if uptime_text=$(LC_ALL=C uptime -p 2>/dev/null); then
    override+=" box-power-uptime { enabled: true; }
textbox-power-uptime { content: \"$(escape_rasi_string "Uptime: ${uptime_text#up }")\"; }"
fi

chosen=$(printf '%s\n' "$lock" "$sleep_opt" "$hibernate" "$logout" "$reboot" "$shutdown" |
    rofi -dmenu -no-custom -theme "$theme" -theme-str "$override") || exit 0

case "$chosen" in
    "$lock")
        lock_screen
        ;;
    "$logout")
        niri msg action quit --skip-confirmation
        ;;
    "$sleep_opt")
        swaync-client -cp &
        lock_screen &
        sleep 0.5
        systemctl suspend
        ;;
    "$hibernate")
        swaync-client -cp &
        lock_screen &
        sleep 0.5
        systemctl hibernate
        ;;
    "$reboot")
        systemctl reboot
        ;;
    "$shutdown")
        systemctl poweroff
        ;;
esac
