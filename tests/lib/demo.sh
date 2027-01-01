# Sourced by the suites that take the README's screenshots: wallpapers and good-looking windows
. $LIB/env.sh
export PYTHONPATH=$LIB; paper=$(command -v swaybg || echo "$PREFIX/usr/bin/swaybg")
[ -x "$paper" ] || { echo "FAIL swaybg is missing"; exit; }
lua() { hyprctl eval "$1" >/dev/null; }
# wall N: puts up wallpapers/N.png; fails if it is not there, as some are not part of the project
wall() {
    [ -f "$ROOT/wallpapers/$1.png" ] || { info "no wallpaper $1"; return 1; }
    "$paper" -o T1 -m fill -i "$ROOT/wallpapers/$1.png" 2>/dev/null & local new=$!; sleep .9; [ -z "$wp" ] || kill $wp; wp=$new
}
lua 'hl.config({general={gaps_out=18,gaps_in=8,border_size=1,col={active_border="rgba(8c1c18ff)",inactive_border="rgba(3a1614ff)"}}, decoration={blur={enabled=true,size=6,passes=3}}})'
lua 'hl.window_rule({match={class="kitty"}, float=true, size={"880","720"}, move={"48","304"}})'
lua 'hl.window_rule({match={class="nvim"}, float=true, size={"980","900"}, move={"48","124"}})'
term() {
    kitty -o confirm_os_window_close=0 -o remember_window_size=no -o font_family='JetBrainsMono Nerd Font' -o font_size=12 -o window_padding_width=14 \
        -o background=#0c0607 -o background_opacity=.82 -o foreground=#cdbba8 -o cursor=#dc3528 -o cursor_blink_interval=0 \
        -o color0=#1a0e0e -o color1=#dc3528 -o color2=#d9a066 -o color3=#d9a066 -o color4=#a8433a -o color5=#c4584c -o color6=#dc5a4c -o color7=#cdbba8 \
        -o color8=#6d5550 -o color9=#f0503f -o color10=#cfa274 -o color11=#e8b87e -o color12=#c9655a -o color13=#dd7a6c -o color14=#dc5a4c -o color15=#efe2d2 "$@" >/dev/null 2>&1 &
}
code() { term --class nvim --title "${1##*/}" nvim --clean -R -c 'set notermguicolors number nowrap laststatus=0 noruler noshowcmd shortmess+=F | let &fcs="eob: " | hi Comment ctermfg=8 | hi Statement ctermfg=1 | hi LineNr ctermfg=8' "$ROOT/$1"; }
helps() { term --class kitty --title 'marrow --help' sh -c 'printf "\033[31m$\033[0m marrow --help\n"; "$MARROW" --help; printf "\033[31m$\033[0m "; sleep 90'; }
empty() { hyprctl clients -j | jq -r '.[].pid' | xargs -r kill; sleep 1.2; }
open() { $MARROW "$1"; sleep 1.3; }
vp move 1919,1079
