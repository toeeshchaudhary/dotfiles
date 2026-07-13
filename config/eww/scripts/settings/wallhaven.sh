#!/usr/bin/env bash
# Wallhaven backend for the Rice Settings theme tab.
# Searches wallhaven.cc (SFW), caches thumbnails locally, and downloads
# the full-res image on click before handing it to the palette engine.
#
# Usage:
#   wallhaven.sh state              JSON: {status, query, results:[[item,...],...]}
#   wallhaven.sh search "<query>"   run a search, cache thumbs
#   wallhaven.sh download "<url>"   download full image to ~/Pictures/Wallpapers + apply
#
# An `item` is {id, thumb(local path), full(url), res}.

set -uo pipefail

CACHE="$HOME/.cache/rice/wallhaven"
THUMBS="$CACHE/thumbs"
RESULTS="$CACHE/results.json"
STATUS="$CACHE/status"
QUERY="$CACHE/query"
WALL_DIR="$HOME/Pictures/Wallpapers"
RT="$HOME/.config/rice/theme/rice-theme"
API="https://wallhaven.cc/api/v1/search"
LIMIT=12

mkdir -p "$THUMBS" "$WALL_DIR"
[ -f "$RESULTS" ] || echo '[]' > "$RESULTS"
[ -f "$STATUS" ]  || echo 'idle' > "$STATUS"

set_status() { printf '%s' "$1" > "$STATUS"; }

cmd="${1:-state}"
case "$cmd" in
    state)
        jq -nc \
            --arg s "$(cat "$STATUS" 2>/dev/null || echo idle)" \
            --arg q "$(cat "$QUERY" 2>/dev/null || echo '')" \
            --argjson r "$(cat "$RESULTS" 2>/dev/null || echo '[]')" \
            '{status:$s, query:$q, results:$r}'
        ;;

    search)
        q="${2:-}"
        printf '%s' "$q" > "$QUERY"
        if [ -z "${q// /}" ]; then
            echo '[]' > "$RESULTS"; set_status idle; exit 0
        fi
        set_status searching
        resp=$(curl -fsS --max-time 20 -G "$API" \
            --data-urlencode "q=$q" \
            --data-urlencode "categories=111" \
            --data-urlencode "purity=100" \
            --data-urlencode "sorting=relevance" \
            --data-urlencode "page=1" 2>/dev/null) || { echo '[]' > "$RESULTS"; set_status error; exit 0; }

        # tab-separated: id, thumb-url, full-url, resolution
        mapfile -t lines < <(printf '%s' "$resp" \
            | jq -r --argjson n "$LIMIT" '.data[:$n][] | [.id, .thumbs.small, .path, .resolution] | @tsv' 2>/dev/null)

        # fetch every thumbnail in parallel — sequential was the slow part
        for line in "${lines[@]}"; do
            IFS=$'\t' read -r id thumb _ _ <<< "$line"
            [ -n "${id:-}" ] || continue
            tf="$THUMBS/$id.jpg"
            [ -s "$tf" ] || curl -fsSL --max-time 12 -o "$tf" "$thumb" 2>/dev/null &
        done
        wait

        # assemble results from the thumbnails that actually landed
        items='[]'
        for line in "${lines[@]}"; do
            IFS=$'\t' read -r id thumb full res <<< "$line"
            [ -n "${id:-}" ] || continue
            tf="$THUMBS/$id.jpg"
            [ -s "$tf" ] || continue
            items=$(jq -c --arg id "$id" --arg thumb "$tf" --arg full "$full" --arg res "$res" \
                '. + [{id:$id, thumb:$thumb, full:$full, res:$res}]' <<< "$items")
        done

        # chunk into rows of 2 for the grid
        jq -c '[range(0; length; 2) as $i | .[$i:$i+2]]' <<< "$items" > "$RESULTS"
        if [ "$(jq 'length' <<< "$items")" -eq 0 ]; then set_status empty; else set_status done; fi
        ;;

    download)
        full="${2:?usage: wallhaven.sh download <url>}"
        fname="${full##*/}"
        case "$fname" in
            *.jpg|*.jpeg|*.png|*.webp) ;;
            *) fname="wallhaven-$(printf '%s' "$full" | md5sum | cut -c1-12).jpg" ;;
        esac
        dest="$WALL_DIR/$fname"
        set_status downloading

        # reuse only a previously-downloaded file that still decodes cleanly
        if [ -s "$dest" ] && magick identify "$dest" >/dev/null 2>&1; then
            "$RT" wallpaper "$dest"; set_status applied; exit 0
        fi

        # Download to a unique temp file, then atomically move into place.
        # This means a partial/aborted transfer or a double-click can never
        # corrupt the destination. `curl -f` exits non-zero on an incomplete
        # transfer, so a zero exit ⇒ the body was fully received.
        tmp=$(mktemp "${TMPDIR:-/tmp}/wh-dl-XXXXXX") || { set_status error; exit 1; }
        if ! curl -fL --connect-timeout 15 --max-time 300 --retry 2 \
                  -A "Mozilla/5.0 (X11; Linux x86_64) rice-settings" \
                  -o "$tmp" "$full" 2>/dev/null; then
            rm -f "$tmp"; set_status error; exit 1
        fi
        # reject anything that is not a decodable image (HTML error page,
        # truncated file, wrong content-type, …)
        if ! magick identify "$tmp" >/dev/null 2>&1; then
            rm -f "$tmp"; set_status error; exit 1
        fi
        mv -f "$tmp" "$dest"
        "$RT" wallpaper "$dest"
        set_status applied
        ;;

    *)
        echo "unknown subcommand: $cmd" >&2; exit 1 ;;
esac
