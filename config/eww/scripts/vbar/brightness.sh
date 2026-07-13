#!/usr/bin/env bash
# Brightness backend for the vertical bar.
#   brightness.sh         -> integer percent 0-100   (poll)
#   brightness.sh up|down -> nudge +/-5%             (scroll)

case "${1:-state}" in
    up)   brightnessctl set 5%+ -q >/dev/null 2>&1 ;;
    down) brightnessctl set 5%- -q >/dev/null 2>&1 ;;
    state|*)
        cur=$(brightnessctl get 2>/dev/null); cur=${cur:-0}
        max=$(brightnessctl max 2>/dev/null); max=${max:-1}
        [ "$max" -le 0 ] && max=1
        echo $(( cur * 100 / max ))
        ;;
esac
