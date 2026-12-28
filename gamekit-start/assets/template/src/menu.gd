extends Control
# First screen, pause, settings, keys. Real buttons, so mouse, keys and gamepad work by themselves. The game stands still while a page is open.
const Keys := preload("res://src/keys.gd")
const Lang := preload("res://src/lang.gd")
var g: Node3D
var page := ""                              # "" closed | title | pause | settings | keys
var _before := ""
var _list: VBoxContainer
var _wait := ""                             # the action whose new key we wait for

func _ready() -> void:
	set_anchors_and_offsets_preset(PRESET_FULL_RECT); visible = false; mouse_filter = MOUSE_FILTER_IGNORE
	if not InputMap.action_get_events("ui_accept").any(func(e): return e is InputEventJoypadButton): var e := InputEventJoypadButton.new(); e.button_index = JOY_BUTTON_A; InputMap.action_add_event("ui_accept", e)
func open(p: String) -> void:
	if p in ["title", "pause"]: _before = p
	page = p; visible = true; g.paused = true; g.save.locked = _before == "title"; _build()
func close() -> void: page = ""; visible = false; g.paused = false; g.save.locked = false; g.save.write_settings()
func _build() -> void:
	for c in get_children(): remove_child(c); c.queue_free()
	var shade := ColorRect.new(); shade.color = Color(0.02, 0.03, 0.06, 0.72); shade.set_anchors_and_offsets_preset(PRESET_FULL_RECT); add_child(shade)
	var mid := CenterContainer.new(); mid.set_anchors_and_offsets_preset(PRESET_FULL_RECT); add_child(mid); _list = VBoxContainer.new(); _list.custom_minimum_size.x = 420; _list.add_theme_constant_override("separation", 8); mid.add_child(_list)
	var head := Label.new(); head.text = ProjectSettings.get_setting("application/config/name") if page == "title" else Lang.t({"pause": "Paused", "settings": "Settings", "keys": "Keys"}[page]); head.add_theme_font_size_override("font_size", 40 if page == "title" else 26); head.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; _list.add_child(head)
	call("_page_" + page)
	for c in _list.get_children(): if c is Button: c.grab_focus(); break
func button(text: String, do: Callable) -> Button:
	var b := Button.new(); b.text = text; b.custom_minimum_size.y = 38; b.add_theme_font_size_override("font_size", 18); b.pressed.connect(do); _list.add_child(b)
	for s in ["normal", "hover", "pressed", "focus"]:
		var o := StyleBoxFlat.new(); o.bg_color = Color(0.10, 0.12, 0.18, 0.9) if s != "pressed" else Color(0.05, 0.06, 0.10); o.set_content_margin_all(6); o.border_color = Color(0.93, 0.72, 0.38); o.draw_center = s != "focus"
		if s in ["focus", "hover"]: o.border_width_left = 3
		b.add_theme_stylebox_override(s, o)
	b.add_theme_color_override("font_focus_color", Color(1.0, 0.88, 0.62)); return b
func _page_title() -> void:
	if g.save.exists(): button(Lang.t("Continue"), close)
	button(Lang.t("New game"), func(): g.save.forget(); g.again("play"))
	button(Lang.t("Settings"), open.bind("settings")); button(Lang.t("Quit"), func(): get_tree().quit())
func _page_pause() -> void:
	button(Lang.t("Continue"), close); button(Lang.t("Settings"), open.bind("settings"))
	button(Lang.t("First screen"), func(): g.save.write(); g.again("title"))
func _page_settings() -> void:
	for x in [["sound", Lang.t("Sound")], ["music", Lang.t("Music")], ["shake", Lang.t("Camera shake")]]:
		var row := HBoxContainer.new(); _list.add_child(row); var l := Label.new(); l.text = x[1]; l.custom_minimum_size.x = 200; row.add_child(l)
		var s := HSlider.new(); s.max_value = 1.0; s.step = 0.1; s.value = g.opt[x[0]]; s.size_flags_horizontal = SIZE_EXPAND_FILL; s.size_flags_vertical = SIZE_SHRINK_CENTER; s.value_changed.connect(func(v): g.opt[x[0]] = v); row.add_child(s)
	if Lang.all().size() > 1: button(Lang.t("Language") + ": " + Lang.now, func(): var a: Array = Lang.all(); g.opt.lang = a[(a.find(Lang.now) + 1) % a.size()]; Lang.use(g.opt.lang); _build())
	button(Lang.t("Keys"), open.bind("keys")); button(Lang.t("Back"), func(): g.save.write_settings(); open(_before))
func _page_keys() -> void:
	for x in Keys.LIST:
		if x[0] in Keys.FIXED: continue
		var b := button("%s:  %s" % [Lang.t(x[3]), Keys.name_of(x[0])], func(): pass); b.pressed.connect(func(): _wait = x[0]; b.text = Lang.t("Press a key"))
	button(Lang.t("Start keys"), func(): Keys.reset(); _build()); button(Lang.t("Back"), func(): g.save.write_settings(); open("settings"))
func _input(e: InputEvent) -> void:
	if page == "": return
	if _wait != "":
		var code := 0
		if e is InputEventKey and e.pressed: code = e.physical_keycode
		elif e is InputEventMouseButton and e.pressed: code = -e.button_index
		if code == 0: return
		if code != KEY_ESCAPE: Keys.put(_wait, code)
		_wait = ""; get_viewport().set_input_as_handled(); _build()
	elif e.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		if page == "pause": close()
		elif page == "settings": open(_before)
		elif page == "keys": open("settings")
