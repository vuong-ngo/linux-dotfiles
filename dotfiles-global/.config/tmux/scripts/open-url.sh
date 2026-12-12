#!/usr/bin/env bash
# ==============================================================================
# Tmux Quick Open URL Popup (Catppuccin Mocha, fzf)
# Captures recent pane output (joining wrapped lines with -J), extracts URLs,
# lets you pick with fzf, and opens the selected URL in the default browser.
# ==============================================================================
set -euo pipefail

pane_id="${1:-}"
capture_args=(capture-pane -p -J -S -500)
[[ -n "$pane_id" ]] && capture_args=(-t "$pane_id" "${capture_args[@]}")

urls="$(
    tmux "${capture_args[@]}" 2>/dev/null \
        | grep -oE 'https?://[^[:space:]<>"{}|\\^`]+' \
        | sed -E 's/[.,;:!?)>\]"'\'']+$//' \
        | tac \
        | awk '!seen[$0]++' \
        || true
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
        --color='bg:-1,bg+:#1e2030,fg:#a6adc8,fg+:#cdd6f4,hl:#cba6f7,hl+:#cba6f7,prompt:#89b4fa,pointer:#89b4fa,header:#6c7086,border:#45475a,info:#6c7086' \
        || true
)"

[[ -z "$selected" ]] && exit 0

if command -v xdg-open >/dev/null 2>&1; then
    nohup xdg-open "$selected" >/dev/null 2>&1 &
elif command -v open >/dev/null 2>&1; then
    nohup open "$selected" >/dev/null 2>&1 &
else
    tmux display-message "No URL opener (xdg-open / open) found."
    exit 1
fi
