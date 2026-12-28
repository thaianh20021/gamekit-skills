extends SceneTree
# Base of every test. A test file extends this and has functions test_NAME(); each gets a fresh game and must call ok() at least once.
#   bash run.sh t fight              all of tests/fight.gd         bash run.sh t fight dodge     only test_dodge...
# The test moves the time itself: run(60) = one second of the game, as fast as the computer can.
const Save := preload("res://src/save.gd")
const Keys := preload("res://src/keys.gd")
const Lang := preload("res://src/lang.gd")
var g: Node3D                               # the game, its hero, its place
var h: Object
var w: Node3D
var bad := 0
var good := 0
var heard: Array = []                       # events since the start of this test: [name, d]
var _cmd := {}
var _late := false                          # over the time of run.sh: every run() and until() ends at once
var _now := ""

func _initialize() -> void:
	var me: String = get_script().resource_path.get_file().get_basename(); Save.file = "user://test_%s.save" % me; Save.settings = "user://test_%s.cfg" % me      # never the player's files
	var only := OS.get_cmdline_user_args(); var names := []
	for m in get_method_list(): if m.name.begins_with("test_") and not m.name in names and (only.is_empty() or Array(only).any(func(a): return m.name.trim_prefix("test_").begins_with(a))): names.append(m.name)
	if names.is_empty(): bad += 1; print("FAIL no test of that name ", only)
	for n in names:
		_now = n; wipe(); await fresh(); var before := good + bad; await call(n)
		if good + bad == before: bad += 1; print("FAIL ", n, ": it checked nothing (or broke off, see SCRIPT ERROR)")
	wipe(); if g: g.queue_free(); await process_frame
	print("test: %d ok, %d FAIL" % [good, bad]); quit(1 if bad else 0)
func wipe() -> void: for p in [Save.file, Save.file + ".old", Save.file + ".gone", Save.settings]: if FileAccess.file_exists(p): DirAccess.remove_absolute(ProjectSettings.globalize_path(p))

func fresh() -> void:                       # a new game with the save that lies there now
	if g: g.queue_free(); await process_frame
	seed(7); heard = []; _cmd = {}; g = load("res://src/game.tscn").instantiate(); root.add_child(g); await process_frame
	g.set_process(false); h = g.hero; w = g.w; g.ev.connect(func(n, d): heard.append([n, d]))
	g.bot = func(): return _cmd.duplicate()
func ok(what: String, yes: bool, seen = null) -> bool:
	if yes: good += 1
	else: bad += 1; print("FAIL ", what, "" if seen == null else "  | %s" % [seen])
	return yes
func run(steps: int, c := {}) -> void:      # c = the command held during these steps
	_cmd = c
	for i in steps:
		if _over(): break
		g.step()
	_cmd = {}; w = g.w
func _over() -> bool:                       # says where the time went, instead of being cut off without a word
	var most := (float(OS.get_environment("LIMIT")) if OS.has_environment("LIMIT") else 110.0) * 900.0
	if not _late and Time.get_ticks_msec() > most: _late = true; bad += 1; print("FAIL out of time (%d s) in %s: an endless wait, or more than one file should hold" % [most / 1000.0, _now])
	return _late
func press(action: String, c := {}) -> void: c = c.duplicate(); c[action] = true; run(1, c)
func times(event: String) -> int: return heard.filter(func(x): return x[0] == event).size()
func alone() -> void:                       # no foes
	for f in g.foes: f.leave()
	g.foes.clear()
func foe(id: String, at: Vector3) -> Object: var f: Object = g.spawn(id, at); return f
func until(what: Callable, most := 600, c := {}) -> bool:
	for i in most:
		if what.call(): return true
		if _late: break
		run(1, c)
	return what.call()
