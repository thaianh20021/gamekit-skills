extends "res://tests/base.gd"
# Who wins? An average player made of a few rules fights many times; tools/bots.sh runs it, tools/bots_sum.py adds up.
#   bash run.sh t bot foe=husk many=2 skill=mid seeds=10 from=0      -> one line per fight: BOT foe many skill seed won seconds health_left
# skill: new = slow to answer, seldom dodges | mid | good. The numbers mean "how it was before against how it is now", not "how hard it feels".
const SKILL := {"new": [26, 0.35], "mid": [16, 0.70], "good": [9, 0.95]}      # steps until it answers a warning, how often it does
func _arg(n: String, d: String) -> String:
	for a in OS.get_cmdline_user_args(): if a.begins_with(n + "="): return a.trim_prefix(n + "=")
	return d
func _initialize() -> void:
	Save.file = "user://test_bot_%d.save" % OS.get_process_id(); Save.settings = Save.file + ".cfg"; var id := _arg("foe", "husk"); var many := int(_arg("many", "1")); var skill := _arg("skill", "mid"); var from := int(_arg("from", "0"))
	for s in range(from, from + int(_arg("seeds", "10"))):
		await fresh(); seed(s * 977 + 13); alone(); h.pos = Vector3(0, 0, 5)
		for i in many: foe(id, h.pos + Vector3((i - (many - 1) * 0.5) * 1.8, 0, -4.5))
		var n := 0; var plan := {}                # foe -> step in which the bot answers its blow, -1 = it does not see it
		while n < 7200 and h.state != "dead" and not g.foes.is_empty(): run(1, _think(n, plan, SKILL[skill])); n += 1
		print("BOT %s %d %s %d %d %.1f %d" % [id, many, skill, s, int(h.state != "dead" and g.foes.is_empty()), n / 60.0, int(h.health)])
	wipe(); g.queue_free(); await process_frame; quit()
func _think(n: int, plan: Dictionary, k: Array) -> Dictionary:
	var l: Array = g.foes.filter(func(f): return f.state != "dead"); if l.is_empty(): return {}
	if h.state == "dodge": for f in plan: plan[f] = -1      # answered; until then it keeps pressing, as people do in the middle of a blow of their own
	for f in l:
		if f.state == "wind" and not plan.has(f): plan[f] = n + int(k[0] * randf_range(0.7, 1.3)) if randf() < k[1] else -1
		elif not f.state in ["wind", "hit"]: plan.erase(f)
		if plan.get(f, -1) > 0 and n >= plan[f] and w.flat(f.pos, h.pos) < f.blow.reach + 0.8 and f.t > f.blow.wind - 14 and h.state != "dodge": return {"dodge": true, "move": Vector2(f.dir.y, -f.dir.x) * (1 if randf() < 0.5 else -1)}
	l.sort_custom(func(a, b): return w.flat(a.pos, h.pos) < w.flat(b.pos, h.pos)); var f: Object = l[0]; var v := Vector2(f.pos.x - h.pos.x, f.pos.z - h.pos.z)
	if v.length() > 1.5: var p: Vector3 = w.way(h.pos, f.pos); return {"move": Vector2(p.x - h.pos.x, p.z - h.pos.z).normalized(), "run": v.length() > 4.0}
	return {"attack": n % 6 == 0 and not (f.state == "wind" and f.t > f.blow.wind * 0.5), "aim": v.normalized()}
