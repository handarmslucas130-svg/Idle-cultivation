extends Control

@onready var qi_label: Label = $VBox/QiLabel
@onready var realm_label: Label = $VBox/RealmLabel
@onready var level_label: Label = $VBox/LevelLabel
@onready var cultivate_button: Button = $VBox/CultivateButton
@onready var level_up_button: Button = $VBox/LevelUpButton
@onready var breakthrough_button: Button = $VBox/BreakthroughButton
@onready var upgrades_button: Button = $VBox/UpgradesButton
@onready var sect_button: Button = $VBox/SectButton
var mentor_button: Button
var realm_path_button: Button
@onready var settings_button: Button = $VBox/SettingsButton
var tournament_button: Button
var ruins_button: Button
var shop_button: Button
var pill_button: Button
var library_button: Button
var dungeon_button: Button
var monster_button: Button
@onready var futuristic_menu: Control = $FuturisticMenu

var _cultivate_handled: bool = false
var _floating_pool: Array[Label] = []
var trauma := 0.0
var _hit_stop_id := 0
var prestige_button: Button
var use_pill_button: Button
var use_item_button: Button
var breakthrough_chance_label: Label
var breakthrough_chance_bar: ProgressBar
var achievements_label: Label
var leaderboard_label: Label
var offline_label: Label
var weather_bg: ColorRect
var click_player: AudioStreamPlayer
var levelup_player: AudioStreamPlayer
var breakthrough_player: AudioStreamPlayer
var music_player: AudioStreamPlayer

var I18N := {
	"en": {"qi": "Qi", "realm": "Realm", "level": "Level"},
	"pt": {"qi": "Qi", "realm": "Reino", "level": "Nivel"},
}

