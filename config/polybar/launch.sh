#!/usr/bin/env bash
killall -q polybar
while pgrep -x polybar >/dev/null; do sleep 0.2; done
for m in $(xrandr --query | awk '/ connected/ {print $1}'); do
    MONITOR=$m polybar --reload Bar1 >/tmp/polybar-$m.log 2>&1 & disown
done
