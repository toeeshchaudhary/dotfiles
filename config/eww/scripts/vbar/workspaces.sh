#!/usr/bin/env bash
# Streams eww markup for the vertical workspace list.
# Emits once on start, then again on every i3 workspace event.
# Output is a (box ...) of clickable per-workspace buttons; the focused
# one gets the .ws-active class. Consumed by a deflisten in vbar.yuck.

emit() {
    local out
    out=$(i3-msg -t get_workspaces 2>/dev/null | jq -r '
        sort_by(.num)
        | map(
            "(button :class \"ws-btn"
            + (if .focused then " ws-active" else "" end) + "\""
            + " :onclick \"i3-msg workspace number " + (.num|tostring) + " >/dev/null\""
            + " \"" + (.num|tostring) + "\")"
          )
        | join(" ")
    ')
    echo "(box :class \"vbar-ws\" :orientation \"v\" :space-evenly false :spacing 4 :valign \"start\" ${out})"
}

emit
# -m keeps the connection open and streams one event per change.
# jq -c normalises each event to a single line so `read` fires once per event.
i3-msg -t subscribe -m '[ "workspace" ]' 2>/dev/null \
    | jq -c --unbuffered '.change' 2>/dev/null \
    | while read -r _; do emit; done
