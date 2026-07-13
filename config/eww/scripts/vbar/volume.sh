#!/usr/bin/env bash
# Volume backend for the vertical bar.
#   volume.sh           -> JSON {"vol":N,"muted":bool}   (poll)
#   volume.sh up|down   -> nudge volume +/-5%            (scroll)
#   volume.sh mute      -> toggle mute                   (click)

case "${1:-state}" in
    up)   pamixer -i 5 >/dev/null 2>&1 ;;
    down) pamixer -d 5 >/dev/null 2>&1 ;;
    mute) pamixer -t   >/dev/null 2>&1 ;;
    state|*)
        vol=$(pamixer --get-volume 2>/dev/null); vol=${vol:-0}
        muted=$(pamixer --get-mute 2>/dev/null); muted=${muted:-false}
        jq -nc --argjson vol "$vol" --argjson muted "$muted" '{vol:$vol, muted:$muted}'
        ;;
esac
