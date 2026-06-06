# Component reference

What each thing in `config/` does, what files matter, and how they hang together.

---

## How everything connects

```
                ┌──────────────────────┐
                │   pywal (~/.cache/   │
                │   wal/colors.*)      │   ← generated from the active wallpaper
                └──────────┬───────────┘
                           │ colors imported by
            ┌──────────────┼──────────────┐
            │              │              │
       eww.scss       (you wire other configs to wal manually if you want)
            │
       eww widgets

  ┌────────────────────────────────────────────────┐
  │ i3 autostart (~/.config/i3/config bottom)      │
  │  - feh wallpaper (via set-wallpaper.sh)        │
  │  - picom (compositor)                          │
  │  - polybar (top bar)                           │
  │  - dunst (notifications)                       │
  │  - dex (XDG autostart entries)                 │
  │  - nm-applet (NetworkManager tray icon)        │
  └────────────────────────────────────────────────┘

  ┌────────────────────────────────────────────────┐
  │ Mod+d → rofi launcher                          │
  │   tabs: apps | run | windows | wallpapers      │
  │   wallpapers tab → wallpaper-rofi.sh           │
  │                    → feh + pywal + symlink     │
  │                    → next i3 reload picks it   │
  │                      up via set-wallpaper.sh   │
  └────────────────────────────────────────────────┘
```

---

## i3

`config/i3/`

| File | Purpose |
|---|---|
| `config` | window manager config. Mod = Mod4 (Super/Win). |
| `i3blocks.conf` | i3blocks bar config — only used if you swap polybar for i3blocks. Polybar is the active bar. |
| `keybindings` | dump of upstream's keybind list as a reference text file. Not read by i3. |
| `scripts/audio_switch_menu.sh` | Mod+p — pactl + rofi to pick a sink |
| `scripts/empty_workspace` | jumps to the lowest-numbered empty workspace |
| `scripts/powermenu` | Mod+Shift+e — shutdown/reboot/logout menu |
| `scripts/power-profiles` | Mod+Shift+p — switches systemd power profiles |
| `scripts/set-wallpaper.sh` | applies `~/.cache/last-wallpaper` → falls back to default. Called from i3 autostart. |
| `scripts/wallpaper-rofi.sh` | rofi script-mode wallpaper picker. Called by rofi's `wallpapers` modi. |

The `config` file is heavily commented upstream. Key sections in reading order: variable declarations → tiling rules → keybinds → workspace assignments → colors → autostart (`exec_always` lines, near the bottom).

---

## picom

`config/picom/`

| File | Purpose |
|---|---|
| `picom.conf` | compositor config. Fading disabled, blur disabled, log to `~/.cache/picom-log.log`. |

Why no animations: deliberate — fade-in/out is distracting and shadows are kept subtle. If you want fades back, set `fading = true;` near the top.

---

## polybar

`config/polybar/`

| File | Purpose |
|---|---|
| `config.ini` | bar definition + every module. Single bar named `Bar1`. |
| `launch.sh` | kills any running polybar, spawns one `Bar1` per connected monitor. Called from i3 autostart. |
| `scripts/` | small shell scripts (CPU, mem, network etc.) sourced by modules. |

