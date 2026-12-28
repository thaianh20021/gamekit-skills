# @TITLE@

Action RPG in the HD-2D style (flat pixel figures in a small 3D world with real light), Godot 4, GDScript. Made with the gamekit skills: `gamekit` tells the whole way of
working, the others the single trades. This file holds what is true for THIS game: keep it current, a new session knows nothing else.

## Read first
1. `DIRECTION.md`: what the owner wants, what is real, what comes next. Short and plain, the owner reads it.
2. `design/00_contract.md`: parts, events, commands, data fields, who owns which file.

## Rules
- Tests first: write the case (situation -> expected result), see it FAIL for the right reason, then the code. Never loosen a test to fit the code.
- Whatever can be seen is looked at: a function `shot_NAME` in `tests/shot.gd`, `bash run.sh shot NAME`, open the picture.
- Tuning lives in `data/*.json`, figures in `tools/figures/cast.py`, sounds in `tools/sound/sounds.py`. `assets/ch` and `assets/sfx` are made by them: never edit by hand.
- Parts talk by `g.tell(event, {...})`; pictures and sounds only listen and never decide a rule.
- `g.w` is a new object after every change of land: never keep it.
- Keys only through `src/keys.gd`; a text writes `[use]`, never a real key. Every sentence goes through `Lang.t("...")`.
- A save of a player is never lost: keys of the save are only added, never renamed; tests use files of their own.
- One line with `func():` takes everything after its `;`, and an `else` after `if a: x; if b: y` belongs to the inner `if`: `python tools/gd_traps.py` looks for both.
- Nothing is committed, published or sent unless the owner asks.

## Commands (bash; on Windows Git Bash)
- `bash run.sh play | import | t NAME [args] | shot [names] | film NAME | export`; import after every change in `assets/`
- `bash tools/run_all.sh` every test, one line each; `bash tools/ship.sh` tests, export, tests against the packed game, zip
- `python tools/figures/cast.py look NAME` / `build all`; `python tools/sound/sounds.py`, `check_sounds.py`
- `bash tools/bots.sh "husk" "1 2 3" "new mid good" 12` who wins
- `python tools/text/missing.py LANG` what is not translated; `merge.py LANG FILE.tsv` takes translations in
- `python -I tools/read_report.py FILE.zip` a report a player sent (F8 in the game)

## State
(date: what was added, which tests ran, what nobody has tried by hand yet)
