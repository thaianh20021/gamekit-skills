extends SceneTree
# The real game in a process of its own: opens the first screen, runs, closes without an error. Finds what falls over only at the end.
func _initialize() -> void:
	var out := []; var code := OS.execute(OS.get_executable_path(), ["--headless", "--path", ProjectSettings.globalize_path("res://"), "--quit-after", "200"], out, true); var bad: bool = code != 0 or "SCRIPT ERROR" in out[0]
	if bad: print("FAIL exit code ", code, " ", out[0].right(600))
	print("test: %d ok, %d FAIL" % [int(not bad), int(bad)]); quit(1 if bad else 0)
