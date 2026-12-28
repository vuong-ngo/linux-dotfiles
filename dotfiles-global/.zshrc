# ==============================================================================
# ZSH CONFIGURATION
# ==============================================================================

# ------------------------------------------------------------------------------
# PATH & ENVIRONMENT
# ------------------------------------------------------------------------------
typeset -U path PATH fpath FPATH

path=(
    "$HOME/.local/bin"(N-/)
    "$HOME/.cargo/bin"(N-/)
    "$HOME/.opencode/bin"(N-/)
    $path
)
export PATH

export LANG="en_US.UTF-8"
export LC_ALL="en_US.UTF-8"
export COLORTERM="truecolor"

export PAGER="less"
export LESS="-R -F -X -i"
export MANPAGER="less -R --use-color -Dd+r -Du+b"

if [[ -n "${SSH_CONNECTION:-}" ]]; then
    export EDITOR="vim"
else
    export EDITOR="nvim"
fi
export VISUAL="$EDITOR"

# Populate LS_COLORS for ls and colorized completion menus
if (( $+commands[dircolors] )); then
    eval "$(dircolors -b)"
fi

# Cache directory for compiled completions and init scripts
ZSH_CACHE_DIR="${XDG_CACHE_HOME:-$HOME/.cache}/zsh"
ZSH_PLUGIN_DIR="${XDG_CONFIG_HOME:-$HOME/.config}/zsh/plugins"
[[ -d "$ZSH_CACHE_DIR" ]] || mkdir -p "$ZSH_CACHE_DIR"

# Cache and zcompile a CLI tool's init script; regenerate only when its binary updates
_zsh_source_cached() {
    local name="$1" bin="$2"
    shift 2
    local cache="${ZSH_CACHE_DIR}/${name}.zsh"
    if [[ ! -s "$cache" || "$bin" -nt "$cache" ]]; then
        "$@" >| "$cache" 2>/dev/null || { rm -f "$cache"; return 1; }
        zcompile "$cache" 2>/dev/null
    fi
    source "$cache"
}

# ------------------------------------------------------------------------------
# STARTUP BANNER
# ------------------------------------------------------------------------------
if [[ -z "${TMUX_POPUP:-}" ]] && [[ -z "${TMUX:-}" || "${TMUX_PANE:-}" == "%0" || "${TMUX_PANE:-}" == "%1" ]] && (( $+commands[fastfetch] )); then
    if [[ -f ~/.config/fastfetch/config_modern.jsonc ]]; then
        fastfetch -c ~/.config/fastfetch/config_modern.jsonc
    elif [[ -f ~/.config/fastfetch/config_lightweight_arch.jsonc ]]; then
        fastfetch -c ~/.config/fastfetch/config_lightweight_arch.jsonc
    fi
fi

# ------------------------------------------------------------------------------
# OPTIONS, OSC 7 & HISTORY
# ------------------------------------------------------------------------------
setopt AUTO_CD              # Type a directory path directly to enter it
setopt AUTO_PUSHD           # Maintain directory stack on cd
setopt PUSHD_IGNORE_DUPS    # Ignore duplicate entries in directory stack
setopt PUSHD_SILENT         # Do not print directory stack after pushd/popd
setopt INTERACTIVE_COMMENTS # Allow inline comments (#) in interactive shell
setopt NO_BEEP              # Disable terminal bell
setopt NO_FLOW_CONTROL      # Disable Ctrl+S/Ctrl+Q XON/XOFF flow freeze
setopt EXTENDED_GLOB        # Enable extended globbing operators
setopt GLOB_DOTS            # Include dotfiles in glob matches
setopt COMPLETE_IN_WORD     # Complete from both ends of a word
setopt ALWAYS_TO_END        # Move cursor to end after completion

# Emit OSC 7 so the terminal emulator tracks the current working directory
autoload -Uz add-zsh-hook
_zsh_osc7() {
    [[ "${TERM:-}" == "dumb" ]] && return
    print -Pn "\e]7;file://%m${PWD}\e\\"
}
add-zsh-hook chpwd _zsh_osc7
_zsh_osc7

# Shared real-time history across terminal tabs and Tmux panes
HISTFILE="${HOME}/.zsh_history"
HISTSIZE=50000
SAVEHIST=50000

setopt SHARE_HISTORY          # Sync history across active sessions
setopt HIST_EXPIRE_DUPS_FIRST # Drop duplicate entries first when trimming
setopt HIST_IGNORE_DUPS       # Skip consecutive identical commands
setopt HIST_IGNORE_ALL_DUPS   # Remove older duplicate commands
setopt HIST_FIND_NO_DUPS      # Omit duplicates when searching history
setopt HIST_IGNORE_SPACE      # Commands prefixed with space are not recorded
setopt HIST_SAVE_NO_DUPS      # Do not write duplicates to HISTFILE
setopt HIST_REDUCE_BLANKS     # Strip extra blanks before saving
setopt HIST_VERIFY            # Confirm history expansions before executing

