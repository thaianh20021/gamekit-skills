# gamekit

**English** | [Tiếng Việt](README_VN.md)

Nine Claude Code skills for making top-down action games in Godot 4, from the first idea to a zip you can send to friends.

They come from the making of The Torch, an HD-2D action RPG. Besides instructions for Claude, the set contains a playable game template and tools for drawing characters, making sound, testing, balancing and exporting.

![The sample game built by gamekit](docs/game_mau.jpg)

The pictures show a game straight out of one command, with nothing adjusted. The one exception is the toads at the top right, added by following the [worked example](gamekit-start/references/example-foe.md).

## Contents

- [Requirements](#requirements)
- [Install](#install)
- [Usage](#usage)
- [The nine skills](#the-nine-skills)
- [Creating a new game](#creating-a-new-game)
- [Everyday commands](#everyday-commands)
- [How a game gets made](#how-a-game-gets-made)
- [Drawing on a GPU server](#drawing-on-a-gpu-server)
- [Repository layout](#repository-layout)
- [Changing the skills](#changing-the-skills)
- [What has been tested](#what-has-been-tested)
- [Troubleshooting](#troubleshooting)
- [License](#license)

## Requirements

| What | Why |
|---|---|
| [Claude Code](https://claude.com/claude-code) | Reads and uses the skills |
| Godot 4.4 or newer (built and tested on 4.7) | Runs the game |
| Export templates of the same Godot version | Exports the game. In Godot: Editor → Manage Export Templates |
| Python 3.10 or newer with `numpy scipy pillow` | Draws characters, makes sounds, creates projects |
| bash (Git Bash on Windows) | Runs the `.sh` scripts |
| `ffmpeg` | Music and films |

```bash
pip install numpy scipy pillow
```

The scripts look for Godot in your PATH and in the winget folder. If they cannot find it, set the path yourself: `export GODOT=/path/to/godot`.

## Install

```bash
git clone https://github.com/thaianh20021/gamekit-skills.git
cd gamekit-skills
python install.py
```

This copies the skills into `~/.claude/skills`. The installer replaces only folders that belong to this set. If a different skill already has the same name, it stops and tells you.

| Command | What it does |
|---|---|
| `python install.py` | Installs, or replaces an older version |
| `python install.py --check` | Checks the set without installing |
| `python install.py --to FOLDER` | Installs somewhere else, such as the `.claude/skills` of one project |

If a running Claude session does not see the skills, start a new one. To uninstall, delete the `gamekit*` folders in `~/.claude/skills`.

## Usage

Tell Claude what you want and it picks the skill:

> Make me a top-down action game called Marsh Lantern

> Add an enemy that throws rocks

> This boss is too easy, measure it again

> Package the game so I can send it to a friend

To call a skill directly, type `/gamekit` or any name from the table below. The skills also recognise requests in Vietnamese.

## The nine skills

| Skill | What it covers | Tools included |
|---|---|---|
| [`gamekit`](gamekit/SKILL.md) | The whole process: direction, stages, working with the game's owner, splitting work between agents, lessons from the previous game | |
| [`gamekit-start`](gamekit-start/SKILL.md) | Creating a game; adding lands, enemies, weapons and systems; GDScript traps; frame time | `new_game.py`, the game template |
| [`gamekit-figures`](gamekit-figures/SKILL.md) | Characters, monsters and animals with whole-body animation, drawn entirely from code | `cast.py`, `doll.py`, `moves.py`, `shoot.py` |
| [`gamekit-art`](gamekit-art/SKILL.md) | Turning AI-generated pictures into usable props, icons and ground textures | `cutout.py`, `texture.py`, `lab.sh` |
| [`gamekit-sound`](gamekit-sound/SKILL.md) | Sound effects and music made from code, then measured | `sounds.py`, `music.py`, `check_sounds.py` |
| [`gamekit-test`](gamekit-test/SKILL.md) | Tests before code, screenshots to look at, a player that presses random keys | `run_all.sh`, `gd_traps.py`, `sheet.py`, `failed.py` |
| [`gamekit-balance`](gamekit-balance/SKILL.md) | Bots of three skill levels fight many times and produce a table | `bots.sh`, `bots_sum.py` |
| [`gamekit-text`](gamekit-text/SKILL.md) | Natural dialogue, translation, finding untranslated text | `missing.py`, `merge.py` |
| [`gamekit-ship`](gamekit-ship/SKILL.md) | Exporting, testing the packed game, zipping, reading players' fault reports | `ship.sh`, `read_report.py` |

## Creating a new game

Claude does this for you when you ask for a game. You can also run it yourself:

```bash
python ~/.claude/skills/gamekit-start/scripts/new_game.py ~/games/marsh_lantern "Marsh Lantern" --lang en --slug MarshLantern
```

| Argument | Meaning |
|---|---|
| Folder | Where the new game goes |
| Title | Shown on the first screen; can be changed later |
| `--lang en` or `vi` | The source language of the sentences in the code |
| `--slug` | Name of the executable and the save folder. Keep it once chosen, or existing saves will no longer be found |
| `--no-build` | Copies the files without making pictures and sounds |

The script copies the template, gathers the tools of the other skills into `tools/`, makes the pictures and sounds, and runs every test. It takes about a minute and must end with `READY`.

A new game already has:

- Two connected lands at night, one of them with walls to walk around
- A hero who walks, runs, dodges, has three different attacks, and wakes at the fire after falling
- Two kinds of enemies that signal their attacks and can be stunned by breaking their stance
- Saves, a title screen, pause, settings, rebindable keys and gamepad support
- English and Vietnamese
- Sound effects, and music that swells when a fight starts
- A fault report on F8: a zip with a screenshot, a log and the save. It stays on the computer and is never sent anywhere

Default controls:

| Action | Keyboard and mouse | Gamepad |
|---|---|---|
| Move | W A S D | Left stick |
| Run | Shift | Press left stick |
| Attack | Left mouse button | X |
| Dodge | Space | B |
| Use, light a fire, rest | E | A |
| Menu | Esc | Start |
| Report a fault | F8 | |

## Everyday commands

Run these inside the game's folder.

| Command | What it does |
|---|---|
| `bash run.sh play` | Plays the game |
| `bash run.sh import` | Imports new pictures and sounds |
| `bash run.sh t fight` | Runs one group of tests |
| `bash tools/run_all.sh` | Runs all tests |
| `bash run.sh shot` | Takes in-game screenshots into `out/shots/` |
| `bash run.sh film tour` | Records a film |
| `python tools/figures/cast.py look hero` | Shows every move of a character |
| `python tools/figures/cast.py build hero` | Builds that character's sprite sheet |
| `python tools/sound/check_sounds.py` | Measures the sounds |
| `bash tools/bots.sh "husk slime" "1 2" "new mid good" 8` | Lets the bots fight |
| `python tools/text/missing.py vi` | Lists text without a Vietnamese translation |
| `bash tools/ship.sh` | Tests, exports and zips the game into `dist/` |

At most three copies of the game run at once; a fourth command waits its turn. Change the limit with `SLOTS=n`.

## How a game gets made

1. **Direction:** one page, `DIRECTION.md`, including what the owner does not want.
2. **First playable:** one place, one hero and one enemy, on the first day.
3. **Look:** settle the hero and the lighting before drawing a lot.
4. **Contract:** `design/00_contract.md` lists the names of parts, events and data.
5. **Systems:** finish one thing at a time. A weapon gets its attacks, pictures, sounds, numbers, tests and text before the next weapon starts.
6. **World and story:** built in stages, each playable to an end.
7. **The owner plays:** their screenshots and complaints lead the next round of work.
8. **Ship often.**

Every change follows the same loop: write a test, see it fail, write the code, look at the pictures, run everything again. More in [roadmap.md](gamekit/references/roadmap.md), [owner.md](gamekit/references/owner.md) and [lessons.md](gamekit/references/lessons.md).

## Drawing on a GPU server

This part is optional. Characters and sounds are made from code and need no GPU. Props, icons and ground can be generated with any tool and passed through `cutout.py` and `texture.py`.

![Props drawn with FLUX.2 klein, after the cut-out](docs/do_vat.png)

If you have a machine you can reach with an SSH key:

```bash
bash tools/art/lab.sh setup              # creates ~/.gamekit/lab.env for you to fill in
bash tools/art/lab.sh look               # shows the GPUs
bash tools/art/lab.sh start              # one worker per GPU
bash tools/art/lab.sh job marsh < jobs.tsv
bash tools/art/lab.sh stop
```

Each line of `jobs.tsv` is one picture, with five tab-separated columns: name, reference picture (or `-`), size, seed, prompt.

The server needs Python with `torch diffusers transformers accelerate pillow` and the FLUX.2 klein model. A worker uses only free GPU memory, leaves when the GPU is full, and stops after 25 minutes without work. The address and key stay in `~/.gamekit/lab.env`; do not commit that file. Details: [server.md](gamekit-art/references/server.md).

## Repository layout

```
install.py              installs the set
docs/                   pictures for this page
gamekit/                the overall process
gamekit-start/
  SKILL.md              what Claude reads first
  references/           read when needed: architecture, GDScript traps, performance, worked example
  scripts/new_game.py   creates a new game
  assets/template/      the game template
gamekit-figures/  gamekit-art/      gamekit-sound/
gamekit-test/     gamekit-balance/  gamekit-text/  gamekit-ship/
```

Every skill has a `SKILL.md`, with its tools in `scripts/`. `new_game.py` expects the skills next to each other, so install the whole set.

## Changing the skills

1. Edit this repository, not the installed copy in `~/.claude/skills`.
2. `python install.py --check`
3. `python install.py`
4. If you changed the template, create a new game and wait for `READY`.

Each game keeps its own copy of the tools in `tools/`, so updating the skills does not change existing games.

## What has been tested

On Windows 10 with Godot 4.7:

- New games in English and Vietnamese, passing all 7 test groups
- A new enemy added by following the worked example and tuned with bots
- Screenshots, films and reading a fault report
- Exporting, testing the packed game, and opening and closing the executable in both languages
- Drawing on a GPU server, drawing from a reference picture, cut-outs and ground textures

Not tested yet:

- Nobody has played the sample game by hand from start to finish
- No physical gamepad has been tried
- macOS and Linux
- The template only has an export preset for Windows

## Troubleshooting

| Symptom | What to do |
|---|---|
| `Godot not found` | Set `GODOT` to the Godot executable |
| `the export made no pack` | Install the export templates for your exact Godot version |
| `NO PICTURE YET of ...` | The character has no sprite sheet, so a grey shape stands in. Run the command printed on that line |
| Code does not run and no error appears | `python tools/gd_traps.py`, then read [godot-traps.md](gamekit-start/references/godot-traps.md) |
| A test reports `out of time` | Something in the named test waits forever |
| A cut-out still shows the background colour | Generate it again on flat magenta `#FF00FF`, or on white for plants |

## License

[MIT](LICENSE). You may use, change and share it, also commercially, as long as the copyright notice stays with it.

Games made with Godot must include Godot's MIT notice; the template has it in `LICENSES.txt`, and `ship.sh` packs it with the game.
