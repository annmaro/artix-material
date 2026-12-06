#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=./global_fn.sh
source "${SCRIPT_DIR}/global_fn.sh"

MODE="link"   # default: symlink so ~/.config edits stay synced with repo
DRY_RUN=0
MANIFEST="${SCRIPT_DIR}/restore_cfg.psv"
BACKUP_ROOT="${HOME}/.config/artix-backups/$(date +%Y%m%d_%H%M%S)"

usage() {
    cat <<EOF
Usage: $(basename "$0") [OPTIONS]

Deploy Configs/ into \$HOME using ${MANIFEST##*/}.

Options:
  -l, --link      Symlink files/directories from Configs/ (default)
  -c, --copy      Copy files honoring P/S/O flags with backups (HyDE style)
  -t, --test      Dry-run (print actions without modifying \$HOME)
  -h, --help      Show this help message
EOF
}

while [[ $# -gt 0 ]]; do
    case "$1" in
        -l|--link) MODE="link"; shift ;;
        -c|--copy) MODE="copy"; shift ;;
        -t|--test) DRY_RUN=1; shift ;;
        -h|--help) usage; exit 0 ;;
        *) echo "Unknown option: $1" >&2; usage >&2; exit 1 ;;
    esac
done

backup_path() {
    local target="$1"
    local rel="${target#"$HOME/"}"
    local dest="${BACKUP_ROOT}/${rel}"
    if [[ "$DRY_RUN" -eq 1 ]]; then
        print_log -sec "backup" -stat "dry-run" "${target} -> ${dest}"
        return 0
    fi
    mkdir -p "$(dirname "$dest")"
    mv "$target" "$dest"
    print_log -sec "backup" -stat "moved" "${target} -> ${dest}"
}

deploy_item() {
    local flag="$1" src="$2" dst="$3"

    if [[ ! -e "$src" && ! -L "$src" ]]; then
        print_log -sec "restore" -stat "skip" "missing source: $src"
        return 0
    fi

    if [[ "$MODE" == "link" ]]; then
        if [[ "$flag" == "P" && -e "$dst" && ! -L "$dst" ]]; then
            print_log -sec "restore" -stat "preserve" "$dst (exists as regular file/dir; use --copy or remove to symlink)"
            return 0
        fi
        if [[ -L "$dst" && "$(readlink "$dst")" == "$src" ]]; then
            print_log -sec "restore" -stat "ok" "$dst -> $src"
            return 0
        fi
        if [[ -e "$dst" || -L "$dst" ]]; then
            if [[ -L "$dst" ]]; then
                [[ "$DRY_RUN" -eq 1 ]] || rm -f "$dst"
            else
                backup_path "$dst"
            fi
        fi
        if [[ "$DRY_RUN" -eq 1 ]]; then
            print_log -sec "link" -stat "dry-run" "$dst -> $src"
        else
            mkdir -p "$(dirname "$dst")"
            ln -sfn "$src" "$dst"
            print_log -sec "link" -stat "linked" "$dst -> $src"
        fi
        return 0
    fi

    # Copy mode (HyDE P/S/O semantics)
    case "$flag" in
        P)
            if [[ -e "$dst" ]]; then
                print_log -sec "copy" -stat "preserve" "$dst"
                return 0
            fi
            ;;
        S|O)
            if [[ -e "$dst" || -L "$dst" ]]; then
                backup_path "$dst"
            fi
            ;;
    esac

    if [[ "$DRY_RUN" -eq 1 ]]; then
        print_log -sec "copy" -stat "dry-run" "$src -> $dst"
    else
        mkdir -p "$(dirname "$dst")"
        cp -a "$src" "$dst"
        print_log -sec "copy" -stat "copied" "$src -> $dst"
    fi
}

while IFS='|' read -r flag target_dir items _deps; do
    [[ -z "${flag// }" || "$flag" =~ ^[[:space:]]*# ]] && continue

    resolved_dir="$(expand_target_vars "$target_dir")"
    rel_dir="${resolved_dir#"$HOME/"}"
    if [[ "$rel_dir" == "$resolved_dir" ]]; then
        print_log -sec "restore" -stat "skip" "target outside \$HOME: $resolved_dir"
        continue
    fi

    for item in $items; do
        src="${CONFIGS_DIR}/${rel_dir}/${item}"
        dst="${resolved_dir}/${item}"
        deploy_item "$flag" "$src" "$dst"
    done
done < "$MANIFEST"

# Ensure local bin scripts are executable
if [[ -d "${CONFIGS_DIR}/.local/bin" ]]; then
    if [[ "$DRY_RUN" -eq 0 ]]; then
        chmod +x "${CONFIGS_DIR}/.local/bin/"* 2>/dev/null || true
    fi
fi
