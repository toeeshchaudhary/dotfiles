#!/usr/bin/env bash
# Multi-stage idle handler (replaces the old xss-lock + idle-lock.sh dance).
#
#   ~4.5 min idle -> dim the backlight   (canceller restores it on activity)
#   ~5   min idle -> restore brightness, then lock with xsecurelock
#   +5s once locked -> xsecurelock DPMS-powers the panels off (handled inside lock)
#
# No xrandr here on purpose: the old script did `xrandr --output eDP-1 --off`,
# which made i3 evacuate that screen's workspaces onto HDMI-1-0 and forced a
# mode renegotiation (the "flash + everything moves" problem). xsecurelock
# simply covers every output, so the layout is untouched.

pkill -x xidlehook 2>/dev/null

DIM_AFTER=270    # seconds of idle before dimming
LOCK_AFTER=30    # additional seconds after dimming before locking (300s total)

exec xidlehook \
    --not-when-fullscreen \
    --timer "$DIM_AFTER" \
        'brightnessctl -sq set 10%' \
        'brightnessctl -rq' \
    --timer "$LOCK_AFTER" \
        'brightnessctl -rq; ~/.local/bin/lock' \
        ''
