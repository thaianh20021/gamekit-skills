extends RefCounted
# Every action has one line here: id, key, button of the gamepad, what it does. Nothing else in the game reads KEY_* or JOY_BUTTON_*.
# Texts never name a real key: they write the action, "[use] Light the fire", and hud.gd draws the key that does it now.
const LIST := [
	["up", KEY_W, -1, "Up"], ["down", KEY_S, -1, "Down"], ["left", KEY_A, -1, "Left"], ["right", KEY_D, -1, "Right"], ["run", KEY_SHIFT, JOY_BUTTON_LEFT_STICK, "Run"],
	["attack", -MOUSE_BUTTON_LEFT, JOY_BUTTON_X, "Attack"], ["dodge", KEY_SPACE, JOY_BUTTON_B, "Dodge"], ["use", KEY_E, JOY_BUTTON_A, "Use"],
	["pause", KEY_ESCAPE, JOY_BUTTON_START, "Menu"], ["report", KEY_F8, -1, "Report a fault"]]
const FIXED := ["pause", "report"]          # cannot be changed
static var key := _start(1)                 # action -> key; a mouse button is a negative number
static var button := _start(2)

static func _start(i: int) -> Dictionary:
	var d := {}
	for x in LIST: d[x[0]] = x[i]
	return d
static func reset() -> void: key = _start(1); button = _start(2)

static func pressed(e: InputEvent) -> String:       # the action that begins with this event, "" = none
	if e is InputEventKey and e.pressed and not e.echo: return _who(key, e.physical_keycode)
	if e is InputEventMouseButton and e.pressed: return _who(key, -e.button_index)
	if e is InputEventJoypadButton and e.pressed: return _who(button, e.button_index)
	return ""
static func _who(d: Dictionary, code: int) -> String:
	for a in d: if d[a] == code: return a
	return ""
static func held(a: String) -> bool:
	var k: int = key[a]
	if k < 0 and Input.is_mouse_button_pressed(-k) or k > 0 and Input.is_physical_key_pressed(k): return true
	return button[a] >= 0 and Input.get_connected_joypads().any(func(j): return Input.is_joy_button_pressed(j, button[a]))
static func stick() -> Vector2:
	var v := Vector2(float(held("right")) - float(held("left")), float(held("down")) - float(held("up")))
	for j in Input.get_connected_joypads():
		var s := Vector2(Input.get_joy_axis(j, JOY_AXIS_LEFT_X), Input.get_joy_axis(j, JOY_AXIS_LEFT_Y))
		if s.length() > 0.25: v += s
	return v.limit_length()

static func put(a: String, code: int) -> bool:      # another key for this action; whoever had it gets the old one
	if a in FIXED or _who(key, code) in FIXED or code == 0: return false
	var other := _who(key, code)
	if other != "" and other != a: key[other] = key[a]
	key[a] = code; return true
static func name_of(a: String, pad := false) -> String:
	if pad and button[a] >= 0: return {JOY_BUTTON_A: "A", JOY_BUTTON_B: "B", JOY_BUTTON_X: "X", JOY_BUTTON_Y: "Y", JOY_BUTTON_START: "Start", JOY_BUTTON_LEFT_STICK: "L3"}.get(button[a], str(button[a]))
	var k: int = key[a]
	if k < 0: return {MOUSE_BUTTON_LEFT: "LMB", MOUSE_BUTTON_RIGHT: "RMB", MOUSE_BUTTON_MIDDLE: "MMB"}.get(-k, "M%d" % -k)
	if DisplayServer.get_name() != "headless": k = DisplayServer.keyboard_get_keycode_from_physical(k)      # what is printed on THIS keyboard
	return OS.get_keycode_string(k)

static func write(c: ConfigFile) -> void:
	for a in key: c.set_value("keys", a, key[a])
static func read(c: ConfigFile) -> void:
	reset(); var d := key.duplicate()
	for a in d: if not a in FIXED: d[a] = int(c.get_value("keys", a, d[a]))
	var seen := {}
	for a in d: seen[d[a]] = true
	if seen.size() == d.size(): key = d      # two actions on one key = a spoilt file: start keys
