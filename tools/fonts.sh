#!/bin/sh
# tools/fonts.sh [DIR]: makes src/font_data.blood again, from the fonts as Google publishes them.
# With DIR, uses the Overpass.ttf and VT323.ttf in there instead of fetching them. Needs uv and curl.
set -eu
# The fonts carry a date; a fixed one makes the same file every time.
export SOURCE_DATE_EPOCH=0
root=$(dirname "$(dirname "$(readlink -f "$0")")")
work=$(mktemp -d); trap 'rm -rf "$work"' EXIT
if [ $# -gt 0 ]; then cp "$1/Overpass.ttf" "$1/VT323.ttf" "$work"; else
    from=https://raw.githubusercontent.com/google/fonts/main/ofl
    curl -sfL -o "$work/Overpass.ttf" "$from/overpass/Overpass%5Bwght%5D.ttf"
    curl -sfL -o "$work/VT323.ttf" "$from/vt323/VT323-Regular.ttf"
fi
tool() { uvx -q --from fonttools "$@"; }
letters=U+0020-007E,U+00A0-017F,U+2010-2015,U+2018-201D,U+2022,U+2026,U+20AC
tool fonttools varLib.instancer "$work/Overpass.ttf" wght=480 -o "$work/text.ttf" -q
tool fonttools varLib.instancer "$work/Overpass.ttf" wght=750 -o "$work/bold.ttf" -q
for f in text bold; do
    tool fonttools subset "$work/$f.ttf" --unicodes="$letters" --no-hinting --desubroutinize --layout-features=kern \
        --output-file="$work/sub-$f.ttf" --drop-tables+=GSUB,STAT,DSIG,MVAR,HVAR,gasp,name
done
tool fonttools subset "$work/VT323.ttf" --unicodes=U+0020-007E,U+2026 --no-hinting --layout-features= \
    --output-file="$work/sub-display.ttf" --drop-tables+=GSUB,GPOS,STAT,DSIG,gasp,name
tool python "$root/tools/fonts.py" "$work" "$root/src/font_data.blood"