func _ready() -> void:
	# Mobile-friendly button sizes
	for b in [cultivate_button, level_up_button, breakthrough_button, upgrades_button, sect_button, settings_button]:
		b.custom_minimum_size = Vector2(0, 72)

	cultivate_button.pressed.connect(_on_cultivate)
	level_up_button.pressed.connect(_on_level_up)
	breakthrough_button.pressed.connect(_on_breakthrough)

	use_pill_button = Button.new()
	use_pill_button.text = "Use Breakthrough Pill"
	use_pill_button.custom_minimum_size = Vector2(0, 72)
	use_pill_button.pressed.connect(_on_use_breakthrough_pill)
	$VBox.call_deferred("add_child", use_pill_button)

	use_item_button = Button.new()
	use_item_button.text = "Use Item for Chance"
	use_item_button.custom_minimum_size = Vector2(0, 72)
	use_item_button.pressed.connect(_on_use_breakthrough_item)
	$VBox.call_deferred("add_child", use_item_button)

	breakthrough_chance_label = Label.new()
	breakthrough_chance_label.text = "Breakthrough chance: 25%"
	$VBox.call_deferred("add_child", breakthrough_chance_label)

	breakthrough_chance_bar = ProgressBar.new()
	breakthrough_chance_bar.min_value = 0
	breakthrough_chance_bar.max_value = 100
	breakthrough_chance_bar.value = 25
	breakthrough_chance_bar.custom_minimum_size = Vector2(280, 24)
	$VBox.call_deferred("add_child", breakthrough_chance_bar)
	upgrades_button.pressed.connect(func(): ScreenStack.push("res://scenes/upgrades.tscn"))
	sect_button.pressed.connect(func(): ScreenStack.push("res://scenes/sect.tscn"))

	mentor_button = Button.new()
	mentor_button.text = "Mentor"
	mentor_button.custom_minimum_size = Vector2(0, 72)
	mentor_button.pressed.connect(func(): ScreenStack.push("res://scenes/mentor.tscn"))
	$VBox.call_deferred("add_child", mentor_button)

	realm_path_button = Button.new()
	realm_path_button.text = "Realm Path"
	realm_path_button.custom_minimum_size = Vector2(0, 72)
	realm_path_button.pressed.connect(func(): ScreenStack.push("res://scenes/realm_path.tscn"))
	$VBox.call_deferred("add_child", realm_path_button)
	settings_button.pressed.connect(func(): ScreenStack.push("res://scenes/settings.tscn"))

	tournament_button = Button.new()
	tournament_button.text = "Tournament"
	tournament_button.custom_minimum_size = Vector2(0, 72)
	tournament_button.pressed.connect(func(): _on_tournament())
	$VBox.call_deferred("add_child", tournament_button)

	ruins_button = Button.new()
	ruins_button.text = "Explore Ruins"
	ruins_button.custom_minimum_size = Vector2(0, 72)
	ruins_button.pressed.connect(func(): _on_ruins())
	$VBox.call_deferred("add_child", ruins_button)

	shop_button = Button.new()
	shop_button.text = "Shop"
	shop_button.custom_minimum_size = Vector2(0, 72)
	shop_button.pressed.connect(func(): ScreenStack.push("res://scenes/shop.tscn"))
	$VBox.call_deferred("add_child", shop_button)

	pill_button = Button.new()
	pill_button.text = "Pill Crafting"
	pill_button.custom_minimum_size = Vector2(0, 72)
	pill_button.pressed.connect(func(): ScreenStack.push("res://scenes/pill_craft.tscn"))
	$VBox.call_deferred("add_child", pill_button)

	library_button = Button.new()
	library_button.text = "Library"
	library_button.custom_minimum_size = Vector2(0, 72)
	library_button.pressed.connect(func(): ScreenStack.push("res://scenes/library.tscn"))
	$VBox.call_deferred("add_child", library_button)

	dungeon_button = Button.new()
	dungeon_button.text = "Dungeon"
	dungeon_button.custom_minimum_size = Vector2(0, 72)
	dungeon_button.pressed.connect(func(): ScreenStack.push("res://scenes/dungeon.tscn"))
	$VBox.call_deferred("add_child", dungeon_button)

	monster_button = Button.new()
	monster_button.text = "Capture Monster"
	monster_button.custom_minimum_size = Vector2(0, 72)
	monster_button.pressed.connect(func(): ScreenStack.push("res://scenes/monster_capture.tscn"))
	$VBox.call_deferred("add_child", monster_button)

	prestige_button = Button.new()
	prestige_button.text = "Ascend"
	prestige_button.custom_minimum_size = Vector2(0, 72)
	prestige_button.pressed.connect(func(): GameManager.prestige())
	$VBox.call_deferred("add_child", prestige_button)

	achievements_label = Label.new()
	achievements_label.text = "Achievements: 0"
	$VBox.call_deferred("add_child", achievements_label)

	leaderboard_label = Label.new()
	$VBox.call_deferred("add_child", leaderboard_label)

	offline_label = Label.new()
	offline_label.text = ""
	$VBox.call_deferred("add_child", offline_label)

	var achievement_row := HBoxContainer.new()
	achievement_row.alignment = BoxContainer.ALIGNMENT_CENTER
	achievement_row.add_theme_constant_override("separation", 8)
	for ach in ["first_click", "qi_100", "qi_1000", "first_disciple", "first_upgrade", "ach_breakthrough"]:
		var ic := TextureRect.new()
		ic.custom_minimum_size = Vector2(48, 48)
		ic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		ic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		ic.texture = GameManager.load_image_texture(GameManager.icon_path(ach))
		achievement_row.add_child(ic)
	$VBox.call_deferred("add_child", achievement_row)

	var progress_rect := TextureRect.new()
	progress_rect.custom_minimum_size = Vector2(280, 32)
	progress_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	progress_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	progress_rect.texture = GameManager.load_image_texture(GameManager.icon_path("progress_bar_fill"))
	$VBox.call_deferred("add_child", progress_rect)

	var panel_rect := TextureRect.new()
	panel_rect.custom_minimum_size = Vector2(280, 64)
	panel_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	panel_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	panel_rect.texture = GameManager.load_image_texture(GameManager.icon_path("panel_frame"))
	$VBox.call_deferred("add_child", panel_rect)

	weather_bg = ColorRect.new()
	weather_bg.color = _weather_color()
	weather_bg.z_index = -1
	call_deferred("add_child", weather_bg)
	call_deferred("move_child", weather_bg, 0)

	var bg_tex := GameManager.load_image_texture("res://assets/images/bg_main.jpg")
	if bg_tex:
		var bg_rect := TextureRect.new()
		bg_rect.texture = bg_tex
		bg_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		bg_rect.stretch_mode = TextureRect.STRETCH_SCALE
		bg_rect.z_index = -2
		call_deferred("add_child", bg_rect)
		call_deferred("move_child", bg_rect, 0)
	var char_tex := GameManager.load_image_texture("res://assets/images/character_cultivating.png")
	if char_tex:
		var char_rect := TextureRect.new()
		char_rect.texture = char_tex
		char_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		char_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		char_rect.custom_minimum_size = Vector2(320, 480)
		char_rect.size = Vector2(320, 480)
		char_rect.position = Vector2(size.x * 0.5 - 160, size.y - 520)
		char_rect.z_index = -1
		call_deferred("add_child", char_rect)
	_update_weather_size()

	GameManager.qi_changed.connect(_update_qi)
	GameManager.realm_changed.connect(_update_realm)
	GameManager.upgrade_purchased.connect(func(_id): _refresh_buttons())
	GameManager.disciple_hired.connect(func(_id): _refresh_buttons())
	GameManager.achievement_unlocked.connect(_on_achievement)
	GameManager.prestiged.connect(_on_prestige)

	click_player = AudioStreamPlayer.new()
	var rnd := AudioStreamRandomizer.new()
	rnd.add_stream(-1, _make_click_stream())
	rnd.random_pitch_semitones = 1.0
	rnd.random_volume_offset_db = 2.0
	click_player.stream = rnd
	click_player.max_polyphony = 4
	call_deferred("add_child", click_player)
	levelup_player = AudioStreamPlayer.new()
	levelup_player.stream = _make_levelup_stream()
	levelup_player.volume_db = -6.0
	call_deferred("add_child", levelup_player)
	breakthrough_player = AudioStreamPlayer.new()
	breakthrough_player.stream = _make_breakthrough_stream()
	breakthrough_player.volume_db = -4.0
	call_deferred("add_child", breakthrough_player)
	music_player = AudioStreamPlayer.new()
	music_player.stream = _make_music_stream()
	music_player.volume_db = -12.0
	call_deferred("add_child", music_player)
	music_player.call_deferred("play")

	var icon_map := {
		cultivate_button: "cultivate",
		level_up_button: "level_up",
		breakthrough_button: "breakthrough",
		use_pill_button: "pill",
		use_item_button: "essence",
		upgrades_button: "click",
		sect_button: "sect",
		settings_button: "settings",
		tournament_button: "tournament",
		ruins_button: "ruins",
		prestige_button: "prestige",
		mentor_button: "meditation",
		realm_path_button: "realm_path",
		shop_button: "shop",
		pill_button: "pill",
		library_button: "library",
		dungeon_button: "dungeon",
		monster_button: "common",
	}
	for b in icon_map:
		var tex := GameManager.load_image_texture(GameManager.icon_path(icon_map[b]))
		if tex:
			b.icon = tex
	cultivate_button.focus_mode = Control.FOCUS_ALL
	cultivate_button.grab_focus()
	for b in [cultivate_button, level_up_button, breakthrough_button, use_pill_button, use_item_button, upgrades_button, sect_button, settings_button, tournament_button, ruins_button, prestige_button, mentor_button, realm_path_button, shop_button, pill_button, library_button, dungeon_button, monster_button]:
		futuristic_menu.style_button(b)
		b.pressed.connect(func(): _bounce_button(b))
	_apply_safe_area()
	_update_qi(GameManager.qi)
	_update_realm(GameManager.realm_index, GameManager.level)
	_refresh_buttons()
	_update_breakthrough_chance_ui()
	call_deferred("_setup_breakthrough_focus")
	if music_player:
		music_player.pitch_scale = 1.0 + GameManager.realm_index * 0.05 + GameManager.cycle * 0.05
	_update_leaderboard()
	if GameManager.last_offline_gain > 0.0 and GameManager.show_offline_gain:
		offline_label.text = "Offline gain: " + str(snapped(GameManager.last_offline_gain, 0.01)) + " Qi"
		var t := create_tween()
		t.tween_interval(4.0)
		t.tween_callback(func(): offline_label.text = "")

