extends "res://tests/base.gd"
# The rules of the fight, one situation -> one expected result.
func test_blow_hurts() -> void:
	alone(); var f := foe("husk", h.pos + Vector3(0, 0, -1.5)); f.d = f.d.duplicate(); f.d.sees = 0.0; var before: float = f.health
	press("attack", {"aim": Vector2(0, -1)}); run(40); ok("a blow takes health", f.health == before - h.n.blows[0].damage, [before, f.health]); ok("struck once, not in every step", times("foe_hit") == 1, times("foe_hit"))
	var f2 := foe("husk", h.pos + Vector3(0, 0, 1.5)); f2.d = f.d; var b2: float = f2.health; press("attack", {"aim": Vector2(0, -1)}); run(40); ok("nobody behind the hero is struck", f2.health == b2)
func test_chain() -> void:
	alone()
	for i in 60: run(1, {"attack": true, "aim": Vector2(0, -1)})
	var l := heard.filter(func(x): return x[0] == "swing").map(func(x): return x[1].n); ok("three different blows in a row", l.slice(0, 3) == [0, 1, 2], l)
	run(120); heard.clear(); press("attack"); ok("after a rest it begins with the first", heard.any(func(x): return x[0] == "swing" and x[1].n == 0))
func test_dodge() -> void:
	alone(); var at: Vector3 = h.pos; press("dodge", {"move": Vector2(1, 0)}); run(4); ok("nothing touches a dodging hero", not h.take(50, Vector2(0, 1), null) and h.health == h.n.health)
	run(40); ok("and the dodge goes somewhere", h.pos.x > at.x + 1.2, h.pos); ok("afterwards a blow lands again", h.take(5, Vector2(0, 1), null) and h.health == h.n.health - 5)
func test_foe_is_honest() -> void:
	alone(); var f := foe("husk", h.pos + Vector3(0, 0, -4.0)); ok("it comes and winds up", until(func(): return f.state == "wind", 900)); var n := 0
	while f.state == "wind" and n < 200: run(1); n += 1
	ok("the warning can be read: at least a quarter of a second", n >= 15, n); ok("whoever stands there is hurt", until(func(): return h.health < h.n.health, 60))
func test_foe_misses_who_steps_aside() -> void:
	alone(); var f := foe("husk", h.pos + Vector3(0, 0, -4.0)); until(func(): return f.state == "wind", 900); run(int(f.blow.wind * 0.6)); press("dodge", {"move": Vector2(1, 0.4)}); run(60); ok("a dodge to the side saves", h.health == h.n.health, h.health)
func test_stance() -> void:
	alone(); var f := foe("husk", h.pos + Vector3(0, 0, -1.4)); f.take(1, 999, Vector2(0, -1), h); ok("no stance left: it stands open", f.state == "broken", f.state); var b: float = f.health; f.take(10, 0, Vector2(0, -1), h); ok("and takes more", f.health == b - 16.0, [b, f.health])
func test_strikes_back() -> void:           # nobody can be held down by quick blows alone
	alone(); foe("husk", h.pos + Vector3(0, 0, -1.4)); h.health = 9999.0; var stood: Vector3 = h.pos
	for i in 200: h.pos = stood; run(1, {"attack": true, "aim": Vector2(0, -1)})
	ok("it winds up while it is being struck", times("windup") > 0, times("windup"))
func test_at_once() -> void:
	alone(); var most := 0; h.health = 9999.0
	for i in 5: foe("husk", h.pos + Vector3(cos(i * 1.25), 0, sin(i * 1.25)) * 2.0)
	for i in 900: run(1); most = maxi(most, g.foes.filter(func(f): return f.state in ["wind", "hit"]).size())
	ok("never more than two strike at the same time", most in [1, 2], most)
func test_goes_home() -> void:
	alone(); var f := foe("husk", h.pos + Vector3(0, 0, -4.0)); f.d = f.d.duplicate(); f.d.sees = 1.0; f.health = 30.0; f.pos = h.pos + Vector3(3.0, 0, -3.5); f.go("come"); ok("lost the hero: goes home", until(func(): return f.state == "idle", 600) and w.flat(f.pos, f.home) < 0.5, [f.state, f.pos]); ok("and is whole again", f.health == f.d.health)
func test_dead_and_awake() -> void:
	g.fires.lit = true; h.take(9999, Vector2(0, 1), null); ok("down", h.state == "dead"); run(160); ok("awake at the fire with all health", h.state == "free" and h.health == h.n.health and w.flat(h.pos, w.spots.fire) < 2.0, [h.state, h.health, h.pos])
func test_fire() -> void:
	h.pos = w.spots.fire + Vector3(0, 0, 1.5); alone(); run(1); ok("the key line offers it", g.prompt.contains("[use]"), g.prompt); press("use"); ok("lit", g.fires.lit and times("fire_lit") == 1)
	h.health = 10; run(3); press("use"); ok("resting heals", h.health == h.n.health and times("rested") == 1); ok("and the foes are back", g.foes.size() > 3, g.foes.size())
	var f := foe("slime", h.pos + Vector3(2, 0, 0)); f.go("come"); run(1); ok("not while somebody hunts the hero", g.prompt == "", g.prompt)
