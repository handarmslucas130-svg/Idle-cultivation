extends Node

func _ready() -> void:
	InputManager._define_actions()
	var problems := PackedStringArray()
	var actions := InputMap.get_actions().filter(func(a): return not String(a).begins_with("ui_"))
	for i in actions.size():
		var action: StringName = actions[i]
		var events := InputMap.action_get_events(action)
		if not events.any(func(e): return e is InputEventKey or e is InputEventMouseButton):
			problems.append("%s: no keyboard or mouse binding" % action)
		if not events.any(func(e): return e is InputEventJoypadButton or e is InputEventJoypadMotion):
			problems.append("%s: no gamepad binding" % action)
	for p in problems:
		printerr("BINDING: ", p)
	print("Checked %d actions, %d problems" % [actions.size(), problems.size()])
	get_tree().quit(1 if problems.size() > 0 else 0)