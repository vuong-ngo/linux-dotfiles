#!/usr/bin/env bash
# ==============================================================================
# Tmux Native fzf Sessionizer (Catppuccin Mocha Theme, Zero Tmux Plugins)
# Lists active sessions first, then project directories with live previews.
# ==============================================================================
set -euo pipefail

if ! command -v fzf >/dev/null 2>&1; then
    echo "Error: 'fzf' is required for Sessionizer."
    read -rn1 -p "Press any key to close..."
    exit 1
fi

# Direct path mode: sessionizer.sh /path/to/dir
if [[ $# -eq 1 && -d "$1" ]]; then
    selected_dir="$(cd "$1" && pwd)"
    selected_name="$(basename "$selected_dir" | tr '.:/ ' '____')"
    if ! tmux has-session -t "$selected_name" 2>/dev/null; then
        tmux new-session -ds "$selected_name" -c "$selected_dir"
    fi
    if [[ -n "${TMUX:-}" ]]; then
        tmux switch-client -t "$selected_name"
    else
        exec tmux attach-session -t "$selected_name"
    fi
    exit 0
fi

# Search roots (override with colon-separated TMUX_SESSIONIZER_PATHS)
declare -a roots=()
if [[ -n "${TMUX_SESSIONIZER_PATHS:-}" ]]; then
    IFS=':' read -r -a roots <<< "$TMUX_SESSIONIZER_PATHS"
else
    for candidate in \
        "$HOME/Documents/Projects" \
        "$HOME/Documents/projects" \
        "/run/media/$USER/data/home/Documents/projects" \
        "$HOME/.config"; do
        [[ -d "$candidate" ]] && roots+=("$candidate")
    done
fi

build_entries() {
    # 1. Active Tmux sessions
    if tmux list-sessions -F '#{session_name}' 2>/dev/null | grep -q .; then
        tmux list-sessions -F '#{session_name}	#{session_windows}w | #{?session_attached,attached,detached}' 2>/dev/null \
            | awk -F'\t' '{ printf "SESSION\t%s\t%s\n", $1, $2 }'
    fi

    # 2. Project directories (depth 1-2)
    if [[ ${#roots[@]} -gt 0 ]]; then
        if command -v fd >/dev/null 2>&1; then
            fd --type d --min-depth 1 --max-depth 2 --exclude .git --exclude node_modules --exclude .venv --exclude target . "${roots[@]}" 2>/dev/null \
                | sed 's:/$::' \
                | sort -u \
                | awk -v home="$HOME" '{
                    disp = $0
                    if (index(disp, home "/") == 1) disp = "~" substr(disp, length(home) + 1)
                    printf "PROJECT\t%s\t%s\n", disp, $0
                }'
        else
            find "${roots[@]}" -mindepth 1 -maxdepth 2 -type d -not -path '*/.*' 2>/dev/null \
                | sort -u \
                | awk -v home="$HOME" '{
                    disp = $0
                    if (index(disp, home "/") == 1) disp = "~" substr(disp, length(home) + 1)
                    printf "PROJECT\t%s\t%s\n", disp, $0
                }'
        fi
    fi
}

preview_cmd='
type={1}
name={2}
target={3}
if [ "$type" = "SESSION" ]; then
    echo "-- Tmux Session: $name --"
    echo ""
    tmux list-windows -t "$name" -F "  #I: #W  (#{window_panes} panes)  #{pane_current_path}" 2>/dev/null || true
else
    echo "-- Directory: $name --"
    if [ -d "$target/.git" ]; then
        echo ""
        git -C "$target" status -sb 2>/dev/null | head -n 15
    fi
    echo ""
    ls -la --color=always "$target" 2>/dev/null | head -n 25
fi
'

selection="$(
    build_entries | fzf \
        --delimiter=$'\t' \
        --with-nth=1,2 \
        --prompt='Session / Project > ' \
        --pointer='>' \
        --marker='*' \
        --header='Enter: Switch or Create Session  |  Esc: Cancel' \
        --layout=reverse \
        --border=none \
        --preview="$preview_cmd" \
        --preview-window='right:52%:wrap:border-left' \
        --color='bg:-1,bg+:#1e2030,fg:#a6adc8,fg+:#cdd6f4,hl:#cba6f7,hl+:#cba6f7,prompt:#89b4fa,pointer:#89b4fa,marker:#a6e3a1,header:#6c7086,border:#45475a,info:#6c7086' \
        || true
)"

[[ -z "$selection" ]] && exit 0

kind="$(printf '%s' "$selection" | cut -f1)"
label="$(printf '%s' "$selection" | cut -f2)"
raw_target="$(printf '%s' "$selection" | cut -f3)"

if [[ "$kind" == "SESSION" ]]; then
    target_session="$label"
else
    target_session="$(basename "$raw_target" | tr '.:/ ' '____')"
    if ! tmux has-session -t "$target_session" 2>/dev/null; then
        tmux new-session -ds "$target_session" -c "$raw_target"
    fi
fi

if [[ -n "${TMUX:-}" ]]; then
    tmux switch-client -t "$target_session"
else
    exec tmux attach-session -t "$target_session"
fi
