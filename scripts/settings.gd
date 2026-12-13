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
	_build_theme_button()
	_build_accessibility_section()
	InputManager._define_actions()
	back_button.grab_focus()
	if not GameManager.onboarding_done and GameManager.onboarding_step == 4:
		GameManager.onboarding_done = true
		GameManager.onboarding_step = 5
	UIHelper.style_button(back_button)

func _setup_audio_buses() -> void:
	SaveManager._ensure_audio_buses()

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
		slider.value = db_to_linear(db)
		slider.value_changed.connect(func(v): _on_volume_changed(bus_name, v))
		slider.custom_minimum_size.x = 280
		hb.add_child(slider)
		audio_box.add_child(hb)

func _on_volume_changed(bus_name: String, value: float) -> void:
	var idx := AudioServer.get_bus_index(bus_name)
	var gain := clampf(value, 0.0, 1.0)
	AudioServer.set_bus_mute(idx, gain <= 0.001)
	AudioServer.set_bus_volume_db(idx, linear_to_db(maxf(gain, 0.001)))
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
		btn.text = tr("SETTINGS_REBIND")
		btn.pressed.connect(func(): _start_rebind(action, binding_lbl, btn))
		UIHelper.style_button(btn)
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
	btn.text = tr("SETTINGS_PRESS_KEY")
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
		status_label.text = tr("SETTINGS_CONFLICT")
	else:
		status_label.text = tr("SETTINGS_REBOUND") % String(action)
	SaveManager.save_now()
	var row = _rebind_rows.get(action)
	if row:
		row["label"].text = _current_binding_text(action)
		row["button"].text = tr("SETTINGS_REBIND")
		row["button"].disabled = false

func _build_slot_buttons() -> void:
	var hb := HBoxContainer.new()
	var lbl := Label.new()
	lbl.text = tr("SETTINGS_SLOT")
	lbl.custom_minimum_size.x = 160
	hb.add_child(lbl)
	for i in 3:
		var btn := Button.new()
		btn.text = str(i)
		btn.custom_minimum_size = Vector2(96, 96)
		btn.icon = GameManager.load_image_texture(GameManager.icon_path("slot_icon"))
		btn.pressed.connect(func(): _switch_slot(i))
		UIHelper.style_button(btn)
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
	lbl.text = tr("SETTINGS_LANGUAGE")
	lbl.custom_minimum_size.x = 160
	hb.add_child(lbl)
	for loc in ["en", "pt"]:
		var btn := Button.new()
		btn.text = loc
		btn.custom_minimum_size = Vector2(96, 96)
		btn.pressed.connect(func(): _switch_locale(loc))
		UIHelper.style_button(btn)
		hb.add_child(btn)
	$Scroll/VBox.add_child(hb)

func _switch_locale(loc: String) -> void:
	GameManager.locale = loc
	GameManager.apply_locale()
	SaveManager.save_now()
	status_label.text = tr("MSG_SUCCESS")

func _build_option_toggles() -> void:
	var options := [
		{"key": "screen_shake_enabled", "label": tr("SETTINGS_SCREEN_SHAKE")},
		{"key": "haptics_enabled", "label": tr("SETTINGS_HAPTICS")},
		{"key": "floating_text_enabled", "label": tr("SETTINGS_FLOATING_TEXT")},
		{"key": "reduce_motion", "label": tr("SETTINGS_REDUCE_MOTION")},
		{"key": "auto_save_enabled", "label": tr("SETTINGS_AUTO_SAVE")},
		{"key": "show_offline_gain", "label": tr("LABEL_OFFLINE_GAIN")},
		{"key": "auto_mode_enabled", "label": tr("SETTINGS_AUTO_MODE")},
		{"key": "auto_click_enabled", "label": tr("MENU_CULTIVATE")},
		{"key": "auto_upgrade_enabled", "label": tr("LABEL_UPGRADES")},
		{"key": "auto_breakthrough_enabled", "label": tr("MENU_BREAKTHROUGH")},
		{"key": "auto_prestige_enabled", "label": tr("MENU_PRESTIGE")},
		{"key": "auto_dungeon_enabled", "label": tr("SCREEN_DUNGEON")},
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

func _build_theme_button() -> void:
	var btn := Button.new()
	btn.text = tr("SETTINGS_THEME")
	btn.custom_minimum_size = Vector2(0, 64)
	btn.pressed.connect(func():
		GameManager.toggle_theme()
		SaveManager.save_now()
		status_label.text = tr("MSG_SUCCESS"))
	UIHelper.style_button(btn)
	$Scroll/VBox.add_child(btn)
	$Scroll/VBox.move_child(btn, back_button.get_index())

func _build_rotate_button() -> void:
	var btn := Button.new()
	btn.text = tr("SETTINGS_ROTATE")
	btn.custom_minimum_size = Vector2(0, 64)
	btn.pressed.connect(_rotate_screen)
	UIHelper.style_button(btn)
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
		status_label.text = tr("SETTINGS_ROTATED")

func _build_accessibility_section() -> void:
	var lbl := Label.new()
	lbl.text = tr("ACCESSIBILITY")
	$Scroll/VBox.add_child(lbl)
	# high contrast toggle
	var hb := HBoxContainer.new()
	var l1 := Label.new()
	l1.text = tr("SETTINGS_HIGH_CONTRAST")
	l1.custom_minimum_size.x = 220
	hb.add_child(l1)
	var cb := CheckBox.new()
	cb.button_pressed = GameManager.high_contrast
	cb.toggled.connect(func(v):
		GameManager.high_contrast = v
		GameManager.apply_accessibility()
		SaveManager.save_now()
		status_label.text = "Option updated")
	hb.add_child(cb)
	$Scroll/VBox.add_child(hb)
	# text scale slider
	var hb2 := HBoxContainer.new()
	var l2 := Label.new()
	l2.text = tr("SETTINGS_TEXT_SCALE")
	l2.custom_minimum_size.x = 220
	hb2.add_child(l2)
	var slider := HSlider.new()
	slider.min_value = 0.8
	slider.max_value = 1.6
	slider.step = 0.1
	slider.value = GameManager.text_scale
	slider.custom_minimum_size.x = 280
	slider.value_changed.connect(func(v):
		GameManager.text_scale = float(v)
		GameManager.apply_accessibility()
		SaveManager.save_now())
	hb2.add_child(slider)
	$Scroll/VBox.add_child(hb2)
	# colorblind mode buttons
	var hb3 := HBoxContainer.new()
	var l3 := Label.new()
	l3.text = tr("SETTINGS_COLORBLIND")
	l3.custom_minimum_size.x = 220
	hb3.add_child(l3)
	for mode in ["none", "protanopia", "deuteranopia", "tritanopia"]:
		var btn := Button.new()
		var key_map := {"none": "SETTINGS_COLORBLIND_NONE", "protanopia": "SETTINGS_COLORBLIND_PROT", "deuteranopia": "SETTINGS_COLORBLIND_DEUT", "tritanopia": "SETTINGS_COLORBLIND_TRIT"}
		btn.text = tr(String(key_map[mode]))
		btn.custom_minimum_size = Vector2(120, 64)
		btn.pressed.connect(func(m = mode):
			GameManager.colorblind_mode = m
			GameManager.apply_accessibility()
			SaveManager.save_now()
			status_label.text = "Option updated")
		UIHelper.style_button(btn)
		hb3.add_child(btn)
	$Scroll/VBox.add_child(hb3)

func _on_option_toggled(key: String, value: bool) -> void:
	GameManager.set(key, value)
	SaveManager.save_now()
	status_label.text = "Option updated"

