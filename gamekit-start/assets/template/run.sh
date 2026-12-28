#!/bin/bash
# bash run.sh play | import | t NAME [args] | shot [names] | film NAME | export
#   t      tests/NAME.gd without a window, faster than real time          shot   pictures into out/shots       film   out/film_NAME.mp4
# At most 3 copies of the game run at once (SLOTS=n), whoever starts them: others wait here. Two copies of the SAME test would share a save: never do that.
cd "$(dirname "$0")"; mkdir -p out/slots; [ -f out/.gdignore ] || : > out/.gdignore      # or Godot imports our pictures
if [ -z "$GODOT" ]; then for f in "$(command -v godot 2>/dev/null)" "$(command -v godot4 2>/dev/null)" "$LOCALAPPDATA"/Microsoft/WinGet/Packages/GodotEngine*/Godot*console.exe /Applications/Godot.app/Contents/MacOS/Godot; do [ -x "$f" ] && GODOT="$f"; done; fi
[ -x "$GODOT" ] || { echo "Godot not found: set GODOT=/path/to/godot"; exit 1; }
HERE="$(pwd -W 2>/dev/null || pwd)"; NOISE="^Godot|^$|OpenGL|Vulkan|D3D12|leaked at exit|still in use at exit|at: (cleanup|clear|unref) \\(|Pages in use exist at exit|PagedAllocator"      # a test that quits leaves things lying; the real game is asked by tests/closes.gd
if [ "$1" != play ] && [ -z "$NOWAIT" ]; then S=""
 while [ -z "$S" ]; do
  for i in $(seq ${SLOTS:-3}); do D=out/slots/$i
   if mkdir $D 2>/dev/null; then S=$D; echo $$ > $D/pid; break; fi
   P=$(cat $D/pid 2>/dev/null); if [ -n "$P" ] && ! kill -0 $P 2>/dev/null; then rm -f $D/pid; rmdir $D 2>/dev/null; fi      # left behind by a run that was cut off
  done; [ -z "$S" ] && sleep 1; done
 trap 'rm -f $S/pid; rmdir $S 2>/dev/null' EXIT; fi
case "$1" in
 play) "$GODOT" --path . ;;
 import) "$GODOT" --headless --path . --import 2>&1 | grep -iE "error" ;;
 t) timeout ${LIMIT:-110} "$GODOT" --headless --fixed-fps 60 --path . --script res://tests/$2.gd -- "${@:3}" 2>&1 | grep -vE "$NOISE"; exit ${PIPESTATUS[0]} ;;
 shot) timeout ${LIMIT:-110} "$GODOT" --path . --resolution ${SIZE:-1600x900} --script res://tests/shot.gd -- "$HERE/out/shots" "${@:2}" 2>&1 | grep -E "ok  |FAIL|SCRIPT|SHADER|res://" ;;
 film) timeout ${LIMIT:-600} "$GODOT" --path . --fixed-fps 60 --resolution 1280x720 --write-movie out/film.avi --script res://tests/film.gd -- "$2" 2>&1 | grep -E "SCRIPT|res://"
   ffmpeg -v error -y -i out/film.avi -c:v libx264 -crf 18 -pix_fmt yuv420p -c:a aac -b:a 160k "out/film_${2:-tour}.mp4" && rm -f out/film.avi && ls -la "out/film_${2:-tour}.mp4" ;;
 export) mkdir -p dist; : > dist/.gdignore; "$GODOT" --headless --path . --export-release PC "dist/@SLUG@.exe" 2>&1 | grep -iE "error" | head; ls -la dist ;;
 *) sed -n 2,4p "$0" ;;
esac
