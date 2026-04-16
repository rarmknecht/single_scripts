#!/usr/bin/env bash
# resize-images.sh — shrink any image in CWD to under 1 MB (in-place)
# Requires: ImageMagick (magick)

set -euo pipefail

MAX=$((1024 * 1024))  # 1 MiB

filesize() { stat -c%s "$1" 2>/dev/null || stat -f%z "$1"; }

found=0
shopt -s nullglob nocaseglob
for f in *.jpg *.jpeg *.png *.gif *.webp *.tiff *.tif *.bmp; do
    [[ -f "$f" ]] || continue
    found=1

    size=$(filesize "$f")
    if (( size <= MAX )); then
        printf "  ok     %s  (%dKB)\n" "$f" "$(( size / 1024 ))"
        continue
    fi

    # Smart first guess: reduce dimensions by sqrt(target/current) with 10% safety margin
    pct=$(awk "BEGIN { v = sqrt($MAX / $size) * 90; printf \"%d\", (v < 5 ? 5 : v) }")

    printf "resize  %s  (%dKB) " "$f" "$(( size / 1024 ))"

    success=0
    for attempt in 1 2 3 4 5 6; do
        magick "$f" -resize "${pct}%" -quality 82 "${f}.tmp"
        new_size=$(filesize "${f}.tmp")
        if (( new_size <= MAX )); then
            mv "${f}.tmp" "$f"
            printf "→ %dKB  (scale=%d%%)\n" "$(( new_size / 1024 ))" "$pct"
            success=1
            break
        fi
        rm -f "${f}.tmp"
        pct=$(awk "BEGIN { v = $pct * 0.80; printf \"%d\", (v < 5 ? 5 : v) }")
        (( pct <= 5 )) && break
    done

    if (( success == 0 )); then
        rm -f "${f}.tmp"
        printf "FAILED (couldn't reach under 1MB)\n"
    fi
done

(( found == 0 )) && echo "No image files found in current directory."
