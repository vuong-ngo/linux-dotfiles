#!/usr/bin/env bash
set -euo pipefail

# --- COLOR DEFINITIONS ---
GREEN='\033[0;32m'
BLUE='\033[0;34m'
YELLOW='\033[1;33m'
NC='\033[0m'

echo -e "${BLUE}====================================================${NC}"
echo -e "${GREEN}      ARCH LINUX HI-FI AUDIO & DSP TOOLKIT         ${NC}"
echo -e "${BLUE}====================================================${NC}\n"

# ------------------------------------------------------------------------------
# AUDIO STACK, EASYEFFECTS & DSP PLUGIN PACKAGES
# ------------------------------------------------------------------------------
AUDIO_PACKAGES=(
    # --- PipeWire Core & Firmware ---
    "pipewire"       # Low-latency audio/video server
    "pipewire-alsa"  # ALSA compatibility layer for PipeWire
    "pipewire-pulse" # PulseAudio compatibility layer (Discord, browsers, games)
    "pipewire-jack"  # JACK compatibility layer
    "wireplumber"    # Session and policy manager for PipeWire
    "sof-firmware"   # Sound Open Firmware for modern Intel laptops
    "alsa-ucm-conf"  # ALSA Use Case Manager profiles
    "alsa-utils"     # ALSA mixer & diagnostics (alsamixer, amixer)
    "pavucontrol"    # GUI volume & Bluetooth profile manager

    # --- EasyEffects 8 & DSP Plugins ---
    "easyeffects"          # PipeWire audio effects processor (EQ, Bass, Mic DSP)
    "lsp-plugins-lv2"      # Parametric Equalizer, Compressor, Filter, Limiter
    "calf"                 # Bass Enhancer, Exciter, Stereo Tools
    "zam-plugins-lv2"      # Maximizer
    "mda.lv2"              # Bass Loudness
    "deepfilternet-ladspa" # Deep-learning microphone noise suppression
    "rnnoise"              # Lightweight neural microphone noise suppression
)

# ------------------------------------------------------------------------------
# EXECUTE INSTALLATION
# ------------------------------------------------------------------------------
echo -e "${YELLOW}[1/2] Installing PipeWire, EasyEffects 8, and DSP plugins...${NC}"
sudo pacman -S --needed --noconfirm "${AUDIO_PACKAGES[@]}"

# ------------------------------------------------------------------------------
# COMPLETION
# ------------------------------------------------------------------------------
echo -e "\n${BLUE}====================================================${NC}"
echo -e "${GREEN}[2/2] ✅ AUDIO PACKAGES INSTALLED SUCCESSFULLY!${NC}"
echo -e "${BLUE}====================================================${NC}"
