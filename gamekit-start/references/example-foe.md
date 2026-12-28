# Worked example: a toad that spits mud, from the wish to the finished game

This was really done with the template, in this order. Copy the order, not the toad. It took one sitting, and three of the four faults on the way were found by tools, not by eyes.

Contents: 1 the wish · 2 names · 3 tests · 4 rules · 5 sound and effect · 6 figure · 7 bots · 8 pictures · 9 ship · what went wrong

## 1. The wish, in three lines (say them to the owner first)
Keeps its distance and spits a slow ball of mud. The warning is a throat that swells. The answer: a step to the side, or run at it and strike while it rests.
A foe without an answer the player can give is not ready to be built.

## 2. Names first
In `design/00_contract.md`: the part `shots.gd` with `throw_(from, dir, speed, damage, who)`, `all`, `clear`; the events `shot` and `splash` with what they carry (`at`). `t parse` compares events with this paper, so a name in only one of the two places is found at once.

## 3. Tests, and see them fail
`tests/toad.gd`, one function for each sentence of the wish:

```gdscript
extends "res://tests/base.gd"
func _toad() -> Object: alone(); h.pos = Vector3(0, 0, 6.5); return foe("toad", h.pos + Vector3(0, 0, -4.5))
func test_spits() -> void:
	var f := _toad(); ok("it puffs up first", until(func(): return f.state == "wind", 600)); ok("then a ball flies", until(func(): return g.shots.all.size() == 1, 120))
	ok("who stands there is hit", until(func(): return h.health < h.n.health, 200)); ok("and the ball is gone", g.shots.all.is_empty())
```

Then: a step to the side is enough; a wall stops the ball; too near and it hops away; no ball comes along into the next land; who chases it is spat at all the same.

## 4. Rules
Numbers in `data/foes.json` (a blow with `reach` 7 and a `speed`), manners in `src/foe_toad.gd`. `spawn` finds the file by its name. Only what differs is written:

```gdscript
extends "res://src/foe.gd"
var _hops := 0                              # steps it has fled: after a second it stands and spits, or a chase would never end
func _strike() -> void: _hops = 0; super._strike()
func _come() -> void:
	if far() < 2.6 and _hops < 60 and g.hero.state != "dead": _hops += 1; _angry = maxi(_angry, 60); _wait = maxi(_wait - 1, 0); _walk_to(pos - Vector3(_to_hero().x, 0, _to_hero().y) * 1.5, 1.0); return
	super._come()
func _hit() -> void:
	fig.blow(blow.move, "hit", t / float(blow.hit))
	if not _done: _done = true; g.shots.throw_(pos + Vector3(dir.x, 0, dir.y) * 0.5, dir, blow.speed, blow.damage, self)
	if t >= blow.hit: go("rest")
```

What flies is a part of its own (`src/shots.gd`, a line in `PARTS`, a variable, a `step()` in `game.gd`), because the next foe will want it too. The heart of it:

```gdscript
func _init(game: Node3D) -> void: g = game; g.ev.connect(func(n, _d): if n == "enter": clear())      # nothing flies on into the next land
func step() -> void:
	for s in all.duplicate():
		s.t += 1; s.pos += Vector3(s.dir.x, 0, s.dir.y) * s.speed / 60.0; _show(s)
		var struck: bool = g.w.flat(s.pos, g.hero.pos) < 0.45 and g.hero.take(s.damage, s.dir, s.who)
		if struck or s.t > 200 or g.w.blocked(s.pos, 0.05): g.tell("splash", {"at": s.pos}); s.node.queue_free(); all.erase(s)
```

The toad has no picture yet. A grey shape stands in, the tests pass in a second.

## 5. Sound and effect
Two entries in `tools/sound/sounds.py` (`spit` = a short thump and a breath of noise, `splash` three times a little different), a line in `MAP` of `sfx.gd`, a line in `vfx.gd` (`"splash": burst(...)`). Then `python tools/sound/sounds.py`, `bash run.sh import`, `python tools/sound/check_sounds.py`. No rule was touched: they listen to the events.

## 6. Figure
`toad()` in `tools/figures/cast.py`: wide body, eyes on top, folded hind legs, and one number `puff` for the throat. The warning is the whole point, so most of the pictures go there: it swells for 30 % of the move, shrinks in an instant, the head shoots forward. Its name goes into `CAST` with `blows=('spit',)` and `parts=(.30, .62)` = where the warning ends and the rest begins.
`cast.py look toad` first, look at the sheet, then `cast.py build toad` and `bash run.sh import`.

## 7. Bots
`bash tools/bots.sh toad "1 2" "new mid good" 8`, three times:

| | two toads against a new / middle / good player, health left | what it meant |
|---|---|---|
| 1 | 86 / 88 / 94, and one toad: 100 / 100 / 100 | harmless. One fight followed step by step: it hopped away for ever and never spat. Test `chased`, then `_hops` |
| 2 | 74 / 80 / 86, and one toad: 86 / 84 / 84 | skill made no difference: the bot looks at blows, not at things that fly. It got eyes for them (below) and now keeps pressing dodge until the dodge comes |
| 3 | 74 / 84 / 94, and one toad: 88 / 100 / 100 | a new player pays for two of them, a good one hardly: right for the second foe of a game |

A new kind of danger needs a line in the bot too, in `_think` of `tests/bot.gd`:

```gdscript
	for s in g.shots.all:                   # what flies: a step to the side, once it is seen
		if not plan.has(s.node): plan[s.node] = n + int(k[0] * randf_range(0.7, 1.3)) if randf() < k[1] else -1
		var u := Vector2(h.pos.x - s.pos.x, h.pos.z - s.pos.z); var off: float = s.dir.cross(u)
		if plan[s.node] > 0 and n >= plan[s.node] and u.dot(s.dir) > 0.0 and u.length() < 4.0 and absf(off) < 0.8: return {"move": s.dir.orthogonal() * (-1.0 if off > 0.0 else 1.0), "run": true}
```

## 8. Pictures
`shot_toad` in `tests/shot.gd`: two toads at two moments of the warning, a ball in the air, the hero between them. Look at it: can one tell in a glance who is about to spit, and is the ball seen on the dark ground? Then put `toad` into a `camps` line of a land.

## 9. Ship
`bash tools/run_all.sh`, `python tools/text/missing.py LANG` (its name wants a translation), then `bash tools/ship.sh`.

## What went wrong, and who noticed
1. The figure's sheet was not built when the tests ran: they filled the screen with errors until the time was up. Today the grey shape stands in and the test base says `out of time` with the name of the test.
2. It could be chased for ever: the bots' table.
3. Running from the hero at the edge of the land asked the way finder for a place outside: errors in the same trace, not one failed test. `run_all.sh` and `bots.sh` count errors since then: read that number too.
4. In the first picture one toad sat behind a stone: the eye. That is allowed, a camp on top of a stone would not be.
