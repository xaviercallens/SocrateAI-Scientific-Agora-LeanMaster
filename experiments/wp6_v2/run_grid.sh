#!/bin/bash
# WP6 v2 stage 6: R0 (all K), then R1 and R2 on G_high, in the frozen order (section 5.1). One core, nice 19.
# Resumable: completed points are skipped (results/<set>_grid.json).  Log: $BIG/grid.log
cd "$(dirname "$0")"
BIG=/mnt/disks/disk-socrateai-local-1/leanmaster/wp6_v2
nice -n 19 ~/venv/bin/python -I stage6_grid.py R0 >> $BIG/grid.log 2>&1 || exit 1
nice -n 19 ~/venv/bin/python -I stage6_grid.py R1 8 16 32 64 >> $BIG/grid.log 2>&1 || exit 1
nice -n 19 ~/venv/bin/python -I stage6_grid.py R2 8 16 32 64 >> $BIG/grid.log 2>&1 || exit 1
echo "GRID DONE $(date -u)" >> $BIG/grid.log
