# Artix Dotfiles (MangoWM + dashq + Matugen)

> **Status:** Work in progress — actively iterating on stability and app coverage.

Personal Wayland desktop configuration for **Artix Linux** (`dinit` + `turnstile`) built around **MangoWM**, **sysc-greet** (`greetd`), **dashq** ([annmaro/dashq](https://github.com/annmaro/dashq)), and a **HyDE-inspired** dynamic theming & layout workflow powered by **Matugen**.

## Repository Structure

```text
.
├── Configs/
│   ├── .config/              # Symlinked into ~/.config via Scripts/restore_cfg.sh
│   │   ├── mango/            # MangoWM compositor config
│   │   ├── dashq/            # dashq config.json + HyDE-repurposed layout presets
│   │   ├── matugen/          # Matugen config.toml + templates for installed apps
│   │   ├── foot/ fuzzel/     # Terminal & launcher configs
│   │   ├── fnott/            # Notification daemon
│   │   ├── fish/ git/        # Fish shell & Git configuration
│   │   ├── btop/ cava/       # System monitor & audio visualizer
│   │   ├── rmpc/ rmpd/       # Music client + daemon
│   │   ├── mpv/ yt-x/ cliamp/# Media player, YouTube TUI & podcast player
│   │   ├── gtk-3.0/ gtk-4.0/ # GTK theming & dark/light mode sync
│   │   ├── waytrogen/        # Wallpaper manager
│   │   └── dinit.d/          # User dinit services (dbus, pipewire, wireplumber, rmpd, syncthing, surge)
│   ├── etc/                  # System greetd, PAM & pihole configs
│   ├── usr/share/wayland-sessions/ # mango.desktop launching start-mango
│   └── .local/bin/           # start-mango, mango-autostart, theme-ctl, fuzzel-logout, etc.
├── Scripts/
│   ├── install.sh            # Main installer (packages, dashq, restore, dinit, greetd, pihole)
│   ├── setup_greetd.sh       # Installs/configures greetd + sysc-greet-mango + turnstile
│   ├── setup_pihole.sh       # Installs/configures Docker + Pi-hole container & dnsmasq records
│   ├── restore_cfg.sh        # Symlink (default) or copy-with-backup (--copy)
│   ├── restore_cfg.psv       # Pipe-separated manifest (HyDE format)
│   ├── restore_svc.sh        # Enables Artix user dinit services
│   ├── pkg_core.lst          # Core Artix packages
│   └── pkg_extra.lst         # Extra installed app packages
└── Source/
    ├── assets/
    └── themes/               # Static theme presets (catppuccin-mocha, gruvbox-dark, tokyo-night, catppuccin-latte)
```

## Bar Layouts (`dashq`)

`dashq` stays a separate repository (`~/Projects/dashq`) and includes all HyDE Waybar layout styles (`full`, `islands`, `dock`, `macos`), 10 group shapes (`pill`, `pill-left`, `pill-right`, `pill-up`, `pill-down`, `pill-in`, `pill-out`, `leaf`, `leaf-inverse`, `square`), and border/transparency variants in `Configs/.config/dashq/layouts/`:

- `default` — Full-width status bar
- `hyde-classic` — Multi-pill floating islands (`hyprdots/01` & `04`)
- `hyde-02-sysinfo` — 6-island hardware monitor split (`hyprdots/02`)
- `hyde-03-split` — Workspaces left, interactive taskbar center, 4-island right (`hyprdots/03` & `11`)
- `hyde-07-media` — Controls/media left, clock center, tray/system right (`hyprdots/07`–`09`)
- `hyde-dock` — Centered 5-island top dock (`hyprdots/10`)
- `hyde-12-mpris` — Taskbar+music left, clock center, controls+system right (`hyprdots/12`–`14`)
- `hyde-15-cava` — Compact 3-island media layout (`hyprdots/15`)
- `hyde-minimal` — 3-island minimal pill bar (`hyprdots/16`–`17`)
- `hyde-bottom` — Bottom-anchored `pill-in` islands with upward popups
- `khing-leaf` — Asymmetric `leaf-inverse` + `pill-in` + `leaf` islands (`khing`)
- `macos-menu` — Thin menu bar with File/Term/View/Help actions (`macos`)

Switch layouts live via `Mod+Alt+B`, the `BarPresetWidget` popup, `qs -c dashq ipc call bar ...`, or:

```bash
theme-ctl bar <preset|next|prev|menu>
```

## Dynamic Theming (`theme-ctl` + Matugen)

`theme-ctl` mirrors HyDE's 4-mode + color-profile workflow (`wallbash.sh` / `wallbashtoggle.sh` / `theme.switch.sh`) on top of `matugen`:

```bash
theme-ctl mode auto|dark|light|theme|next|menu
theme-ctl profile default|vibrant|pastel|mono|expressive|fidelity|neutral|next|menu
theme-ctl contrast <float>   # -1.0 .. 1.0
theme-ctl theme <name>|next|menu
theme-ctl wallpaper next|prev|random|menu
theme-ctl status
```

- **`auto`:** Uses ImageMagick brightness analysis on the active wallpaper (including video frames via `ffmpegthumbnailer`) to choose dark or light mode.
- **`dark` / `light`:** Forces Matugen dark/light palette extraction from the wallpaper.
- **`profile`:** Maps HyDE color profiles (`default`, `vibrant`, `pastel`, `mono`, etc.) to Matugen `--type` schemes (`scheme-tonal-spot`, `scheme-vibrant`, `scheme-fruit-salad`, `scheme-monochrome`, etc.).
- **`theme`:** Applies any of the 12 HyDE custom themes in `Source/themes/` (`catppuccin-mocha`, `catppuccin-latte`, `rose-pine`, `tokyo-night`, `material-sakura`, `graphite-mono`, `decay-green`, `edge-runner`, `frosted-glass`, `gruvbox-retro`, `synth-wave`, `nordic-blue`, plus `gruvbox-dark`).
- Updates `dashq` (`MatugenColors.qml`, light & dark contrast-aware), `mango` (`colors.conf`), `foot` (live PTY OSC), `fuzzel`, `fnott`, `gtk-3.0`/`gtk-4.0`, `btop`, `cava`, `rovr`, `fastfetch`, `rmpc`, and `antigravity`.

## Installation

### 1. Prerequisites

On a fresh **Artix Linux (`dinit`)** system, install `git`, `base-devel`, and an AUR helper (`paru` or `yay`) so AUR packages in `Scripts/pkg_core.lst` and `Scripts/pkg_extra.lst` (such as `mangowm-git`, `quickshell-git`, `sysc-greet-mango`, `gslapper`, `waytrogen-bin`, and `matugen-bin`) can be installed:

```bash
sudo pacman -S --needed git base-devel
# Also install paru or yay before running the full installer
```

### 2. Clone the Repository

```bash
git clone https://github.com/annmaro/artix-material.git ~/Projects/artix-material
cd ~/Projects/artix-material
```

### 3. Dry-Run (Recommended First)

Preview package detection, `dashq` setup, symlink targets, backups, and `dinit` service actions without making any changes:

```bash
./Scripts/install.sh --test
```

### 4. Run the Installer

Run the full installation (installs packages, clones/links `~/dashq`, symlinks `Configs/` into `$HOME`, and enables user `dinit` services):

```bash
./Scripts/install.sh
```

Or run individual stages as needed:

```bash
./Scripts/install.sh --install    # -i: install packages from pkg_core.lst & pkg_extra.lst
./Scripts/install.sh --dashq      # -q: clone/link ~/Projects/dashq -> ~/.config/quickshell/dashq
./Scripts/install.sh --restore    # -r: symlink Configs/ into $HOME (backs up existing files)
./Scripts/install.sh --services   # -s: enable user dinit services (dbus, pipewire, wireplumber, rmpd, syncthing, surge)
./Scripts/install.sh --greetd     # -g: configure greetd + sysc-greet-mango + turnstile + mango.desktop (sudo)
./Scripts/install.sh --pihole     # -p: configure Docker + Pi-hole container & dnsmasq records (sudo)
./Scripts/restore_cfg.sh --copy   # copy files with P/S/O flags instead of symlinking
```

> **Note:** Existing non-symlink files at target paths are backed up automatically under `~/.config/artix-backups/<timestamp>/`.

### 5. Generate Initial Theme Files

Generated Matugen files (`colors.toml`, `colors.ini`, `fnott.ini`, `MatugenColors.qml`, etc.) are excluded in `.gitignore`. Generate them once after restoring:

```bash
export PATH="$HOME/.local/bin:$PATH"

# Apply a built-in static palette preset:
theme-ctl theme catppuccin-mocha

# Or generate colors from a wallpaper in ~/Pictures/Wallpapers:
theme-ctl wallpaper random
```

### 6. Post-Install & Machine-Specific Notes

- **PATH:** Ensure `~/.local/bin` is in your shell `PATH` so `start-mango`, `mango-autostart`, `theme-ctl`, `matugen-apply`, `fuzzel-logout`, and `dashq-*` helpers resolve cleanly.
- **Greeter (`greetd` + `sysc-greet-mango` + `turnstile`):** Run `./Scripts/setup_greetd.sh` (or `./Scripts/install.sh --greetd`) to install `greetd`, `greetd-dinit`, and `sysc-greet-mango`, configure `/etc/greetd/config.toml` (`vt = 7`), ensure `/etc/pam.d/greetd` includes `system-login` (`pam_turnstile.so`), install `/usr/local/bin/start-mango` and `/usr/share/wayland-sessions/mango.desktop`, and enable `greetd` in `dinit`.
- **Display output:** Adjust `monitor_rule` in `Configs/.config/mango/config.toml` for your displays, then validate with `mango -p -c Configs/.config/mango/config.toml`.

## License

Licensed under the [MIT License](LICENSE).
