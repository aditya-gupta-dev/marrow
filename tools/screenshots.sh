#!/bin/bash
# Takes the README's screenshots again, in the sandbox of tests/run, and puts them in docs/images/demo.
# Besides what the tests need, it wants swaybg, neovim, imagemagick, ffmpeg and ttf-jetbrains-mono-nerd.
set -euo pipefail
cd "$(dirname "$(readlink -f "$0")")/.."
to=docs/images/demo; out=tests/out; mkdir -p "$to"
tests/run demo          # one after the other: the film needs the machine to itself
tests/run demo-closing  # either stops this script when something was missing

for f in "$out"/demo/*.png "$out"/demo-closing/music.png; do
    magick "$f" -strip -sampling-factor 4:4:4 -quality 88 "$to/$(basename "$f" .png).jpg"
done

# The pictures of the film are named after the moment they were taken, in milliseconds.
film=$PWD/$out/demo-closing/film; list=$(mktemp); trap 'rm -f "$list"' EXIT
find "$film" -name '*.ppm' -printf '%f\n' | sort | awk -F. -v dir="$film" '
    $1 < 350 || $1 > 3600 { next }
    last { printf "duration %.3f\n", ($1 - at) / 1000 }
    { printf "file %s/%s\n", dir, $0; at = $1; last = $0 }
    END { printf "duration 1.0\nfile %s/%s\n", dir, last }' > "$list"
ffmpeg -v error -y -f concat -safe 0 -i "$list" -loop 0 -vf \
    'fps=20,split[a][b];[a]palettegen=max_colors=128[p];[b][p]paletteuse=dither=bayer:bayer_scale=4:diff_mode=rectangle' "$to/closing.gif"
ls -l "$to"
