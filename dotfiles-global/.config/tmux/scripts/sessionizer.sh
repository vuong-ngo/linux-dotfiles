#!/usr/bin/env bash
# ==============================================================================
# Tmux Project Directory Finder (Terminal Palette, Zero Tmux Plugins)
# Lists project directories with live previews.
# Enter : open the selected directory in a new tmux window (tab)
# ==============================================================================
set -euo pipefail

if ! command -v fzf >/dev/null 2>&1; then
    echo "Error: 'fzf' is required for Project Finder."
    read -rn1 -p "Press any key to close..."
    exit 1
fi

if ! command -v tmux >/dev/null 2>&1; then
    echo "Error: 'tmux' is required for Project Finder."
    exit 1
fi

# Target pane: the tmux binding passes #{pane_id}; fall back to TMUX_PANE.
target_pane="${TMUX_PANE:-}"
direct_dir=""
if [[ $# -gt 0 && "$1" == %* ]]; then
    target_pane="$1"
    shift
fi
if [[ $# -gt 0 && -d "$1" ]]; then
    direct_dir="$(cd "$1" && pwd)"
fi

open_new_window() {
    local dir="$1"
    local name target_window window_id

    name="$(basename "$dir")"
    [[ -n "$name" ]] || name="project"

    if [[ -n "$target_pane" ]] && target_window="$(tmux display-message -p -t "$target_pane" '#{window_id}' 2>/dev/null)" && [[ -n "$target_window" ]]; then
        # -a inserts the new tab right after the target pane's window.
        window_id="$(tmux new-window -a -P -F '#{window_id}' -t "$target_window" -c "$dir" -n "$name" 2>/dev/null || true)"
    else
        window_id="$(tmux new-window -a -P -F '#{window_id}' -c "$dir" -n "$name" 2>/dev/null || true)"
    fi

    if [[ -n "$window_id" ]]; then
        # Keep the project name instead of letting automatic-rename replace it.
        tmux set-window-option -t "$window_id" automatic-rename off 2>/dev/null || true
        tmux select-window -t "$window_id" 2>/dev/null || true
    else
        tmux display-message "Project Finder: failed to open a new tab in $dir." 2>/dev/null || true
    fi
}

if [[ -n "$direct_dir" ]]; then
    open_new_window "$direct_dir"
    exit 0
fi

# Search roots (override with colon-separated TMUX_SESSIONIZER_PATHS)
declare -a roots=()
declare -A seen_roots=()
add_root() {
    local candidate="$1"
    [[ -d "$candidate" ]] || return 0
    local real
    real="$(cd -P "$candidate" 2>/dev/null && pwd)" || return 0
    if [[ -z "${seen_roots[$real]+x}" ]]; then
        seen_roots["$real"]=1
        roots+=("$candidate")
    fi
}
if [[ -n "${TMUX_SESSIONIZER_PATHS:-}" ]]; then
    IFS=':' read -r -a _raw_roots <<<"$TMUX_SESSIONIZER_PATHS"
    for candidate in "${_raw_roots[@]}"; do
        add_root "$candidate"
    done
else
    for candidate in \
        "$HOME/Documents/Projects" \
        "$HOME/Documents/projects" \
        "/run/media/$USER/data/home/Documents/projects" \
        "$HOME/.config"; do
        add_root "$candidate"
    done
fi

build_entries() {
    [[ ${#roots[@]} -gt 0 ]] || return 0
    if command -v fd >/dev/null 2>&1; then
        fd --type d --min-depth 1 --max-depth 2 --exclude .git --exclude node_modules --exclude .venv --exclude target . "${roots[@]}" 2>/dev/null |
            sed 's:/$::' |
            sort -u |
            awk -v home="$HOME" '{
                disp = $0
                if (index(disp, home "/") == 1) disp = "~" substr(disp, length(home) + 1)
                printf "%s\t%s\n", disp, $0
            }'
    else
        find "${roots[@]}" -mindepth 1 -maxdepth 2 -type d \
            -not -path '*/.*' -not -path '*/node_modules*' -not -path '*/target*' 2>/dev/null |
            sort -u |
            awk -v home="$HOME" '{
                disp = $0
                if (index(disp, home "/") == 1) disp = "~" substr(disp, length(home) + 1)
                printf "%s\t%s\n", disp, $0
            }'
    fi
}

entries="$(build_entries || true)"
if [[ -z "$entries" ]]; then
    tmux display-message "No project directories found. Set TMUX_SESSIONIZER_PATHS to add search roots." 2>/dev/null || true
    exit 0
fi

preview_cmd='
name={1}
target={2}
echo "-- Directory: $name --"
if [ -e "$target/.git" ]; then
    echo ""
    git -C "$target" status -sb 2>/dev/null | head -n 15
fi
echo ""
ls -la --color=always "$target" 2>/dev/null | head -n 25
'

raw="$(
    printf '%s\n' "$entries" | fzf \
        --delimiter=$'\t' \
        --with-nth=1 \
        --prompt='Open project > ' \
        --pointer='>' \
        --header='Enter: open new tab in directory  |  Esc: Cancel' \
        --layout=reverse \
        --border=none \
        --preview="$preview_cmd" \
        --preview-window='right:52%:wrap:border-left' \
        --color='bg:-1,bg+:black,fg:-1,fg+:bright-white,hl:magenta,hl+:magenta,prompt:bright-cyan,pointer:bright-cyan,marker:cyan,header:bright-black,border:bright-cyan,info:bright-black' ||
        true
)"

[[ -z "$raw" ]] && exit 0

selection="$raw"
raw_target="${selection##*$'\t'}"
[[ -d "$raw_target" ]] || exit 0

open_new_window "$raw_target"
