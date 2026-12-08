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

CUSTOM_RECORDS_SRC="${CONFIGS_DIR}/etc/pihole/dnsmasq.d/05-custom-records.conf"
ENV_EXAMPLE_SRC="${CONFIGS_DIR}/etc/pihole/pihole.env.example"

for f in "$CUSTOM_RECORDS_SRC" "$ENV_EXAMPLE_SRC"; do
    if [[ ! -f "$f" ]]; then
        print_log -sec "pihole" -stat "err" "missing source file: $f"
        exit 1
    fi
done

run_root() {
    if [[ "$DRY_RUN" -eq 1 ]]; then
        print_log -sec "pihole" -stat "dry-run" "sudo $*"
    elif [[ "$EUID" -eq 0 ]]; then
        "$@"
    else
        sudo "$@"
    fi
}

run_docker() {
    if [[ "$DRY_RUN" -eq 1 ]]; then
        print_log -sec "pihole" -stat "dry-run" "docker $*"
    elif docker info >/dev/null 2>&1; then
        docker "$@"
    else
        sudo docker "$@"
    fi
}

# 1. Install docker and docker-dinit if missing
missing_pkgs=()
for pkg in docker docker-dinit; do
    pacman -Qq "$pkg" >/dev/null 2>&1 || missing_pkgs+=("$pkg")
done

if [[ ${#missing_pkgs[@]} -gt 0 ]]; then
    if [[ "$DRY_RUN" -eq 1 ]]; then
        print_log -sec "pihole" -stat "dry-run" "sudo pacman -S --needed ${NOCONFIRM:+$NOCONFIRM }${missing_pkgs[*]}"
    else
        sudo pacman -S --needed ${NOCONFIRM:+"$NOCONFIRM"} "${missing_pkgs[@]}"
    fi
fi

# 2. Ensure user is in docker group and dockerd dinit service is enabled/running
if ! id -nG "$USER" | tr ' ' '\n' | grep -qx docker; then
    run_root usermod -aG docker "$USER"
fi

if [[ "$DRY_RUN" -eq 1 ]]; then
    print_log -sec "pihole" -stat "dry-run" "sudo dinitctl enable dockerd && sudo dinitctl start dockerd"
else
    if [[ -e /etc/dinit.d/dockerd ]]; then
        run_root dinitctl enable dockerd || run_root ln -sfn ../dockerd /etc/dinit.d/boot.d/dockerd
        run_root dinitctl start dockerd || true
        print_log -sec "pihole" -stat "enabled" "dockerd dinit service enabled"
    else
        print_log -sec "pihole" -stat "err" "/etc/dinit.d/dockerd not found (is docker-dinit installed?)"
        exit 1
    fi
fi

# 3. Create persistent directories & deploy declarative dnsmasq records (from nixri)
run_root mkdir -p /var/lib/pihole/pihole /var/lib/pihole/dnsmasq.d
run_root install -Dm644 "$CUSTOM_RECORDS_SRC" /var/lib/pihole/dnsmasq.d/05-custom-records.conf

# 4. Resolve Pi-hole environment file (agenix path from nixri, or /etc/pihole/pihole.env)
ENV_FILE=""
if [[ -f "${HOME}/.config/agenix/pihole_env" ]]; then
    ENV_FILE="${HOME}/.config/agenix/pihole_env"
    print_log -sec "pihole" -stat "ok" "using agenix env file: $ENV_FILE"
elif [[ -f /etc/pihole/pihole.env ]]; then
    ENV_FILE="/etc/pihole/pihole.env"
    print_log -sec "pihole" -stat "ok" "using env file: $ENV_FILE"
else
    ENV_FILE="/etc/pihole/pihole.env"
    run_root install -Dm600 "$ENV_EXAMPLE_SRC" "$ENV_FILE"
    print_log -sec "pihole" -stat "warn" "created $ENV_FILE from template; set FTLCONF_webserver_api_password there if needed"
fi

# 5. Pull and recreate the Pi-hole container matching nixri/modules/nixos/services/pihole.nix
run_docker pull pihole/pihole:latest
if [[ "$DRY_RUN" -eq 1 ]]; then
    print_log -sec "pihole" -stat "dry-run" "docker rm -f pihole (if existing)"
else
    run_docker rm -f pihole >/dev/null 2>&1 || true
fi

run_docker run -d \
    --name pihole \
    --restart unless-stopped \
    --cap-add=NET_ADMIN \
    --network=host \
    -e TZ=UTC \
    -e FTLCONF_dns_listeningMode=NONE \
    -e FTLCONF_misc_etc_dnsmasq_d=true \
    --env-file "$ENV_FILE" \
    -v /var/lib/pihole/pihole:/etc/pihole \
    -v /var/lib/pihole/dnsmasq.d:/etc/dnsmasq.d \
    pihole/pihole:latest

print_log -sec "pihole" -stat "ok" "Pi-hole container configured (network=host, NET_ADMIN, custom records in /var/lib/pihole/dnsmasq.d)"
print_log -sec "pihole" -stat "info" "If a firewall is active, allow TCP 53, 80 and UDP 53"
