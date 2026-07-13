#!/usr/bin/env bash
# Network backend: wifi status + toggle. Picking an SSID delegates to rofi-network.
# Usage:
#   network.sh state
#   network.sh toggle-wifi
#   network.sh pick

set -euo pipefail
cmd="${1:-state}"

case "$cmd" in
    state)
        wifi_on=$(nmcli -t radio wifi 2>/dev/null || echo "disabled")
        ssid=$(nmcli -t -f ACTIVE,SSID dev wifi 2>/dev/null | awk -F: '$1=="yes"{print $2; exit}')
        ssid=${ssid:-""}
        # Ethernet up?
        eth=$(nmcli -t -f DEVICE,TYPE,STATE device 2>/dev/null \
            | awk -F: '$2=="ethernet" && $3=="connected"{print $1; exit}')
        eth=${eth:-""}

        jq -nc \
            --arg wifi_on "$wifi_on" \
            --arg ssid "$ssid" \
            --arg eth "$eth" \
            '{wifi_on:($wifi_on=="enabled"), ssid:$ssid, eth:$eth}'
        ;;
    toggle-wifi)
        cur=$(nmcli -t radio wifi)
        if [ "$cur" = "enabled" ]; then
            nmcli radio wifi off
        else
            nmcli radio wifi on
        fi
        ;;
    pick)
        # Re-use the existing rofi network picker.
        setsid ~/.config/rofi/scripts/rofi-network >/dev/null 2>&1 < /dev/null &
        ;;
    *)
        echo "unknown subcommand: $cmd" >&2; exit 1 ;;
esac
