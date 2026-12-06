#!/usr/bin/env bash
# Shared logging and helper functions for Artix dotfiles scripts (HyDE-inspired)

set -euo pipefail

ARTIX_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
export ARTIX_ROOT
export CONFIGS_DIR="${ARTIX_ROOT}/Configs"
export SCRIPTS_DIR="${ARTIX_ROOT}/Scripts"
export SOURCE_DIR="${ARTIX_ROOT}/Source"

print_log() {
    local sec="" stat="" msg=""
    while [[ $# -gt 0 ]]; do
        case "$1" in
            -sec) sec="${2:-}"; shift 2 ;;
            -stat) stat="${2:-}"; shift 2 ;;
            *) msg="${msg:+$msg }$1"; shift ;;
        esac
    done
    printf '[%s] %s%s\n' "${sec:-artix}" "${stat:+${stat}: }" "${msg}"
}

pkg_installed() {
    local pkg="$1"
    pacman -Qi "$pkg" >/dev/null 2>&1
}

detect_aur_helper() {
    if command -v paru >/dev/null 2>&1; then
        echo "paru"
    elif command -v yay >/dev/null 2>&1; then
        echo "yay"
    else
        echo ""
    fi
}

expand_target_vars() {
    local input="$1"
    input="${input//\$\{HOME\}/$HOME}"
    input="${input//\$HOME/$HOME}"
    input="${input//\$\{XDG_CONFIG_HOME\}/${XDG_CONFIG_HOME:-$HOME/.config}}"
    input="${input//\$\{XDG_DATA_HOME\}/${XDG_DATA_HOME:-$HOME/.local/share}}"
    input="${input//\$\{XDG_STATE_HOME\}/${XDG_STATE_HOME:-$HOME/.local/state}}"
    printf '%s\n' "$input"
}
