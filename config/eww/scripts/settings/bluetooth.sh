#!/usr/bin/env bash
# Bluetooth backend: adapter power + paired devices. Pairing/scan defers to rofi-bluetooth.
# Usage:
#   bluetooth.sh state
#   bluetooth.sh toggle-power
#   bluetooth.sh connect <mac>
#   bluetooth.sh disconnect <mac>
#   bluetooth.sh manage          — launches rofi-bluetooth

set -euo pipefail
cmd="${1:-state}"

if ! command -v bluetoothctl >/dev/null 2>&1; then
    jq -nc '{available:false, powered:false, devices:[]}'
    exit 0
fi

case "$cmd" in
    state)
        show=$(bluetoothctl show 2>/dev/null || true)
        powered="false"
        if printf '%s\n' "$show" | grep -q 'Powered: yes'; then
            powered="true"
        fi

        # Paired devices with current connection state.
        devs_json='[]'
        if [ "$powered" = "true" ]; then
            paired=$(bluetoothctl devices Paired 2>/dev/null || true)
            devs_json='[]'
            tmp=$(mktemp)
            printf '%s\n' "$paired" | awk 'NF{ mac=$2; $1=""; $2=""; sub(/^  */,""); print mac"\t"$0 }' \
            | while IFS=$'\t' read -r mac name; do
                info=$(bluetoothctl info "$mac" 2>/dev/null || true)
                connected="no"
                if printf '%s\n' "$info" | grep -q 'Connected: yes'; then connected="yes"; fi
                jq -nc --arg mac "$mac" --arg name "$name" \
                    --arg connected "$connected" \
                    '{mac:$mac, name:$name, connected:($connected=="yes")}' >> "$tmp"
            done
            if [ -s "$tmp" ]; then
                devs_json=$(jq -sc '.' < "$tmp")
            fi
            rm -f "$tmp"
        fi

        jq -nc \
            --arg powered "$powered" \
            --argjson devs "$devs_json" \
            '{available:true, powered:($powered=="true"), devices:$devs}'
        ;;
    toggle-power)
        powered_raw=$(bluetoothctl show | awk -F': ' '/Powered:/{print $2; exit}')
        if [ "$powered_raw" = "yes" ]; then
            bluetoothctl power off >/dev/null
        else
            bluetoothctl power on >/dev/null
        fi
        ;;
    connect)
        bluetoothctl connect "$2" >/dev/null 2>&1 &
        ;;
    disconnect)
        bluetoothctl disconnect "$2" >/dev/null 2>&1 &
        ;;
    manage)
        setsid ~/.config/rofi/scripts/rofi-bluetooth >/dev/null 2>&1 < /dev/null &
        ;;
    *)
        echo "unknown subcommand: $cmd" >&2; exit 1 ;;
esac
