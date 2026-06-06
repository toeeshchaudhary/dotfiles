# Keybind reference

Mod = `Mod4` = the **Super / Win** key. Mostly stock i3 defaults plus rofi launcher + screenshot + custom scripts.

The authoritative source is `~/.config/i3/config` after install — what's listed below is the active subset (commented-out bindings are excluded).

---

## Window management

| Key | Action |
|---|---|
| `Mod+Return` | open kitty (terminal) |
| `Mod+q` | close focused window |
| `Mod+f` | fullscreen toggle |
| `Mod+Shift+space` | toggle floating mode |
| `Mod+space` | focus toggle (floating ↔ tiling) |
| `Mod+a` | focus parent container |
| `Mod+h` | split horizontally |
| `Mod+v` | split vertically |
| `Mod+s` | stacking layout |
| `Mod+g` | tabbed layout |
| `Mod+e` | toggle split layout |
| `Mod+r` | enter resize mode (then arrow keys; Escape to exit) |

## Focus

| Key | Action |
|---|---|
| `Mod+j` / `Mod+k` / `Mod+b` / `Mod+o` | focus left / down / up / right (vim-ish — note `b` and `o`, not `h` and `l`) |
| `Mod+←` / `Mod+↓` / `Mod+↑` / `Mod+→` | same, with arrow keys |

## Move windows

| Key | Action |
|---|---|
| `Mod+Shift+j` / `Shift+k` / `Shift+b` / `Shift+o` | move window left / down / up / right |
| `Mod+Shift+←/↓/↑/→` | same, with arrows |

## Workspaces

| Key | Action |
|---|---|
| `Mod+1`..`Mod+0` | switch to workspace 1..10 |
| `Mod+Shift+1`..`Mod+Shift+0` | move focused window to workspace 1..10 |
| `Mod+Tab` | next workspace |
| `Mod+Shift+Tab` | previous workspace |
| `Mod+Shift+n` | jump to the lowest-numbered empty workspace |
| `Mod+numpad 1..0` | workspace 1..10 (numlock-aware) |

## i3 control

| Key | Action |
|---|---|
| `Mod+Shift+c` | reload i3 config (no restart) |
| `Mod+Shift+r` | restart i3 in place (preserves layout) |
| `Mod+Shift+e` | powermenu (shutdown / reboot / logout) |
| `Mod+F1` | open `~/.config/i3/keybindings` in `xed` (only if `xed` is installed) |

## Launcher (rofi)

| Key | Action |
|---|---|
| `Mod+d` / `F9` | rofi launcher (drun tab by default) |
| `Mod+t` / `F10` | rofi window switcher (window tab) |

**Inside rofi:** `Tab` next tab · `Shift+Tab` previous tab · `Enter` select · `Escape` close · `Ctrl+J/K` down/up. Tabs in order: **apps · run · windows · wallpapers**.

## Apps

| Key | Action |
|---|---|
| `Mod+w` | brave |
| `Mod+Shift+w` | librewolf |
| `Mod+Alt+w` | firefox |
| `Mod+n` | thunar file manager |
| `Mod+p` | audio output switcher (rofi → pactl) |
| `Mod+Shift+p` | power profiles menu (systemd power profiles) |
| `XF86PowerOff` | power profiles menu |

## Screenshots

All saved to `~/Pictures/SrennShot/` *(sic — upstream typo preserved)*. Ctrl variants copy to clipboard instead.

| Key | Action |
|---|---|
| `Print` | full screen → file |
| `Mod+Print` | active window → file |
| `Shift+Print` | region select → file |
| `Ctrl+Print` | full screen → clipboard |
| `Ctrl+Mod+Print` | active window → clipboard |
| `Ctrl+Shift+Print` | region select → clipboard |
| `Mod+Shift+s` | region select → `~/Pictures/Screenshots/` + clipboard + notify |

## Media keys

| Key | Action |
|---|---|
| `XF86AudioRaiseVolume` / `XF86AudioLowerVolume` | volume ±5% |
| `Mod+XF86AudioRaiseVolume` / `Mod+XF86AudioLowerVolume` | volume ±1% (fine control) |
| `XF86AudioMute` | toggle mute |
| `XF86AudioPlay` / `Pause` / `Next` / `Prev` | playerctl (Spotify, MPRIS players) |
| `XF86MonBrightnessUp` / `Down` | brightness ±5% (laptops only — no-op on desktops) |

## Resize mode (`Mod+r`)

Inside resize mode:

| Key | Action |
|---|---|
| `j` / `k` / `l` / `;` | shrink width / grow height / shrink height / grow width |
| `←` / `↓` / `↑` / `→` | same with arrows |
| `Enter` / `Escape` | leave resize mode |

## Disabled / commented-out

These are present in the config but commented — uncomment to use:

- `Mod+l` — `i3-msg exit` (logout to display manager). Disabled because the default i3 `Mod+l` (focus right) is more useful day-to-day.
- `Mod+c` — rofi clipboard via `greenclip`. Disabled because `rofi-greenclip` isn't installed.
- `xss-lock` idle locker — disabled because the lockscreen was excluded from this bundle.
