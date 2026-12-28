#!/usr/bin/env bash
set -euo pipefail

WATCH_DIR="${1:-$HOME/scripts}"
STATE_DIR="${XDG_DATA_HOME:-$HOME/.local/share}/scriptguard"
REGISTRY="${STATE_DIR}/registry.tsv"

mkdir -p "$WATCH_DIR" "$STATE_DIR"
touch "$REGISTRY"

if ! command -v inotifywait >/dev/null 2>&1; then
    echo "[scriptguard-watch] ERROR: inotifywait not found. Install inotify-tools." >&2
    exit 1
fi

inotifywait -m -r -e close_write,moved_to --format '%w%f' "$WATCH_DIR" | while read -r FILE; do
    if [[ "$FILE" == *.sh ]] || head -n 1 "$FILE" 2>/dev/null | grep -qE '^#!.*(bash|sh)'; then
        HASH="$(sha256sum "$FILE" 2>/dev/null | awk '{print $1}')"
        [[ -z "$HASH" ]] && continue

        if ! awk -F'\t' -v h="$HASH" '$1 == h {found=1; exit} END {exit !found}' "$REGISTRY"; then
            NOW="$(date -Iseconds)"
            echo -e "${HASH}\tUNTESTED\t${FILE}\t${NOW}" >> "$REGISTRY"
            echo "[scriptguard-watch] Registered new UNTESTED script: ${FILE}"
        fi
    fi
done
