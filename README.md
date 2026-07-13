# Rizwan's i3 dotfiles

A grayscale i3wm rice with pywal-driven theming. Based on [vkt00/i3_-rice](https://github.com/vkt00/i3_-rice) with personal modifications. No animations, sharp corners, JetBrains Mono everywhere.

> **Bundle is meant for a desktop PC with an Intel CPU + AMD GPU on Arch Linux.** Laptop-specific bits (battery, backlight) have been stripped from polybar; the lockscreen (qylock / quickshell) is also intentionally not included.

---

## Quick start

```bash
unzip dotfiles.zip
cd dotfiles
./install.sh
```

Then install the package list from [`docs/INSTALL.md`](docs/INSTALL.md), log out of Hyprland, log into an i3 session. That's the 30-second version. For the full story keep reading.

---

## What's in the bundle

```
dotfiles/
├── install.sh                       # See docs/INSTALL.md for what it does
├── README.md                        # This file
├── docs/
│   ├── INSTALL.md                   # Detailed install + dependency list
│   ├── COMPONENTS.md                # What each config dir does, file by file
│   ├── KEYBINDS.md                  # Full keybind reference
│   ├── CUSTOMIZATION.md             # Recolor / refont / rebind
│   └── TROUBLESHOOTING.md           # Things that break + how to fix them
├── config/                          # Goes to ~/.config/<name>
│   ├── i3/                          # Window manager (config + scripts)
│   ├── picom/                       # Compositor (animations off)
│   ├── polybar/                     # Top bar
│   ├── alacritty/                   # Primary terminal
│   ├── kitty/                       # Secondary terminal
│   ├── rofi/                        # Launcher (4 tabs: apps, run, windows, wallpapers)
│   ├── dunst/                       # Notifications
│   ├── eww/                         # Widgets (not autostarted, optional)
│   ├── plank/                       # Plank dock launchers (dock1)
│   ├── wal/                         # pywal templates
│   └── starship.toml                # Shell prompt
├── plank/                           # Dock assets applied by install.sh
│   ├── themes/Pywal/                # Plank theme -> ~/.local/share/plank/themes
│   └── plank.dconf                  # Dock layout/settings -> dconf
└── wallpapers/
    └── glt.png                      # Default wallpaper (Girls' Last Tour)
```

---

## Documentation map

| If you want to… | Read |
|---|---|
| Install on a fresh Arch box | [`docs/INSTALL.md`](docs/INSTALL.md) |
| Know what every config dir does | [`docs/COMPONENTS.md`](docs/COMPONENTS.md) |
| See every keybind | [`docs/KEYBINDS.md`](docs/KEYBINDS.md) |
| Change colors, fonts, or layout | [`docs/CUSTOMIZATION.md`](docs/CUSTOMIZATION.md) |
| Fix something that's broken | [`docs/TROUBLESHOOTING.md`](docs/TROUBLESHOOTING.md) |

---

## Hyprland → i3 in one paragraph

i3 runs under X11, not Wayland. That changes: no PipeWire screen-share portal (screen sharing works via X11/XWayland — easier in some apps, broken in others), no fractional scaling (set `Xft.dpi` in `~/.Xresources` for HiDPI), monitors managed by `xrandr` not `hyprctl`, compositor effects come from `picom` (animations deliberately disabled in this config). Mod key is `Mod4` = Super/Win, not Alt. Keybinds are mostly stock i3 defaults plus rofi launcher + a few custom scripts. See [`docs/KEYBINDS.md`](docs/KEYBINDS.md) for the full list.

---

## Headline features

- **4-tab rofi launcher** (Mod+d): apps, run, windows, **wallpapers**. The wallpapers tab scans `~/Pictures/` and sets the chosen image as your background + regenerates the pywal palette. Tab/Shift+Tab cycles tabs. See [`docs/COMPONENTS.md#rofi`](docs/COMPONENTS.md#rofi).
- **Persistent wallpaper across sessions** via a `~/.cache/last-wallpaper` symlink. See [`docs/COMPONENTS.md#wallpaper-system`](docs/COMPONENTS.md#wallpaper-system).
- **No animations anywhere.** picom fading off, no eww transitions, no cursor blink.
- **Grayscale + gold accent** color scheme defined inline in each config; not Tokyo Night, not Catppuccin.

---

## License / attribution

i3 config + polybar + picom started from [vkt00/i3_-rice](https://github.com/vkt00/i3_-rice). Wallpaper is [wallhaven `qdxpjd`](https://wallhaven.cc/w/qdxpjd) (Girls' Last Tour, 2560×1440). Everything else is hand-rolled or stock upstream defaults. Use this however you want.
