#!/usr/bin/env bash
# Basic dotfiles installer.
# Copies configs into ~/.config and the wallpaper into ~/Pictures/Wallpapers.
# Backs up anything it would overwrite.

set -euo pipefail

DOTFILES_DIR="$( cd "$( dirname "${BASH_SOURCE[0]}" )" && pwd )"
CONFIG_SRC="$DOTFILES_DIR/config"
WALLPAPER_SRC="$DOTFILES_DIR/wallpapers"
DEST_CONFIG="$HOME/.config"
DEST_WALLPAPER="$HOME/Pictures/Wallpapers"
STAMP="$(date +%Y%m%d-%H%M%S)"
BACKUP_DIR="$HOME/.config/_bak/dotfiles-install-$STAMP"

bold() { printf '\033[1m%s\033[0m\n' "$*"; }
info() { printf '  -> %s\n' "$*"; }

bold "Installing dotfiles from: $DOTFILES_DIR"
mkdir -p "$DEST_CONFIG" "$DEST_WALLPAPER" "$BACKUP_DIR"

# --- copy configs (back up any existing target) ---
for entry in "$CONFIG_SRC"/*; do
  name="$(basename "$entry")"
  target="$DEST_CONFIG/$name"
  if [ -e "$target" ]; then
    info "Backing up existing $target -> $BACKUP_DIR/$name"
    mv "$target" "$BACKUP_DIR/$name"
  fi
  info "Installing $name"
  cp -r "$entry" "$target"
done

# --- wallpaper ---
for wp in "$WALLPAPER_SRC"/*; do
  [ -e "$wp" ] || continue
  name="$(basename "$wp")"
  target="$DEST_WALLPAPER/$name"
  if [ -e "$target" ]; then
    info "Wallpaper $name already exists, leaving in place"
  else
    info "Installing wallpaper $name"
    cp "$wp" "$target"
  fi
done

# --- patch hardcoded /home/toeesh paths to $HOME ---
# eww.scss imports an absolute path to the pywal colors file.
EWW_SCSS="$DEST_CONFIG/eww/eww.scss"
if [ -f "$EWW_SCSS" ]; then
  info "Patching $EWW_SCSS to use $HOME"
  sed -i "s|/home/toeesh|$HOME|g" "$EWW_SCSS"
fi

# --- screenshots directory referenced by i3 keybinds ---
mkdir -p "$HOME/Pictures/SrennShot"

# --- plank dock: launchers land in ~/.config/plank via the copy loop above;
#     the Pywal theme lives outside ~/.config and the dock layout lives in dconf. ---
PLANK_SRC="$DOTFILES_DIR/plank"
if [ -d "$PLANK_SRC" ]; then
  # patch hardcoded /home/toeesh path in the osu launcher item
  for item in "$DEST_CONFIG"/plank/dock1/launchers/*.dockitem; do
    [ -f "$item" ] && sed -i "s|/home/toeesh|$HOME|g" "$item"
  done
  # install the Pywal plank theme
  if [ -d "$PLANK_SRC/themes" ]; then
    info "Installing plank themes to ~/.local/share/plank/themes"
    mkdir -p "$HOME/.local/share/plank/themes"
    cp -r "$PLANK_SRC"/themes/* "$HOME/.local/share/plank/themes/"
  fi
  # load the saved dock layout/settings into dconf
  if command -v dconf >/dev/null 2>&1 && [ -f "$PLANK_SRC/plank.dconf" ]; then
    info "Loading plank settings into dconf (/net/launchpad/plank/)"
    dconf load /net/launchpad/plank/ < "$PLANK_SRC/plank.dconf" || \
      info "dconf load failed (non-fatal); import $PLANK_SRC/plank.dconf manually"
  fi
fi

# --- generate pywal colors so eww/alacritty/etc. have something to read ---
if command -v wal >/dev/null 2>&1; then
  WP="$DEST_WALLPAPER/glt.png"
  if [ -f "$WP" ]; then
    info "Generating pywal colors from wallpaper"
    wal -i "$WP" -n -q || info "pywal failed (non-fatal); run 'wal -i $WP' manually later"
  fi
else
  info "pywal (python-pywal) not installed yet — install it, then run: wal -i $DEST_WALLPAPER/glt.png"
fi

bold "Done."
echo
echo "Backed up replaced configs to: $BACKUP_DIR"
echo "Next steps:"
echo "  1. Read README.md and install the listed packages with pacman/yay."
echo "  2. Log into an i3 session (via your display manager or .xinitrc)."
echo "  3. If polybar glyphs look like boxes, install a Nerd Font:"
echo "       sudo pacman -S ttf-jetbrains-mono-nerd"
