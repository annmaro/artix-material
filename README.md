# Artix Dotfiles (Umbriel + dashq + Matugen)

> **Status:** Work in progress — actively iterating on stability and app coverage.

Personal Wayland desktop configuration for **Artix Linux** (`dinit`) built around **Umbriel**, **dashq** ([annmaro/dashq](https://github.com/annmaro/dashq)), and a **HyDE-inspired** dynamic theming & layout workflow powered by **Matugen**.

## Repository Structure

```text
.
├── Configs/
│   ├── .config/              # Symlinked into ~/.config via Scripts/restore_cfg.sh
│   │   ├── umbriel/          # Compositor config
│   │   ├── dashq/            # dashq config.json + HyDE-repurposed layout presets
│   │   ├── matugen/          # Matugen config.toml + templates for all themed apps
│   │   ├── foot/             # Terminal config + live OSC color script
│   │   ├── fuzzel/           # Application & dmenu launcher
│   │   ├── fnott/            # Notification daemon
│   │   ├── gtk-3.0/ gtk-4.0/ # GTK theming & dark/light mode sync
│   │   ├── qt5ct/ qt6ct/     # Qt5 / Qt6 color schemes
│   │   ├── Kvantum/          # Kvantum flat Material theme
│   │   ├── btop/ cava/       # System monitor & audio visualizer
│   │   ├── nvim/ zed/ Code/  # Editors
│   │   ├── vesktop/ spicetify/ # Chat & music client themes
│   │   ├── waytrogen/        # Wallpaper manager
│   │   └── dinit.d/          # User dinit services (dbus, pipewire, wireplumber)
│   └── .local/bin/           # theme-ctl, matugen-apply, foot-apply-colors, etc.
├── Scripts/
│   ├── install.sh            # Main installer (packages, dashq, restore, dinit)
│   ├── restore_cfg.sh        # Symlink (default) or copy-with-backup (--copy)
│   ├── restore_cfg.psv       # Pipe-separated manifest (HyDE format)
│   ├── restore_svc.sh        # Enables Artix user dinit services
│   ├── pkg_core.lst          # Core Artix packages
│   └── pkg_extra.lst         # Extra & themed app packages
└── Source/
    ├── assets/
    └── themes/               # Static theme presets (catppuccin-mocha, gruvbox-dark, tokyo-night, catppuccin-latte)
```

## Bar Layouts (`dashq`)

`dashq` stays a separate repository (`~/dashq`) and includes layouts repurposed from HyDE's Waybar presets in `Configs/.config/dashq/layouts/`:

- `default` — Full-width status bar
- `hyde-classic` — Multi-pill floating islands (`hyprdots/01` & `05`)
- `hyde-minimal` — 3-island minimal pill bar (`hyprdots/15`–`17`)
- `hyde-dock` — Centered top dock (`hyprdots/10`)
- `khing-leaf` — Asymmetric `leaf-inverse` + `pill` + `leaf` islands (`khing`)
- `macos-menu` — Thin menu bar with File/View/Help actions (`macos`)

Switch layouts live via `Mod+Alt+B`, the `BarPresetWidget` popup, or:

```bash
theme-ctl bar <preset|next|prev|menu>
```

## Dynamic Theming (`theme-ctl` + Matugen)

`theme-ctl` mirrors HyDE's 4-mode workflow on top of `matugen`:

```bash
theme-ctl mode auto|dark|light|theme|next|menu
theme-ctl theme catppuccin-mocha|gruvbox-dark|tokyo-night|catppuccin-latte
theme-ctl wallpaper next|prev|random|menu
theme-ctl status
```

- **`auto`:** Uses ImageMagick brightness analysis on the active wallpaper to choose dark or light mode.
- **`dark` / `light`:** Forces Matugen dark/light palette extraction from the wallpaper.
- **`theme`:** Applies a static palette preset from `Source/themes/`.
- Updates `dashq` (`MatugenColors.qml`), `umbriel`, `foot` (live PTY OSC), `fuzzel`, `fnott`, `gtk-3.0`/`gtk-4.0`, `qt5ct`/`qt6ct`, `Kvantum`, `btop`, `cava`, `nvim`, `zed`, `Code`, `vesktop`, and `spicetify`.

## Installation

### 1. Prerequisites

On a fresh **Artix Linux (`dinit`)** system, install `git`, `base-devel`, and an AUR helper (`paru` or `yay`) so AUR packages in `Scripts/pkg_core.lst` and `Scripts/pkg_extra.lst` (such as `quickshell-git`, `umbriel`, `waytrogen`, `awww`, and `adw-gtk-theme`) can be installed:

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
./Scripts/install.sh --dashq      # -q: clone/link ~/dashq -> ~/.config/quickshell/dashq
./Scripts/install.sh --restore    # -r: symlink Configs/ into $HOME (backs up existing files)
./Scripts/install.sh --services   # -s: enable user dinit services (dbus, pipewire, wireplumber)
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

- **PATH:** Ensure `~/.local/bin` is in your shell `PATH` so `theme-ctl`, `matugen-apply`, `mpris-ctl`, `fuzzel-logout`, and `dashq-*` helpers resolve from Umbriel and Quickshell.
- **Qt theming:** Set `QT_QPA_PLATFORMTHEME=qt6ct` (or `qt5ct`) in your shell/session environment for `qt5ct`/`qt6ct` and `Kvantum` themes to apply.
- **Waytrogen paths:** Update `executable_script` and `wallpaper_folder` in `Configs/.config/waytrogen/config.json` if your username is not `annmaro`.
- **Display output & cursor:** Update `[output.Virtual-1]` and `hardware_cursor = false` in `Configs/.config/umbriel/config.toml` for bare-metal monitors, then validate:
  ```bash
  umbriel config validate
  ```
- **Third-party apps:** `spicetify` requires an initial `spicetify backup apply` once Spotify is installed; `vesktop` requires enabling `matugen.theme.css` in Vesktop/Vencord theme settings.

## License

Licensed under the [MIT License](LICENSE).
