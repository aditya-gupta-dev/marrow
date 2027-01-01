# Components that talk nonsense, too much, or not at all
MUTE=1; . $LIB/env.sh; export OUT; fds() { ls /proc/$M/fd | wc -l; }; n=$(fds)
python3 $TESTS/components/rude.py 2>&1; sleep .6
ok "marrow is alive, and has let go of everything" "$(kill -0 $M && echo alive) $(fds) $(open_ panel)" "alive $n 0"; shot after; mem; clean
