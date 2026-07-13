#!/usr/bin/env bash
# Rofi script-mode wallpaper picker.
# Lists image files under ~/Pictures (skipping Screenshots, Raws), and on
# selection sets the wallpaper via feh + regenerates the pywal palette.
#
# Wired up in ~/.config/rofi/config.rasi via the `wallpapers:` modi entry.

set -u

PIC_DIR="$HOME/Pictures"
MARKER="$HOME/.cache/last-wallpaper"

if [ -z "${1:-}" ]; then
    # Initial listing.
    [ -d "$PIC_DIR" ] || exit 0
    cd "$PIC_DIR"
    find . \
        \( -type d \( -iname Screenshots -o -iname Raws -o -iname .thumbnails \) -prune \) -o \
        -type f \( -iname '*.jpg' -o -iname '*.jpeg' -o -iname '*.png' -o -iname '*.webp' \) \
        -printf '%P\n' 2>/dev/null | sort
    exit 0
fi

# Selection: $1 is a path relative to ~/Pictures.
SELECTED="$PIC_DIR/$1"
[ -f "$SELECTED" ] || exit 0

# Hand off to the palette engine: it sets the wallpaper, regenerates the
# pywal cache, and recolours the whole rice when colour mode is adaptive.
RT="$HOME/.config/rice/theme/rice-theme"
if [ -x "$RT" ]; then
    "$RT" wallpaper "$SELECTED"
else
    feh --no-fehbg --bg-fill "$SELECTED" >/dev/null 2>&1 &
    command -v wal >/dev/null 2>&1 && wal -i "$SELECTED" -n -q >/dev/null 2>&1 &
    mkdir -p "$(dirname "$MARKER")"
    ln -sfn "$SELECTED" "$MARKER"
fi

exit 0
