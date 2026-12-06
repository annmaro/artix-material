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

## Deployment

Dry-run first (safe — prints actions without modifying `$HOME`):

```bash
./Scripts/install.sh --restore --test
```

Deploy symlinks into `$HOME`:

```bash
./Scripts/install.sh --restore
```

Use `./Scripts/restore_cfg.sh --copy` if you prefer HyDE-style copy-with-backup (`P`/`S`/`O` flags) instead of symlinks.

## License

Licensed under the [MIT License](LICENSE).