Active modules in `modules-right`: `pulseaudio | cpu | mem | date | powermenu`. Battery and backlight were removed for desktop use — see [`CUSTOMIZATION.md`](CUSTOMIZATION.md#re-adding-laptop-modules) to put them back.

If a module shows `--`, the hardware path it's reading from doesn't exist on your machine. See [`TROUBLESHOOTING.md`](TROUBLESHOOTING.md#polybar-module-shows----).

---

## alacritty

`config/alacritty/`

The main terminal — `Mod+Return` launches it. Config is a single `alacritty.toml`. Cursor blinking is explicitly disabled. Font is `JetBrains Mono` at 11pt.

To swap colors at runtime, alacritty can re-read pywal's generated `~/.cache/wal/colors-alacritty.toml` if you import it. The bundled config has hardcoded grayscale colors instead.

---

## kitty

`config/kitty/`

Second terminal — not bound by default. Upstream rice shipped with kitty as the primary terminal; this bundle keeps alacritty primary but ships kitty's config in case you prefer kitty (just edit the `Mod+Return` line in `~/.config/i3/config`).

---

## rofi

`config/rofi/`

| File | Purpose |
|---|---|
| `config.rasi` | main config + theme. Defines modes, keybinds, and full visual style. |
| `drun.rasi`, `window.rasi`, `powermenu.rasi` | per-mode style overrides (mostly unused now; `config.rasi` carries the styling). |
| `rofi-network-manager.conf` | unused unless you install `rofi-network-manager`. |

### Tabs (`modi`)

```
drun                                        # app launcher
run                                         # shell command runner
window                                      # focus a running window
wallpapers:~/.config/i3/scripts/wallpaper-rofi.sh   # custom: pick wallpaper
```

### Keybinds inside rofi

| Key | Action |
|---|---|
| `Tab` | next tab |
| `Shift+Tab` | previous tab |
| `Enter` | select / run |
| `Escape` | close |
| `Ctrl+J` / `Ctrl+K` | down / up (vim style — rofi defaults) |
| typing | fuzzy filter |

`drun-show-actions = true` exposes "right-click actions" — e.g. Firefox shows "New Private Window" / "New Window" as separate entries.

### The wallpapers tab in detail

`wallpaper-rofi.sh` works in two modes (rofi's script protocol):

1. **No arg** → list mode. Finds image files (`.jpg`/`.jpeg`/`.png`/`.webp`) under `~/Pictures/`, skipping `Screenshots/`, `Raws/`, and `.thumbnails/`. Prints filenames relative to `~/Pictures/`.
2. **Arg = a chosen entry** → action mode. Resolves the path, runs `feh --no-fehbg --bg-fill <path>`, regenerates pywal colors via `wal -i -n -q`, and updates the `~/.cache/last-wallpaper` symlink.

The `-n` to wal skips setting the wallpaper (feh already did it). The `-q` is quiet.

---

## dunst

`config/dunst/`

Notification daemon. Auto-spawns on the first `notify-send` — no need to start it manually. Position: top-right, both monitors. Critical notifications stay until dismissed; normal ones time out in 10s.

To test: `notify-send "title" "body"`.

---

## eww

`config/eww/`

Widgets. **Not autostarted** — they only render if you explicitly run `eww open <window-name>`. Config is `eww.yuck` + `eww.scss` + `eww_widgets.yuck` + `eww_windows.yuck`.

The bundled widgets reference battery (`BAT0`) — fine on a laptop, errors on a desktop. If you're running this on a desktop and want to open the eww window, edit `eww_windows.yuck` and remove the `(battery :bat ...)` line.

Stylesheet imports pywal's `colors.scss` — `install.sh` patches the path so it resolves to `$HOME/.cache/wal/colors.scss`.

---

## wal (pywal)

`config/wal/`

Templates pywal uses to generate themed files. When you run `wal -i <image>`, pywal:

1. Extracts the dominant 16-color palette from the image.
2. For each template in `~/.config/wal/templates/`, substitutes color placeholders and writes the result to `~/.cache/wal/`.
3. Updates `~/.cache/wal/wal` (the current selection record).

If you want alacritty / polybar to track the wallpaper colors, source the corresponding generated file from each config. The bundled configs have hardcoded grayscale colors instead — pywal only currently drives eww.

---

## starship.toml

`config/starship.toml` (not a directory — single file)

Shell prompt config. Requires `starship` installed. Hook into bash/zsh per starship's install instructions:

```bash
# in ~/.zshrc:
eval "$(starship init zsh)"
```

---

## Wallpaper system

The three pieces work together:

1. **`set-wallpaper.sh`** — reads `~/.cache/last-wallpaper` (a symlink). If it resolves to a real file, applies it via `feh`. Otherwise falls back to `~/Pictures/Wallpapers/glt.png`. Called from i3 autostart with `exec_always`.
2. **`wallpaper-rofi.sh`** — the rofi tab. On selection writes the symlink and applies the wallpaper immediately.
3. **`~/.cache/last-wallpaper` symlink** — the persistence layer. Survives reboots, logouts, i3 reloads.

To reset back to the default wallpaper:

```bash
rm ~/.cache/last-wallpaper
i3-msg reload
```