func _process(delta: float) -> void:
	_cultivate_handled = false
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

func _notification(what: int) -> void:
	if what == NOTIFICATION_RESIZED:
		_update_weather_size()

func _update_weather_size() -> void:
	if weather_bg:
		weather_bg.size = size
		weather_bg.position = Vector2.ZERO

func _weather_color() -> Color:
	var h: int = Time.get_datetime_dict_from_system()["hour"]
	if h < 6 or h > 20:
		return Color(0.05, 0.05, 0.15)
	elif h < 12:
		return Color(0.6, 0.8, 1.0)
	elif h < 18:
		return Color(0.4, 0.7, 1.0)
	else:
		return Color(0.9, 0.6, 0.3)

func _input(event: InputEvent) -> void:
	if event.is_action_pressed("cultivate"):
		GameManager.cultivate_click()
		_cultivate_handled = true
		_spawn_floating(GameManager.click_power * GameManager.prestige_multiplier * GameManager.sect_multiplier * GameManager.achievement_multiplier)
		click_player.play()
		_haptic(30)
		add_trauma(0.3)
		hit_stop(0.05)
		get_viewport().set_input_as_handled()

func _on_cultivate() -> void:
	if _cultivate_handled:
		_cultivate_handled = false
		return
	GameManager.cultivate_click()
	_spawn_floating(GameManager.click_power * GameManager.prestige_multiplier * GameManager.sect_multiplier * GameManager.achievement_multiplier)
	click_player.play()
	_haptic(30)
	add_trauma(0.3)
	hit_stop(0.05)

