#!/usr/bin/env bash
# Theme backend for the Rice Settings theme tab.
# Delegates colour/wallpaper work to rice-theme (the palette engine).
# Usage:
#   theme.sh state                 JSON: {current, mode, wallpapers, wall_rows}
#   theme.sh set-wallpaper <path>  apply a local wallpaper (+recolour if adaptive)
#   theme.sh set-mode <default|adaptive>
#   theme.sh regen                 re-render the palette from current state

set -euo pipefail
cmd="${1:-state}"
WALL_DIR="$HOME/Pictures/Wallpapers"
CUR_FILE="$HOME/.cache/last-wallpaper"
RT="$HOME/.config/rice/theme/rice-theme"

case "$cmd" in
    state)
        current=""
        if [ -L "$CUR_FILE" ]; then current=$(readlink -f "$CUR_FILE" 2>/dev/null || echo "")
        elif [ -f "$CUR_FILE" ]; then current=$(cat "$CUR_FILE" 2>/dev/null || echo ""); fi
        mode=$("$RT" get-mode 2>/dev/null || echo default)

        walls_json='[]'
        if [ -d "$WALL_DIR" ]; then
            walls_json=$(find "$WALL_DIR" -maxdepth 2 -type f \
                \( -iname '*.png' -o -iname '*.jpg' -o -iname '*.jpeg' -o -iname '*.webp' \) \
                | sort \
                | jq -R --arg cur "$current" -s 'split("\n") | map(select(length>0)) | map({path:., name:(.|split("/")|last), active:(. == $cur)})')
        fi
        # chunk into rows of 2 for the thumbnail grid
        rows_json=$(echo "$walls_json" | jq -c '[range(0; length; 2) as $i | .[$i:$i+2]]')

        jq -nc --argjson walls "$walls_json" --argjson rows "$rows_json" \
               --arg current "$current" --arg mode "$mode" \
            '{current:$current, mode:$mode, wallpapers:$walls, wall_rows:$rows}'
        ;;
    set-wallpaper)
        "$RT" wallpaper "$2"
        ;;
    set-mode)
        "$RT" mode "$2"
        ;;
    regen)
        "$RT" apply
        ;;
    *)
        echo "unknown subcommand: $cmd" >&2; exit 1 ;;
esac
