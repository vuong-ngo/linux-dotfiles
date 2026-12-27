#!/usr/bin/env bash
# ==============================================================================
# Tmux Quick Open URL Popup (Terminal Palette, fzf)
# Captures recent pane output (joining wrapped lines with -J), extracts URLs,
# lets you pick with fzf, and opens the selected URL in the default browser.
# ==============================================================================
set -euo pipefail

pane_id="${1:-}"
capture_args=(capture-pane -p -J -S -500)
[[ -n "$pane_id" ]] && capture_args+=(-t "$pane_id")

urls="$(
    tmux "${capture_args[@]}" 2>/dev/null |
        grep -oE 'https?://[^[:space:]<>"{}|\\^`]+' |
        sed -E "s/[].,;:!?)>\"']+\$//" |
        tac |
        awk '!seen[$0]++' ||
        true
)"

if [[ -z "$urls" ]]; then
    tmux display-message "No URLs found in current pane."
    exit 0
fi

if ! command -v fzf >/dev/null 2>&1; then
    tmux display-message "fzf is required for Prefix + u URL picker."
    exit 1
fi

selected="$(
    printf '%s\n' "$urls" | fzf \
        --prompt='URL > ' \
        --header='Enter: Open in browser  |  Esc: Cancel' \
        --layout=reverse \
        --border=none \
        --color='bg:-1,bg+:black,fg:-1,fg+:bright-white,hl:magenta,hl+:magenta,prompt:bright-cyan,pointer:bright-cyan,header:bright-black,border:bright-cyan,info:bright-black' ||
        true
)"

[[ -z "$selected" ]] && exit 0

if command -v xdg-open >/dev/null 2>&1; then
    if command -v setsid >/dev/null 2>&1; then
        setsid -f xdg-open "$selected" </dev/null >/dev/null 2>&1
    else
        nohup xdg-open "$selected" </dev/null >/dev/null 2>&1 &
    fi
elif command -v open >/dev/null 2>&1; then
    nohup open "$selected" </dev/null >/dev/null 2>&1 &
else
    tmux display-message "No URL opener (xdg-open / open) found."
    exit 1
fi
