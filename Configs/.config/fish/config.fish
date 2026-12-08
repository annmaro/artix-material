# Fish configuration (ported from nixri for Artix + MangoWM)

fish_add_path -m "$HOME/.local/bin"
set -gx SUDO_EDITOR nvim

if status is-interactive
    if string match -q 'foot*' "$TERM"; and test -r "$HOME/.config/foot/osc-colors.sh"
        sh "$HOME/.config/foot/osc-colors.sh"
    end
    bind \ca beginning-of-line
    bind \ce end-of-line
    set -gx FZF_DEFAULT_OPTS "--color=bg+:#504945,bg:#292828,spinner:#d8a657,hl:#ea6962 --color=fg:#ddc7a1,header:#7daea3,info:#d3869b,pointer:#d8a657"
    set -g fish_color_autosuggestion green
    set -g fish_color_error normal

    # Common abbreviations
    abbr -a cls clear
    abbr -a l 'eza -lh --icons=auto'
    abbr -a ls 'eza -1 --icons=auto'
    abbr -a ll 'eza -lha --icons=auto --sort=name --group-directories-first'
    abbr -a tree 'eza --icons=auto --tree'
    abbr -a cp 'cp -iv'
    abbr -a mv 'mv -iv'
    abbr -a rm 'rm -vI'
    abbr -a mkd 'mkdir -pv'
    abbr -a grep 'grep --color=always'
    abbr -a dots 'cd ~/Projects/artix-material'
    abbr -a projects 'cd ~/Projects'
    abbr -a list-windows "mmsg get all-clients | jq '.clients[] | {\"id\": .id, \"app\": (.appid // \"Unknown\"), \"title\": .title}'"
    abbr -a list-monitors "mmsg get all-monitors | jq '.monitors[] | {\"name\": .name, \"active\": .active, \"layout\": .layout_symbol}'"
    abbr -a list-layers "mmsg get all-layers | jq '.layers[] | {\"name\": .name, \"layer\": .layer, \"monitor\": .monitor}'"

    if command -q zoxide
        zoxide init fish | source
    end

    if command -q starship
        starship init fish | source
    end
end

function r --description "Launch rovr and cd into last directory on exit"
    set -l tmp (mktemp -t "rovr-cwd.XXXXXX")
    rovr --cwd-file="$tmp" $argv
    if test -f "$tmp"
        set -l cwd (cat -- "$tmp")
        rm -f -- "$tmp"
        if test -n "$cwd" -a "$cwd" != "$PWD"
            cd -- "$cwd"
        end
    end
end

function surge
    command surge -o (pwd) $argv
end

function dmount --description "Mount a block partition interactively via udisksctl + fzf"
    set -l selection (lsblk -rpo "NAME,SIZE,TYPE,FSTYPE,LABEL,MOUNTPOINT" | \
        awk '$3=="part" && $4!="swap" && $6=="" {print $1, "(" $2, $4, ($5 ? $5 : "no-label") ")"}' | \
        fzf --header="Select partition to mount" --prompt="Mount > " --height=40% --reverse)

    if test -z "$selection"
        echo "No partition selected."
        return 0
    end

    set -l target_device (string split ' ' -- $selection)[1]
    echo "Mounting $target_device..."

    set -l out (udisksctl mount -b "$target_device" 2>&1)
    set -l status_code $status
    echo $out

    if test $status_code -eq 0
        set -l mount_path (string replace -r '.* at (.*?)\.?$' '$1' -- $out)
        if command -q notify-send
            notify-send -u normal -i drive-harddisk "Drive Mounted" "$target_device\n→ $mount_path"
        end
        if test -d "$mount_path"
            cd "$mount_path"
            echo "Opening rovr in: $mount_path"
            rovr "$mount_path"
        end
    else if command -q notify-send
        notify-send -u critical -i dialog-error "Mount Failed" "$out"
    end
end

function dumount --description "Unmount a block partition interactively via udisksctl + fzf"
    set -l selection (lsblk -rpo "NAME,SIZE,TYPE,MOUNTPOINT,LABEL" | \
        awk '$3=="part" && $4!="" && $4!="/" && $4!="/boot" {print $1, "(" $2, $4, ($5 ? $5 : "") ")"}' | \
        fzf --header="Select partition to unmount" --prompt="Unmount > " --height=40% --reverse)

    if test -z "$selection"
        echo "No partition selected."
        return 0
    end

    set -l target_device (string split ' ' -- $selection)[1]
    echo "Unmounting $target_device..."
    udisksctl unmount -b "$target_device"
end
