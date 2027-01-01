# The example in sdk/README.md
MUTE=1; . $LIB/env.sh; python3 $TESTS/components/counter.py 2>$OUT/c.err & sleep .8; $MARROW counter; sleep .4; $MARROW counter press; $MARROW counter Press; sleep .4; shot two; $MARROW --help | tail -5; clean; ok err "$(cat $OUT/c.err)" ""
