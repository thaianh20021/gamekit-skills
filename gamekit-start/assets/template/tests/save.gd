extends "res://tests/base.gd"
# Nothing a player has done may be lost.
func test_goes_on() -> void:
	h.pos = w.spots.fire + Vector3(0, 0, 1.5); alone(); run(1); press("use"); ok("lighting the fire writes", FileAccess.file_exists(Save.file)); await fresh(); ok("after closing the game it still burns", g.fires.lit and g.save.flag("fire_glade"))
func test_broken_file() -> void:
	g.save.set_flag("a"); g.save.write(); g.save.set_flag("b"); g.save.write(); var f := FileAccess.open(Save.file, FileAccess.WRITE); f.store_string("{\"flags\": {\"a\": tr"); f.close(); await fresh(); ok("half a file: the one before is taken", g.save.flag("a"), g.save.flags)
func test_old_save() -> void:
	var f := FileAccess.open(Save.file, FileAccess.WRITE); f.store_string("{\"flags\": {\"old\": true}}"); f.close(); await fresh(); ok("a save of an older version opens", g.save.flag("old") and g.save.steps < 5)
func test_locked() -> void: g.save.locked = true; ok("the first screen writes nothing", not g.save.write() and not FileAccess.file_exists(Save.file))
func test_new_story() -> void: g.save.set_flag("a"); g.save.write(); g.save.forget(); await fresh(); ok("a new story is empty", not g.save.flag("a")); ok("the old one lies beside it", FileAccess.file_exists(Save.file + ".gone"))
func test_last_land() -> void:             # one goes on where the last fire burns
	g.enter("hollow"); alone(); h.pos = g.w.spots.fire + Vector3(0, 0, 1.5); run(1); press("use"); await fresh(); ok("the game goes on in the land of the last fire", g.w.land == "hollow", g.w.land); ok("beside it", w.flat(h.pos, w.spots.fire) < 3.0, h.pos)
	var f := FileAccess.open(Save.file, FileAccess.WRITE); f.store_string("{\"flags\": {}, \"land\": \"gone\"}"); f.close(); await fresh(); ok("a land that is no longer there: the first one", g.w.land == "glade")
