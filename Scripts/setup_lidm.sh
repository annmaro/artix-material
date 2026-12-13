#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=./global_fn.sh
source "${SCRIPT_DIR}/global_fn.sh"

DRY_RUN=0
NOCONFIRM=""
for arg in "$@"; do
    case "$arg" in
        -t|--test) DRY_RUN=1 ;;
        -d|--defaults|--noconfirm) NOCONFIRM="--noconfirm" ;;
    esac
done

LIDM_CFG_SRC="${CONFIGS_DIR}/etc/lidm.ini"
START_MANGO_SRC="${CONFIGS_DIR}/.local/bin/start-mango"
MANGO_DESKTOP_SRC="${CONFIGS_DIR}/usr/share/wayland-sessions/mango.desktop"

for f in "$LIDM_CFG_SRC" "$START_MANGO_SRC" "$MANGO_DESKTOP_SRC"; do
    if [[ ! -f "$f" ]]; then
        print_log -sec "lidm" -stat "err" "missing source file: $f"
        exit 1
    fi
done

run_root() {
    if [[ "$DRY_RUN" -eq 1 ]]; then
        print_log -sec "lidm" -stat "dry-run" "sudo $*"
    elif [[ "$EUID" -eq 0 ]]; then
        "$@"
    else
        sudo "$@"
    fi
}

# 1. Disable and remove greetd / sysc-greet-mango if present
if [[ -e /etc/dinit.d/boot.d/greetd ]]; then
    run_root dinitctl disable greetd || run_root rm -f /etc/dinit.d/boot.d/greetd
    print_log -sec "lidm" -stat "ok" "disabled greetd dinit service"
fi

old_pkgs=()
for pkg in sysc-greet-mango greetd-agreety greetd-dinit greetd; do
    pacman -Qq "$pkg" >/dev/null 2>&1 && old_pkgs+=("$pkg")
done

if [[ ${#old_pkgs[@]} -gt 0 ]]; then
    if [[ "$DRY_RUN" -eq 1 ]]; then
        print_log -sec "lidm" -stat "dry-run" "sudo pacman -Rns ${NOCONFIRM:+$NOCONFIRM }${old_pkgs[*]}"
    else
        run_root pacman -Rns ${NOCONFIRM:+"$NOCONFIRM"} "${old_pkgs[@]}"
        print_log -sec "lidm" -stat "ok" "removed legacy greeter packages: ${old_pkgs[*]}"
    fi
fi

# 2. Install lidm and lidm-dinit from AUR
missing_aur=()
for pkg in lidm lidm-dinit; do
    pacman -Qq "$pkg" >/dev/null 2>&1 || missing_aur+=("$pkg")
done

if [[ ${#missing_aur[@]} -gt 0 ]]; then
    helper="$(detect_aur_helper)"
    if [[ -n "$helper" ]]; then
        if [[ "$DRY_RUN" -eq 1 ]]; then
            print_log -sec "lidm" -stat "dry-run" "$helper -S --needed ${NOCONFIRM:+$NOCONFIRM }${missing_aur[*]}"
        else
            "$helper" -S --needed ${NOCONFIRM:+"$NOCONFIRM"} "${missing_aur[@]}"
        fi
    else
        print_log -sec "lidm" -stat "err" "No AUR helper (paru/yay) found to install: ${missing_aur[*]}"
        exit 1
    fi
fi

# 3. Install /etc/lidm.ini
run_root install -Dm644 "$LIDM_CFG_SRC" /etc/lidm.ini

# 4. Install /usr/local/bin/start-mango and /usr/share/wayland-sessions/mango.desktop
run_root install -Dm755 "$START_MANGO_SRC" /usr/local/bin/start-mango
run_root install -Dm644 "$MANGO_DESKTOP_SRC" /usr/share/wayland-sessions/mango.desktop

# 5. Enable lidm in system dinit boot.d (tty7 via agetty)
if [[ "$DRY_RUN" -eq 1 ]]; then
    print_log -sec "lidm" -stat "dry-run" "sudo dinitctl enable lidm"
else
    if [[ -e /etc/dinit.d/lidm ]]; then
        run_root dinitctl enable lidm || run_root ln -sfn ../lidm /etc/dinit.d/boot.d/lidm
        print_log -sec "lidm" -stat "enabled" "lidm dinit service enabled"
    else
        print_log -sec "lidm" -stat "warn" "/etc/dinit.d/lidm not found (is lidm-dinit installed?)"
    fi
fi

print_log -sec "lidm" -stat "ok" "LiDM + MangoWM configured (tty7, turnstile via login/system-login)"
