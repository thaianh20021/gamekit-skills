#!/bin/bash
# Every test group, one line each; three at a time (more would starve each other).  bash tools/run_all.sh [N] ["name args" ...]
# Without names: all of tests/*.gd that are tests. Whole outputs: out/log/. What failed: python tools/failed.py out/all.txt
cd "$(dirname "$0")/.."; N=${1:-3}; shift; mkdir -p out/log; export LIMIT=${LIMIT:-400}
if [ $# = 0 ]; then for f in tests/*.gd; do n=$(basename "$f" .gd); case $n in base|shot|bot|film) ;; *) set -- "$@" "$n" ;; esac; done; fi
one() { L="out/log/$(echo $1 | tr ' ' _).txt"; bash run.sh t $1 > "$L" 2>&1
  S=$(grep -E '^test:' "$L" | tail -1); echo "$1: ${S:-NO RESULT (cut off after $LIMIT s, or it fell over)} | errors: $(grep -cE '^(SCRIPT )?ERROR' "$L") $(grep -m2 -E '^FAIL|^(SCRIPT )?ERROR' "$L" | tr '\n' ' ' | cut -c1-260)"; }
export -f one; printf '%s\n' "$@" | xargs -P "$N" -d '\n' -I{} bash -c 'one "{}"' | tee out/all.txt
