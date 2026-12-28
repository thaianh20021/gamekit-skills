extends SceneTree
# A film of the game: bash run.sh film NAME   -> out/film_NAME.mp4 (Godot writes every picture, so it never stutters). A scene = a function film_NAME().
const Save := preload("res://src/save.gd")
var g: Node3D
var h: Object
var w: Node3D
var _cmd := {}
func _initialize() -> void:
	Save.file = "user://test_film.save"; Save.settings = "user://test_film.cfg"; Save.forget(); g = load("res://src/game.tscn").instantiate(); root.add_child(g); await process_frame
	g.set_process_unhandled_input(false); h = g.hero; w = g.w; g.opt.music = 0.5
	g.bot = func(): return _cmd.duplicate()
	await call("film_" + (OS.get_cmdline_user_args() + PackedStringArray(["tour"]))[0]); quit()
func wait(frames: int, c := {}) -> void:
	_cmd = c
	for i in frames: await process_frame
	_cmd = {}
func film_tour() -> void:
	await wait(40); while w.flat(h.pos, w.spots.fire) > 1.9: await wait(1, {"move": Vector2(0, -1)})
	await wait(20); await wait(1, {"use": true}); await wait(120); var f: Object = g.foes[0]; h.health = 9999
	for i in 600:
		if f.gone or f.state == "dead": break
		var v := Vector2(f.pos.x - h.pos.x, f.pos.z - h.pos.z); var p: Vector3 = w.way(h.pos, f.pos); await wait(1, {"move": Vector2(p.x - h.pos.x, p.z - h.pos.z).normalized(), "run": true} if v.length() > 1.5 else {"attack": i % 8 == 0, "aim": v.normalized()})
	await wait(90)
