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

GREETD_CFG_SRC="${CONFIGS_DIR}/etc/greetd/config.toml"
GREETD_PAM_SRC="${CONFIGS_DIR}/etc/pam.d/greetd"
START_MANGO_SRC="${CONFIGS_DIR}/.local/bin/start-mango"
MANGO_DESKTOP_SRC="${CONFIGS_DIR}/usr/share/wayland-sessions/mango.desktop"

for f in "$GREETD_CFG_SRC" "$GREETD_PAM_SRC" "$START_MANGO_SRC" "$MANGO_DESKTOP_SRC"; do
    if [[ ! -f "$f" ]]; then
        print_log -sec "greetd" -stat "err" "missing source file: $f"
        exit 1
    fi
done

run_root() {
    if [[ "$DRY_RUN" -eq 1 ]]; then
        print_log -sec "greetd" -stat "dry-run" "sudo $*"
    elif [[ "$EUID" -eq 0 ]]; then
        "$@"
    else
        sudo "$@"
    fi
}

# 1. Install greetd, greetd-dinit, and sysc-greet-mango (pulls kitty & gslapper)
missing_repo=()
for pkg in greetd greetd-dinit; do
    pacman -Qq "$pkg" >/dev/null 2>&1 || missing_repo+=("$pkg")
done

if [[ ${#missing_repo[@]} -gt 0 ]]; then
    if [[ "$DRY_RUN" -eq 1 ]]; then
        print_log -sec "greetd" -stat "dry-run" "sudo pacman -S --needed ${NOCONFIRM:+$NOCONFIRM }${missing_repo[*]}"
    else
        sudo pacman -S --needed ${NOCONFIRM:+"$NOCONFIRM"} "${missing_repo[@]}"
    fi
fi

if ! pacman -Qq sysc-greet-mango >/dev/null 2>&1; then
    helper="$(detect_aur_helper)"
    if [[ -n "$helper" ]]; then
        if [[ "$DRY_RUN" -eq 1 ]]; then
            print_log -sec "greetd" -stat "dry-run" "$helper -S --needed ${NOCONFIRM:+$NOCONFIRM }sysc-greet-mango"
        else
            "$helper" -S --needed ${NOCONFIRM:+"$NOCONFIRM"} sysc-greet-mango
        fi
    else
        print_log -sec "greetd" -stat "err" "No AUR helper (paru/yay) found to install sysc-greet-mango"
        exit 1
    fi
fi

# 2. Ensure greeter user and runtime/cache directories exist with proper permissions
if ! id greeter >/dev/null 2>&1; then
    run_root useradd -M -d /var/lib/greeter -G video,render,input -s /usr/bin/nologin greeter
else
    run_root usermod -d /var/lib/greeter -aG video,render,input greeter
fi

run_root mkdir -p /var/cache/sysc-greet /var/lib/greeter/Pictures/wallpapers /var/lib/greeter/.cache /var/lib/greeter/.config /var/lib/greeter/.local/state
run_root chown -R greeter:greeter /var/cache/sysc-greet /var/lib/greeter
run_root chmod 755 /var/lib/greeter

# 3. Install /etc/greetd/config.toml (vt = 7) & /etc/pam.d/greetd (system-login -> turnstile + elogind)
run_root install -Dm644 "$GREETD_CFG_SRC" /etc/greetd/config.toml
run_root install -Dm644 "$GREETD_PAM_SRC" /etc/pam.d/greetd

# 4. Install /usr/local/bin/start-mango and /usr/share/wayland-sessions/mango.desktop
run_root install -Dm755 "$START_MANGO_SRC" /usr/local/bin/start-mango
run_root install -Dm644 "$MANGO_DESKTOP_SRC" /usr/share/wayland-sessions/mango.desktop

# 5. Enable greetd (and verify turnstiled/logind) in system dinit boot.d
if [[ "$DRY_RUN" -eq 1 ]]; then
    print_log -sec "greetd" -stat "dry-run" "sudo dinitctl enable greetd"
else
    if [[ -e /etc/dinit.d/greetd ]]; then
        run_root dinitctl enable greetd || run_root ln -sfn ../greetd /etc/dinit.d/boot.d/greetd
        print_log -sec "greetd" -stat "enabled" "greetd dinit service enabled"
    else
        print_log -sec "greetd" -stat "warn" "/etc/dinit.d/greetd not found (is greetd-dinit installed?)"
    fi
fi

print_log -sec "greetd" -stat "ok" "sysc-greet + greetd + MangoWM configured (vt = 7, turnstile via system-login)"
