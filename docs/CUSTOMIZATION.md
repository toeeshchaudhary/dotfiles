# Customization guide

How to change colors, fonts, layout, and bindings without breaking anything.

---

## Recolor everything

The active palette is grayscale with a gold/iris accent (`#e0c373`). It's defined inline in each config — there is no central theme file. The fastest way to recolor is **drive it from pywal**:

1. Set a wallpaper you like via `Mod+d → wallpapers` tab. pywal regenerates `~/.cache/wal/colors.*`.
2. Wire individual configs to read from there. The bundled configs use hardcoded colors instead — to switch, replace:

### alacritty

Edit `~/.config/alacritty/alacritty.toml` and replace the `[colors.*]` blocks with:

```toml
[general]
import = ["~/.cache/wal/colors-alacritty.toml"]
```

### rofi

Edit `~/.config/rofi/config.rasi`. Replace the color variables in the `*` block with `@import` of pywal's rasi output:

```rasi
@import "~/.cache/wal/colors-rofi-dark.rasi"
```

### polybar

Edit `~/.config/polybar/config.ini`, add at the very top:

```ini
include-file = ~/.cache/wal/colors-polybar
```

(You may need to manually create that template under `~/.config/wal/templates/` — pywal doesn't ship a polybar template by default.)

### Just change the accent color

If you want to keep grayscale and only swap the gold accent: search each `config.rasi`, `config.ini`, `alacritty.toml`, `picom.conf`, and `dunstrc` for the literal hex `#e0c373` and replace.

```bash
grep -rl "#e0c373" ~/.config/
```

---

## Change fonts

Every config references `"JetBrains Mono"` (with a space). To change globally:

```bash
grep -rl "JetBrains Mono" ~/.config/
```

That lists every file. Sed-replace as needed:

```bash
grep -rl "JetBrains Mono" ~/.config/ | xargs sed -i 's/JetBrains Mono/Iosevka/g'
```

After installing the new font (`sudo pacman -S ttf-iosevka` or similar), reload i3 (`Mod+Shift+c`) and restart polybar (`~/.config/polybar/launch.sh`).

> ⚠️ If you move away from a Nerd Font and polybar uses glyph icons, you'll see boxes. Either pick a Nerd-Font-patched alternative (e.g. `ttf-iosevka-nerd`) or replace the glyphs in polybar `config.ini` with plain text.

---

## Rebind keys

All keybinds live in `~/.config/i3/config`. Pattern:

```
bindsym $mod+<key> exec <command>
```

After editing, reload with `Mod+Shift+c`. If a binding has a syntax error i3 will pop a top-of-screen warning but stay running with the previous config.

Common changes:

- **Default terminal**: line ~128, `bindsym $mod+Return exec kitty` → swap `kitty` for `alacritty`.
- **Default browser**: lines ~239-241, change `brave` / `librewolf` / `firefox` to whatever you actually have installed.
- **Wallpaper picker without launcher**: add a dedicated binding:
  ```
  bindsym $mod+Shift+w exec --no-startup-id rofi -show wallpapers
  ```
- **Lockscreen**: install `i3lock` then uncomment the `Mod+l` block — replace `i3-msg exit` with `i3lock -c 0e0e10` for a flat dark lock screen.

---

## Change the rofi launcher

`~/.config/rofi/config.rasi` is the only file that matters.

- **Add a tab**: append to the `modi` line. Custom modes follow the format `name:/path/to/script` — see `wallpapers:~/.config/i3/scripts/wallpaper-rofi.sh` as a template. Also add a matching `display-<name>` entry for the tab label.
- **Resize the window**: `width: 52em;` in the `window` block. `lines: 14;` in `listview` controls how many rows fit.
- **Reorder tabs**: change the order in the `modi` line. The first one is the default when you run `rofi -show drun` (whatever the `-show` arg is).
- **Change the keybind for tab switching**: `kb-mode-next` and `kb-mode-previous` in the configuration block. Other defaults that conflict with Tab must be cleared first (`kb-row-tab`, `kb-element-next`, `kb-element-prev`) — see the comments in the file.
- **Bigger icons**: `element-icon { size: 1.5em; }` — bump to 2em.

---

## Polybar — change what's on the bar

`~/.config/polybar/config.ini`, look for:

```ini
modules-left   = menu sep i3 sep title
modules-center =
modules-right  = pulseaudio sep cpu sep mem sep date sep powermenu
```

`sep` is a literal separator module — keep them between real modules for spacing. Each module name corresponds to a `[module/<name>]` block further down in the file.

### Re-adding laptop modules

For a laptop, add `backlight` and `battery` back:

```ini
modules-right = pulseaudio sep backlight sep cpu sep mem sep battery sep date sep powermenu
```

The blocks already exist further down in the file (search for `[module/backlight]` and `[module/battery]`). Verify:

- Backlight `card =` matches a directory under `/sys/class/backlight/` (`intel_backlight`, `amdgpu_bl0`, `acpi_video0`, …).
- Battery `battery =` matches a directory under `/sys/class/power_supply/` (`BAT0`, `BAT1`).

### Adding a network module

Polybar ships an `internal/network` module. Add a block:

```ini
[module/network]
type = internal/network
interface-type = wired   ; or wireless
format-connected = <label-connected>
label-connected = "  %ifname% %local_ip%"
format-disconnected = <label-disconnected>
label-disconnected = "  disconnected"
```

Then add `network` to `modules-right` (or wherever you want it). Find your interface name with `ip link`.

---

## Picom — re-enable animations / blur

`~/.config/picom/picom.conf`:

- `fading = false;` → `true;` enables fade-in/out on window open/close.
- For blur behind floating windows, add at the top:
  ```
  blur-method = "dual_kawase";
  blur-strength = 5;
  blur-background = true;
  blur-background-frame = true;
  blur-background-fixed = true;
  blur-background-exclude = [
      "window_type = 'dock'",
      "window_type = 'desktop'",
  ];
  ```

Restart picom: `pkill picom && picom -b`.

---

## Wallpaper picker — change the source directory

Edit `~/.config/i3/scripts/wallpaper-rofi.sh`:

```bash
PIC_DIR="$HOME/Pictures"        # change to "$HOME/Wallpapers" or whatever
```

To exclude additional subdirectories, add them to the `find` prune list:

```bash
\( -type d \( -iname Screenshots -o -iname Raws -o -iname .thumbnails -o -iname YourFolder \) -prune \) -o \
```

To support more image formats, extend the file-type clause:

```bash
-type f \( -iname '*.jpg' -o -iname '*.jpeg' -o -iname '*.png' -o -iname '*.webp' -o -iname '*.bmp' -o -iname '*.avif' \)
```

---

## Add an autostart application

Two options:

**Option 1 — i3 config (recommended for X11-specific apps):**

```
exec --no-startup-id flameshot
exec_always --no-startup-id pkill -x polybar; ~/.config/polybar/launch.sh
```

`exec` runs once on i3 start. `exec_always` runs every reload (good for things you'd want to restart on reload, like the bar).

**Option 2 — XDG autostart (recommended for desktop-environment-agnostic apps):**

Drop a `.desktop` file into `~/.config/autostart/`. `dex` (in i3 autostart) picks it up. Example `~/.config/autostart/discord.desktop`:

```ini
[Desktop Entry]
Type=Application
Name=Discord
Exec=discord --start-minimized
X-GNOME-Autostart-enabled=true
```

---

## Two-monitor setup

The bundled `i3 config` has no monitor lines — the rice was originally laptop-only. For a dual-monitor desktop, add to i3 autostart near the other `exec_always` lines:

```
exec_always --no-startup-id xrandr --output DP-1 --mode 1920x1080 --rate 144 --primary --output HDMI-A-0 --mode 1920x1080 --rate 60 --right-of DP-1
```

Find your actual output names with `xrandr | grep " connected"`.

Polybar's `launch.sh` already spawns one bar per connected monitor, so it'll pick the second one up automatically.

If your setup is consistent, install `autorandr` and save the profile:

```bash
autorandr --save desktop
autorandr --change   # reapplies on plug-in
```
