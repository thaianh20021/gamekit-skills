extends SceneTree
# Pictures of the game, to be LOOKED at: bash run.sh shot [names]   -> out/shots/NAME.jpg. Add a function shot_NAME() for every new thing that can be seen.
# Every picture is measured too: more than 4 % pure white = burnt out, a mean under 0.02 = pitch dark.
const Save := preload("res://src/save.gd")
var g: Node3D
var h: Object
var w: Node3D
var _cmd := {}
func _initialize() -> void:
	Save.file = "user://test_shot.save"; Save.settings = "user://test_shot.cfg"; Save.forget(); create_timer(100.0).timeout.connect(quit); var a := OS.get_cmdline_user_args(); var dir := a[0]; DirAccess.make_dir_recursive_absolute(dir); var bad := 0
	for m in get_method_list():
		var n: String = m.name.trim_prefix("shot_")
		if not m.name.begins_with("shot_") or a.size() > 1 and not n in a.slice(1): continue
		if g: g.queue_free(); await process_frame
		seed(7); load("res://src/game.gd").begin = "play"; g = load("res://src/game.tscn").instantiate(); root.add_child(g); await process_frame
		g.bot = func(): return _cmd.duplicate()
		h = g.hero; w = g.w; _cmd = {}; await call(m.name); await RenderingServer.frame_post_draw; var im := root.get_texture().get_image(); im.save_jpg("%s/%s.jpg" % [dir, n], 0.92)
		im.resize(160, 90, Image.INTERPOLATE_BILINEAR); var white := 0; var sum := 0.0
		for y in 90: for x in 160: var c := im.get_pixel(x, y); white += int(minf(c.r, minf(c.g, c.b)) > 0.93); sum += c.get_luminance()
		var wrong := white > 14400 * 0.04 or sum / 14400 < 0.02; bad += int(wrong); print("%s %s  white %.1f %%  mean %.2f" % ["FAIL" if wrong else "ok  ", n, white / 144.0, sum / 14400])
	print("test: %d FAIL" % bad); quit()
func wait(frames: int, c := {}) -> void:
	_cmd = c
	for i in frames: await process_frame
	_cmd = {}
func alone() -> void: for f in g.foes: f.leave()
func shot_start() -> void: await wait(50)
func shot_hollow() -> void: g.fires.lit = true; g.enter("hollow", "fire_side"); w = g.w; g.fires.lit = true; g.fires._lamp.want = 1.0; w.focus = h.pos; await wait(60)
func shot_way() -> void: alone(); h.pos = w.spots.from_hollow; h.dir = Vector2(1, 0); w.focus = h.pos; await wait(30)
func shot_fire() -> void: alone(); h.pos = w.spots.fire + Vector3(0.8, 0, 1.7); await wait(20); await wait(1, {"use": true}); await wait(80)
func shot_fight() -> void:
	alone(); g.fires.lit = true; g.fires._lamp.want = 1.0; h.pos = Vector3(-1.5, 0, 3.2); w.focus = h.pos; await wait(40); var f: Object = g.spawn("husk", h.pos + Vector3(1.6, 0, -0.5)); g.spawn("slime", h.pos + Vector3(-2.6, 0, -1.2)); await wait(3)
	g.process_mode = Node.PROCESS_MODE_DISABLED; f.dir = Vector2(-1, 0.2); f.blow = f.d.blows[0]; f.go("wind"); for i in 20: f.step()
	h.dir = Vector2(1, -0.2); h.go("free"); _cmd = {"attack": true, "aim": Vector2(1, -0.2)}; h.step({"attack": true, "dodge": false, "aim": Vector2(1, -0.2), "move": Vector2.ZERO, "run": false}); for i in 11: h.step({"attack": false, "dodge": false, "aim": Vector2.ZERO, "move": Vector2.ZERO, "run": false})
	g.vfx._process(0.06); await wait(2)
func shot_blows() -> void:                 # the marks of the three blows, side by side in time: three pictures in one
	alone(); g.fires.lit = true; g.fires._lamp.want = 1.0; h.pos = Vector3(0, 0, 2.6); w.focus = h.pos; await wait(40); g.process_mode = Node.PROCESS_MODE_DISABLED
	for i in 3: g.vfx._slash({"at": h.pos + Vector3((i - 1) * 4.2, 0, 1.0), "dir": Vector2(1, 0), "by": h, "blow": h.n.blows[i]}); g.vfx._process(0.0)
	g.vfx._process(0.07); await wait(2)
func shot_menu() -> void: g.hud.menu.open("title"); await wait(20)
func shot_keys() -> void: g.hud.menu.open("keys"); await wait(20)
