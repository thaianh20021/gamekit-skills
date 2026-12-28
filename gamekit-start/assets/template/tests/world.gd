extends "res://tests/base.gd"
# The place: everything a player must get to can be reached on foot, nobody walks through walls or gets stuck. Every land is asked, new ones by themselves.
func test_reach() -> void:
	for l in w.lands():
		g.enter(l); w = g.w
		for k in w.spots: ok("%s: spot %s can be reached" % [l, k], w.reach(w.spots.start, w.spots[k], 2.0), w.spots[k])
		for f in g.foes: ok("%s: a foe stands free: %s" % [l, f.id], not w.blocked(f.pos, 0.2) and w.reach(w.spots.start, f.pos), f.pos)
		for x in w.ways: ok("%s: the way to %s can be reached" % [l, x.land], w.reach(w.spots.start, x.at, 1.0), x.at)
func test_ways() -> void:                  # from every land to the next and back, on foot
	for l in w.lands():
		g.enter(l); w = g.w; ok("%s: there is a way out" % l, w.ways.size() > 0 or w.lands().size() == 1)
		for x in w.ways.duplicate():
			ok("%s: it leads to a land that is there" % l, x.land in w.lands(), x.land); g.enter(l); run(1); alone(); h.pos = x.at + (w.spots.start - x.at).normalized() * 2.0; var to: Vector3 = x.at - h.pos
			ok("%s: walking in leads to %s" % [l, x.land], until(func(): return g.w.land == x.land, 200, {"move": Vector2(to.x, to.z).normalized()}), g.w.land)
			ok("one does not stand in a way or a wall over there", not g.w.blocked(h.pos, 0.3) and g.w.ways.all(func(y): return g.w.flat(y.at, h.pos) > 1.6), h.pos); ok("and there is a way back", g.w.ways.any(func(y): return y.land == l))
			run(60); ok("standing still one stays", g.w.land == x.land)
func test_walls() -> void: g.enter("hollow"); alone(); w = g.w; ok("walls block", w.walls.size() > 0 and w.blocked(Vector3(w.walls[0].get_center().x, 0, w.walls[0].get_center().y)))
func test_edge() -> void:
	alone()
	for i in 8: h.pos = w.spots.start; run(400, {"move": Vector2.from_angle(i * TAU / 8.0), "run": true}); ok("never outside or inside a stone", not w.blocked(h.pos, 0.3), h.pos)
func test_way_off_the_land() -> void:       # somebody runs from the hero at the very edge: the place aimed at is no place any more
	var a := Vector3(0, 0, -w.edge + 0.6); var p: Vector3 = w.way(a, a + Vector3(0, 0, -3)); ok("still a place of this land", p.is_finite() and absf(p.z) <= w.edge + 1.0, p); ok("nobody walks out", absf(w.walk(a, Vector2(0, -3)).z) <= w.edge, w.walk(a, Vector2(0, -3)))
func test_foe_finds_the_way() -> void:
	alone(); var r: Vector3 = w.rounds.filter(func(x): return Vector2(x.x, x.y).length() < 8.0)[0]; h.pos = Vector3(r.x - 1.8, 0, r.y); h.health = 9999; var f := foe("slime", Vector3(r.x + 1.8, 0, r.y)); ok("round the stone to the hero", until(func(): return w.flat(f.pos, h.pos) < 1.6, 600), [f.pos, h.pos])
func test_camera() -> void:
	ok("the hero is in the middle of the picture", w.cam != null and absf(w.cam.position.x - w.focus.x) < 0.1); ok("enough cells for the shadows", w.lamps.size() <= 12, w.lamps.size())
