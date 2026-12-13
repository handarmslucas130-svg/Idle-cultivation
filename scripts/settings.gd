extends Control

@onready var bg: TextureRect = $BG
@onready var audio_box: VBoxContainer = $Scroll/VBox/AudioBox
@onready var rebind_box: VBoxContainer = $Scroll/VBox/RebindBox
@onready var options_box: VBoxContainer = $Scroll/VBox/OptionsBox
@onready var back_button: Button = $Scroll/VBox/BackButton
@onready var status_label: Label = $Scroll/VBox/StatusLabel

var _waiting_for: StringName = &""
var _rebind_rows: Dictionary = {}

func _ready() -> void:
	bg.texture = GameManager.load_image_texture("res://assets/images/settings_bg.jpg")
	back_button.pressed.connect(func(): ScreenStack.pop())
	UIHelper.apply_safe_area(self, $Scroll)
	_setup_audio_buses()
	_build_audio_sliders()
	_build_rebind_list()
	_build_slot_buttons()
	_build_locale_buttons()
	_build_option_toggles()
	_build_rotate_button()
	InputManager._define_actions()
	back_button.grab_focus()
	_style_button(back_button)

func _setup_audio_buses() -> void:
	for bus_name in ["Music", "SFX"]:
		if AudioServer.get_bus_index(bus_name) == -1:
			AudioServer.add_bus()
			AudioServer.set_bus_name(AudioServer.bus_count - 1, bus_name)

func _build_audio_sliders() -> void:
	for bus_name in ["Master", "Music", "SFX", "Ambience", "UI", "Voice"]:
		var hb := HBoxContainer.new()
		var lbl := Label.new()
		lbl.text = bus_name
		lbl.custom_minimum_size.x = 160
		hb.add_child(lbl)
		var slider := HSlider.new()
		slider.min_value = 0.0
		slider.max_value = 1.0
		slider.step = 0.01
		var idx := AudioServer.get_bus_index(bus_name)
		var db := AudioServer.get_bus_volume_db(idx)
		slider.value = sqrt(db_to_linear(db))
		slider.value_changed.connect(func(v): _on_volume_changed(bus_name, v))
		slider.custom_minimum_size.x = 280
		hb.add_child(slider)
		audio_box.add_child(hb)

func _on_volume_changed(bus_name: String, value: float) -> void:
	var idx := AudioServer.get_bus_index(bus_name)
	var gain := clampf(value, 0.0, 1.0)
	AudioServer.set_bus_mute(idx, gain <= 0.0)
	AudioServer.set_bus_volume_linear(idx, gain * gain)
	SaveManager.save_now()

func _build_rebind_list() -> void:
	for c in rebind_box.get_children():
		c.queue_free()
	var actions := InputMap.get_actions().filter(func(a): return not String(a).begins_with("ui_"))
	for action in actions:
		var hb := HBoxContainer.new()
		var lbl := Label.new()
		lbl.text = String(action)
		lbl.custom_minimum_size.x = 220
		hb.add_child(lbl)
		var binding_lbl := Label.new()
		binding_lbl.text = _current_binding_text(action)
		binding_lbl.custom_minimum_size.x = 220
		hb.add_child(binding_lbl)
		var btn := Button.new()
		btn.text = "Rebind"
		btn.pressed.connect(func(): _start_rebind(action, binding_lbl, btn))
		_style_button(btn)
		hb.add_child(btn)
		rebind_box.add_child(hb)
		_rebind_rows[action] = {"label": binding_lbl, "button": btn}

func _current_binding_text(action: StringName) -> String:
	var events := InputMap.action_get_events(action)
	if events.is_empty():
		return "(none)"
	return events[0].as_text()

func _start_rebind(action: StringName, binding_lbl: Label, btn: Button) -> void:
	_waiting_for = action
	btn.text = "Press key..."
	btn.disabled = true

func _unhandled_input(event: InputEvent) -> void:
	if _waiting_for == &"":
		return
	if not InputManager.is_bindable(event):
		return
	get_viewport().set_input_as_handled()
	var action := _waiting_for
	_waiting_for = &""
	var ok := InputManager.rebind(action, event)
	if not ok:
		status_label.text = "Conflict: key already used by another action."
	else:
		status_label.text = "Rebound " + String(action) + " successfully."
	SaveManager.save_now()
	var row = _rebind_rows.get(action)
	if row:
		row["label"].text = _current_binding_text(action)
		row["button"].text = "Rebind"
		row["button"].disabled = false
func _build_slot_buttons() -> void:
	var hb := HBoxContainer.new()
	var lbl := Label.new()
	lbl.text = "Slot"
	lbl.custom_minimum_size.x = 160
	hb.add_child(lbl)
	for i in 3:
		var btn := Button.new()
		btn.text = str(i)
		btn.custom_minimum_size = Vector2(96, 96)
		btn.icon = GameManager.load_image_texture(GameManager.icon_path("slot_icon"))
		btn.pressed.connect(func(): _switch_slot(i))
		_style_button(btn)
		hb.add_child(btn)
	$Scroll/VBox.add_child(hb)

