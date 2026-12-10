extends Node

func _ready() -> void:
	InputManager._define_actions()
	SaveManager._ensure_audio_buses()

	var idx := AudioServer.get_bus_index("Master")
	AudioServer.set_bus_volume_db(idx, -10.0)

	var key_event := InputEventKey.new()
	key_event.physical_keycode = KEY_Q
	var rebind_ok := InputManager.rebind("cultivate", key_event)

	SaveManager.save_atomic(SaveManager.SAVE_PATH, GameManager.capture_state())

	# Reset to defaults to prove reload restores saved values
	AudioServer.set_bus_volume_db(idx, 0.0)
	var space_event := InputEventKey.new()
	space_event.physical_keycode = KEY_SPACE
	InputManager.rebind("cultivate", space_event)

	var data := SaveManager.load_save(SaveManager.SAVE_PATH)
	SaveManager.apply_settings(data.get("settings", {}))

	var ok := rebind_ok
	ok = ok and absf(AudioServer.get_bus_volume_db(AudioServer.get_bus_index("Master")) - (-10.0)) < 0.01
	var cultivate_events := InputMap.action_get_events("cultivate")
	var has_q := cultivate_events.any(func(e): return e is InputEventKey and e.physical_keycode == KEY_Q)
	ok = ok and has_q

	DirAccess.remove_absolute(ProjectSettings.globalize_path(SaveManager.SAVE_PATH))
	DirAccess.remove_absolute(ProjectSettings.globalize_path(SaveManager.SAVE_PATH + ".bak"))
	DirAccess.remove_absolute(ProjectSettings.globalize_path(SaveManager.SAVE_PATH + ".tmp"))

	print("SETTINGS_TEST ", "ok" if ok else "FAIL")
	get_tree().quit(0 if ok else 1)