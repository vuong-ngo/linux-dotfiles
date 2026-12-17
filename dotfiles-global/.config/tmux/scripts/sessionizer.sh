#!/usr/bin/env bash
# ==============================================================================
# Tmux Project Directory Finder (Catppuccin Mocha, Zero Tmux Plugins)
# Lists project directories with live previews.
# Enter  : open the selected directory in a new tmux window (tab)
# Ctrl-Y : insert the cd command into the current shell pane without running it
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

pane_command() {
    tmux display-message -p -t "$1" '#{pane_current_command}' 2>/dev/null || true
}

pane_is_shell() {
    case "$1" in
        sh|bash|zsh|fish|dash|ksh|mksh|ash|nu|elvish|tcsh|csh) return 0 ;;
        *) return 1 ;;
    esac
}

open_new_window() {
    local dir="$1"
    local name session window_id

    name="$(basename "$dir")"
    [[ -n "$name" ]] || name="project"

    if [[ -n "$target_pane" ]] && session="$(tmux display-message -p -t "$target_pane" '#{session_id}' 2>/dev/null)" && [[ -n "$session" ]]; then
        # -a inserts the new tab right after the current window.
        window_id="$(tmux new-window -a -P -F '#{window_id}' -t "$session" -c "$dir" -n "$name" 2>/dev/null || true)"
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

insert_cd() {
    local dir="$1"
    local pane="$target_pane"
    local cmd quoted

    if [[ -z "$pane" ]] || ! tmux display-message -p -t "$pane" '#{pane_id}' >/dev/null 2>&1; then
        tmux display-message "Project Finder: no target pane found." 2>/dev/null || true
        return 0
    fi

    cmd="$(pane_command "$pane")"
    if ! pane_is_shell "$cmd"; then
        # Never inject shell input into an editor or another full-screen app.
        tmux set-buffer "$dir" >/dev/null 2>&1 || true
        tmux display-message "Pane is running '${cmd:-unknown}'. Path copied to tmux buffer: $dir" 2>/dev/null || true
        return 0
    fi

    printf -v quoted '%q' "$dir"
    tmux send-keys -t "$pane" -l "cd -- $quoted"
    tmux select-pane -t "$pane" 2>/dev/null || true
}

if [[ -n "$direct_dir" ]]; then
    open_new_window "$direct_dir"
    exit 0
fi

# Search roots (override with colon-separated TMUX_SESSIONIZER_PATHS)
declare -a roots=()
if [[ -n "${TMUX_SESSIONIZER_PATHS:-}" ]]; then
    IFS=':' read -r -a roots <<<"$TMUX_SESSIONIZER_PATHS"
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
        find "${roots[@]}" -mindepth 1 -maxdepth 2 -type d -not -path '*/.*' 2>/dev/null |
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
        --header='Enter: open new tab in directory  |  Ctrl-Y: insert cd command  |  Esc: Cancel' \
        --expect=ctrl-y \
        --layout=reverse \
        --border=none \
        --preview="$preview_cmd" \
        --preview-window='right:52%:wrap:border-left' \
        --color='bg:-1,bg+:#1e2030,fg:#a6adc8,fg+:#cdd6f4,hl:#cba6f7,hl+:#cba6f7,prompt:#89b4fa,pointer:#89b4fa,marker:#a6e3a1,header:#6c7086,border:#89b4fa,info:#6c7086' ||
        true
)"

[[ -z "$raw" ]] && exit 0

key=""
selection="$raw"
if [[ "$raw" == *$'\n'* ]]; then
    key="${raw%%$'\n'*}"
    selection="${raw#*$'\n'}"
fi
[[ -z "$selection" ]] && exit 0

raw_target="${selection##*$'\t'}"
[[ -d "$raw_target" ]] || exit 0

if [[ "$key" == "ctrl-y" ]]; then
    insert_cd "$raw_target"
else
    open_new_window "$raw_target"
fi
