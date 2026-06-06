# Troubleshooting

Common failure modes and fixes. If something here doesn't help, run the failing command from a terminal and read the error — most things print useful messages.

---

## Polybar doesn't appear

Run the launcher manually and read the output:

```bash
~/.config/polybar/launch.sh
```

Common causes:

- **`polybar: command not found`** — install: `sudo pacman -S polybar`.
- **`Unrecognized environment variable: MONITOR`** — your monitor name isn't autodetected. Edit `~/.config/polybar/config.ini` line ~9:
  ```ini
  monitor = ${env:MONITOR:DP-1}
  ```
  Change `DP-1` to your actual output name from `xrandr | grep " connected"`.
- **Module errors** spam the launch script output — see the module-specific sections below.

To restart polybar after a config change:

```bash
pkill -x polybar; ~/.config/polybar/launch.sh
```

---

## Polybar glyphs render as boxes (▢)

Nerd Font isn't installed. Fix:

```bash
sudo pacman -S ttf-jetbrains-mono-nerd
fc-cache -fv
pkill -x polybar; ~/.config/polybar/launch.sh
```

Verify:

```bash
fc-list | grep -i 'jetbrains.*nerd'
```

If that returns nothing, the font isn't installed. If it returns a path but glyphs still show as boxes, your terminal/polybar is caching the old font — log out and back in.

---

## Polybar module shows `--`

The hardware device the module is reading from doesn't exist on your machine.

| Module | Where it reads | Fix |
|---|---|---|
| `backlight` | `/sys/class/backlight/<card>/` | Run `ls /sys/class/backlight/`. Set `card = <name>` in `[module/backlight]` to whatever directory is listed (`intel_backlight`, `amdgpu_bl0`, `acpi_video0`). |
| `battery` | `/sys/class/power_supply/<battery>/` | Run `ls /sys/class/power_supply/`. Use the right `BAT*` name. On a desktop, remove the battery module from `modules-right` (no battery exists). |
| `pulseaudio` | PulseAudio / PipeWire | `pamixer --get-volume` should print a number. If not, your audio stack isn't running — `systemctl --user status pipewire pulseaudio` to check. |
| `cpu`, `mem` | `/proc/stat`, `/proc/meminfo` | Should always work on Linux. If broken, the bundled bash one-liner is mangled — see "polybar cpu/mem broken" below. |

---

## Wallpaper doesn't load on boot

1. Is the file there? `ls ~/Pictures/Wallpapers/glt.png`
2. Is feh installed? `which feh`
3. Did `~/.cache/last-wallpaper` get pointed at a missing file? Check:
   ```bash
   readlink -f ~/.cache/last-wallpaper
   ```
   If it points at something that no longer exists, `set-wallpaper.sh` falls back to the default — but if the default is also missing, you get a black screen. Fix:
   ```bash
   rm ~/.cache/last-wallpaper
   feh --no-fehbg --bg-fill ~/Pictures/Wallpapers/glt.png
   ```

To force-apply manually:

```bash
~/.config/i3/scripts/set-wallpaper.sh
```

---

## Wallpapers tab in rofi is empty

The script can't find any images under `~/Pictures/`. Test it standalone:

```bash
~/.config/i3/scripts/wallpaper-rofi.sh
```

If that prints nothing:

- Is `~/Pictures/` populated with `.jpg`/`.jpeg`/`.png`/`.webp` files? `find ~/Pictures -maxdepth 3 -iname '*.png' | head`
- Are the only images in directories the script prunes? It skips `Screenshots/`, `Raws/`, `.thumbnails/` — edit the script to remove a directory from the prune list.

If the standalone script prints filenames but the rofi tab is still empty, restart rofi (kill any stale instance and reopen).

---

## Wallpapers tab works but doesn't change the wallpaper

Click selects but nothing changes? Two reasons:

1. **feh not installed**: `sudo pacman -S feh`.
2. **Selected file got resolved to the wrong path**: `wallpaper-rofi.sh` joins `$HOME/Pictures` + the chosen entry. If you renamed your `Pictures` directory or symlinked it, edit `PIC_DIR=` at the top of the script.

To verify the wallpaper actually changed, even if it doesn't look like it did:

```bash
readlink -f ~/.cache/last-wallpaper
```

That's the file `set-wallpaper.sh` will pick up on the next i3 reload.

---

## Rofi shows "Failed to set binding Tab" / similar

Rofi refuses to bind a key that's already taken by a default. The fix is in `~/.config/rofi/config.rasi` — clear the conflicting defaults *before* assigning Tab to a new function. The bundled config already does this for Tab / Shift+Tab:

```rasi
kb-row-tab:          "";
kb-element-next:     "";
kb-element-prev:     "";
kb-mode-next:        "Tab";
kb-mode-previous:    "ISO_Left_Tab";
```

If you bind a different key and hit the same error, dump the defaults to find what's already using it:

```bash
rofi -dump-config | grep -i "<your-key>"
```

Clear each one (`<name>: "";`) before your new binding.

---

## Notifications don't appear

