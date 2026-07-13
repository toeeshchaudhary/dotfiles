#!/usr/bin/env bash
# Music backend for the vertical bar. Returns "artist - title" while a
# player is Playing, else empty (the widget hides on empty output).
# playerctl is optional on this system, so degrade silently if absent.

command -v playerctl >/dev/null 2>&1 || { echo ""; exit 0; }
[ "$(playerctl status 2>/dev/null)" = "Playing" ] || { echo ""; exit 0; }
playerctl metadata --format '{{artist}} - {{title}}' 2>/dev/null
