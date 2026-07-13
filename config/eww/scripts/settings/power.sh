#!/usr/bin/env bash
# Power backend: power profile + lifecycle actions.
# Usage:
#   power.sh state
#   power.sh set-profile <performance|balanced|power-saver>
#   power.sh action <lock|logout|suspend|reboot|shutdown>

set -euo pipefail
cmd="${1:-state}"

case "$cmd" in
    state)
        profile=""
        if command -v powerprofilesctl >/dev/null 2>&1; then
            profile=$(powerprofilesctl get 2>/dev/null || echo "")
        fi
        jq -nc --arg profile "$profile" '{profile:$profile}'
        ;;
    set-profile)
        powerprofilesctl set "$2"
        ;;
    action)
        case "$2" in
            lock)     i3-msg exit ;;
            logout)   i3-msg exit ;;
            suspend)  systemctl suspend ;;
            reboot)   systemctl reboot ;;
            shutdown) systemctl poweroff ;;
            *) echo "unknown action: $2" >&2; exit 1 ;;
        esac
        ;;
    *)
        echo "unknown subcommand: $cmd" >&2; exit 1 ;;
esac
