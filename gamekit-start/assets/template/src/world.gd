extends Node3D
# The place: ground, trees, lamps, camera, and the questions the rules ask: may one stand here, how does one get there. No rules of the fight.
# A land is a function _land_NAME() that fills spots, camps, walls and rounds. Nothing random may decide a rule: `rng` starts the same every time.
const Figure := preload("res://src/figure.gd")
const CELL := 0.5                           # size of a square of the way finder, metres
var land := ""
var spots := {}                             # name -> place: "start", "fire", ...
var camps: Array = []                       # {at, foes: [ids]}
var ways: Array = []                        # way_out(): {at, land}; the hero arrives over there at the spot "from_" + this land
var rounds: Array = []                      # round things that block: Vector3(x, z, radius)
var walls: Array[Rect2] = []                # straight ones, on the ground plan
var edge := 14.0                            # nobody leaves this circle
var lamps: Array = []                       # {light, energy, on 0..1, want 0|1, phase}
var props: Array = []
var cam: Camera3D
var lens: CameraAttributesPractical
var env: Environment
var focus := Vector3.ZERO
var far := 27.0                             # metres from the camera to what it looks at
var rng := RandomNumberGenerator.new()
var _grid: AStarGrid2D

func build(name_: String) -> void:
	land = name_; rng.seed = hash(name_); _sky(); call("_land_" + name_); _make_grid()
	if spots.has("fire"): spots.fire_side = spots.fire + Vector3(0, 0, 1.6)      # where one wakes and rests
func lands() -> Array: return get_method_list().map(func(m): return m.name).filter(func(n): return n.begins_with("_land_")).map(func(n): return n.trim_prefix("_land_"))

func _land_glade() -> void:
	spots = {"start": Vector3(0, 0, 8.5), "fire": Vector3(0, 0, 0), "from_hollow": Vector3(10.4, 0, 0.6)}; edge = 14.0; way_out(Vector3(12.8, 0, 0.6), "hollow")
	camps = [{"at": Vector3(-7.5, 0, -4.5), "foes": ["husk", "slime"]}, {"at": Vector3(7.0, 0, -6.0), "foes": ["slime", "slime"]}, {"at": Vector3(0.5, 0, -10.0), "foes": ["husk", "husk"]}]
	ground(Vector3(0, 0, 3.4))
	for r in [[-4.6, 3.2], [5.2, 2.0], [-9.5, 1.5], [3.6, -7.4]]: prop("rock", Vector3(r[0], 0, r[1])); rounds.append(Vector3(r[0], r[1], 0.8))
	forest(90, 170)

func _land_hollow() -> void:                # a fallen house in the wood: small, walls, its own fire
	spots = {"start": Vector3(-6.4, 0, 2.0), "fire": Vector3(1.6, 0, 0.4), "from_glade": Vector3(-6.4, 0, 2.0)}; edge = 9.5; way_out(Vector3(-8.5, 0, 2.0), "glade")
	camps = [{"at": Vector3(3.6, 0, -4.4), "foes": ["husk"]}, {"at": Vector3(-2.6, 0, -5.2), "foes": ["slime", "slime"]}]
	ground(Vector3(1.6, 0.4, 2.6))
	for r in [[-1.6, -2.6, 2.6, 0.7, 2.1], [2.6, -2.6, 3.2, 0.7, 1.5], [5.1, -2.6, 0.7, 4.6, 1.9], [4.0, 3.2, 1.8, 0.7, 0.9], [-1.6, -2.6, 0.7, 2.2, 1.6]]: wall(Rect2(r[0], r[1], r[2], r[3]), r[4])
	forest(70, 70)

func forest(trees: int, tufts: int) -> void:      # a ring of trees outside the edge, open where a way leads out; grass inside
	for i in trees:
		var a := rng.randf() * TAU; var d := edge + 1.0 + sqrt(rng.randf()) * 11.0; var p := Vector3(cos(a) * d, 0, sin(a) * d)
		if not ways.any(func(x): return x.at.normalized().dot(p.normalized()) > 0.965): prop("pine", p, rng.randf_range(0.8, 1.25))
	for i in tufts:
		var a := rng.randf() * TAU; var d := 3.6 + sqrt(rng.randf()) * (edge - 1.0); var p := Vector3(cos(a) * d, 0, sin(a) * d)
		if not walls.any(func(q): return q.grow(0.3).has_point(Vector2(p.x, p.z))): prop("tuft", p, rng.randf_range(0.7, 1.2))
