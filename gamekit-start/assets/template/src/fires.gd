extends RefCounted
# The fire of a land: lit once with "use", then a place to rest (health back, game saved, foes back).
const Figure := preload("res://src/figure.gd")
const Lang := preload("res://src/lang.gd")
var g: Node3D
var lit := false
var _fig: Node3D
var _lamp := {}
var _phase := 0.0

func _init(game: Node3D) -> void: g = game; g.ev.connect(func(n, _d): if n == "enter": _place())
func _place() -> void:
	_fig = null
	if not g.w.spots.has("fire"): return
	_fig = Figure.make(g.w, "fire", g.w.spots.fire, 2.2); lit = g.save.flag("fire_" + g.w.land); _lamp = g.w.lamp(g.w.spots.fire + Vector3(0, 1.1, 0.2), 5.0, 9.0, Color(1.0, 0.68, 0.36), lit)
func step(c: Dictionary) -> void:
	if _fig == null: return
	_phase += 1 / 40.0; _fig.loop("idle" if lit else "out", _phase)
	if g.hero.state != "free" or g.w.flat(g.hero.pos, g.w.spots.fire) > 2.2: return
	if g.foes.any(func(f): return not f.state in ["idle", "dead"]): return      # not while somebody hunts the hero
	g.prompt = Lang.t("[use] Rest") if lit else Lang.t("[use] Light the fire")
	if not c.use: return
	c.use = false; g.save.land = g.w.land
	if not lit: lit = true; _lamp.want = 1.0; g.save.set_flag("fire_" + g.w.land); g.tell("fire_lit", {"at": _fig.position})
	else: g.dark = 1.0; g.hero.health = g.hero.n.health; g.enter(g.w.land, "fire_side"); g.tell("rested", {})
	g.save.write()
