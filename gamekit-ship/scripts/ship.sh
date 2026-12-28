#!/bin/bash
# bash tools/ship.sh [tests...]     from the sources to a zip one can send. Default tests against the pack: fight save screens
# Works in a copy, so the project and a running game are never disturbed: import, export, the tests against the PACKED game, the real exe opened and closed
# in every language with an empty save folder, zip. dist/ is only touched at the end, and not while the game runs.
cd "$(dirname "$0")/.."; HERE="$(pwd)"; EXE=$(sed -n 's/^export_path="dist\/\(.*\)"/\1/p' export_presets.cfg); NAME=${EXE%.exe}; [ $# = 0 ] && set -- fight save screens
grep -q 'tests/\*' export_presets.cfg || { echo "export_presets.cfg no longer keeps tests/* out: mend that first"; exit 1; }
if [ -z "$GODOT" ]; then for f in "$(command -v godot 2>/dev/null)" "$(command -v godot4 2>/dev/null)" "$LOCALAPPDATA"/Microsoft/WinGet/Packages/GodotEngine*/Godot*console.exe; do [ -x "$f" ] && GODOT="$f"; done; fi; export GODOT NOWAIT=1
C="$(mktemp -d)"; mkdir "$C/g" "$C/run"; trap 'rm -rf "${C:?}"' EXIT; W="$(cd "$C" && (pwd -W 2>/dev/null || pwd))"; bad=0
cp -r project.godot export_presets.cfg run.sh assets src shaders data tests "$C/g/"; [ -d .godot ] && cp -r .godot "$C/g/"; [ -f LICENSES.txt ] && cp LICENSES.txt "$C/g/"
(cd "$C/g" && bash run.sh import; bash run.sh export > /dev/null); P="$C/g/dist/$NAME.pck"; S=$(stat -c %s "$P" 2>/dev/null || echo 0)
[ "$S" -gt 200000 ] && echo "ok   exported, pack $((S/1024)) KB" || { echo "FAIL the export made no pack (are the export templates of this Godot version installed?)"; exit 1; }
N=$(ls assets/ch/*.json data/*.json | wc -l); for f in $(ls assets/ch/*.json data/*.json); do grep -aq "$f" "$P" || { echo "FAIL not in the pack: $f (include_filter)"; bad=1; }; done; echo "     $N data files looked for"
(cd "$C/g" && sed -i 's/tests\/\*, //' export_presets.cfg && "$GODOT" --headless --path . --export-pack PC "$W/run/test.pck" 2>&1 | grep -iE "^error" | head -3)
export APPDATA="$W/run/data" XDG_DATA_HOME="$W/run/data"; mkdir -p "$APPDATA"
packed() { cd "$C/run"; L="$(timeout 150 "$GODOT" --headless --fixed-fps 60 --main-pack test.pck --script res://tests/$1.gd 2>&1)"; T=$(echo "$L" | grep '^test:' | tail -1); [[ "$T" == *" 0 FAIL" ]] && echo "ok   packed $1: $T" || { echo "FAIL packed $1: $T $(echo "$L" | grep -E 'FAIL|SCRIPT ERROR' | head -2)"; return 1; }; }
opened() { mkdir -p "$C/run/$1"; (cd "$C/g/dist"; [[ "$OSTYPE" == msys* || "$OSTYPE" == cygwin* ]] && R="./$EXE" || R="$GODOT --main-pack $NAME.pck"; APPDATA="$W/run/$1" XDG_DATA_HOME="$W/run/$1" GAME_LANG=$1 timeout 60 $R ${HEADLESS:+--headless} --quit-after 240 > "$C/run/$1.txt" 2>&1; K=$?; [ $K = 0 ] && ! grep -q "SCRIPT ERROR" "$C/run/$1.txt" && echo "ok   the real game opened and closed ($1)" || { echo "FAIL the real game ($1): exit code $K"; tail -3 "$C/run/$1.txt"; exit 1; }); }
PIDS=(); for t in "$@"; do packed $t & PIDS+=($!); done; wait "${PIDS[@]}"; for p in "${PIDS[@]}"; do wait $p || bad=1; done; PIDS=()
for l in $(sed -n 's/^const SOURCE := "\(.*\)".*/\1/p' src/lang.gd) $(ls data/lang_*.json 2>/dev/null | sed 's/.*lang_\(.*\)\.json/\1/'); do opened $l & PIDS+=($!); done; wait "${PIDS[@]}"; for p in "${PIDS[@]}"; do wait $p || bad=1; done
[ $bad = 0 ] || { echo "NOT shipped"; exit 1; }
[ -f LICENSES.txt ] && cp LICENSES.txt "$C/g/dist/"; python "$HERE/tools/zip_build.py" "$W/g/dist" "$NAME" "$W/run/$NAME.zip" || exit 1
if command -v tasklist > /dev/null && tasklist 2>/dev/null | grep -qi "^$EXE"; then echo "The game is running: close it and run this again (dist/ was not touched)"; exit 1; fi
mkdir -p dist; cp "$C/g/dist/"* "$C/run/$NAME.zip" dist/ && cmp "$P" "dist/$NAME.pck" && echo "SHIPPED: dist/$NAME.zip ($(($(stat -c %s "dist/$NAME.zip")/1024)) KB)"
