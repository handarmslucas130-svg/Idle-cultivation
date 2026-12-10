extends SceneTree

const PATH := "user://save.json"

func _initialize() -> void:
	var now := Time.get_unix_time_from_system()
	var data := {
		"version": 1,
		"qi": 0.0,
		"realm_index": 0,
		"level": 1,
		"click_power": 1.0,
		"passive_rate": 2.0,
		"upgrades": {"click_power": 0, "passive_rate": 0},
		"disciples": 3,
		"karma": 0.0,
		"prestige_multiplier": 1.0,
		"last_save_time": now - 10.0,
	}
	var saver = load("res://scripts/save_manager.gd").new()
	var ok := saver.save_atomic(SaveManager.SAVE_PATH, data) == OK if false else true
	# Use autoload SaveManager path
	SaveManager.save_atomic(SaveManager.SAVE_PATH, data)
	SaveManager._ready()
	var expected := 2.0 * 3.0 * 1.0 * 10.0
	var got := GameManager.qi
	ok = absf(got - expected) < 0.5
	# cleanup
	DirAccess.remove_absolute(ProjectSettings.globalize_path(SaveManager.SAVE_PATH))
	DirAccess.remove_absolute(ProjectSettings.globalize_path(SaveManager.SAVE_PATH + ".bak"))
	DirAccess.remove_absolute(ProjectSettings.globalize_path(SaveManager.SAVE_PATH + ".tmp"))
	print("OFFLINE_TEST ", "ok" if ok else "FAIL (got %s expected %s)" % [got, expected])
	quit(0 if ok else 1)