# ------------------------------------------------------------------------------
# VI MODE, CLIPBOARD & KEYBINDINGS
# ------------------------------------------------------------------------------
bindkey -v
export KEYTIMEOUT=15

# Edit current command line in $EDITOR (Ctrl+X Ctrl+E)
autoload -Uz edit-command-line
zle -N edit-command-line
bindkey -M vicmd '^X^E' edit-command-line
bindkey -M viins '^X^E' edit-command-line

# Vim text objects and surround (ci", da', ci(, visual S)
autoload -Uz select-quoted select-bracketed surround
zle -N select-quoted
zle -N select-bracketed
zle -N add-surround surround

for _m in visual viopp; do
    for _c in {a,i}{\',\",\`}; do
        bindkey -M "$_m" "$_c" select-quoted
    done
    for _c in {a,i}${(s..)^:-'()[]{}<>bB'}; do
        bindkey -M "$_m" "$_c" select-bracketed
    done
done
unset _m _c
bindkey -M visual S add-surround

# Copy text to the system clipboard (Wayland wl-copy / X11 xclip)
_zsh_clip_copy() {
    if [[ -n "${WAYLAND_DISPLAY:-}" ]] && (( $+commands[wl-copy] )); then
        printf '%s' "$1" | wl-copy >/dev/null 2>&1
    elif [[ -n "${DISPLAY:-}" ]] && (( $+commands[xclip] )); then
        printf '%s' "$1" | xclip -selection clipboard -in >/dev/null 2>&1
    fi
}

# Read text from the system clipboard (Wayland wl-paste / X11 xclip)
_zsh_clip_paste() {
    if [[ -n "${WAYLAND_DISPLAY:-}" ]] && (( $+commands[wl-paste] )); then
        wl-paste --no-newline 2>/dev/null
    elif [[ -n "${DISPLAY:-}" ]] && (( $+commands[xclip] )); then
        xclip -selection clipboard -out 2>/dev/null
    fi
}

# Vi ZLE widget wrappers syncing yank, delete, change, and paste with the clipboard
_vi_yank_clip()        { zle .vi-yank; _zsh_clip_copy "$CUTBUFFER"; }
_vi_yank_line_clip()   { zle .vi-yank-whole-line; _zsh_clip_copy "$CUTBUFFER"; }
_vi_delete_clip()      { zle .vi-delete; _zsh_clip_copy "$CUTBUFFER"; }
_vi_delete_char_clip() { zle .vi-delete-char; _zsh_clip_copy "$CUTBUFFER"; }
_vi_kill_eol_clip()    { zle .vi-kill-eol; _zsh_clip_copy "$CUTBUFFER"; }
_vi_change_clip()      { zle .vi-change; _zsh_clip_copy "$CUTBUFFER"; }
_vi_change_eol_clip()  { zle .vi-change-eol; _zsh_clip_copy "$CUTBUFFER"; }
_vi_put_after_clip()   { local c="$(_zsh_clip_paste)"; [[ -n "$c" ]] && CUTBUFFER="$c"; zle .vi-put-after; }
_vi_put_before_clip()  { local c="$(_zsh_clip_paste)"; [[ -n "$c" ]] && CUTBUFFER="$c"; zle .vi-put-before; }
_vi_put_replace_clip() { local c="$(_zsh_clip_paste)"; [[ -n "$c" ]] && CUTBUFFER="$c"; zle .put-replace-selection; }

zle -N vi-yank _vi_yank_clip
zle -N vi-yank-whole-line _vi_yank_line_clip
zle -N vi-delete _vi_delete_clip
zle -N vi-delete-char _vi_delete_char_clip
zle -N vi-kill-eol _vi_kill_eol_clip
zle -N vi-change _vi_change_clip
zle -N vi-change-eol _vi_change_eol_clip
zle -N vi-put-after _vi_put_after_clip
zle -N vi-put-before _vi_put_before_clip
zle -N put-replace-selection _vi_put_replace_clip

# Editing, navigation & history search keycodes (Kitty / Foot / Ghostty / Tmux)
bindkey -M viins '^?' backward-delete-char
bindkey -M viins '^H' backward-delete-char
bindkey -M viins '^W' backward-kill-word
bindkey -M viins '^U' backward-kill-line
bindkey -M viins '^A' beginning-of-line
bindkey -M viins '^E' end-of-line
bindkey -M viins '^L' clear-screen
bindkey -M viins '^[.' insert-last-word
bindkey -M vicmd '^?' vi-backward-char
bindkey -M vicmd '^L' clear-screen

bindkey -M viins '^[[3~' delete-char
bindkey -M vicmd '^[[3~' vi-delete-char
bindkey '^[[H' beginning-of-line
bindkey '^[[F' end-of-line
bindkey '^[OH' beginning-of-line
bindkey '^[OF' end-of-line
bindkey '^[[1;5C' forward-word
bindkey '^[[1;5D' backward-word

autoload -Uz up-line-or-beginning-search down-line-or-beginning-search
zle -N up-line-or-beginning-search
zle -N down-line-or-beginning-search
bindkey '^[[A' up-line-or-beginning-search
bindkey '^[[B' down-line-or-beginning-search
bindkey '^[OA' up-line-or-beginning-search
bindkey '^[OB' down-line-or-beginning-search
bindkey -M vicmd 'k' up-line-or-beginning-search
bindkey -M vicmd 'j' down-line-or-beginning-search

# ------------------------------------------------------------------------------
# COMPLETION
# ------------------------------------------------------------------------------
if [[ -d "$ZSH_PLUGIN_DIR/zsh-completions/src" ]]; then
    fpath=("$ZSH_PLUGIN_DIR/zsh-completions/src" $fpath)
fi

autoload -Uz compinit
_zcompdump="${ZSH_CACHE_DIR}/zcompdump"
_zcomp_stale=(${_zcompdump}(#qN.mh+24))
if [[ ! -f "$_zcompdump" ]] || (( ${#_zcomp_stale} )); then
    compinit -d "$_zcompdump"
    zcompile "$_zcompdump" 2>/dev/null
else
    compinit -C -d "$_zcompdump"
fi
unset _zcompdump _zcomp_stale

zstyle ':completion:*' menu select
zstyle ':completion:*' list-colors "${(s.:.)LS_COLORS}"
zstyle ':completion:*' matcher-list 'm:{a-zA-Z}={A-Za-z}' 'r:|[._-]=* r:|=*' 'l:|=* r:|=*'
zstyle ':completion:*' use-cache on
zstyle ':completion:*' cache-path "${ZSH_CACHE_DIR}/zcompcache"
zstyle ':completion:*:*:kill:*:processes' list-colors '=(#b) #([0-9]#)*=0=01;31'
zstyle ':completion:*:processes' command "ps -u $USER -o pid,user,comm -w -w"

# ------------------------------------------------------------------------------
# PROMPT & FZF
# ------------------------------------------------------------------------------
if (( $+commands[starship] )) && [[ "${TERM:-}" != "dumb" ]]; then
    _zsh_source_cached starship "${commands[starship]}" starship init zsh
fi

if (( $+commands[fzf] )); then
    export FZF_DEFAULT_OPTS="--height=50% --layout=reverse --border=rounded --color=bg:-1,bg+:black,fg:-1,fg+:bright-white,hl:magenta,hl+:magenta,prompt:bright-cyan,pointer:bright-cyan,marker:cyan,header:bright-black,border:bright-cyan,info:bright-black"
    if (( $+commands[fd] )); then
        export FZF_DEFAULT_COMMAND="fd --type f --hidden --follow --exclude .git"
        export FZF_CTRL_T_COMMAND="$FZF_DEFAULT_COMMAND"
        export FZF_ALT_C_COMMAND="fd --type d --hidden --follow --exclude .git"
    fi
    if (( $+commands[bat] )); then
        export FZF_CTRL_T_OPTS="--preview 'bat --style=numbers --color=always --line-range=:120 {} 2>/dev/null || ls -la {}'"
    fi
    _zsh_source_cached fzf "${commands[fzf]}" fzf --zsh
fi

# ------------------------------------------------------------------------------
# PLUGINS
# ------------------------------------------------------------------------------
export ZSH_AUTOSUGGEST_HIGHLIGHT_STYLE="fg=#6c7086"
export ZSH_AUTOSUGGEST_STRATEGY=(history completion)
export ZSH_AUTOSUGGEST_BUFFER_MAX_SIZE=20
export ZSH_AUTOSUGGEST_USE_ASYNC=1

if [[ -f "$ZSH_PLUGIN_DIR/zsh-autosuggestions/zsh-autosuggestions.zsh" ]]; then
    source "$ZSH_PLUGIN_DIR/zsh-autosuggestions/zsh-autosuggestions.zsh"
    bindkey '^ ' autosuggest-accept
fi

export ZSH_HIGHLIGHT_MAXLENGTH=512
if [[ -f "$ZSH_PLUGIN_DIR/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh" ]]; then
    source "$ZSH_PLUGIN_DIR/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh"
fi

# ------------------------------------------------------------------------------
# ALIASES & FUNCTIONS
# ------------------------------------------------------------------------------
alias ls='ls --color=auto --group-directories-first'
alias ll='ls -lh'
alias la='ls -lah'
alias grep='grep --color=auto'
alias diff='diff --color=auto'

alias cp='cp -iv'
alias mv='mv -iv'
alias rm='rm -I'
alias ..='cd ..'
alias ...='cd ../..'
alias ....='cd ../../..'
alias d='dirs -v'
alias open='xdg-open >/dev/null 2>&1'
alias reload='TMUX_POPUP=1 exec zsh'

if [[ -f ~/.config/niri/scripts/aliases.sh ]]; then
    source ~/.config/niri/scripts/aliases.sh
fi

# Create a directory (including parents) and enter it: mkcd <dir>
mkcd() {
    mkdir -p "$1" && cd "$1"
}

# Move up N parent directories (default: 1): up [N]
up() {
    local n="${1:-1}" p=""
    while (( n-- > 0 )); do
        p+="../"
    done
    cd "${p:-..}"
}
