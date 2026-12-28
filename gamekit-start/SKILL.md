---
name: gamekit-start
description: Start a new Godot 4 action game that is playable in its first minute, and grow it cleanly - a template with hero, foes, fire, saves, menus, changeable keys, gamepad, languages, report key and tests, plus how to add a place, foe, weapon, system or screen, known GDScript traps and frame time. Use when somebody starts a game or prototype ("tạo project game mới", "dựng khung game", "làm khung Godot"), wants an HD-2D or top-down action RPG base, asks how to structure game code, adds a new land, foe, skill, boss or menu to a gamekit project, meets a strange GDScript bug (code that silently never runs, invisible things, lost clicks) or a game that stutters. Part of the gamekit set; the whole way of working is in gamekit.
---

# gamekit-start: the project

## A new game
Needs Godot 4.4 or newer (made with 4.7), Python 3.10+ with `numpy scipy pillow`, bash (Git Bash on Windows), `ffmpeg` for music and films. Then, from anywhere:

```bash
python <this skill>/scripts/new_game.py FOLDER "Title of the Game" --lang vi --slug ShortName
```

`--lang` = the language the sentences in the code are written in: take the one the owner reads. `--slug` names the exe and the save folder and never changes again, the title may.
It copies the template, gathers the tools of the sibling skills into `tools/`, draws the figures, makes the sounds, imports and runs every test (about a minute). It must end with `READY`.
Then look at it yourself (`bash run.sh shot`, open `out/shots/`), show the owner a picture, and fill in `DIRECTION.md` with them.

If Godot is not found: `GODOT=/path/to/godot`. For the export the templates of the same version have to be installed (Editor -> Manage Export Templates); installing them is the owner's click.

## What the template can do
Two small lands by night: a glade with a fire, and a ruin with walls one has to walk round; the ways between them; a hero who walks, runs, dodges, strikes three different blows, falls and wakes at the fire; two kinds of foes with honest warnings and stance; saves that survive crashes; first screen, pause, settings, keys; keyboard, mouse and gamepad; two languages; F8 = a report with picture and diary; sound for every event and music that swells in a fight. It is meant to be replaced piece by piece, and to keep running while you do that.

## How it is built, in five lines
- `game.gd` runs the rules in steps, 60 a second, and turns keys into one command `{move, aim, run, attack, dodge, use}`. Tests and bots hand in commands instead.
- The rules (`hero foe fires save`) are plain objects with `step()`. They know places and numbers, no pictures.
- `g.tell(event, {...})` says what happened. `vfx sfx hud report` listen and decide nothing.
- The place (`world.gd`) answers questions: may one stand here, how does one get there. After a change of land it is a new object.
- Numbers are in `data/*.json`, names of everything in `design/00_contract.md` (a test compares it with the code).

More: `references/architecture.md`. Read it before you add a system.

A figure that is not drawn yet is no reason to wait: a grey shape stands in and one line names the command that draws it. So rules and tests come first, the picture after; `t parse` goes on complaining until it is there.

## Adding things
| What | Where | Do not forget |
|---|---|---|
| A foe | entry in `data/foes.json`, figure in `tools/figures/cast.py`, name in `camps` of a land | `t fight`, `tools/bots.sh`, a picture beside the hero; **the whole way step by step: `references/example-foe.md`** |
| A foe with its own trick | `src/foe_NAME.gd` extends `foe.gd`, chosen in `game.spawn` | the trick gets a warning and an answer the player can give |
| A land | `_land_NAME()` in `world.gd`: `spots`, `camps`, `walls`, `rounds`, `edge`, lamps | `t world` for it (everything can be reached), its own light, a way back |
| A weapon | entry like `hero.json` with its own blows, sheet, sounds | whole: picture, sound, number, test, text; then the next |
| A system | `src/NAME.gd` with `_init(game)` and `step()`, a line in `PARTS` of `game.gd` and in the contract | what it saves (new key with a start value), who takes the key `use` first |
| Something to see or hear | listen to an event in `vfx.gd` / `sfx.gd` | a function `shot_NAME` in `tests/shot.gd` |
| A screen | a page in `menu.gd` or its own Control | mouse, keys and gamepad, both languages, the window test |
| A key | a line in `keys.gd` `LIST` | texts write `[name]` |
| A setting | a key in `opt` of `game.gd` | saved by itself |

## While you write GDScript
Dense one-liners are the habit of this template; two forms of them are accepted by the parser and do something else than you think. They bit the author of this skill again while writing it:

```gdscript
x = func(): return 1; b = 2          # b = 2 belongs to the function and never runs: put the function on a line of its own
if a: one(); if b: two()
else: three()                        # this else belongs to `if b`
```

`python tools/gd_traps.py` finds both. The other traps (typed values, captured variables, lost clicks, forgotten JSON in the export): `references/godot-traps.md`; read it when something "simply does not happen".

Slow or stuttering: `references/performance.md`.