func _on_level_up() -> void:
	if GameManager.level_up():
		levelup_player.play()
		_haptic(40)

func _on_breakthrough() -> void:
	if GameManager.breakthrough():
		breakthrough_player.play()
		_haptic(80)
		add_trauma(0.6)
	_update_breakthrough_chance_ui()

func _on_use_breakthrough_pill() -> void:
	if GameManager.use_pill("breakthrough_pill"):
		_update_breakthrough_chance_ui()

func _on_use_breakthrough_item() -> void:
	if GameManager.use_item_for_breakthrough("essence") or GameManager.use_item_for_breakthrough("stone") or GameManager.use_item_for_breakthrough("herb"):
		_update_breakthrough_chance_ui()

func _on_ruins() -> void:
	if GameManager.explore_ruins():
		offline_label.text = "Ruins explored!"
	else:
		offline_label.text = "Need 100 Qi to explore"

func _on_tournament() -> void:
	if GameManager.tournament():
		offline_label.text = "Tournament won! +500 Qi"
	else:
		offline_label.text = "Tournament on cooldown or need 1000 Qi"

func _update_qi(qi: float) -> void:
	var loc = I18N.get(GameManager.locale, I18N["en"])
	qi_label.text = loc["qi"] + ": " + str(snapped(qi, 0.01))
	_refresh_buttons()
	_update_breakthrough_chance_ui()
	call_deferred("_setup_breakthrough_focus")
	if music_player:
		music_player.pitch_scale = 1.0 + GameManager.realm_index * 0.05 + GameManager.cycle * 0.05
	_update_leaderboard()

func _setup_breakthrough_focus() -> void:
	if breakthrough_button and use_pill_button:
		breakthrough_button.focus_neighbor_bottom = use_pill_button.get_path()
		use_pill_button.focus_neighbor_top = breakthrough_button.get_path()
	if use_pill_button and use_item_button:
		use_pill_button.focus_neighbor_bottom = use_item_button.get_path()
		use_item_button.focus_neighbor_top = use_pill_button.get_path()

func _update_breakthrough_chance_ui() -> void:
	if breakthrough_chance_label:
		breakthrough_chance_label.text = "Breakthrough chance: " + str(int(GameManager.breakthrough_chance * 100)) + "%"
	if breakthrough_chance_bar:
		breakthrough_chance_bar.value = GameManager.breakthrough_chance * 100.0

