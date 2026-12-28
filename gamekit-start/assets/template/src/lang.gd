extends RefCounted
# Every sentence the player can read goes through t(). The sentence in the code is the source; other languages are tables data/lang_XX.json {source: translation}.
# Translate first, fill in after: Lang.t("Took %d gold") % n. Never join pieces with +: other languages have another order.
const SOURCE := "@LANG@"                    # the language the code is written in
static var now := SOURCE
static var missing := {}                    # asked for and not there (tests read it)
static var _table := {}
static func all() -> Array:                 # languages there are
	var r := [SOURCE]
	for f in DirAccess.get_files_at("res://data"): if f.begins_with("lang_") and f.ends_with(".json"): r.append(f.trim_prefix("lang_").trim_suffix(".json"))
	return r
static func use(id: String) -> void:
	if id == "": id = OS.get_environment("GAME_LANG") if OS.get_environment("GAME_LANG") != "" else SOURCE
	now = id if id in all() else SOURCE; _table = {} if now == SOURCE else JSON.parse_string(FileAccess.get_file_as_string("res://data/lang_%s.json" % now))
static func t(s: String) -> String:
	if now == SOURCE or s == "": return s
	if not _table.has(s): missing[s] = true; return s
	return _table[s]
