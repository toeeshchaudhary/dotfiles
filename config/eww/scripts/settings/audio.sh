#!/usr/bin/env bash
# Audio backend for the eww settings panel.
# Usage:
#   audio.sh state             — JSON: {"volume":N,"muted":bool,"sink":"name","sinks":[{id,name,desc,active}]}
#   audio.sh set-volume N      — set sink volume to N (0-100)
#   audio.sh toggle-mute
#   audio.sh set-sink <name>   — switch default sink and move existing streams

set -euo pipefail

cmd="${1:-state}"

case "$cmd" in
    state)
        sink=$(pactl get-default-sink 2>/dev/null || echo "")
        vol=$(pamixer --sink "$sink" --get-volume 2>/dev/null || echo 0)
        muted=$(pamixer --sink "$sink" --get-mute 2>/dev/null || echo false)

        sinks_json=$(pactl -f json list sinks 2>/dev/null | \
            jq -c --arg active "$sink" '[.[] | {
                id: .index,
                name: .name,
                desc: (.description // .name),
                active: (.name == $active)
            }]' 2>/dev/null || echo "[]")

        jq -nc \
            --argjson volume "$vol" \
            --arg muted "$muted" \
            --arg sink "$sink" \
            --argjson sinks "$sinks_json" \
            '{volume:$volume, muted:($muted=="true"), sink:$sink, sinks:$sinks}'
        ;;
    set-volume)
        sink=$(pactl get-default-sink)
        pamixer --sink "$sink" --set-volume "$2"
        ;;
    toggle-mute)
        sink=$(pactl get-default-sink)
        pamixer --sink "$sink" --toggle-mute
        ;;
    set-sink)
        pactl set-default-sink "$2"
        # Move existing streams to the new sink so the change is audible immediately.
        pactl list short sink-inputs | awk '{print $1}' | while read -r id; do
            pactl move-sink-input "$id" "$2" 2>/dev/null || true
        done
        ;;
    *)
        echo "unknown subcommand: $cmd" >&2
        exit 1
        ;;
esac
