#!/usr/bin/env bash
set -euo pipefail

# --- COLOR DEFINITIONS ---
BLUE='\033[0;34m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m'

echo -e "${BLUE}====================================================${NC}"
echo -e "${GREEN}           ZSH & CLI AUTO-INSTALLER (ARCH)          ${NC}"
echo -e "${BLUE}====================================================${NC}\n"

# ------------------------------------------------------------------------------
# STEP 1: Install core shell & CLI dependencies
# ------------------------------------------------------------------------------
echo -e "${YELLOW}[1/3] Installing packages: zsh, starship, tmux, fzf, fd, bat, ripgrep, git...${NC}"
sudo pacman -S --needed --noconfirm \
    zsh starship tmux fzf fd bat ripgrep git curl wget less tree gawk

# ------------------------------------------------------------------------------
# STEP 2: Set Zsh as default shell (if not already)
# ------------------------------------------------------------------------------
echo -e "${YELLOW}[2/3] Checking default login shell...${NC}"
ZSH_BIN="$(command -v zsh)"
if [[ "${SHELL:-}" != "$ZSH_BIN" ]]; then
    chsh -s "$ZSH_BIN"
else
    echo "Default shell is already $ZSH_BIN."
fi

# ------------------------------------------------------------------------------
# STEP 3: Install or update Zsh plugins (idempotent)
# ------------------------------------------------------------------------------
echo -e "${YELLOW}[3/3] Syncing Zsh plugins into ~/.config/zsh/plugins...${NC}"
ZSH_PLUGIN_DIR="${HOME}/.config/zsh/plugins"
mkdir -p "$ZSH_PLUGIN_DIR"

sync_plugin() {
    local repo="$1"
    local dest="${ZSH_PLUGIN_DIR}/$2"
    if [[ -d "$dest/.git" ]]; then
        git -C "$dest" pull --ff-only
    else
        git clone --depth=1 "$repo" "$dest"
    fi
}

sync_plugin "https://github.com/zsh-users/zsh-autosuggestions.git" "zsh-autosuggestions"
sync_plugin "https://github.com/zsh-users/zsh-completions.git" "zsh-completions"
sync_plugin "https://github.com/zsh-users/zsh-syntax-highlighting.git" "zsh-syntax-highlighting"

echo -e "\n${GREEN}[OK] Zsh environment is ready.${NC}"
echo -e "${YELLOW}Log out and log back in if the default login shell was changed.${NC}"
