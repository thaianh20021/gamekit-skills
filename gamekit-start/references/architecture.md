# How the template is built, and how it grows

## One step of time
`_process` collects time and calls `step()` 60 times a second, never more than five at once. `step()`: new command -> `fires` and other parts that may take the key `use` -> hero -> foes -> save, report.
Everything that decides something happens in `step()`; `_process` of nodes only draws. So a test can run a minute of game in a blink, a slow computer plays the same game, and slow motion is one number (`g.slow`).
On screens above 60 Hz figures are drawn between two steps: `figure.gd` moves only the card, never the place the rules know.

## Who may know whom
- Everybody has `g`. `g.hero`, `g.w`, `g.save` may be asked and called.
- Rules never call `vfx`, `sfx`, `hud`. They tell. If you want to write `g.vfx.` in a rule, an event is missing.
- A question that two parts ask gets one function with one answer: "may one be struck now", "is somebody hunting the hero", "is a boss fighting". The first game had three copies of the last one; one of them let the player walk out of the fight.

## The key `use`
Many things want it: fire, chest, bell, door, person. Order in `step()` = who comes first. Whoever takes it sets `c.use = false` and has written its offer into `g.prompt`, so the line on the screen and the deed can never differ. Keep things that want it at least 2 m apart and test the crowded places.

## Growing systems
- A part with its own save data gives `data() -> Dictionary` and `take(d: Dictionary)`; `save.gd` asks each. Every key read with a start value.
- Many kinds of one thing: a base with the shared manners, one small file per kind that overrides one or two functions (`foe_archer.gd extends "res://src/foe.gd"`). Data decides numbers, code decides manners.
- Skills: a table in JSON with a form (cut, shot, circle on the ground, dash, guard) and numbers; one function per form. Forms times elements times numbers give many skills out of little code. Two skills must still not look alike.
- Bosses: parts of health (`100 -> 66 -> 33`), each adds one new blow and drops an old one. Set one flag "boss is fighting", from which doors, music, bars and saving follow.
- Errands: a list of steps in data `{text, at, until: event or condition}`; an errand with a small game of its own is a file with `start step end` that also answers "may one leave now".
- Conditions in data are words: `after:bell`, `night`, `has:key`. One function reads them, used by people, doors, shops.

## Saving
What: flags, numbers, what one owns, last land and fire. Not: places of foes, effects, anything that can be worked out from the rest.
When: at the fire, at every step of an errand, when something is won. Not while the first screen is open (`locked`).

## Lands
A land is a function that fills lists. What the eye sees and what the feet feel come from the same line: whoever adds a rock adds its circle to `rounds`. `rng` has a fixed start per land, so it looks the same every time and pictures can be compared.
Big things nobody walks through are `walls`; the way finder works on squares of half a metre and is made once after the land is built.
Per land one thing that is only there: a rule (hidden shots freeze halfway), a foe, a light, a piece of story.

## The camera
A long lens (`fov` 32) looking down steeply: figures stand upright and are drawn once per view. Keep it still and slow. A special picture (a bridge, a boss that rises) may move it, hands off the player meanwhile, and only for moments that deserve it.
