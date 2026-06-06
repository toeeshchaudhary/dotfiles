# Install guide

## What `install.sh` actually does

Run `./install.sh` from the bundle root. In order:

1. **Resolves paths.** Sources `config/` and `wallpapers/` relative to the script's own directory, so the bundle works no matter where you put it.
2. **Creates a backup directory** at `~/.config/_bak/dotfiles-install-<YYYYMMDD-HHMMSS>/`. Anything it would overwrite gets moved here first — never deleted. Roll back by moving these directories back.
3. **Copies each config directory** into `~/.config/<name>`. Existing targets are moved to the backup dir before being replaced.
4. **Installs the wallpaper** into `~/Pictures/Wallpapers/`. If `glt.png` already exists there it's left alone (your existing collection is safe).
5. **Patches `~/.config/eww/eww.scss`** to replace the bundled `/home/toeesh/...` absolute import path with `$HOME` for your user. Without this eww would fail to compile its stylesheet.
6. **Creates `~/Pictures/SrennShot/`** (yes, sic — upstream typo preserved because the i3 keybinds expect this name). This is where screenshots go.
7. **Runs `wal -i <wallpaper>`** if `python-pywal` is installed, generating the initial color palette under `~/.cache/wal/`. If pywal isn't installed yet, the script just prints a reminder.
8. **Prints next steps.**

It is idempotent — running it twice just creates a second backup. It never touches files outside `~/.config/`, `~/Pictures/Wallpapers/`, `~/Pictures/SrennShot/`, and `~/.cache/`.

---

## Package dependencies

### Core — install before logging into i3

Without these, the bar won't start or the keybinds will silently fail:

```bash
sudo pacman -S \
  i3-wm i3status xorg-server xorg-xinit xorg-xrandr xorg-xset xorg-xsetroot \
  picom polybar alacritty kitty rofi dunst \
  feh imagemagick maim \
  pamixer alsa-utils pulseaudio-alsa \
  dex network-manager-applet \
  python-pywal
```

What each one is for:

| Package | Why |
|---|---|
| `i3-wm`, `i3status` | the window manager itself |
| `xorg-*` | X11 server + utilities (`xrandr` for monitors, `xset` for screen blank, `xsetroot` for cursor) |
| `picom` | compositor — without it windows have no transparency/shadows |
| `polybar` | the top bar |
| `alacritty`, `kitty` | terminals (i3 launches alacritty on Mod+Return; kitty shipped with the upstream rice) |
| `rofi` | launcher (Mod+d) |
| `dunst` | notification daemon (without it, app notifications are silently dropped) |
| `feh` | sets the wallpaper |
| `imagemagick` | provides `magick` — pywal uses it to extract colors |
| `maim` | screenshot tool used by Print/Mod+Print/Shift+Print |
| `pamixer`, `alsa-utils`, `pulseaudio-alsa` | volume control on XF86Audio* keys |
| `dex` | runs `~/.config/autostart/*.desktop` entries on i3 start |
| `network-manager-applet` | system-tray icon for NetworkManager |
| `python-pywal` | generates the color palette from the wallpaper |

### Fonts (mandatory)

```bash
sudo pacman -S ttf-jetbrains-mono ttf-jetbrains-mono-nerd noto-fonts noto-fonts-emoji
```

- `ttf-jetbrains-mono` — the primary font, referenced as `"JetBrains Mono"` in every config.
- `ttf-jetbrains-mono-nerd` — needed for polybar's status glyphs (CPU, RAM icons etc.). Without it those render as empty boxes.
- `noto-fonts`, `noto-fonts-emoji` — covers CJK + emoji fallback so window titles in non-Latin scripts don't render as tofu.

> **The Nerd Font package replaces plain JetBrains Mono.** That's fine — fontconfig still resolves `"JetBrains Mono"` to the patched build, and you get the glyphs. If you'd rather keep plain JBM and only add the symbol glyphs as a fallback, install `ttf-nerd-fonts-symbols-mono` instead of `-nerd`.

### Recommended quality-of-life

Referenced by config but optional:

```bash
sudo pacman -S \
  zsh starship \
  eza bat fzf zoxide \
  tmux \
  ripgrep fd \
  btop fastfetch \
  xclip \
  papirus-icon-theme
```

| Package | Why |
|---|---|
| `zsh` | shell (set as default via `chsh -s /usr/bin/zsh` after install) |
| `starship` | prompt — `starship.toml` is bundled |
| `eza`, `bat` | modern `ls` / `cat` replacements |
| `fzf`, `zoxide` | fuzzy finder + smart `cd` |
| `tmux` | terminal multiplexer |
| `ripgrep`, `fd` | fast file/text search |
| `btop`, `fastfetch` | system monitor + neofetch-style intro |
| `xclip` | clipboard from terminal |
| `papirus-icon-theme` | icon theme rofi uses for app icons (referenced as `icon-theme: "Papirus-Dark"` in `config.rasi`) |

### AUR (use `yay`)

```bash
yay -S eww
```

Eww (ElKowar's Wacky Widgets) isn't in the official repos. The config is bundled but no widget is auto-started, so this is optional — only install if you plan to actually open the widgets.

### Skipping a package

If you skip a package, the corresponding feature just won't work — nothing else breaks. e.g. skip `pamixer` and the volume keys do nothing; skip `papirus-icon-theme` and rofi shows fallback icons; skip the Nerd Font and polybar shows boxes where the glyphs would be.

---

## Post-install checklist

```bash
# 1. Verify pywal generated the palette
ls ~/.cache/wal/colors.scss   # should exist

# 2. Verify the wallpaper is in place
ls ~/Pictures/Wallpapers/glt.png

# 3. Set zsh as your default shell (if installed)
chsh -s /usr/bin/zsh

# 4. Log out, then log into an i3 session
```

If you don't have a display manager, the minimal `~/.xinitrc` is:

```bash
echo "exec i3" > ~/.xinitrc
startx
```

If you do have one (SDDM / LightDM / GDM), pick **i3** from the session dropdown on the login screen.

---

## First-boot verification

After logging into i3:

| Check | Command / expectation |
|---|---|
| Polybar started | top bar visible. If not: run `~/.config/polybar/launch.sh` from a terminal and read the error. |
| Wallpaper loaded | not a black screen. If black: `feh --no-fehbg --bg-fill ~/Pictures/Wallpapers/glt.png` |
| Compositor running | windows have a slight transparency. If everything is opaque: `pgrep picom` should print a PID. |
| Notifications work | `notify-send "hello"` — should pop up top-right. |
| Screenshots work | press `Print` — `~/Pictures/SrennShot/Pic_*.png` should appear. |
| Launcher works | `Mod+d` opens rofi with four tabs (apps / run / windows / wallpapers). Tab cycles tabs. |
| Volume keys work | press XF86AudioRaiseVolume / lower — `pamixer --get-volume` reflects the change. |

If any of these fail, see [`TROUBLESHOOTING.md`](TROUBLESHOOTING.md).

---

## Rolling back

The installer never deletes anything. To restore the previous configs:

```bash
BACKUP=~/.config/_bak/dotfiles-install-<timestamp>   # tab-complete to find yours
for dir in "$BACKUP"/*; do
    name=$(basename "$dir")
    rm -rf ~/.config/"$name"
    mv "$dir" ~/.config/"$name"
done
```

Reload i3 (`Mod+Shift+r`) and you're back where you started.
