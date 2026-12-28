extends RefCounted
# A foe: sees, comes, winds up, strikes, rests, breaks, falls. Everything that differs is in data/foes.json; a foe with manners of its own extends this file.
# Honest foes: `wind` is a picture that holds still long enough to be read, and after it nothing about the blow changes any more.
const Figure := preload("res://src/figure.gd")
const Hero := preload("res://src/hero.gd")
const AT_ONCE := 2                          # so many may strike at the same time, the others wait their turn
var g: Node3D
var id := ""
var d := {}
var pos := Vector3.ZERO
var home := Vector3.ZERO
var dir := Vector2(0, 1)
var health := 1.0
var stance := 1.0                           # runs out = broken: stands open for a while
var state := "idle"                         # idle | come | wind | hit | rest | hurt | broken | dead
var t := 0
var gone := false
var blow := {}
var fig: Node3D
var _phase := randf()
var _wait := 40
var _angry := 0                             # steps it goes on hunting whoever struck it, however far
var _firm := 0                              # steps until it can flinch again
var _done := false
var _push := Vector2.ZERO

func _init(game: Node3D, id_: String, at: Vector3) -> void:
	g = game; id = id_; d = JSON.parse_string(FileAccess.get_file_as_string("res://data/foes.json"))[id]; pos = at; home = at; health = d.health; stance = d.stance; fig = Figure.make(g.w, d.sheet, at, 1.5)
func leave() -> void: gone = true; fig.queue_free()
func go(s: String) -> void: state = s; t = 0
func far() -> float: return g.w.flat(pos, g.hero.pos)
func _to_hero() -> Vector2: return Vector2(g.hero.pos.x - pos.x, g.hero.pos.z - pos.z).normalized()

func step() -> void:
	t += 1; _firm = maxi(_firm - 1, 0); call("_" + state)
	if not gone: fig.position = pos; fig.dir = dir

func _idle() -> void:
	_phase += 1 / 100.0; fig.loop("idle", _phase); stance = d.stance
	if g.hero.state != "dead" and (far() < d.sees or _angry > 0): go("come"); g.tell("seen", {"foe": self})
func _come() -> void:
	_wait = maxi(_wait - 1, 0)
	_angry = maxi(_angry - 1, 0)
	if g.hero.state == "dead" or far() > d.sees * 2.2 and _angry == 0:      # lost: home, and whole again there
		_walk_to(home, 1.0)
		if g.w.flat(pos, home) < 0.4: go("idle"); health = d.health
		return
	var near: float = d.blows[0].reach * 0.8
	if far() < near and _wait == 0 and g.foes.filter(func(f): return f.state in ["wind", "hit"]).size() < AT_ONCE: _strike(); return
	if far() > near: _walk_to(g.hero.pos, 1.0)
	else: dir = _to_hero(); _phase += 1 / 100.0; fig.loop("idle", _phase)
func _walk_to(p: Vector3, k: float) -> void:
	var to: Vector3 = g.w.way(pos, p); var v := Vector2(to.x - pos.x, to.z - pos.z)
	if v.length() < 0.05: return
	dir = v.normalized(); var push := Vector2.ZERO
	for f in g.foes: if f != self and f.state != "dead" and g.w.flat(f.pos, pos) < 0.9: push += Vector2(pos.x - f.pos.x, pos.z - f.pos.z)      # not all on one spot
	pos = g.w.walk(pos, (dir + push * 0.8).limit_length() * d.walk * k / 60.0); _phase += d.walk * k / 60.0 / 1.6; fig.loop("walk", _phase)

func _strike() -> void: blow = d.blows[randi() % d.blows.size()]; dir = _to_hero(); _done = false; go("wind"); g.tell("windup", {"foe": self, "blow": blow})
func _wind() -> void:
	fig.blow(blow.move, "wind", t / float(blow.wind))
	if t < blow.wind * 0.6: dir = dir.slerp(_to_hero(), 0.08).normalized()      # it follows the hero at first, then the blow is set
	if t >= blow.wind: go("hit"); g.tell("cut", {"by": self, "at": pos, "dir": dir, "blow": blow})
func _hit() -> void:
	fig.blow(blow.move, "hit", t / float(blow.hit)); pos = g.w.walk(pos, dir * blow.step / blow.hit)
	if not _done and Hero.in_blow(pos, dir, blow, g.hero.pos, 0.25): _done = true; g.hero.take(blow.damage, dir, self)
	if t >= blow.hit: go("rest")
func _rest() -> void:
	fig.blow(blow.move, "rest", t / float(blow.rest))
	if t >= blow.rest: go("come"); _wait = int(d.gap * randf_range(0.7, 1.3))
func _hurt() -> void:
	pos = g.w.walk(pos, _push * (1.0 - t / 14.0) / 60.0); fig.once("hurt", t / 14.0)
	if t >= 14: go("come")
func _broken() -> void:
	_phase += 1 / 60.0; fig.loop("broken", _phase)
	if t >= 110: stance = d.stance; go("come")
func _dead() -> void:
	fig.once("die", t / 26.0); fig.ghost = clampf((t - 40) / 40.0, 0.0, 1.0)
	if t > 80: leave()

func take(damage: float, stance_: float, from: Vector2, _who: Object) -> void:
	if state == "dead": return
	var open := state == "broken"; health -= damage * (1.6 if open else 1.0); stance -= stance_; _push = from * 2.4; _angry = 600
	fig.flash(Color(0.8, 0.8, 0.7)); fig.squash(0.12); g.shake(0.22); g.tell("foe_hit", {"foe": self, "at": pos, "damage": damage, "open": open})
	if health <= 0.0: go("dead"); g.slow = minf(g.slow, 0.5); g.tell("foe_dead", {"foe": self, "at": pos})
	elif open: return
	elif stance <= 0.0: go("broken"); g.tell("foe_broken", {"foe": self, "at": pos})
	elif state in ["idle", "come", "rest"] and _firm == 0: _firm = d.firm; go("hurt")      # it flinches once, then stands firm for a while: or nobody would ever get to strike back
