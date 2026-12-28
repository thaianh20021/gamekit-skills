extends Node
# Event -> sound. Files: assets/sfx/NAME.wav or NAME_1.wav, NAME_2.wav ... (one of them is taken by chance). Made by tools/sound/sounds.py.
const MAP := {"foot": ["step", -14.0], "swing": ["swing", -8.0], "foe_hit": ["hit", -3.0], "hero_hit": ["ouch", -2.0], "foe_dead": ["fall", -4.0], "foe_broken": ["break", -3.0], "dodge": ["dodge", -9.0], "dodged": ["ring", -10.0],
	"windup": ["warn", -12.0], "fire_lit": ["ignite", 0.0], "rested": ["rest", -5.0], "hero_dead": ["down", -2.0]}      # event -> [file, dB]
var g: Node3D
var heard := {}                             # event -> how often (tests)
var _files := {}
var _players: Array = []
var _music := {}                            # "calm" | "fight" -> player; both run all the time, only their loudness changes
var _tense := 0.0

func _ready() -> void:
	for f in ResourceLoader.list_directory("res://assets/sfx"):
		if f.get_extension() in ["wav", "ogg"]: var n := f.get_basename(); var k := n.get_slice("_", 0) if n.get_slice("_", 1).is_valid_int() else n; _files.get_or_add(k, []).append(load("res://assets/sfx/" + f))
	for i in 12: var p := AudioStreamPlayer.new(); add_child(p); _players.append(p)
	for k in ["calm", "fight"]:
		if not _files.has("music" + k): continue
		var s = _files["music" + k][0]; if s is AudioStreamWAV: s.loop_mode = AudioStreamWAV.LOOP_FORWARD; s.loop_end = int(s.get_length() * s.mix_rate)
		elif "loop" in s: s.loop = true
		var p := AudioStreamPlayer.new(); p.stream = s; p.volume_db = -80.0; add_child(p); p.play(); _music[k] = p
	g.ev.connect(_on)
func has(k: String) -> bool: return _files.has(k)
func _on(n: String, _d: Dictionary) -> void:
	if not MAP.has(n): return
	heard[n] = heard.get(n, 0) + 1; var k: String = MAP[n][0]
	if not _files.has(k) or g.opt.sound <= 0.0: return
	for p in _players: if not p.playing: p.stream = _files[k].pick_random(); p.volume_db = MAP[n][1] + linear_to_db(g.opt.sound); p.pitch_scale = randf_range(0.95, 1.05); p.play(); return
func _process(dt: float) -> void:
	var hunted: bool = g.foes.any(func(f): return f.state in ["come", "wind", "hit", "rest", "hurt"]); _tense = move_toward(_tense, float(hunted), dt * (0.8 if hunted else 0.25))
	for k in _music: _music[k].volume_db = linear_to_db(maxf(g.opt.music * (sqrt(_tense) if k == "fight" else sqrt(1.0 - _tense)), 0.0001))
