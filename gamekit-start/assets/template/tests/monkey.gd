extends "res://tests/base.gd"
# Somebody who does not read: presses anything, opens menus in the middle of a blow, dies, goes on. Asked afterwards: does the game still answer?
# bash run.sh t monkey            more: SEEDS=20 bash run.sh t monkey
func test_anything() -> void:
	for s in int(OS.get_environment("SEEDS")) if OS.get_environment("SEEDS") != "" else 4:
		await fresh(); var r := RandomNumberGenerator.new(); r.seed = s; var move := Vector2.ZERO
		for i in 5400:
			if i % 24 == 0: move = Vector2.ZERO if r.randf() < 0.25 else Vector2.from_angle(r.randf() * TAU)
			run(1, {"move": move, "aim": Vector2.from_angle(r.randf() * TAU), "run": r.randf() < 0.5, "attack": r.randf() < 0.06, "dodge": r.randf() < 0.03, "use": r.randf() < 0.1})
			if r.randf() < 0.002: g.hud.menu.open("pause"); g.hud.menu.close()
			if w.blocked(h.pos, 0.2): ok("seed %d: inside something" % s, false, h.pos); break
			if h.health > h.n.health or h.health < 0 or not h.pos.is_finite(): ok("seed %d: impossible numbers" % s, false, [h.health, h.pos]); break
		until(func(): return h.state == "free", 400); h.health = 9999; alone(); var at: Vector3 = h.pos
		for k in 4: if w.flat(h.pos, at) < 0.5: run(40, {"move": Vector2.from_angle(k * PI / 2)})
		ok("seed %d: the hero still walks" % s, w.flat(h.pos, at) > 0.5, [h.state, h.pos])
