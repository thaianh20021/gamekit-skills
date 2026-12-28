extends CanvasLayer
# The bars, the line at the bottom, the news, the dark. Draws what the rules say; menus are in menu.gd.
const Keys := preload("res://src/keys.gd")
const Lang := preload("res://src/lang.gd")
var g: Node3D
var menu: Control
var news: Array = []                        # [text, seconds left]
var _draw_: Control
var _shown := 1.0                           # the pale bar behind the health, follows slowly

func share() -> float: return clampf(g.hero.health / g.hero.n.health, 0.0, 1.0)      # of the bar; never longer than the bar
func _ready() -> void:
	_draw_ = Control.new(); _draw_.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT); _draw_.mouse_filter = Control.MOUSE_FILTER_IGNORE; _draw_.draw.connect(_paint); add_child(_draw_)      # a full-screen control that does not ignore the mouse swallows every click
	menu = load("res://src/menu.gd").new(); menu.g = g; add_child(menu); g.ev.connect(_on)
func say(s: String) -> void: news.append([s, 3.0])
func _on(n: String, _d: Dictionary) -> void:
	if n == "fire_lit": say(Lang.t("The fire burns again."))
	elif n == "reported": say(Lang.t("Report saved. The folder is open."))
func _process(dt: float) -> void:
	_shown = move_toward(_shown, share(), dt * 0.35)
	if not news.is_empty() and not g.paused: news[0][1] -= dt; if news[0][1] <= 0.0: news.pop_front()
	_draw_.queue_redraw()
func _paint() -> void:
	var s := _draw_.size; var f := ThemeDB.fallback_font
	if menu.page != "title":
		var k: float = share()
		_draw_.draw_rect(Rect2(24, 24, 224, 14), Color(0, 0, 0, 0.55)); _draw_.draw_rect(Rect2(26, 26, 220 * _shown, 10), Color(0.85, 0.75, 0.6)); _draw_.draw_rect(Rect2(26, 26, 220 * k, 10), Color(0.78, 0.22, 0.2))
		if g.prompt != "" and not g.paused: _line(g.prompt, s.y - 60)
		if not news.is_empty(): var w := f.get_string_size(news[0][0], HORIZONTAL_ALIGNMENT_LEFT, -1, 20).x; _draw_.draw_string_outline(f, Vector2((s.x - w) * 0.5, 90), news[0][0], HORIZONTAL_ALIGNMENT_LEFT, -1, 20, 6, Color(0, 0, 0, 0.7)); _draw_.draw_string(f, Vector2((s.x - w) * 0.5, 90), news[0][0], HORIZONTAL_ALIGNMENT_LEFT, -1, 20)
	if g.dark > 0.0: _draw_.draw_rect(Rect2(Vector2.ZERO, s), Color(0, 0, 0, g.dark))
static func pieces(line: String, pad: bool) -> Array:      # "[use] Rest" -> [["E", true], [" Rest", false]]
	var r := []
	for x in line.split("["):
		if "]" in x: var a: String = x.get_slice("]", 0); r.append([Keys.name_of(a, pad) if Keys.key.has(a) else a, true]); x = x.substr(a.length() + 1)
		if x != "": r.append([x, false])
	return r
func _line(line: String, y: float) -> void:
	var f := ThemeDB.fallback_font; var l := pieces(line, g.pad); var w := 0.0
	for p in l: w += f.get_string_size(p[0], HORIZONTAL_ALIGNMENT_LEFT, -1, 18).x + (16 if p[1] else 0)
	var x := (_draw_.size.x - w) * 0.5; _draw_.draw_rect(Rect2(x - 16, y - 22, w + 32, 34), Color(0, 0, 0, 0.5))
	for p in l:
		var q := f.get_string_size(p[0], HORIZONTAL_ALIGNMENT_LEFT, -1, 18).x
		if p[1]: _draw_.draw_rect(Rect2(x, y - 17, q + 12, 23), Color(0.92, 0.88, 0.8)); _draw_.draw_string(f, Vector2(x + 6, y), p[0], HORIZONTAL_ALIGNMENT_LEFT, -1, 18, Color(0.1, 0.09, 0.12)); x += q + 16
		else: _draw_.draw_string(f, Vector2(x, y), p[0], HORIZONTAL_ALIGNMENT_LEFT, -1, 18); x += q
