extends SceneTree

const PATH := "user://test_save.json"

func _initialize() -> void:
	var saver_script = load("res://scripts/save_manager.gd")
	var saver = saver_script.new()
	var ok := true
	var first := {"version": 1, "qi": 7.0}
	first["version"] = 1
	var second := first.duplicate(true)
	second["qi"] = 4.0
	ok = ok and saver.save_atomic(PATH, first) == OK
	ok = ok and saver.save_atomic(PATH, second) == OK
	var loaded: Dictionary = saver.load_save(PATH)
	ok = ok and loaded.get("version") is int and loaded["qi"] == 4.0
	var f := FileAccess.open(PATH, FileAccess.WRITE)
	f.store_string("{\"version\": 1, \"qi\": 99")
	f.close()
	var fallback: Dictionary = saver.load_save(PATH)
	ok = ok and fallback["qi"] == 7.0
	for p in [PATH, PATH + ".bak", PATH + ".tmp"]:
		DirAccess.remove_absolute(ProjectSettings.globalize_path(p))
	print("SAVE_ROUNDTRIP ", "ok" if ok else "FAIL")
	quit(0 if ok else 1)