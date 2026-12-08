#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=./global_fn.sh
source "${SCRIPT_DIR}/global_fn.sh"

DO_INSTALL=0
DO_RESTORE=0
DO_SERVICES=0
DO_DASHQ=0
DO_GREETD=0
DO_PIHOLE=0
RESTORE_MODE="--link"
DRY_RUN=0
NOCONFIRM=""

show_help() {
    cat <<EOF
Usage: $(basename "$0") [OPTIONS]

Artix + MangoWM + dashq installer (HyDE-inspired).

Options:
  -i, --install     Install packages from Scripts/pkg_core.lst & pkg_extra.lst
  -d, --defaults    Pass --noconfirm to package manager
  -r, --restore     Deploy Configs/ into \$HOME (symlink mode by default)
  -c, --copy        Use HyDE-style copy-with-backup mode for --restore
  -q, --dashq       Clone/link ~/Projects/dashq to ~/.config/quickshell/dashq
  -s, --services    Enable Artix user dinit services (dbus, pipewire, wireplumber, rmpd, syncthing, surge)
  -g, --greetd      Configure system greetd + sysc-greet-mango + turnstile + mango.desktop (uses sudo)
  -p, --pihole      Configure Docker + Pi-hole container & custom dnsmasq records (uses sudo)
  -t, --test        Dry-run (no filesystem or package changes)
  -h, --help        Show this help message

If no action flags are provided, runs: --install --restore --dashq --services
EOF
}

while [[ $# -gt 0 ]]; do
    case "$1" in
        -i|--install) DO_INSTALL=1; shift ;;
        -d|--defaults) DO_INSTALL=1; NOCONFIRM="--noconfirm"; shift ;;
        -r|--restore) DO_RESTORE=1; shift ;;
        -c|--copy) RESTORE_MODE="--copy"; shift ;;
        -q|--dashq) DO_DASHQ=1; shift ;;
        -s|--services) DO_SERVICES=1; shift ;;
        -g|--greetd) DO_GREETD=1; shift ;;
        -p|--pihole) DO_PIHOLE=1; shift ;;
        -t|--test) DRY_RUN=1; shift ;;
        -h|--help) show_help; exit 0 ;;
        *) echo "Unknown option: $1" >&2; show_help >&2; exit 1 ;;
    esac
done

if [[ "$DO_INSTALL" -eq 0 && "$DO_RESTORE" -eq 0 && "$DO_SERVICES" -eq 0 && "$DO_DASHQ" -eq 0 && "$DO_GREETD" -eq 0 && "$DO_PIHOLE" -eq 0 ]]; then
    DO_INSTALL=1
    DO_RESTORE=1
    DO_DASHQ=1
    DO_SERVICES=1
fi

