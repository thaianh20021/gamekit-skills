extends "res://tests/base.gd"
# Menus, keys, languages, report.
func _key(code: int) -> void: var e := InputEventKey.new(); e.physical_keycode = code; e.keycode = code; e.pressed = true; root.push_input(e, true); e = e.duplicate(); e.pressed = false; root.push_input(e, true)
func test_menu() -> void:
	g.hud.menu.open("pause"); ok("a menu stops the game", g.paused); g.hud.menu.open("settings"); g.hud.menu.open("keys"); var n: int = g.hud.menu._list.get_children().filter(func(c): return c is Button).size(); ok("every changeable key has a button", n == Keys.LIST.size() - Keys.FIXED.size() + 2, n)
	g.hud.menu.open("pause"); _key(KEY_ESCAPE); await process_frame; ok("Esc closes it", not g.paused and g.hud.menu.page == "")
func test_keys() -> void:
	ok("start keys are all different", Keys.key.values().size() == Keys.LIST.size() and Keys.LIST.all(func(x): return Keys._who(Keys.key, Keys.key[x[0]]) == x[0])); var had: int = Keys.key.use; Keys.put("use", KEY_F); ok("changed", Keys.key.use == KEY_F)
	Keys.put("use", Keys.key.dodge); ok("two actions never share a key", Keys.key.dodge == KEY_F and Keys.key.use == KEY_SPACE); ok("Esc cannot be given away", not Keys.put("use", KEY_ESCAPE)); g.save.write_settings(); Keys.reset(); g.save.read_settings(); ok("kept in the settings", Keys.key.dodge == KEY_F); Keys.reset(); ok("and back", Keys.key.use == had)
func test_key_line() -> void: var l: Array = load("res://src/hud.gd").pieces("[use] Rest", false); ok("the line shows the real key", l == [["E", true], [" Rest", false]], l)
func test_no_real_keys_in_code() -> void:
	if not FileAccess.file_exists("res://src/keys.gd"): ok("the packed game has no sources to read", true); return
	for f in DirAccess.get_files_at("res://src"):
		if not f.ends_with(".gd") or f in ["keys.gd", "menu.gd"]: continue
		var s := FileAccess.get_file_as_string("res://src/" + f); ok("no KEY_ or JOY_BUTTON_ in " + f, not RegEx.create_from_string("\\b(KEY_[A-Z]|JOY_BUTTON_)").search(s))
func test_languages() -> void:
	for l in Lang.all():
		g.opt.lang = l; Lang.use(l); Lang.missing.clear(); g.hud.menu.open("title"); for p in ["pause", "settings", "keys"]: g.hud.menu.open(p)
		h.pos = w.spots.fire + Vector3(0, 0, 1.5); alone(); g.hud.menu.close(); run(2); ok("nothing missing in " + l, Lang.missing.is_empty(), Lang.missing.keys())
	Lang.use(Lang.SOURCE)
func test_bar() -> void: h.health = h.n.health * 90.0; ok("more health than fits does not run over the bar", g.hud.share() == 1.0, g.hud.share()); h.health = -5.0; ok("nor under it", g.hud.share() == 0.0)
func test_report() -> void:
	g.save.set_flag("a"); g.save.write(); run(400); var p: String = g.report.make(); var z := ZIPReader.new(); ok("a zip", z.open(p) == OK, p); var l := z.get_files(); ok("with state, diary and save", "state.txt" in l and "diary.txt" in l and Save.file.get_file() in l, l)
	var all := ""
	for f in l: all += z.read_file(f).get_string_from_utf8()
	z.close(); var me := OS.get_environment("USERNAME"); ok("without the name of the user", me.length() < 3 or not all.contains(me)); DirAccess.remove_absolute(ProjectSettings.globalize_path(p))
func test_sounds() -> void:
	for e in g.sfx.MAP: ok("sound file for " + e, g.sfx.has(g.sfx.MAP[e][0]), g.sfx.MAP[e][0])
func test_in_the_middle() -> void:
	for p in ["title", "pause", "settings", "keys"]:
		g.hud.menu.open(p); await process_frame; await process_frame; var r: Rect2 = g.hud.menu._list.get_global_rect(); var s: Vector2 = root.get_visible_rect().size
		ok("%s lies in the middle and inside the window" % p, r.get_center().distance_to(s / 2.0) < 4.0 and Rect2(Vector2.ZERO, s).encloses(r), [r, s])