func _switch_slot(slot: int) -> void:
	SaveManager.save_atomic(SaveManager.slot_path(GameManager.current_slot), GameManager.capture_state())
	GameManager.current_slot = slot
	var data := SaveManager.load_save(SaveManager.slot_path(slot))
	if not data.is_empty():
		GameManager.apply_state(data)
		SaveManager.apply_settings(data.get("settings", {}))
	status_label.text = "Switched to slot " + str(slot)

func _build_locale_buttons() -> void:
	var hb := HBoxContainer.new()
	var lbl := Label.new()
	lbl.text = "Locale"
	lbl.custom_minimum_size.x = 160
	hb.add_child(lbl)
	for loc in ["en", "pt"]:
		var btn := Button.new()
		btn.text = loc
		btn.custom_minimum_size = Vector2(96, 96)
		btn.pressed.connect(func(): _switch_locale(loc))
		_style_button(btn)
		hb.add_child(btn)
	$Scroll/VBox.add_child(hb)

func _switch_locale(loc: String) -> void:
	GameManager.locale = loc
	SaveManager.save_now()
	status_label.text = "Locale set to " + loc

func _build_option_toggles() -> void:
	var options := [
		{"key": "screen_shake_enabled", "label": "Screen Shake"},
		{"key": "haptics_enabled", "label": "Haptic Feedback"},
		{"key": "floating_text_enabled", "label": "Floating Numbers"},
		{"key": "reduce_motion", "label": "Reduce Motion"},
		{"key": "auto_save_enabled", "label": "Auto Save"},
		{"key": "show_offline_gain", "label": "Show Offline Gain"},
		{"key": "auto_mode_enabled", "label": "Auto Mode"},
		{"key": "auto_click_enabled", "label": "Auto Click"},
		{"key": "auto_upgrade_enabled", "label": "Auto Upgrade"},
		{"key": "auto_breakthrough_enabled", "label": "Auto Breakthrough"},
		{"key": "auto_prestige_enabled", "label": "Auto Prestige"},
		{"key": "auto_dungeon_enabled", "label": "Auto Dungeon"},
	]
	for opt in options:
		var hb := HBoxContainer.new()
		var lbl := Label.new()
		lbl.text = String(opt["label"])
		lbl.custom_minimum_size.x = 220
		hb.add_child(lbl)
		var cb := CheckBox.new()
		cb.button_pressed = bool(GameManager.get(String(opt["key"])))
		cb.toggled.connect(func(v): _on_option_toggled(String(opt["key"]), v))
		hb.add_child(cb)
		options_box.add_child(hb)

func _build_rotate_button() -> void:
	var btn := Button.new()
	btn.text = "Rotate Screen"
	btn.custom_minimum_size = Vector2(0, 64)
	btn.pressed.connect(_rotate_screen)
	_style_button(btn)
	$Scroll/VBox.add_child(btn)
	$Scroll/VBox.move_child(btn, back_button.get_index())

func _rotate_screen() -> void:
	if DisplayServer.has_feature(DisplayServer.FEATURE_ORIENTATION):
		var current := DisplayServer.screen_get_orientation()
		if current == DisplayServer.SCREEN_LANDSCAPE or current == DisplayServer.SCREEN_REVERSE_LANDSCAPE:
			DisplayServer.screen_set_orientation(DisplayServer.SCREEN_PORTRAIT)
		else:
			DisplayServer.screen_set_orientation(DisplayServer.SCREEN_LANDSCAPE)
	else:
		var size := DisplayServer.window_get_size()
		DisplayServer.window_set_size(Vector2i(size.y, size.x))
	status_label.text = "Screen rotated"

func _on_option_toggled(key: String, value: bool) -> void:
	GameManager.set(key, value)
	SaveManager.save_now()
	status_label.text = "Option updated"

func _style_button(b: Button) -> void:
	var tex := GameManager.load_image_texture("res://assets/images/button_base.jpg")
	if tex == null:
		return
	var normal := StyleBoxTexture.new()
	normal.texture = tex
	var hover := StyleBoxTexture.new()
	hover.texture = tex
	hover.modulate_color = Color(1.1, 1.1, 1.1)
	var pressed := StyleBoxTexture.new()
	pressed.texture = tex
	pressed.modulate_color = Color(0.8, 0.8, 0.8)
	b.add_theme_stylebox_override("normal", normal)
	b.add_theme_stylebox_override("hover", hover)
	b.add_theme_stylebox_override("pressed", pressed)
	b.add_theme_constant_override("icon_max_width", 32)