func _update_realm(_ri: int, lvl: int) -> void:
	var r = GameManager.REALMS[GameManager.realm_index]
	var loc2 = I18N.get(GameManager.locale, I18N["en"])
	var realm_name: String = r["name"]
	if GameManager.cycle > 0:
		realm_name += " (Cycle " + str(GameManager.cycle) + ")"
	realm_label.text = loc2["realm"] + ": " + realm_name
	level_label.text = loc2["level"] + ": " + str(lvl) + " / " + str(r["max_level"])
	_refresh_buttons()
	_update_breakthrough_chance_ui()
	call_deferred("_setup_breakthrough_focus")
	if music_player:
		music_player.pitch_scale = 1.0 + GameManager.realm_index * 0.05 + GameManager.cycle * 0.05

func _refresh_buttons() -> void:
	level_up_button.disabled = not GameManager.can_level_up()
	breakthrough_button.disabled = not GameManager.can_breakthrough()
	prestige_button.disabled = not GameManager.can_prestige()
	if GameManager.tournament_cooldown > 0.0:
		tournament_button.text = "Tournament (" + str(int(GameManager.tournament_cooldown)) + "s)"
		tournament_button.disabled = true
	else:
		tournament_button.text = "Tournament"
		tournament_button.disabled = GameManager.qi < 1000.0
	prestige_button.visible = GameManager.realm_index == GameManager.REALMS.size() - 1

func _on_achievement(id: String) -> void:
	achievements_label.text = "Achievements: " + str(GameManager.unlocked_achievements.size()) + " (+" + id + ")"
	_update_leaderboard()

func _on_prestige() -> void:
	offline_label.text = "Ascended! Prestige " + str(GameManager.prestige_count)

func _update_leaderboard() -> void:
	leaderboard_label.text = "Best: " + str(snapped(GameManager.best_qi, 0.01)) + " Qi (Realm " + str(GameManager.best_realm + 1) + ")"

func _spawn_floating(amount: float) -> void:
	if not GameManager.floating_text_enabled:
		return
	var lbl: Label
	if _floating_pool.is_empty():
		lbl = Label.new()
	else:
		lbl = _floating_pool.pop_back()
	lbl.text = "+" + str(snapped(amount, 0.01))
	lbl.position = cultivate_button.position + Vector2(0, -10)
	lbl.modulate.a = 1.0
	lbl.visible = true
	if not lbl.is_inside_tree():
		call_deferred("add_child", lbl)
	var tween := create_tween()
	tween.tween_property(lbl, "position", lbl.position + Vector2(0, -60), 0.8)
	tween.parallel().tween_property(lbl, "modulate:a", 0.0, 0.8)
	tween.tween_callback(func():
		lbl.visible = false
		_floating_pool.append(lbl)
	)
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

func _apply_safe_area() -> void:
	if not OS.has_feature("mobile"):
		return
	var safe := Rect2(DisplayServer.get_display_safe_area())
	var win := Rect2(Rect2i(DisplayServer.window_get_position(), DisplayServer.window_get_size()))
	var inner := safe.intersection(win)
	var to_ui := get_viewport_rect().size / win.size
	var vbox := $VBox
	vbox.offset_left = int((inner.position.x - win.position.x) * to_ui.x)
	vbox.offset_top = int((inner.position.y - win.position.y) * to_ui.y)
	vbox.offset_right = -int((win.end.x - inner.end.x) * to_ui.x)
	vbox.offset_bottom = -int((win.end.y - inner.end.y) * to_ui.y)

func _bounce_button(b: Button) -> void:
	if GameManager.reduce_motion:
		return
	var tw := create_tween()
	tw.tween_property(b, "scale", Vector2(0.95, 0.95), 0.08)
	tw.tween_property(b, "scale", Vector2(1.0, 1.0), 0.12)

func _haptic(ms: int) -> void:
	if not GameManager.haptics_enabled:
		return
	if OS.has_feature("mobile"):
		Input.vibrate_handheld(ms)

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
	b.add_theme_constant_override("icon_max_width", 48)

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
