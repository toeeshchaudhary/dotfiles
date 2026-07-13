#!/usr/bin/env bash
# Display backend: brightness, autorandr profiles, redshift toggle.
# Usage:
#   display.sh state
#   display.sh set-brightness N         — 0-100
#   display.sh apply-profile <name>
#   display.sh toggle-redshift

set -euo pipefail
cmd="${1:-state}"

case "$cmd" in
    state)
        max=$(brightnessctl m 2>/dev/null || echo 1)
        cur=$(brightnessctl g 2>/dev/null || echo 0)
        bright=$(( cur * 100 / (max > 0 ? max : 1) ))

        profiles_json='[]'
        if command -v autorandr >/dev/null 2>&1; then
            active=$(autorandr --current 2>/dev/null | head -1 || echo "")
            profiles_json=$(autorandr 2>/dev/null \
                | sed 's/ (detected)//;s/ (current)//' \
                | jq -R --arg active "$active" -s 'split("\n") | map(select(length > 0)) | map({name: ., active: (. == $active)})' \
                || echo '[]')
        fi

        redshift=false
        if pgrep -x redshift >/dev/null 2>&1; then redshift=true; fi

        jq -nc \
            --argjson brightness "$bright" \
            --argjson profiles "$profiles_json" \
            --arg redshift "$redshift" \
            '{brightness:$brightness, profiles:$profiles, redshift:($redshift=="true")}'
        ;;
    set-brightness)
        brightnessctl set "${2}%" >/dev/null
        ;;
    apply-profile)
        autorandr --load "$2" 2>/dev/null || autorandr "$2"
        ;;
    toggle-redshift)
        if pgrep -x redshift >/dev/null 2>&1; then
            pkill -x redshift
        else
            setsid redshift >/dev/null 2>&1 < /dev/null &
        fi
        ;;
    *)
        echo "unknown subcommand: $cmd" >&2; exit 1 ;;
esac
