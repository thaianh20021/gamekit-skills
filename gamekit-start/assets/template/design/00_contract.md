# Contract: names and borders

Whoever writes a part reads this first and changes it together with the code. It lets several people or agents work at the same time without reading each other's files.

## Time and space
60 steps of rules a second, whatever the screen does; lengths in the data are steps. 1 unit = 1 m, the ground is x/z, `-z` goes up the screen. 52 sprite pixels = 1.7 m, everywhere.

## Parts (`src/`)
| File | On `g` | Does | Asks and calls |
|---|---|---|---|
| `game.gd` | itself | time, camera, commands, events | `tell(event, d)` `enter(land, spot)` `spawn(id, at)` `shake(k)` `again("play"\|"title")` `prompt` `dark` `slow` `paused` |
| `world.gd` | `g.w` | the place; a NEW object after every change of land | `spots camps ways lamps`, `blocked walk way reach flat lands()`; to build: `ground prop wall lamp way_out forest` |
| `hero.gd` | `g.hero` | the hero | `pos dir state health`, `take(damage, from, who)`, `Hero.in_blow(...)` |
| `foe.gd` | in `g.foes` | one foe, all kinds | `take(damage, stance, from, who)` `leave()` |
| `fires.gd` | `g.fires` | the fire of a land | `lit` |
| `save.gd` | `g.save` | progress, settings | `flag(n) set_flag(n) write()` `land` `locked` |
| `report.gd` | `g.report` | F8: a zip with picture, state, diary, save | `make()` |
| `figure.gd` | | a pixel figure on a card | `Figure.make(parent, sheet, at, glow)`, `loop once blow flash squash shake wear` |
| `vfx.gd sfx.gd hud.gd menu.gd` | nodes | show and sound, decide nothing | `hud.say(text)`, `hud.menu.open(page)` |
| `keys.gd lang.gd` | static | keys, languages | `Keys.held Keys.name_of`, `Lang.t` |

## The command of a step
`{move: Vector2, aim: Vector2, run, attack, dodge, use: bool}`. A part that uses up a key takes it out: `c.use = false`. Tests and bots put a function into `g.bot` that returns it.

## Events: `g.tell(name, {...})`, heard with `g.ev.connect(func(n, d): ...)`
| Event | Fields |
|---|---|
| `enter` | land |
| `foot` `dodge` `dodged` `hero_dead` | at |
| `swing` | by, n (which blow of the chain) |
| `windup` | foe, blow |
| `cut` | by, at, dir, blow |
| `hero_hit` | at, damage |
| `foe_hit` | foe, at, damage, open |
| `foe_broken` `foe_dead` | foe, at |
| `seen` | foe |
| `fire_lit` | at |
| `rested` `woke` | |
| `reported` | file |

(`tests/parse.gd` checks that every event of the code stands here.)

## Data
- `data/hero.json`: health, walk, run (m/s), dodge {steps, safe, speed}, blows [{move, wind, hit, rest, reach (m), half (degrees to each side), damage, stance, step (m forward), side}]
- `data/foes.json`: id -> {name, sheet, health, stance, firm (steps until it flinches again), walk, sees (m), gap (steps between blows), blows [...]}
- `data/lang_XX.json`: sentence of the source -> translation

## Who works on what
| Who | May change | Reads only |
|---|---|---|
| | | |

## Decided on the way
(one line each: what, why, date)
