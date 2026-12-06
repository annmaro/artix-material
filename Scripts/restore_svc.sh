#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=./global_fn.sh
source "${SCRIPT_DIR}/global_fn.sh"

DRY_RUN=0
if [[ "${1:-}" == "-t" || "${1:-}" == "--test" ]]; then
    DRY_RUN=1
fi

SERVICES=(dbus pipewire pipewire-pulse wireplumber)
USER_DINIT_DIR="${XDG_CONFIG_HOME:-$HOME/.config}/dinit.d"
BOOT_D="${USER_DINIT_DIR}/boot.d"

if ! command -v dinitctl >/dev/null 2>&1; then
    print_log -sec "services" -stat "warn" "dinitctl not found; skipping service activation"
    exit 0
fi

for svc in "${SERVICES[@]}"; do
    src="/etc/dinit.d/user/${svc}"
    dst="${BOOT_D}/${svc}"
    if [[ ! -e "$src" ]]; then
        print_log -sec "services" -stat "skip" "missing system user service: $src"
        continue
    fi
    if [[ "$DRY_RUN" -eq 1 ]]; then
        print_log -sec "services" -stat "dry-run" "enable user dinit service: $svc ($dst -> $src)"
    else
        mkdir -p "$BOOT_D"
        ln -sfn "$src" "$dst"
        print_log -sec "services" -stat "enabled" "$svc"
    fi
done
