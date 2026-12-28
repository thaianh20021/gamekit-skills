extends SceneTree
# Does every script parse? A script that does not is otherwise only noticed when somebody uses it.
func _initialize() -> void:
	var bad := 0; var all := 0
	for dir in ["src", "tests"]:
		for f in DirAccess.get_files_at("res://" + dir):
			if f.ends_with(".gd"): all += 1; if not (load("res://%s/%s" % [dir, f]) as GDScript).can_instantiate(): bad += 1; print("FAIL ", dir, "/", f)
	var paper := FileAccess.get_file_as_string("res://design/00_contract.md"); var tell := RegEx.create_from_string("\\btell\\(\"(\\w+)\"")
	if paper != "":                         # every event of the code stands in the contract
		for f in DirAccess.get_files_at("res://src"):
			for m in tell.search_all(FileAccess.get_file_as_string("res://src/" + f)): if m.get_string(1) != "name" and not "`%s`" % m.get_string(1) in paper: bad += 1; all += 1; print("FAIL not in design/00_contract.md: event ", m.get_string(1), " of ", f)
	var foes = JSON.parse_string(FileAccess.get_file_as_string("res://data/foes.json"))
	for id in foes:                         # every foe has its picture (while it is being made, only this line complains)
		all += 1; if not FileAccess.file_exists("res://assets/ch/%s.json" % foes[id].sheet): bad += 1; print("FAIL no picture of ", id, ": python tools/figures/cast.py build ", foes[id].sheet)
	print("test: %d ok, %d FAIL" % [all - bad, bad]); quit(1 if bad else 0)
