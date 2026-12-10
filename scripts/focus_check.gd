extends Node

func _ready() -> void:
	var scenes := ["res://scenes/main.tscn", "res://scenes/upgrades.tscn", "res://scenes/sect.tscn", "res://scenes/settings.tscn", "res://scenes/shop.tscn", "res://scenes/pill_craft.tscn", "res://scenes/library.tscn", "res://scenes/dungeon.tscn", "res://scenes/monster_capture.tscn", "res://scenes/mentor.tscn", "res://scenes/realm_path.tscn"]
	var ok := true
	for s in scenes:
		var ps := load(s)
		var inst: Node = ps.instantiate()
		get_tree().root.call_deferred("add_child", inst)
		await get_tree().process_frame
		await get_tree().process_frame
		await get_tree().process_frame
		var focus := get_viewport().gui_get_focus_owner()
		if focus == null:
			printerr("FOCUS MISSING: ", s)
			ok = false
		else:
			print("FOCUS OK: ", s, " -> ", focus.name)
		inst.queue_free()
		await get_tree().process_frame
	print("FOCUS_CHECK ", "ok" if ok else "FAIL")
	get_tree().quit(0 if ok else 1)