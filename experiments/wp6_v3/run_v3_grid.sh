#!/bin/bash
# WP6 v3 stage 3 (S3.3-S3.5): R0 (all K, increasing), then R1 and R2 on {8, 16, 32, 64}, in the frozen order (section 5.1).
# One core, nice 19, BLAS pinned. Resumable: finished points are skipped (results/<set>_grid.json).
# Hard gate V3-D8 is enforced inside stage3_grid.py. Log: $BIG/grid3.log
# Stop:   pkill -f run_v3_grid.sh; pkill -f stage3_grid.py
# Resume: cd <this dir> && setsid nohup ./run_v3_grid.sh >/dev/null 2>&1 </dev/null &
cd "$(dirname "$0")"
BIG=/mnt/disks/disk-socrateai-local-1/leanmaster/wp6_v3
export OMP_NUM_THREADS=1 OPENBLAS_NUM_THREADS=1 MKL_NUM_THREADS=1
echo "START $(date -u)" >> $BIG/grid3.log
nice -n 19 ~/venv/bin/python -I stage3_grid.py R0 >> $BIG/grid3.log 2>&1 || { echo "STOPPED R0 rc=$? $(date -u)" >> $BIG/grid3.log; exit 1; }
nice -n 19 ~/venv/bin/python -I stage3_grid.py R1 8 16 32 64 >> $BIG/grid3.log 2>&1 || { echo "STOPPED R1 rc=$? $(date -u)" >> $BIG/grid3.log; exit 1; }
nice -n 19 ~/venv/bin/python -I stage3_grid.py R2 8 16 32 64 >> $BIG/grid3.log 2>&1 || { echo "STOPPED R2 rc=$? $(date -u)" >> $BIG/grid3.log; exit 1; }
echo "GRID3 DONE $(date -u)" >> $BIG/grid3.log