install_packages() {
    local helper pkgs=() repo_pkgs=() aur_pkgs=() line
    helper="$(detect_aur_helper)"

    for list in "${SCRIPT_DIR}/pkg_core.lst" "${SCRIPT_DIR}/pkg_extra.lst"; do
        [[ -f "$list" ]] || continue
        while IFS= read -r line; do
            line="${line%%#*}"
            line="${line// /}"
            [[ -z "$line" ]] && continue
            pkgs+=("$line")
        done < "$list"
    done

    for p in "${pkgs[@]}"; do
        if pacman -Si "$p" >/dev/null 2>&1; then
            repo_pkgs+=("$p")
        else
            aur_pkgs+=("$p")
        fi
    done

    if [[ "$DRY_RUN" -eq 1 ]]; then
        print_log -sec "pkg" -stat "dry-run" "repo packages (${#repo_pkgs[@]}): ${repo_pkgs[*]}"
        print_log -sec "pkg" -stat "dry-run" "AUR packages (${#aur_pkgs[@]}): ${aur_pkgs[*]}"
        return 0
    fi

    if [[ ${#repo_pkgs[@]} -gt 0 ]]; then
        sudo pacman -S --needed ${NOCONFIRM:+"$NOCONFIRM"} "${repo_pkgs[@]}"
    fi
    if [[ ${#aur_pkgs[@]} -gt 0 ]]; then
        if [[ -n "$helper" ]]; then
            "$helper" -S --needed ${NOCONFIRM:+"$NOCONFIRM"} "${aur_pkgs[@]}"
        else
            print_log -sec "pkg" -stat "warn" "No AUR helper (paru/yay) found for: ${aur_pkgs[*]}"
        fi
    fi
}

setup_dashq() {
    local dashq_dir="${HOME}/Projects/dashq"
    if [[ ! -d "$dashq_dir" && -d "${HOME}/dashq" ]]; then
        dashq_dir="${HOME}/dashq"
    fi
    if [[ ! -d "$dashq_dir" ]]; then
        if [[ "$DRY_RUN" -eq 1 ]]; then
            print_log -sec "dashq" -stat "dry-run" "git clone https://github.com/annmaro/dashq.git $dashq_dir"
            return 0
        fi
        mkdir -p "$(dirname "$dashq_dir")"
        git clone https://github.com/annmaro/dashq.git "$dashq_dir"
    fi
    if [[ -x "${dashq_dir}/install.sh" ]]; then
        if [[ "$DRY_RUN" -eq 1 ]]; then
            print_log -sec "dashq" -stat "dry-run" "run ${dashq_dir}/install.sh"
        else
            bash "${dashq_dir}/install.sh"
        fi
    fi
}

setup_default_shell() {
    local fish_bin current_shell
    fish_bin="$(command -v fish || true)"
    [[ -n "$fish_bin" ]] || return 0

    current_shell="$(getent passwd "$USER" | cut -d: -f7)"
    if [[ "$current_shell" == "$fish_bin" ]]; then
        print_log -sec "shell" -stat "ok" "default shell already $fish_bin"
        return 0
    fi

    if [[ "$DRY_RUN" -eq 1 ]]; then
        print_log -sec "shell" -stat "dry-run" "chsh -s $fish_bin $USER"
        return 0
    fi

    if chsh -s "$fish_bin" "$USER" 2>/dev/null || sudo chsh -s "$fish_bin" "$USER"; then
        print_log -sec "shell" -stat "ok" "default shell set to $fish_bin"
    else
        print_log -sec "shell" -stat "warn" "failed to set default shell to $fish_bin"
    fi
}

if [[ "$DO_INSTALL" -eq 1 ]]; then
    install_packages
fi

if [[ "$DO_DASHQ" -eq 1 ]]; then
    setup_dashq
fi

if [[ "$DO_RESTORE" -eq 1 ]]; then
    args=("$RESTORE_MODE")
    [[ "$DRY_RUN" -eq 1 ]] && args+=(--test)
    bash "${SCRIPT_DIR}/restore_cfg.sh" "${args[@]}"
    setup_default_shell
fi

if [[ "$DO_SERVICES" -eq 1 ]]; then
    args=()
    [[ "$DRY_RUN" -eq 1 ]] && args+=(--test)
    bash "${SCRIPT_DIR}/restore_svc.sh" "${args[@]}"
fi

if [[ "$DO_GREETD" -eq 1 ]]; then
    args=()
    [[ "$DRY_RUN" -eq 1 ]] && args+=(--test)
    [[ -n "$NOCONFIRM" ]] && args+=(--noconfirm)
    bash "${SCRIPT_DIR}/setup_greetd.sh" "${args[@]}"
fi

if [[ "$DO_PIHOLE" -eq 1 ]]; then
    args=()
    [[ "$DRY_RUN" -eq 1 ]] && args+=(--test)
    [[ -n "$NOCONFIRM" ]] && args+=(--noconfirm)
    bash "${SCRIPT_DIR}/setup_pihole.sh" "${args[@]}"
fi
