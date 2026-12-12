# ==============================================================================
# ZSH CONFIGURATION
# ==============================================================================

# ------------------------------------------------------------------------------
# 1. STARTUP BANNER (Fastfetch - Top-level shell or primary Tmux pane only)
# ------------------------------------------------------------------------------
if [[ -z "${TMUX_POPUP:-}" ]] && [[ -z "$TMUX" || "$TMUX_PANE" == "%0" || "$TMUX_PANE" == "%1" ]]; then
    if [[ -f ~/.config/fastfetch/config_lightweight_arch.jsonc ]] && (( $+commands[fastfetch] )); then
        fastfetch -c ~/.config/fastfetch/config_lightweight_arch.jsonc
    fi
fi

# ------------------------------------------------------------------------------
# 2. ENVIRONMENT VARIABLES & LOCALE
# ------------------------------------------------------------------------------
export LANG="en_US.UTF-8"
export LC_ALL="en_US.UTF-8"
export COLORTERM="truecolor"
export ARCHFLAGS="-arch $(uname -m)"

# Pagers
export PAGER="less"
export LESS="-R -F -X -i"
export MANPAGER="less -R --use-color -Dd+r -Du+b"

# Default editors (minimal vim over SSH, full Neovim locally)
if [[ -n "${SSH_CONNECTION:-}" ]]; then
    export EDITOR="vim"
else
    export EDITOR="nvim"
fi
export VISUAL="nvim"

# ------------------------------------------------------------------------------
# 3. SHELL OPTIONS, DIRECTORY NAVIGATION & HISTORY
# ------------------------------------------------------------------------------
# 3.1 Core Shell & Directory Stack Options
setopt AUTO_PUSHD           # Maintain directory stack on cd
setopt PUSHD_IGNORE_DUPS    # Ignore duplicate entries in directory stack
setopt PUSHD_SILENT         # Do not print directory stack after pushd/popd
setopt INTERACTIVE_COMMENTS # Allow inline comments (#) in interactive shell
setopt NO_BEEP              # Disable terminal bell on error
setopt EXTENDED_GLOB        # Enable extended globbing operators
setopt GLOB_DOTS            # Include dotfiles in glob matches

# Report current working directory (OSC 7 for Foot / Kitty / Ghostty / Wayland)
function chpwd() {
    print -Pn "\e]7;file://%m${PWD}\e\\"
}

# 3.2 History (Shared in real time across terminal tabs & Tmux panes)
HISTFILE="${HOME}/.zsh_history"
HISTSIZE=50000
SAVEHIST=50000

setopt SHARE_HISTORY          # Sync history across all active sessions
setopt HIST_EXPIRE_DUPS_FIRST # Drop duplicate entries first when trimming
setopt HIST_IGNORE_DUPS       # Skip consecutive identical commands
setopt HIST_IGNORE_ALL_DUPS   # Remove older duplicate commands from history
setopt HIST_FIND_NO_DUPS      # Omit duplicates when searching history
setopt HIST_IGNORE_SPACE      # Commands prefixed with space are not recorded
setopt HIST_SAVE_NO_DUPS      # Do not write duplicates to HISTFILE
setopt HIST_REDUCE_BLANKS     # Strip superfluous blanks before saving
setopt HIST_VERIFY            # Confirm history expansions before executing

# ------------------------------------------------------------------------------
# 4. VI MODE, TEXT OBJECTS, CLIPBOARD & KEYBINDINGS
# ------------------------------------------------------------------------------
# 4.1 Vi Mode Core
bindkey -v
export KEYTIMEOUT=15

# Edit current command line in $EDITOR (Ctrl+X Ctrl+E)
autoload -Uz edit-command-line
zle -N edit-command-line
bindkey -M vicmd '^X^E' edit-command-line
bindkey -M viins '^X^E' edit-command-line

# 4.2 Vim Text Objects & Surround (ci", da', ci(, visual S)
autoload -Uz select-quoted select-bracketed surround
zle -N select-quoted
zle -N select-bracketed
zle -N add-surround surround

