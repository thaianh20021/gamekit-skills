---
name: gamekit-test
description: Test a game made with gamekit (or any Godot 4 game) without playing it by hand - write the case first and see it fail, run every test in a minute, look at pictures from the game, let a random player press anything, hunt faults that come now and then, turn a player's screenshot or report into a test. Use before and after every change to game code, when somebody reports a bug, sends a screenshot of something stuck or ugly, says "game bị lỗi", "kẹt rồi", "sửa đi", "không ấn được", asks whether it still works, or before shipping. Part of the gamekit set.
---

# gamekit-test: knowing that it works

Three kinds of looking, and each finds what the others cannot:

| | Finds | Command |
|---|---|---|
| **Tests** of rules | what was broken | `bash run.sh t fight [name]`, all: `bash tools/run_all.sh` |
| **Pictures** | what is ugly, covered, too dark, cut off | `bash run.sh shot [names]`, then open `out/shots/` |
| **A player** | what is confusing or dull | bots (`gamekit-balance`), then the owner |

## Test first
1. Write the situation and what should be: `func test_door_shut_in_boss_fight()` in `tests/THEME.gd` (`extends "res://tests/base.gd"`).
2. Run it and see it FAIL, for the reason you think. A test that passes before the change tests nothing.
3. Write the code until it passes. When the test is in the way, the test is right until the owner says otherwise: do not loosen it to fit the code.
4. The related groups, then all of them.

```gdscript
extends "res://tests/base.gd"
func test_fire_not_in_a_fight() -> void:
	alone(); h.pos = w.spots.fire + Vector3(0, 0, 1.5)      # alone() = no foes; h = hero, w = place, g = game
	foe("husk", h.pos + Vector3(3, 0, 0)); until(func(): return times("seen") > 0)
	press("use"); ok("the fire does not answer while one is hunted", not g.fires.lit)
```
Helpers: `run(steps, command)`, `press("attack", {"aim": Vector2(0, -1)})`, `until(condition, most_steps)`, `foe(id, at)`, `alone()`, `times(event)`, `await fresh()` (close and open the game with the save that lies there), `ok(what, yes, seen)`. Say what was seen: a failing line should tell the cause without another run.

Every test group has a save file of its own; never run the same group twice at the same time, never touch the player's files.

## A fault somebody reports
1. **Read the picture**: place, season, health, companion, line at the bottom, mark on the map. The fault is often in the combination.
2. **Rebuild exactly that state** in a test. Try to do what they wanted to do, by keys, not by calling the function you suspect.
3. It passes? Then your state differs from theirs. Read their report (`python -I tools/read_report.py FILE.zip`: state, diary, save) before guessing.
4. Mend the cause, then ask: where else is the same pattern? Look there too.
5. Keep the test.

"Nothing happens" most often means: code swallowed by a one-liner (`python tools/gd_traps.py`), a flag that another part sets back, a key that somebody else took, a Control that eats the click.

## Pictures
A function `shot_NAME` in `tests/shot.gd` builds the scene and holds it. Open the picture at full size and ask: does the hero stand out? Can I read the text? Is anything cut off, doubled, floating, in the wrong scale? Would the owner like it? `python tools/sheet.py OUT COLS WIDTH files` puts many on one page. The script also fails on burnt-out and pitch-dark pictures.
For movement: `bash run.sh film tour` (needs ffmpeg), or a row of pictures some frames apart.

## Somebody who presses anything
`SEEDS=20 bash run.sh t monkey` plays with random keys, opens menus in the middle of a blow, dies, goes on, and asks at the end whether the hero still walks. For every errand or small game write such a player too: starts it, walks away in the middle, dies in it, closes the game in it, comes back.

## Now and then
A test that fails one time in thirty is a real fault, not bad luck. Fix the seed (`seed(n)` before it), run it a few hundred times in one process, print the seed that fails, then look at that one step by step. In the first game each of these was real: a foe circling at exactly the distance at which it neither struck nor came nearer.

## Quick and all
`run_all.sh` runs three groups at a time and prints one line each; `python tools/failed.py out/all.txt` what failed. A line without a result counts as failed. Split a group that takes over a minute into parts (`t errands bell`), they then run side by side.
Before shipping the tests run once more against the packed game (`gamekit-ship`): missing files show only there.

Say what you ran and what it said. "Should work" is not a result.
