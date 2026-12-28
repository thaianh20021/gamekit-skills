#!/bin/bash
# bash tools/bots.sh "husk slime" "1 2 3" "new mid good" SEEDS     fights in parts, three processes at a time -> out/bots.txt and the table
cd "$(dirname "$0")/.."; mkdir -p out/log; S=${4:-12}; P=4; export LIMIT=${LIMIT:-400}
one() { bash run.sh t bot foe=$1 many=$2 skill=$3 from=$4 seeds=$5 2>&1 | grep -E "^BOT|^(SCRIPT )?ERROR"; }; export -f one
for f in $1; do for m in ${2:-1}; do for k in ${3:-mid}; do for ((i=0;i<S;i+=P)); do echo "$f $m $k $i $((S-i<P?S-i:P))"; done; done; done; done | xargs -P 3 -I{} bash -c 'one {}' > out/bots.txt
E=$(grep -c ERROR out/bots.txt); [ "$E" = 0 ] || { echo "$E ERRORS during the fights, the first:"; grep -m1 ERROR out/bots.txt; }
python tools/bots_sum.py out/bots.txt