for m in visual viopp; do
    for c in {a,i}{\',\",\`}; do
        bindkey -M "$m" "$c" select-quoted
    done
    for c in {a,i}${(s..)^:-'()[]{}<>bB'}; do
        bindkey -M "$m" "$c" select-bracketed
    done
done
bindkey -M visual S add-surround

# 4.3 System Clipboard Sync for Vi Mode (Wayland wl-clipboard / X11 xclip)
function _zsh_clip_copy() {
    if [[ -n "${WAYLAND_DISPLAY:-}" ]] && (( $+commands[wl-copy] )); then
        printf '%s' "$1" | wl-copy >/dev/null 2>&1
    elif [[ -n "${DISPLAY:-}" ]] && (( $+commands[xclip] )); then
        printf '%s' "$1" | xclip -selection clipboard -in >/dev/null 2>&1
    fi
}

function _zsh_clip_paste() {
    if [[ -n "${WAYLAND_DISPLAY:-}" ]] && (( $+commands[wl-paste] )); then
        wl-paste --no-newline 2>/dev/null
    elif [[ -n "${DISPLAY:-}" ]] && (( $+commands[xclip] )); then
        xclip -selection clipboard -out 2>/dev/null
    fi
}

function _vi_yank_clip()        { zle .vi-yank; _zsh_clip_copy "$CUTBUFFER"; }
function _vi_yank_line_clip()   { zle .vi-yank-whole-line; _zsh_clip_copy "$CUTBUFFER"; }
function _vi_delete_clip()      { zle .vi-delete; _zsh_clip_copy "$CUTBUFFER"; }
function _vi_delete_char_clip() { zle .vi-delete-char; _zsh_clip_copy "$CUTBUFFER"; }
function _vi_kill_eol_clip()    { zle .vi-kill-eol; _zsh_clip_copy "$CUTBUFFER"; }
function _vi_change_clip()      { zle .vi-change; _zsh_clip_copy "$CUTBUFFER"; }
function _vi_change_eol_clip()  { zle .vi-change-eol; _zsh_clip_copy "$CUTBUFFER"; }
function _vi_put_after_clip()   { local c="$(_zsh_clip_paste)"; [[ -n "$c" ]] && CUTBUFFER="$c"; zle .vi-put-after; }
function _vi_put_before_clip()  { local c="$(_zsh_clip_paste)"; [[ -n "$c" ]] && CUTBUFFER="$c"; zle .vi-put-before; }
function _vi_put_replace_clip() { local c="$(_zsh_clip_paste)"; [[ -n "$c" ]] && CUTBUFFER="$c"; zle .put-replace-selection; }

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

# 4.4 Universal Terminal Keycodes (Kitty / Foot / Ghostty / Tmux)
# Editing & deletion
bindkey -M viins '^?' backward-delete-char
bindkey -M viins '^H' backward-delete-char
bindkey -M viins '^W' backward-kill-word
bindkey -M viins '^U' backward-kill-line
bindkey -M vicmd '^?' vi-backward-char
bindkey -M viins '^[[3~' delete-char
bindkey -M vicmd '^[[3~' vi-delete-char

# Line & word navigation
bindkey -M viins '^A' beginning-of-line
bindkey -M viins '^E' end-of-line
bindkey '^[[H' beginning-of-line
bindkey '^[[F' end-of-line
bindkey '^[OH' beginning-of-line
bindkey '^[OF' end-of-line
bindkey '^[[1;5C' forward-word
bindkey '^[[1;5D' backward-word

# Prefix-filtered history search (Up/Down arrows and j/k in Normal mode)
autoload -Uz up-line-or-beginning-search down-line-or-beginning-search
zle -N up-line-or-beginning-search
zle -N down-line-or-beginning-search
bindkey '^[[A' up-line-or-beginning-search
bindkey '^[[B' down-line-or-beginning-search
bindkey -M vicmd 'k' up-line-or-beginning-search
bindkey -M vicmd 'j' down-line-or-beginning-search

# ------------------------------------------------------------------------------
# 5. ALIASES & UTILITY FUNCTIONS
# ------------------------------------------------------------------------------
# Colorized defaults
alias ls='ls --color=auto --group-directories-first'
alias grep='grep --color=auto'
alias diff='diff --color=auto'

# Safer file operations & helpers
alias cp='cp -iv'
alias mv='mv -iv'
alias rm='rm -I'
alias open='xdg-open >/dev/null 2>&1'
alias reload='source ~/.zshrc && echo "Zsh reloaded successfully."'

# External Niri helper aliases (if present)
if [[ -f ~/.config/niri/scripts/aliases.sh ]]; then
    source ~/.config/niri/scripts/aliases.sh
fi

# Create directory and enter it immediately
function mkcd() {
    mkdir -p "$1" && cd "$1"
}

# ------------------------------------------------------------------------------
# 6. PLUGINS, COMPLETION & PROMPT (STRICT LOAD ORDER)
# ------------------------------------------------------------------------------
ZSH_PLUGIN_DIR="${HOME}/.config/zsh/plugins"

# 6.1 Extra Completions (must prepend to fpath before compinit)
if [[ -d "$ZSH_PLUGIN_DIR/zsh-completions/src" ]]; then
    fpath=("$ZSH_PLUGIN_DIR/zsh-completions/src" $fpath)
fi

# 6.2 Completion System (24h cached compinit)
autoload -Uz compinit
if [[ -n ${ZDOTDIR:-$HOME}/.zcompdump(#qN.mh+24) ]]; then
    compinit -d "${ZDOTDIR:-$HOME}/.zcompdump"
else
    compinit -C
fi

zstyle ':completion:*' menu select
zstyle ':completion:*' list-colors "${(s.:.)LS_COLORS}"
zstyle ':completion:*' matcher-list 'm:{a-zA-Z}={A-Za-z}' 'r:|[._-]=* r:|=*' 'l:|=* r:|=*'
zstyle ':completion:*' use-cache on
zstyle ':completion:*' cache-path "${HOME}/.zcompcache"
zstyle ':completion:*:*:kill:*:processes' list-colors '=(#b) #([0-9]#)*=0=01;31'
zstyle ':completion:*:processes' command "ps -u $USER -o pid,user,comm -w -w"

# 6.3 Prompt (Starship)
if (( $+commands[starship] )); then
    # Prevent recursive wrapping of zle-keymap-select on 'reload'
    if [[ "${widgets[zle-keymap-select]-}" == *"starship"* ]]; then
        zle -D zle-keymap-select 2>/dev/null
        unset __starship_preserved_zle_keymap_select
    fi
    eval "$(starship init zsh)"
fi

# 6.4 FZF Shell Integration (Ctrl+R history, Ctrl+T files, Alt+C cd)
if (( $+commands[fzf] )); then
    export FZF_DEFAULT_OPTS="--height=50% --layout=reverse --border=rounded --color=bg:-1,bg+:#1e2030,fg:#a6adc8,fg+:#cdd6f4,hl:#cba6f7,hl+:#cba6f7,prompt:#89b4fa,pointer:#89b4fa,marker:#a6e3a1,header:#6c7086,border:#45475a,info:#6c7086"
    if (( $+commands[fd] )); then
        export FZF_DEFAULT_COMMAND="fd --type f --hidden --follow --exclude .git"
        export FZF_CTRL_T_COMMAND="$FZF_DEFAULT_COMMAND"
        export FZF_ALT_C_COMMAND="fd --type d --hidden --follow --exclude .git"
    fi
    if (( $+commands[bat] )); then
        export FZF_CTRL_T_OPTS="--preview 'bat --style=numbers --color=always --line-range=:120 {} 2>/dev/null || ls -la {}'"
    fi
    source <(fzf --zsh)
fi

# 6.5 Autosuggestions
export ZSH_AUTOSUGGEST_HIGHLIGHT_STYLE="fg=#6c7086"
export ZSH_AUTOSUGGEST_STRATEGY=(history completion)
if [[ -f "$ZSH_PLUGIN_DIR/zsh-autosuggestions/zsh-autosuggestions.zsh" ]]; then
    source "$ZSH_PLUGIN_DIR/zsh-autosuggestions/zsh-autosuggestions.zsh"
    bindkey '^ ' autosuggest-accept
fi

# 6.6 Syntax Highlighting (must be sourced last among plugins and ZLE widgets)
if [[ -f "$ZSH_PLUGIN_DIR/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh" ]]; then
    source "$ZSH_PLUGIN_DIR/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh"
fi

# ------------------------------------------------------------------------------
# 7. PATH & EXTERNAL TOOL EXPORTS
# Kept at the bottom so newly installed CLI tools naturally append here.
# ------------------------------------------------------------------------------
typeset -U path PATH

path=(
    "$HOME/.local/bin"
    $path
)
export PATH
