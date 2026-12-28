#!/bin/bash
# Draws pictures on a machine of your own with a GPU.   bash tools/art/lab.sh setup | start | job NAME < jobs.tsv | put FILES... | look | stop
#   job    waits for the pictures and fetches them into out/draw/NAME/          put   reference pictures for the second field of a job
# Where the machine is stands in ~/.gamekit/lab.env, never in the project (it may be shared). `setup` writes an empty one to be filled in by hand:
#   LAB_SSH="ssh -i ~/.ssh/KEY USER@HOST"   LAB_DIR=gamekit   LAB_PY=python3   LAB_GPUS="0"   LAB_GB=10   LAB_MODEL=
set -o pipefail; HERE="$(cd "$(dirname "$0")" && pwd)"; ENV="${GAMEKIT_ENV:-$HOME/.gamekit/lab.env}"
if [ "$1" = setup ]; then mkdir -p "$(dirname "$ENV")"; [ -f "$ENV" ] && { echo "$ENV is there already"; exit 0; }
 printf '%s\n' '# the machine that draws; python there needs: torch diffusers transformers accelerate pillow' 'LAB_SSH="ssh -i ~/.ssh/KEY USER@HOST"' 'LAB_DIR=gamekit' 'LAB_PY=python3' '# only cards you may use' 'LAB_GPUS="0"' 'LAB_GB=10' '# a folder or a name of the hub; empty = FLUX.2 klein' 'LAB_MODEL=' > "$ENV"; echo "now fill in $ENV"; exit 0; fi
[ -f "$ENV" ] || { echo "no $ENV: bash tools/art/lab.sh setup, then fill it in. Without such a machine: gamekit-art/SKILL.md, part 'Other ways'"; exit 1; }
. "$ENV"; case "$LAB_SSH" in *USER@HOST*|"") echo "$ENV is not filled in yet"; exit 1;; esac
R="$LAB_SSH -o BatchMode=yes -o ConnectTimeout=20"; D="${LAB_DIR:-gamekit}"; NAME_OK='^[A-Za-z0-9_-]+$'
case "$1" in
 start) $R "mkdir -p $D/in $D/q $D/run $D/done $D/out; cat > $D/draw_worker.py" < "$HERE/draw_worker.py" || exit 1
  $R "cd $D; for g in ${LAB_GPUS:-0}; do if [ -f pid\$g ] && kill -0 \$(cat pid\$g) 2>/dev/null; then echo card \$g: works already; else CUDA_DEVICE_ORDER=PCI_BUS_ID CUDA_VISIBLE_DEVICES=\$g GAMEKIT_GB=${LAB_GB:-10} ${LAB_MODEL:+GAMEKIT_MODEL=$LAB_MODEL} setsid nohup ${LAB_PY:-python3} draw_worker.py > card\$g.log 2>&1 < /dev/null & echo \$! > pid\$g; echo card \$g: started; fi; done" ;;
 put) shift; for f in "$@"; do $R "cat > $D/in/'$(basename "$f")'" < "$f" && echo "put $(basename "$f")"; done ;;
 job) [[ "$2" =~ $NAME_OK ]] || { echo "a job needs a plain NAME"; exit 1; }; N=$(set -- ${LAB_GPUS:-0}; echo $#)      # one part a card
  $R "cd $D && rm -f done/$2~*.tsv && cat > $2.tmp && for k in \$(seq 0 $((N-1))); do awk -v k=\$k 'NR%$N==k' $2.tmp > a.$2; mv a.$2 q/$2~\$k.tsv; done; rm $2.tmp
   for i in \$(seq ${WAIT:-280}); do [ \$(ls done/$2~*.tsv 2>/dev/null | wc -l) = $N ] && break; a=0; for p in pid*; do kill -0 \$(cat \$p) 2>/dev/null && a=1; done; [ \$a = 1 ] || { echo 'no worker is running: start'; tail -3 card*.log; exit 3; }; sleep 1; done
   cat card*.log | grep '^$2~.*BAD' | tail -5; [ \$(ls done/$2~*.tsv 2>/dev/null | wc -l) = $N ] || echo 'not all are ready yet: the same command with an empty input fetches them later'" || exit 1
  mkdir -p "out/draw/$2"; $R "cd $D/out/$2 && tar cf - *.png" | tar xf - -C "out/draw/$2"; ls "out/draw/$2" | wc -l | sed 's/$/ pictures in out\/draw\/'"$2"'/' ;;
 look) $R "nvidia-smi --query-gpu=index,memory.used,memory.free,utilization.gpu --format=csv; cd $D && tail -n 2 card*.log; ls q run" ;;
 stop) $R "cd $D; for p in pid*; do kill \$(cat \$p) 2>/dev/null && echo \$p stopped; rm -f \$p; done" ;;      # only our own workers
 *) sed -n 2,5p "$0" ;;
esac
