extends RefCounted
# The hero: walking, dodging, three blows in a row, falling and waking up. Numbers: data/hero.json (lengths in steps, 60 = 1 s).
const Figure := preload("res://src/figure.gd")
var g: Node3D
var n: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/hero.json"))
var pos := Vector3.ZERO
var dir := Vector2(0, -1)
var health: float = n.health
var state := "free"                         # free | wind | hit | rest | dodge | hurt | dead
var t := 0                                  # steps in this state
var safe := 0                               # steps nothing can touch the hero
var fig: Node3D
var _phase := 0.0
var _chain := 0                             # which blow comes next
var _chain_t := 0
var _again := false                         # the key was pressed during a blow: the next one follows
var _hit := []                              # foes this blow already struck
var _push := Vector2.ZERO

func _init(game: Node3D) -> void: g = game; fig = Figure.make(g.w, "hero")
func blow_now() -> Dictionary: return n.blows[_chain]
func go(s: String) -> void: state = s; t = 0

func step(c: Dictionary) -> void:
	t += 1; safe = maxi(safe - 1, 0); _chain_t = maxi(_chain_t - 1, 0)
	if state in ["wind", "hit", "rest"]: _blow(c)
	elif state == "dodge": _dodge()
	elif state == "hurt": _hurt()
	elif state == "dead": _dead()
	if state == "free": _free(c)
	fig.position = pos; fig.dir = dir

func _free(c: Dictionary) -> void:
	if c.dodge: _start_dodge(c); return
	if c.attack: _start_blow(c); return
	var v: Vector2 = c.move
	if v.length() < 0.1: _phase += 1 / 110.0; fig.loop("idle", _phase); return
	var speed: float = n.run if c.run else n.walk; dir = v.normalized(); pos = g.w.walk(pos, v * speed / 60.0); var before := _phase
	_phase += speed / 60.0 / 1.9; fig.loop("run", _phase)      # the legs turn with the ground that passes, never with time
	if floorf(before * 2.0) != floorf(_phase * 2.0): g.tell("foot", {"at": pos})

func _start_blow(c: Dictionary) -> void:
	_chain = (_chain + 1) % n.blows.size() if _chain_t > 0 else 0; _hit = []; _again = false
	if c.aim != Vector2.ZERO: dir = c.aim
	elif c.move != Vector2.ZERO: dir = c.move.normalized()
	go("wind"); g.tell("swing", {"by": self, "n": _chain})
func _blow(c: Dictionary) -> void:
	var b := blow_now(); _again = _again or c.attack
	if c.dodge and state != "hit": _start_dodge(c); return
	fig.blow(b.move, state, t / float(b[state]))
	if state != "rest" and t <= b[state]: pos = g.w.walk(pos, dir * b.step / (b.wind + b.hit))
	if state == "hit":
		for f in g.foes:
			if f in _hit or f.state == "dead" or not in_blow(pos, dir, b, f.pos, 0.35): continue
			_hit.append(f); f.take(b.damage, b.stance, dir, self)
	if t < b[state]: return
	if state == "wind": go("hit"); g.tell("cut", {"by": self, "at": pos, "dir": dir, "blow": b})
	elif state == "hit": go("rest")
	else: go("free"); _chain_t = n.chain
	if state == "rest" and _again: _chain_t = 1; _start_blow(c)
static func in_blow(at: Vector3, d: Vector2, b: Dictionary, p: Vector3, body: float) -> bool:      # one question for everybody who strikes
	var v := Vector2(p.x - at.x, p.z - at.z)
	return v.length() < b.reach + body and (v.length() < 0.6 or absf(d.angle_to(v)) < deg_to_rad(b.half) + atan(body / v.length()))

func _start_dodge(c: Dictionary) -> void:
	if c.move != Vector2.ZERO: dir = c.move.normalized()
	go("dodge"); safe = n.dodge.safe; g.tell("dodge", {"at": pos})
func _dodge() -> void:
	var k: float = t / float(n.dodge.steps); pos = g.w.walk(pos, dir * n.dodge.speed * (1.0 - k * k) / 60.0); fig.once("dodge", k)
	if t >= n.dodge.steps: go("free")

func take(damage: float, from: Vector2, _who: Object) -> bool:      # false = it went past
	if state == "dead" or safe > 0:
		if state == "dodge": g.tell("dodged", {"at": pos})
		return false
	health = maxf(health - damage, 0.0); dir = -from; _push = from * 3.0; safe = 30; fig.flash(Color(0.9, 0.2, 0.15)); g.shake(0.5); g.tell("hero_hit", {"at": pos, "damage": damage})
	if health <= 0.0: go("dead"); g.slow = 0.35; g.tell("hero_dead", {"at": pos})
	else: go("hurt")
	return true
func _hurt() -> void:
	pos = g.w.walk(pos, _push * (1.0 - t / float(n.hurt)) / 60.0); fig.once("hurt", t / float(n.hurt))
	if t >= n.hurt: go("free")
func _dead() -> void:
	fig.once("die", t / 50.0)
	if t > 70: g.dark = minf(g.dark + 0.06, 1.0)
	if t > 110: go("free"); health = n.health; dir = Vector2(0, 1); g.enter(g.w.land, "fire_side" if g.fires.lit and g.w.spots.has("fire_side") else "start"); safe = 60; g.tell("woke", {})
