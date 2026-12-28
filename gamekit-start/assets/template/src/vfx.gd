extends Node3D
# What flashes and flies. Listens to events, decides nothing.
var g: Node3D
var _bits: Array = []                       # {node, v, t, life}
var _free: Array = []
var _marks: Array = []                      # {node, t, life}

func _ready() -> void: g.ev.connect(_on)
func _on(n: String, d: Dictionary) -> void:
	match n:
		"cut": _slash(d)
		"foe_hit": burst(d.at + Vector3(0, 0.8, 0), Color(1.0, 0.85, 0.55), 12 if d.open else 7)
		"hero_hit": burst(d.at + Vector3(0, 0.8, 0), Color(1.0, 0.25, 0.2), 10)
		"foe_dead": burst(d.at + Vector3(0, 0.5, 0), Color(0.6, 0.75, 1.0), 18)
		"foe_broken": burst(d.at + Vector3(0, 1.2, 0), Color(1.0, 0.95, 0.6), 14)
		"fire_lit": burst(d.at + Vector3(0, 0.4, 0), Color(1.0, 0.6, 0.2), 30)
		"dodge": burst(d.at + Vector3(0, 0.1, 0), Color(0.25, 0.25, 0.28), 5)
func burst(at: Vector3, c: Color, many: int) -> void:
	for i in many:
		var m: MeshInstance3D = _free.pop_back() if not _free.is_empty() else _new_bit()
		m.visible = true; m.position = at; m.material_override.albedo_color = c; m.material_override.emission = c
		_bits.append({"node": m, "v": Vector3(randfn(0, 2.2), randf_range(1.0, 4.5), randfn(0, 1.6)), "t": 0.0, "life": randf_range(0.25, 0.6)})
func _new_bit() -> MeshInstance3D:
	var m := MeshInstance3D.new(); m.mesh = QuadMesh.new(); m.mesh.size = Vector2.ONE * 0.085; var s := StandardMaterial3D.new(); s.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED; s.emission_enabled = true; s.emission_energy_multiplier = 1.6; m.material_override = s
	m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(m); return m
func _slash(d: Dictionary) -> void:
	var m := MeshInstance3D.new(); var q := QuadMesh.new(); q.size = Vector2.ONE * d.blow.reach * 2.25; q.orientation = PlaneMesh.FACE_Y; m.mesh = q; var s := ShaderMaterial.new(); s.shader = preload("res://shaders/slash.gdshader"); m.material_override = s
	s.set_shader_parameter("wide", deg_to_rad(d.blow.half)); s.set_shader_parameter("side", float(d.blow.get("side", 1))); s.set_shader_parameter("colour", Color(1.0, 0.92, 0.75) if d.by == g.hero else Color(1.0, 0.35, 0.25))
	m.position = d.at + Vector3(0, 0.7, 0); m.rotation.y = atan2(d.dir.x, d.dir.y); m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(m); _marks.append({"node": m, "t": 0.0, "life": 0.24})
func _process(dt: float) -> void:
	dt *= g.slow if not g.paused else 0.0
	for b in _bits: b.t += dt; b.v.y -= 11.0 * dt; b.node.position += b.v * dt; b.node.scale = Vector3.ONE * maxf(1.0 - b.t / b.life, 0.05)
	for b in _bits: if b.t >= b.life: b.node.visible = false; _free.append(b.node)
	_bits = _bits.filter(func(b): return b.t < b.life)
	for m in _marks: m.t += dt; m.node.material_override.set_shader_parameter("t", minf(m.t / m.life, 1.0)); if m.t >= m.life: m.node.queue_free()
	_marks = _marks.filter(func(m): return m.t < m.life)
