extends Control

var radial_menu: Control
var onboarding_label: Label
var click_player: AudioStreamPlayer
var levelup_player: AudioStreamPlayer
var breakthrough_player: AudioStreamPlayer
var trauma := 0.0
var _hit_stop_id := 0

func _ready() -> void:
	_apply_screen_orientation()
	_setup_audio()
	_setup_onboarding_label()
	_setup_radial_menu()

func _setup_radial_menu() -> void:
	var script := load("res://scripts/radial_menu.gd")
	if script == null:
		return
	radial_menu = script.new()
	add_child(radial_menu)
	radial_menu.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	radial_menu.setup_main_menu()
	radial_menu.option_pressed.connect(_on_radial_option)
	radial_menu.focus_first()

func _setup_audio() -> void:
	click_player = AudioStreamPlayer.new()
	var rnd := AudioStreamRandomizer.new()
	rnd.add_stream(-1, _make_click_stream())
	rnd.random_pitch_semitones = 1.0
	rnd.random_volume_offset_db = 2.0
	click_player.stream = rnd
	click_player.max_polyphony = 4
	add_child(click_player)

	levelup_player = AudioStreamPlayer.new()
	levelup_player.stream = _make_levelup_stream()
	levelup_player.volume_db = -6.0
	add_child(levelup_player)

	breakthrough_player = AudioStreamPlayer.new()
	breakthrough_player.stream = _make_breakthrough_stream()
	breakthrough_player.volume_db = -4.0
	add_child(breakthrough_player)

	AudioManager.play_music("main_music")


func _setup_onboarding_label() -> void:
	onboarding_label = Label.new()
	onboarding_label.text = ""
	onboarding_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	onboarding_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	onboarding_label.anchor_left = 0.0
	onboarding_label.anchor_right = 1.0
	onboarding_label.offset_left = 8
	onboarding_label.offset_right = -8
	onboarding_label.offset_top = 8
	onboarding_label.offset_bottom = 48
	add_child(onboarding_label)
	_update_onboarding_label()
	GameManager.qi_changed.connect(func(_q): _update_onboarding_label())

func _update_onboarding_label() -> void:
	if onboarding_label == null:
		return
	if GameManager.onboarding_done:
		onboarding_label.text = ""
		return
	var expected := GameManager.onboarding_expected_action()
	onboarding_label.text = "Onboarding: do '%s'" % expected

func _on_radial_option(id: StringName) -> void:
	if not GameManager.onboarding_done:
		var expected := GameManager.onboarding_expected_action()
		if expected != "" and String(id) != expected:
			return
		_update_onboarding_label()
	match id:
		&"cultivate":
			click_player.play()
			_haptic(30)
			add_trauma(0.3)
			hit_stop(0.05)
		&"level_up":
			levelup_player.play()
			_haptic(40)
		&"breakthrough":
			breakthrough_player.play()
			_haptic(80)
			add_trauma(0.6)
		&"prestige":
			breakthrough_player.play()
			_haptic(80)
		_:
			click_player.play()

func _process(delta: float) -> void:
	if trauma > 0.0:
		var real_dt := delta / maxf(Engine.time_scale, 0.0001)
		trauma = maxf(trauma - 1.2 * real_dt, 0.0)
		var shake := trauma * trauma
		var t := Time.get_ticks_msec() / 1000.0 * 30.0
		position = Vector2(12.0 * shake * sin(t * 1.7), 8.0 * shake * sin(t * 2.3))
		if trauma == 0.0:
			position = Vector2.ZERO
	else:
		position = Vector2.ZERO

func _input(event: InputEvent) -> void:
	if event.is_action_pressed("cultivate"):
		GameManager.cultivate_click()
		click_player.play()
		_haptic(30)
		add_trauma(0.3)
		hit_stop(0.05)
		get_viewport().set_input_as_handled()

func _apply_screen_orientation() -> void:
	if DisplayServer.has_feature(DisplayServer.FEATURE_ORIENTATION):
		DisplayServer.screen_set_orientation(DisplayServer.SCREEN_SENSOR)

func _haptic(ms: int) -> void:
	if not GameManager.haptics_enabled:
		return
	if OS.has_feature("mobile"):
		Input.vibrate_handheld(ms)

func add_trauma(amount: float) -> void:
	if not GameManager.screen_shake_enabled or GameManager.reduce_motion:
		return
	trauma = clampf(trauma + amount, 0.0, 1.0)

func hit_stop(duration: float = 0.05, slow: float = 0.05) -> void:
	if GameManager.reduce_motion:
		return
	_hit_stop_id += 1
	var my_id := _hit_stop_id
	Engine.time_scale = slow
	await get_tree().create_timer(duration, true, false, true).timeout
	if my_id == _hit_stop_id:
		Engine.time_scale = 1.0

func _make_levelup_stream() -> AudioStreamWAV:
	var stream := AudioStreamWAV.new()
	stream.format = AudioStreamWAV.FORMAT_16_BITS
	stream.mix_rate = 22050
	stream.stereo = false
	var data := PackedByteArray()
	for i in 4410:
		var t := float(i) / 22050.0
		var v := sin(t * 660.0 * TAU) * (1.0 - t * 5.0) + sin(t * 990.0 * TAU) * 0.3
		var s := int(clamp(v, -1.0, 1.0) * 32767)
		data.append(s & 0xFF)
		data.append((s >> 8) & 0xFF)
	stream.data = data
	return stream

func _make_breakthrough_stream() -> AudioStreamWAV:
	var stream := AudioStreamWAV.new()
	stream.format = AudioStreamWAV.FORMAT_16_BITS
	stream.mix_rate = 22050
	stream.stereo = false
	var data := PackedByteArray()
	for i in 8820:
		var t := float(i) / 22050.0
		var v := sin(t * 440.0 * TAU) * 0.4 + sin(t * 660.0 * TAU) * 0.3 + sin(t * 880.0 * TAU) * 0.2
		var env := 1.0 - t / 0.4
		if env < 0.0:
			env = 0.0
		v *= env
		var s := int(clamp(v, -1.0, 1.0) * 32767)
		data.append(s & 0xFF)
		data.append((s >> 8) & 0xFF)
	stream.data = data
	return stream

func _make_click_stream() -> AudioStreamWAV:
	var stream := AudioStreamWAV.new()
	stream.format = AudioStreamWAV.FORMAT_16_BITS
	stream.mix_rate = 22050
	stream.stereo = false
	var data := PackedByteArray()
	for i in 2205:
		var t := float(i) / 22050.0
		var v := sin(t * 880.0 * TAU) * (1.0 - t * 10.0)
		var s := int(clamp(v, -1.0, 1.0) * 32767)
		data.append(s & 0xFF)
		data.append((s >> 8) & 0xFF)
	stream.data = data
	return stream

func _make_music_stream() -> AudioStreamWAV:
	var stream := AudioStreamWAV.new()
	stream.format = AudioStreamWAV.FORMAT_16_BITS
	stream.mix_rate = 22050
	stream.stereo = false
	stream.loop_mode = AudioStreamWAV.LOOP_FORWARD
	stream.loop_begin = 0
	var data := PackedByteArray()
	var total := 22050 * 2
	for i in total:
		var t := float(i) / 22050.0
		var v := sin(t * 220.0 * TAU) * 0.15
		var s := int(clamp(v, -1.0, 1.0) * 32767)
		data.append(s & 0xFF)
		data.append((s >> 8) & 0xFF)
	stream.data = data
	stream.loop_end = total
	return stream