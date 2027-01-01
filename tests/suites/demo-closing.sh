# No checks: the music player, and a film of a window and a section closing, for the README
MUTE=1; . $LIB/demo.sh
mkdir -p $HOME/.config/marrow; printf '[cat]\nspawn = fixed\nposition = 62\n' > $HOME/.config/marrow/marrow.conf
lua 'hl.config({animations={enabled=true}}); hl.curve("a",{type="bezier",points={{0.3,0},{0.8,0.15}}}); hl.animation({leaf="windowsOut",enabled=true,speed=2,bezier="a",style="popin 90%"}); hl.animation({leaf="fadeOut",enabled=true,speed=2,bezier="a"})'
export OUT; python3 $LIB/media_player.py 2>/dev/null & python3 -B $ROOT/sdk/python/music.py 2>/dev/null &
wall 1; code sdk/python/music.py; sleep 1.2; open music; shot music
wall 4; rm -rf "$OUT/film"; mkdir "$OUT/film"
# One grim is too slow for a film; four take turns. Each picture is named after its moment in ms.
t0=$(date +%s%N); film=()
for i in 1 2 3 4; do
    (sleep .0$((i * 2)); while n=$(( ($(date +%s%N) - t0) / 1000000 )); [ $n -lt 4000 ]; do grim -o T1 -s .5 -t ppm "$OUT/film/$(printf %04d $n).ppm"; done) & film+=($!)
done
sleep .6; $MARROW close; sleep 1.3; hyprctl clients -j | jq -r '.[].pid' | xargs kill; wait "${film[@]}"
info "$(ls $OUT/film | wc -l) frames"
cat $OUT/marrow.log