```bash
notify-send "test" "test body"
```

If nothing happens:

- **dunst not running**: `pgrep -x dunst`. If empty, start it: `dunst &`. It should auto-spawn via D-Bus on the next `notify-send`, but if you killed it, it might not respawn cleanly.
- **dunst not installed**: `sudo pacman -S dunst`.
- **Wrong notification daemon active**: some KDE/GNOME packages drop alternative daemons. Check `ps aux | grep -E 'dunst|notification'`. Kill the rival and start dunst.

---

## Screenshots — `Print` does nothing

```bash
maim test.png
```

If that errors:

- **maim not installed**: `sudo pacman -S maim`.
- **`xdotool` missing** (for Mod+Print): `sudo pacman -S xdotool`.
- **Output directory missing**: `mkdir -p ~/Pictures/SrennShot`.

For clipboard variants (`Ctrl+Print`):

- **xclip missing**: `sudo pacman -S xclip`.

---

## Eww errors when opened

```bash
eww open dashboard   # or whatever your window is called
```

Most likely error: battery widget on a desktop. Edit `~/.config/eww/eww_windows.yuck` and delete the `(battery :bat '${EWW_BATTERY.BAT0}')` line.

Second-most-likely: SCSS fails to compile. Check that `install.sh` actually patched the import path:

```bash
grep colors.scss ~/.config/eww/eww.scss
```

That should read `@import '/home/<you>/.cache/wal/colors.scss';`. If it still says `/home/toeesh/...`, re-run `install.sh` or sed-fix it manually.

Third: pywal hasn't run yet — `~/.cache/wal/colors.scss` doesn't exist. Run `wal -i ~/Pictures/Wallpapers/glt.png`.

---

## i3 reload fails (red bar at top)

i3 saves the previous config and stays running. Read the error message it prints; common ones:

- **Syntax error on line N** — open `~/.config/i3/config`, find that line, fix the typo.
- **Unknown command** — usually a missing variable. The config uses `$mod`, `$ws1`..`$ws10`, etc. — check those are defined at the top of the file.
- **exec failed** — a script in `exec` / `exec_always` returned non-zero or wasn't executable. Test it standalone, `chmod +x` if needed.

To see what i3 *thinks* the config looks like after parsing:

```bash
i3 -C   # validate config without applying
```

---

## Audio control keys do nothing

The bundled config uses `amixer` (ALSA). On PulseAudio/PipeWire setups, swap to `pamixer` for consistency. Edit `~/.config/i3/config` around the `XF86AudioRaiseVolume` lines:

```
bindsym XF86AudioRaiseVolume exec --no-startup-id pamixer -i 5
bindsym XF86AudioLowerVolume exec --no-startup-id pamixer -d 5
bindsym XF86AudioMute        exec --no-startup-id pamixer -t
```

Then `Mod+Shift+c` to reload.

---

## i3 starts but no Mod+key works

The Mod key isn't where you expect. Run:

```bash
xmodmap | grep -i mod
```

Look for `mod4` line — it should include `Super_L` (left Win key). If your `Super_L` is mapped to a different mod number, either rebind your keyboard (`xmodmap`) or change `set $mod Mod4` to whichever mod has Super at the top of `~/.config/i3/config`.

---

## Pywal regenerates colors but nothing changes color

The bundled configs use **hardcoded** colors, not pywal output. Selecting a wallpaper does call `wal`, but only configs that actually `@import` the pywal output will reflect the change — by default that's just `eww`.

To make alacritty / rofi / polybar follow pywal: see [`CUSTOMIZATION.md → Recolor everything`](CUSTOMIZATION.md#recolor-everything).

---

## Hyprland workflows that don't translate

| Hyprland thing | i3 equivalent |
|---|---|
| `hyprctl monitors` | `xrandr --listmonitors` |
| `hyprctl dispatch ...` | `i3-msg ...` |
| `hyprland.conf` reload | `i3-msg reload` (or Mod+Shift+c) |
| Per-monitor scaling | `Xft.dpi` in `~/.Xresources` — integer scaling only on X11 |
| `bindl` exec on lock | no equivalent; lockscreen isn't included in this bundle |
| Wayland-native screen sharing | XWayland portal for individual apps; OBS Studio works via X11 capture |
| `windowrulev2` | i3's `for_window [class="..."] ...` rules |
| Wallpaper via `hyprpaper` | `feh --bg-fill` (this bundle uses it via `set-wallpaper.sh`) |

---

## Nuclear options

If you want to start clean without losing your current setup:

```bash
# Snapshot everything first
mkdir -p ~/dotfiles-snapshot-$(date +%F)
cp -r ~/.config/{i3,picom,polybar,alacritty,kitty,rofi,dunst,eww,wal} ~/dotfiles-snapshot-$(date +%F)/

# Then re-run install
cd /path/to/dotfiles
./install.sh
```

To roll back to your snapshot:

```bash
for dir in ~/dotfiles-snapshot-*/[a-z]*; do
    cp -r "$dir" ~/.config/
done
i3-msg reload
```
