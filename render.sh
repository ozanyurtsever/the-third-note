#!/bin/bash
# The shell packs the bits and connects the renderer's input and output streams.
set -euo pipefail
cd "$(dirname "$0")"
export LC_ALL=C

fail() { echo "$*" >&2; exit 1; }

[[ $(uname -sm) == "Darwin arm64" ]] || fail "Run this in a native Apple silicon Mac terminal."
movie=The-Third-Note.mov
[[ ! -e $movie ]] || fail "Move $movie out of the way before rendering again."

tmp=$(mktemp -d .render.XXXXXXXX)
trap 'rm -rf "$tmp"' EXIT
bin=$tmp/film

# Four bytes per line, already in file order.
[[ $(wc -l < film.bits) -eq 12292 && $(grep -cE '^[01]{32}$' film.bits) -eq 12292 ]] ||
    fail "Expected 12,292 lines of 32 bits in film.bits."
fold -w8 film.bits | paste - - - - |
    paste -d ' ' <(jot -w '%08x:' 12292 0 - 4) - |
    xxd -r -b -c4 > "$bin"
[[ $(wc -c < "$bin") -eq 49168 ]] || fail "Packing failed. Check that xxd supports -r -b."
chmod +x "$bin"
codesign -s - "$bin"

echo "Rendering 10 one-minute sections in parallel…"
pids=()
for n in {0..9}; do
    # Each renderer writes JPEG frames to stdout and their sizes to stderr.
    "$bin" "$n" > "$tmp/$n.mjpg" 2> "$tmp/$n.stsz" &
    pids+=("$!")
done
for pid in "${pids[@]}"; do
    wait "$pid" || fail "A render process failed."
done
for table in "$tmp"/*.stsz; do
    [[ $(wc -c < "$table") -eq 4800 ]] || fail "Incomplete frame size table."
done

echo "Synthesizing the soundtrack and writing the movie…"
cat "$tmp"/*.stsz "$tmp"/*.mjpg | "$bin" > "$tmp/movie"
# The header, frame table and PCM track precede the JPEG data.
bytes=19709824
for chunk in "$tmp"/*.mjpg; do
    bytes=$((bytes + $(wc -c < "$chunk")))
done
[[ $(wc -c < "$tmp/movie") -eq $bytes ]] || fail "Incomplete movie. Check available disk space."
ln "$tmp/movie" "$movie"
echo "Created $movie"