func way_out(at: Vector3, to: String) -> void:      # two stones and a low light; walking in changes the land (game.gd). Never two of them nearer than 4 m
	var side := Vector3(-at.z, 0, at.x).normalized() * 1.7; ways.append({"at": at, "land": to}); lamp(at + Vector3(0, 0.7, 0), 1.6, 4.0, Color(0.72, 0.82, 1.0))
	for k in [-1, 1]: var p: Vector3 = at + side * k; prop("rock", p, 1.3); rounds.append(Vector3(p.x, p.z, 0.8))
func wall(r: Rect2, high: float, colour := Color(0.36, 0.37, 0.45)) -> void:      # a box of masonry nobody walks through: what one sees and what blocks come from the same line
	var b := BoxMesh.new(); b.size = Vector3(r.size.x, high, r.size.y); var m := ShaderMaterial.new(); m.shader = preload("res://shaders/stone.gdshader"); m.set_shader_parameter("colour", colour)
	var n := MeshInstance3D.new(); n.mesh = b; n.material_override = m; n.position = Vector3(r.get_center().x, high * 0.5, r.get_center().y); add_child(n); walls.append(r)

func ground(bare: Vector3) -> void:         # bare = x, z, radius of the trodden place; a tile named ground_LAND is used by itself
	var m := ShaderMaterial.new(); m.shader = preload("res://shaders/ground.gdshader"); m.set_shader_parameter("bare", bare); var t := "res://assets/tex/ground_%s.png" % land
	if ResourceLoader.exists(t): m.set_shader_parameter("tile", load(t)); m.set_shader_parameter("use_tile", 1.0)
	var p := PlaneMesh.new(); p.size = Vector2(80, 80); var n := MeshInstance3D.new(); n.mesh = p; n.material_override = m; add_child(n)
func prop(sheet: String, at: Vector3, size := 1.0) -> Node3D:
	var f: Node3D = Figure.make(self, sheet, at); f.scale = Vector3.ONE * size; props.append(f); f.set_process(false); return f
func lamp(at: Vector3, energy: float, reach: float, colour := Color(1.0, 0.7, 0.38), on := true) -> Dictionary:
	var l := OmniLight3D.new(); l.position = at; l.light_color = colour; l.omni_range = reach; l.omni_attenuation = 1.15; l.shadow_enabled = true; l.shadow_bias = 0.06; l.shadow_normal_bias = 1.2; l.light_volumetric_fog_energy = 1.4; add_child(l)
	var d := {"light": l, "energy": energy, "on": float(on), "want": float(on), "phase": rng.randf() * 20.0}; lamps.append(d); l.light_energy = energy * d.on; return d

func _sky() -> void:
	env = Environment.new(); env.background_mode = Environment.BG_COLOR; env.background_color = Color(0.03, 0.05, 0.09)
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR; env.ambient_light_color = Color(0.42, 0.52, 0.78); env.ambient_light_energy = 0.55
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC; env.tonemap_white = 5.0; env.glow_enabled = true; env.glow_intensity = 0.6; env.glow_bloom = 0.05; env.glow_hdr_threshold = 1.05
	env.ssao_enabled = true; env.ssao_intensity = 2.0; env.volumetric_fog_enabled = true; env.volumetric_fog_density = 0.012; env.volumetric_fog_albedo = Color(0.55, 0.68, 0.9); env.volumetric_fog_length = 52
	lens = CameraAttributesPractical.new(); lens.dof_blur_far_enabled = true; lens.dof_blur_far_transition = 9; lens.dof_blur_near_enabled = true; lens.dof_blur_near_transition = 3; lens.dof_blur_amount = 0.06
	var we := WorldEnvironment.new(); we.environment = env; we.camera_attributes = lens; add_child(we)
	var moon := DirectionalLight3D.new(); moon.light_color = Color(0.62, 0.74, 1.0); moon.light_energy = 0.85; moon.rotation = Vector3(-0.95, 0.7, 0); moon.shadow_enabled = true; moon.directional_shadow_max_distance = 58; add_child(moon)
	cam = Camera3D.new(); cam.fov = 32; cam.far = 90; add_child(cam); look(Vector3.ZERO, 0.0, 9.0)

