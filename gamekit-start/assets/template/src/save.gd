extends RefCounted
# Progress. Rules that keep people's saves alive: written beside the old file and only then put in its place; the one before stays as .old; a broken file falls back
# to it; a key an old save does not have gets its start value; keys are never renamed, only added. Settings live in a file of their own.
static var file := "user://game.save"       # tests set their own, never the player's
static var settings := "user://settings.cfg"
const Keys := preload("res://src/keys.gd")
const Lang := preload("res://src/lang.gd")
var g: Node3D
var flags := {}                             # what has happened: "fire_glade": true
var land := ""                              # where the last fire was used: the game goes on there
var steps := 0                              # time played
var locked := false                         # true = nothing is written (first screen, reports)

func _init(game: Node3D) -> void: g = game; read_settings(); read()
func flag(n: String) -> bool: return flags.get(n, false)
func set_flag(n: String) -> void: flags[n] = true
func step() -> void: steps += 1

static func _read_file(p: String) -> Dictionary:
	if not FileAccess.file_exists(p): return {}
	var j := JSON.new(); return j.data if j.parse(FileAccess.get_file_as_string(p)) == OK and j.data is Dictionary else {}
static func exists() -> bool: return not _read_file(file).is_empty() or not _read_file(file + ".old").is_empty()
func read() -> void:
	var d := _read_file(file)
	if d.is_empty(): d = _read_file(file + ".old")
	flags = d.get("flags", {}); steps = int(d.get("steps", 0)); land = d.get("land", "")
func write() -> bool:
	if locked: return false
	var f := FileAccess.open(file + ".new", FileAccess.WRITE)
	if f == null: return false
	f.store_string(JSON.stringify({"flags": flags, "steps": steps, "land": land})); f.close()
	var real := func(p: String) -> String: return ProjectSettings.globalize_path(p)
	if FileAccess.file_exists(file): DirAccess.rename_absolute(real.call(file), real.call(file + ".old"))
	return DirAccess.rename_absolute(real.call(file + ".new"), real.call(file)) == OK
static func forget() -> void:               # a new story; the old one stays beside it as .gone
	for p in [file, file + ".old"]: if FileAccess.file_exists(p): DirAccess.rename_absolute(ProjectSettings.globalize_path(p), ProjectSettings.globalize_path(p + ".gone"))

func read_settings() -> void:
	var c := ConfigFile.new(); c.load(settings)
	for k in g.opt: g.opt[k] = c.get_value("opt", k, g.opt[k])
	Keys.read(c); Lang.use(g.opt.lang)
func write_settings() -> void:
	var c := ConfigFile.new(); c.load(settings)
	for k in g.opt: c.set_value("opt", k, g.opt[k])
	Keys.write(c); c.save(settings)
