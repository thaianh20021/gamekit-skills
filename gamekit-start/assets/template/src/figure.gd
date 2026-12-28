extends Node3D
# One pixel figure on a flat card. The rules say WHAT it does and how far along it is; this file picks the picture.
#   loop("walk", 0.35)               goes round: t is a phase, 0..1 is one full turn
#   once("die", 0.5)                 plays through and stays on the last picture
#   blow("chop", "wind", 0.5)        a blow: wind | hit | rest, t 0..1 inside that part, so the rules decide how long each lasts
#   dir = Vector2(x, z)              where it looks; five views are drawn (s se e ne n), the other three are mirrored
# A move that a sheet does not have falls back (INSTEAD), so the rules never wait for art.
const PX := 1.7 / 52.0                      # metres per sprite pixel: one number for the whole game
const TILT := 0.75                          # the camera looks down by this much (43 degrees)
static var up := 1.0 / cos(TILT)            # cards are stretched, so their pixels stay square on the screen
const INSTEAD := {"run": "walk", "walk": "idle", "blow2": "blow1", "blow3": "blow2", "heavy": "blow3", "blow1": "idle", "sweep": "chop", "chop": "bump", "bump": "idle", "broken": "hurt", "die": "hurt", "hurt": "idle", "drink": "idle", "parry": "idle", "dodge": "run"}
const NEAR := {"s": ["s", "se", "e"], "se": ["se", "e", "s"], "e": ["e", "se", "s"], "ne": ["ne", "n", "e"], "n": ["n", "ne", "e"]}
static var _store := {}                     # sheets read so far: name -> [json, texture]
var id := ""
var info := {}
var card := MeshInstance3D.new()
var mat := ShaderMaterial.new()
var dir := Vector2(0, 1)
var cell := -1
var ghost := 0.0                            # 0..1: fades into a dark shape, then away
var _turn := 0
var _flash := Color.BLACK
var _flash_t := 0.0
var _shake := 0.0
var _squash := 0.0

static func make(parent: Node3D, sheet: String, at := Vector3.ZERO, glow := 0.0) -> Node3D:
	var f: Node3D = load("res://src/figure.gd").new(); f.position = at; f.mat.shader = preload("res://shaders/sprite.gdshader"); f.mat.set_shader_parameter("glow", glow)
	f.card.mesh = QuadMesh.new(); f.card.material_override = f.mat; f.add_child(f.card); f.wear(sheet); parent.add_child(f); f.loop("idle", 0.0); return f

func wear(sheet: String) -> void:           # another sheet on the same card
	if not _store.has(sheet): _store[sheet] = _read(sheet)
	id = sheet; info = _store[sheet][0]; var s := Vector2(info.cell[0], info.cell[1])
	card.mesh.size = Vector2(s.x, s.y * up) * PX; card.mesh.center_offset = Vector3(0, (info.foot[1] - s.y * 0.5) * PX * up, 0); mat.set_shader_parameter("tex", _store[sheet][1])

static func _read(sheet: String) -> Array:
	var at := "res://assets/ch/" + sheet
	if FileAccess.file_exists(at + ".json") and ResourceLoader.exists(at + ".png"): return [JSON.parse_string(FileAccess.get_file_as_string(at + ".json")), load(at + ".png")]
	print("NO PICTURE YET of %s (a grey shape stands in): python tools/figures/cast.py build %s, then bash run.sh import" % [sheet, sheet])      # rules can be written and tested before the figure is drawn
	var im := Image.create_empty(32, 56, false, Image.FORMAT_RGBA8)
	for y in range(6, 52): for x in range(8, 24): if Vector2(x - 15.5, (minf(y - 14, 0) if y < 14 else maxf(y - 44, 0)) * 1.0).length() < 8.0: im.set_pixel(x, y, Color(0.6, 0.6, 0.66) if y < 24 else Color(0.42, 0.42, 0.5))
	return [{"cell": [32, 56], "foot": [16, 52], "cols": 1, "count": 1, "moves": {"idle": {"s": [0]}}}, ImageTexture.create_from_image(im)]

func has(move: String) -> bool: return info.moves.has(move)
func _views(move: String) -> Dictionary:
	for i in 8:
		if info.moves.has(move): return info.moves[move]
		move = INSTEAD.get(move, "idle")
	return info.moves["idle"]

func _put(move: String, part: String, t: float) -> void:
	var views := _views(move); var a := atan2(absf(dir.x), dir.y) / (PI * 0.25)
	if absf(a - _turn) > 0.62: _turn = clampi(roundi(a), 0, 4)      # a little sticky, or it flickers between two views
	var v: String = views.keys()[0]
	for k in NEAR[["s", "se", "e", "ne", "n"][_turn]]: if views.has(k): v = k; break
	var l = views[v]
	if l is Dictionary: l = l[part] if l.has(part) else l.wind + l.hit + l.rest
	cell = int(l[clampi(int(t * l.size()), 0, l.size() - 1)]); var flip := -1.0 if dir.x < 0.0 and v != "s" and v != "n" else 1.0
	var c := int(info.cols); var g := Vector2(1.0 / c, 1.0 / ceilf(info.count / float(c)))
	mat.set_shader_parameter("frame", Vector4((cell % c) * g.x, (cell / c) * g.y, g.x, g.y)); mat.set_shader_parameter("flip", flip)
	card.mesh.center_offset.x = (info.cell[0] * 0.5 - info.foot[0]) * PX * flip

func loop(move: String, t: float) -> void: _put(move, "", fposmod(t, 1.0))
func once(move: String, t: float) -> void: _put(move, "", minf(t, 0.999))
func blow(move: String, part: String, t: float) -> void: _put(move, part, minf(t, 0.999))
func flash(c: Color, steps := 6) -> void: _flash = c; _flash_t = steps
func shake(steps := 6) -> void: _shake = steps
func squash(k := 0.18) -> void: _squash = k      # over 0 flattens, under 0 stretches; springs back by itself

# The rules make 60 steps a second, the screen may show more: in between the picture (never the figure itself) slides from the step before to the last one.
static var steps := 0
static var part := 0.0
var _seen := -1
var _old := Vector3.INF
var _back := Vector3.ZERO
func _process(dt: float) -> void:
	if steps != _seen:
		_back = (_old - position) / maxi(steps - _seen, 1) if _old.is_finite() else Vector3.ZERO; _seen = steps; _old = position
		if _back.length_squared() > 0.36: _back = Vector3.ZERO      # put somewhere else, not a step
	_flash_t = maxf(_flash_t - dt * 60.0, 0.0); _shake = maxf(_shake - dt * 60.0, 0.0); _squash = lerpf(_squash, 0.0, 1.0 - exp(-dt * 14.0))
	var k := minf(_flash_t / 6.0, 1.0); mat.set_shader_parameter("flash", Vector3(_flash.r, _flash.g, _flash.b) * k); mat.set_shader_parameter("ghost", ghost)
	card.position = _back * (1.0 - part); card.position.x += sin(Time.get_ticks_msec() * 0.09) * 0.05 * minf(_shake / 4.0, 1.0); card.scale = Vector3(1.0 + _squash * 0.7, 1.0 - _squash, 1.0)
