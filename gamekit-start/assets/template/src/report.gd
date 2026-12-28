extends RefCounted
# Key F8: a zip a friend can send when something is wrong: picture, state, save, settings, and what happened before. Nothing is ever sent by the game itself.
var g: Node3D
var last := ""                              # the zip written last
var _diary: Array = []                      # the last few minutes, one line per event
func _init(game: Node3D) -> void: g = game; g.ev.connect(func(n, d): if n != "foot": _note(n + (" " + d.foe.id if d.has("foe") else "")))
func _note(s: String) -> void: _diary.append("%8.1f  %s" % [g.tick / 60.0, s]); if _diary.size() > 400: _diary.pop_front()
func step() -> void: if g.tick % 300 == 0: _note(state_line())
func state_line() -> String: return "land %s  hero %s %.1f,%.1f health %d  foes %s" % [g.w.land, g.hero.state, g.hero.pos.x, g.hero.pos.z, g.hero.health, g.foes.map(func(f): return f.id + ":" + f.state)]
func clean(s: String) -> String:            # no names of people or folders in it
	for v in ["USERPROFILE", "HOME", "USERNAME"]: var x := OS.get_environment(v); if x.length() > 2: s = s.replace(x.replace("\\", "/"), "~").replace(x, "~")
	return s
func make() -> String:
	DirAccess.make_dir_recursive_absolute("user://reports"); var name_ := "user://reports/report_%s.zip" % Time.get_datetime_string_from_system().replace(":", "-"); var z := ZIPPacker.new()
	if z.open(name_) != OK: return ""
	var put := func(n: String, b: PackedByteArray): z.start_file(n); z.write_file(b); z.close_file()
	put.call("state.txt", clean("\n".join(["%s  Godot %s  %s  %s" % [ProjectSettings.get_setting("application/config/name"), Engine.get_version_info().string, OS.get_name(), RenderingServer.get_video_adapter_name()], state_line(), "fps %d" % Engine.get_frames_per_second(), "flags %s" % [g.save.flags]])).to_utf8_buffer())
	put.call("diary.txt", clean("\n".join(_diary)).to_utf8_buffer())
	for p in [g.save.file, g.save.settings]: if FileAccess.file_exists(p): put.call(p.get_file(), clean(FileAccess.get_file_as_string(p)).to_utf8_buffer())
	if DisplayServer.get_name() != "headless": put.call("picture.jpg", g.get_viewport().get_texture().get_image().save_jpg_to_buffer(0.85))
	z.close(); last = name_; g.tell("reported", {"file": name_})
	if DisplayServer.get_name() != "headless": OS.shell_show_in_file_manager(ProjectSettings.globalize_path(name_))
	return name_
