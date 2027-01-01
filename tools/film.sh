#!/bin/bash
# Makes the README's heading and its film again: films marrow in the sandbox of tests/run, writes a
# line below every scene and joins them. Needs what tools/screenshots.sh needs, wf-recorder, and a
# graphics card that encodes H.264. KEEP=1 uses the scenes of the last time.
set -euo pipefail
cd "$(dirname "$(readlink -f "$0")")/.."
to=docs/images; film=tests/out/demo-film/film; work=$(mktemp -d); trap 'rm -rf "$work"' EXIT
draw() { blood run marrow.shot.main -- "$1" "$work/$2.ppm" "${@:3}"; }
draw name name; magick "$work/name.ppm" -filter point -resize 200% -strip "$to/marrow.png"
[ -n "${KEEP:-}" ] || LIMIT=${LIMIT:-130} tests/run demo-film

# What is written below each scene, and what part of the screen it shows: all of it, made smaller,
# or 1280x720 of it as it is, from this far to the right.
scenes=(
    '1-bar|all|Workspaces, load, and a bar that drools when the processor is busy'
    '2-sound|640|A level for every program that plays or listens'
    '3-wifi|640|Join a network without leaving the bar'
    '4-bluetooth|640|What is paired, and what is in range'
    '5-power|640|Battery, light and power profile'
    '6-levels|320|Volume and light keys'
    '7-notifications|640|Pop-ups, and a list of what you missed'
    '8-music|all|Your own section, in Python, Go or Rust'
    '9-closing|all|Nothing just closes'
)
fade=0.3; in=(); graph=; n=0; at=0
for s in "${scenes[@]}"; do
    IFS='|' read -r name part text <<< "$s"
    draw caption "$n" "$text"
    # The first moment of a scene is the camera starting up.
    long=$(ffprobe -v error -show_entries format=duration -of csv=p=0 "$film/$name.mp4"); long=$(echo "$long - .5" | bc)
    in+=(-ss 0.5 -t "$long" -i "$film/$name.mp4" -loop 1 -framerate 60 -t "$long" -i "$work/$n.ppm")
    if [ "$part" = all ]; then view=scale=1280:720:flags=lanczos; else view=crop=1280:720:$part:0; fi
    graph+="[$((2 * n)):v]fps=60,$view,format=yuv444p,setsar=1[p$n];[$((2 * n + 1)):v]format=yuv444p,setsar=1[t$n];[p$n][t$n]vstack,settb=1/60[s$n];"
    if [ $n = 0 ]; then last=s0; at=$long; else
        graph+="[$last][s$n]xfade=duration=$fade:offset=$(echo "$at - $fade" | bc)[x$n];"; last=x$n; at=$(echo "$at + $long - $fade" | bc)
    fi
    n=$((n + 1))
done
ffmpeg -v error -y "${in[@]}" -filter_complex "${graph%;}" -map "[$last]" -c:v libx264 -preset slow -crf 20 -pix_fmt yuv420p -movflags +faststart -map_metadata -1 "$to/marrow.mp4"
# GitHub shows no film that lies in the repository, but it does play pictures that move.
ffmpeg -v error -y -i "$to/marrow.mp4" -vf fps=20,scale=960:-2:flags=lanczos -c:v libwebp_anim -quality 62 -compression_level 5 -loop 0 "$to/marrow.webp"
ls -l "$to"/marrow.*
