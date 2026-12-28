extends Node3D
# The frame of the game: reads the keys, runs the rules 60 times a second, moves the camera, passes events around. No rules of its own.
# Every part gets `g` (this node) and talks to the others through g.tell("name", {...}). The list of parts, events and fields: design/00_contract.md.
const World := preload("res://src/world.gd")
const Keys := preload("res://src/keys.gd")
const Figure := preload("res://src/figure.gd")
signal ev(name: String, d: Dictionary)
static var begin := "play" if "--script" in OS.get_cmdline_args() else "title"      # tests go straight in
const FIRST := "glade"                      # the land of a new game
const PARTS := ["hero", "fires", "report"]  # objects, made in this order with new(self), after save and world; a new part gets a line here and a variable below
const NODES := ["vfx", "sfx", "hud"]                    # nodes: they draw, sound or listen, and never decide anything
var w: Node3D                               # the place (world.gd). A NEW object after every change of land: never keep it in a variable of your own
var save: Object
var hero: Object
var fires: Object
var report: Object
var vfx: Node
var sfx: Node
var hud: Node
var foes: Array = []
const IDLE := {"move": Vector2.ZERO, "aim": Vector2.ZERO, "run": false, "attack": false, "dodge": false, "use": false}
var bot := Callable()                       # tests and bots: a function that returns the command instead of the keys
var cmd := IDLE.duplicate()                 # the command of this step
var prompt := ""                            # the line at the bottom: "[use] Light the fire"; written anew in every step
var tick := 0                               # steps since the start, 60 = one second
var paused := false                         # a menu is open
var slow := 1.0                             # under 1 = slow motion; comes back by itself
var dark := 0.0                             # 0..1 black over everything
var opt := {"sound": 0.8, "music": 0.5, "shake": 1.0, "lang": ""}
var pad := false                            # the last thing touched was a gamepad
var _acc := 0.0
var _pressed := {}
var _shake := 0.0
var _aim := Vector2(0, 1)

func _ready() -> void:
	save = load("res://src/save.gd").new(self); w = World.new(); add_child(w); w.build(save.land if save.land in w.lands() else FIRST)
	for n in PARTS: set(n, load("res://src/%s.gd" % n).new(self))
	for n in NODES:
		var s: Node = load("res://src/%s.gd" % n).new(); s.g = self; set(n, s); add_child(s)
	enter(w.land, "fire_side" if save.flag("fire_" + w.land) else "start")
	if begin == "title": hud.menu.open("title")

func again(how: String) -> void: begin = how; get_tree().reload_current_scene()      # everything anew: "title" or "play"

func enter(land: String, spot := "start") -> void:       # into a land: also used for the one we are in
	for f in foes: f.leave()
	foes.clear()
	if w.land != land:
		var old := w; w = World.new(); add_child(w); w.build(land); hero.fig.reparent(w, false); old.queue_free()
	hero.pos = w.spots[spot]; hero.fig.position = hero.pos; w.focus = hero.pos
	for c in w.camps: for i in c.foes.size(): spawn(c.foes[i], c.at + Vector3(cos(i * 2.1), 0, sin(i * 2.1)) * 1.2)
	tell("enter", {"land": land})
func _ways() -> void:                       # walked into a way out: the next land. A boss that fights would shut it here
	if hero.state != "free": return
	for x in w.ways: if w.flat(hero.pos, x.at) < 1.1: dark = 1.0; enter(x.land, "from_" + w.land); return

func spawn(id: String, at: Vector3) -> Object:
	var own := "res://src/foe_%s.gd" % id; var f: Object = load(own if ResourceLoader.exists(own) else "res://src/foe.gd").new(self, id, at); foes.append(f); return f      # foe_ID.gd = a kind with manners of its own

func tell(name_: String, d := {}) -> void: ev.emit(name_, d)

func shake(k: float) -> void: _shake = maxf(_shake, k)

# --- time: rules run in steps of 1/60 s, whatever the screen does ---
func _process(dt: float) -> void:
	slow = move_toward(slow, 1.0, dt * 1.6)
	if paused: _pressed.clear()
	else:
		_acc = minf(_acc + dt * slow * 60.0, 5.0)
		while _acc >= 1.0: _acc -= 1.0; step()
	Figure.steps = tick; Figure.part = _acc
	_shake = maxf(_shake - dt * 2.0, 0.0); w.look(hero.pos + Vector3(hero.dir.x, 0, hero.dir.y) * 0.9, _shake * _shake * 0.4 * opt.shake, dt)

func step() -> void:
	tick += 1; prompt = ""; cmd = _command()
	dark = move_toward(dark, 0.0, 0.03)
	fires.step(cmd)                         # whoever wants the key "use" comes before the hero and takes it out of cmd
	hero.step(cmd); _ways()
	for f in foes.duplicate(): f.step()
	foes = foes.filter(func(f): return not f.gone)
	save.step(); report.step()

# --- keys -> one command per step ---
func _unhandled_input(e: InputEvent) -> void:
	var a := Keys.pressed(e)
	if e is InputEventJoypadButton or e is InputEventJoypadMotion and absf(e.axis_value) > 0.4: pad = true
	elif e is InputEventKey or e is InputEventMouse: pad = false
	if a == "report": report.make()
	elif a == "pause": hud.menu.open("pause")
	elif a != "": _pressed[a] = true

func _command() -> Dictionary:
	if bot.is_valid(): var b: Dictionary = bot.call(); b.merge(IDLE); return b
	var c := {"move": Keys.stick(), "run": Keys.held("run")}
	if pad:
		if c.move.length() > 0.2: _aim = c.move.normalized()
	else:
		var m := get_viewport().get_mouse_position(); var o: Vector3 = w.cam.project_ray_origin(m); var d: Vector3 = w.cam.project_ray_normal(m)
		if d.y < -0.01: var p := o + d * ((0.8 - o.y) / d.y); _aim = Vector2(p.x - hero.pos.x, p.z - hero.pos.z).normalized()
	c.aim = _aim
	for a in ["attack", "dodge", "use"]: c[a] = _pressed.has(a)
	_pressed.clear(); return c
