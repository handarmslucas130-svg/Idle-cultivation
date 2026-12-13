extends Node

func _ready() -> void:
	_define_actions()

func _define_actions() -> void:
	var key_actions := {
		"cultivate": KEY_SPACE,
		"navigate_up": KEY_UP,
		"navigate_down": KEY_DOWN,
		"navigate_left": KEY_LEFT,
		"navigate_right": KEY_RIGHT,
		"confirm": KEY_ENTER,
		"back": KEY_ESCAPE,
	}
	# Analog stick support: map left stick to navigation
	var stick_actions := {
		"navigate_up": {"axis": JOY_AXIS_LEFT_Y, "value": -1.0},
		"navigate_down": {"axis": JOY_AXIS_LEFT_Y, "value": 1.0},
		"navigate_left": {"axis": JOY_AXIS_LEFT_X, "value": -1.0},
		"navigate_right": {"axis": JOY_AXIS_LEFT_X, "value": 1.0},
	}
	var pad_buttons := {
		"cultivate": JOY_BUTTON_A,
		"navigate_up": JOY_BUTTON_DPAD_UP,
		"navigate_down": JOY_BUTTON_DPAD_DOWN,
		"navigate_left": JOY_BUTTON_DPAD_LEFT,
		"navigate_right": JOY_BUTTON_DPAD_RIGHT,
		"confirm": JOY_BUTTON_A,
		"back": JOY_BUTTON_B,
	}
	for name in key_actions:
		if not InputMap.has_action(name):
			InputMap.add_action(name)
		var ev := InputEventKey.new()
		ev.physical_keycode = key_actions[name]
		if not InputMap.action_has_event(name, ev):
			InputMap.action_add_event(name, ev)
		var pad := InputEventJoypadButton.new()
		pad.button_index = pad_buttons[name]
		if not InputMap.action_has_event(name, pad):
			InputMap.action_add_event(name, pad)
	# Add analog stick events for navigation
	for action_name in stick_actions:
		var info: Dictionary = stick_actions[action_name]
		var motion := InputEventJoypadMotion.new()
		motion.axis = info["axis"]
		motion.axis_value = info["value"]
		if not InputMap.action_has_event(action_name, motion):
			InputMap.action_add_event(action_name, motion)

func rebind(action: StringName, captured: InputEvent) -> bool:
	var event := _to_binding(captured)
	for other in InputMap.get_actions():
		if other != action and not String(other).begins_with("ui_") and InputMap.action_has_event(other, event):
			return false
	for old in InputMap.action_get_events(action):
		if old.get_class() == event.get_class():
			InputMap.action_erase_event(action, old)
	InputMap.action_add_event(action, event)
	return true

func _to_binding(e: InputEvent) -> InputEvent:
	if e is InputEventKey:
		var k := InputEventKey.new()
		k.physical_keycode = e.physical_keycode
		return k
	var b := e.duplicate() as InputEvent
	b.device = -1
	if b is InputEventJoypadMotion:
		b.axis_value = signf(b.axis_value)
	return b

func is_bindable(e: InputEvent) -> bool:
	if e is InputEventKey or e is InputEventJoypadButton or e is InputEventMouseButton:
		return e.pressed and not e.is_echo()
	return e is InputEventJoypadMotion and absf(e.axis_value) > 0.5