func look(at: Vector3, shake: float, dt: float) -> void:
	focus = focus.lerp(at, 1.0 - exp(-dt * 5.0)); var t := Time.get_ticks_msec() * 0.001
	var s := Vector3(sin(t * 71.0) + sin(t * 43.0), 0, sin(t * 59.0) + sin(t * 37.0)) * 0.5 * shake
	cam.position = focus + s + Vector3(0, sin(Figure.TILT), cos(Figure.TILT)) * far; cam.rotation = Vector3(-Figure.TILT, 0, 0)
	lens.dof_blur_far_distance = far + 8.0; lens.dof_blur_near_distance = far * 0.6
	for l in lamps:
		l.on = move_toward(l.on, l.want, dt * 1.5); l.light.light_energy = l.energy * l.on * (1.0 + 0.10 * sin(t * 9.0 + l.phase) + 0.06 * sin(t * 23.0 + l.phase))

# --- questions of the rules ---
static func flat(a: Vector3, b: Vector3) -> float: return Vector2(a.x - b.x, a.z - b.z).length()
func blocked(p: Vector3, body := 0.35) -> bool:
	if Vector2(p.x, p.z).length() > edge - body: return true
	for r in rounds: if Vector2(p.x - r.x, p.z - r.y).length() < r.z + body: return true
	for q in walls: if q.grow(body).has_point(Vector2(p.x, p.z)): return true
	return false
func walk(from: Vector3, step_: Vector2, body := 0.35) -> Vector3:      # one step, sliding along what is in the way
	var p := from + Vector3(step_.x, 0, step_.y)
	if not blocked(p, body): return p
	for turn in [0.5, -0.5, 1.0, -1.0, 1.4, -1.4]:
		var s := step_.rotated(turn) * cos(turn); p = from + Vector3(s.x, 0, s.y)
		if not blocked(p, body): return p
	return from
func straight(a: Vector3, b: Vector3) -> bool:
	var n := int(flat(a, b) / 0.25) + 1
	for i in n + 1: if blocked(a.lerp(b, i / float(n)), 0.3): return false
	return true
func _make_grid() -> void:
	_grid = AStarGrid2D.new(); var n := int(edge / CELL) + 1; _grid.region = Rect2i(-n, -n, 2 * n + 1, 2 * n + 1); _grid.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES; _grid.update()
	for x in range(-n, n + 1): for z in range(-n, n + 1): _grid.set_point_solid(Vector2i(x, z), blocked(Vector3(x * CELL, 0, z * CELL)))
func _cell(p: Vector3) -> Vector2i:         # the nearest free square
	var e := _grid.region.end.x - 1; var c := Vector2i(clampi(roundi(p.x / CELL), -e, e), clampi(roundi(p.z / CELL), -e, e)); var best := c; var d := 99.0
	for x in range(-2, 3): for z in range(-2, 3):
		var q := c + Vector2i(x, z)
		if _grid.is_in_boundsv(q) and not _grid.is_point_solid(q) and Vector2(x, z).length() < d: d = Vector2(x, z).length(); best = q
	return best
func way(a: Vector3, b: Vector3) -> Vector3:        # where to walk now to get to b; a itself when there is no way
	if straight(a, b): return b
	var l := _grid.get_id_path(_cell(a), _cell(b)); var r := a
	for i in range(1, mini(l.size(), 12)):          # the farthest square of the way that can be seen
		var p := Vector3(l[i].x * CELL, 0, l[i].y * CELL)
		if i == 1 or straight(a, p): r = p
	return r
func reach(a: Vector3, b: Vector3, near := 1.2) -> bool:        # can one walk from a to within `near` of b?
	for i in 16:
		var p := b + Vector3(cos(i * TAU / 16.0), 0, sin(i * TAU / 16.0)) * near * (0.0 if i == 0 else 1.0)
		if not blocked(p) and (straight(a, p) or not _grid.get_id_path(_cell(a), _cell(p)).is_empty()): return true
	return false
