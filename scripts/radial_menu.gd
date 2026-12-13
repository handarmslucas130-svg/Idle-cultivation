extends Control
class_name RadialMenu

signal option_pressed(id: StringName)

@export var character_scale := 0.36
@export var button_size := Vector2(220, 120)
@export var ring_gap := 28.0
@export var start_angle := -PI * 0.5
@export var label_font_size := 30

var _entries: Array[Dictionary] = []
var _buttons: Array[Button] = []
var _rings: Array[Array] = []
var _grade: ScrollContainer
var _grade_box: GridContainer
var _background: TextureRect
var _character: TextureRect
var _hud: PanelContainer
var _qi_label: Label
var _realm_label: Label
var _level_label: Label
var _achievements_label: Label
var _chance_label: Label
var _chance_bar: ProgressBar
var _progress_bar: ProgressBar
var _progress_label: Label
var _cooldown_label: Label
var _stones_label: Label
var _event_banner_label: Label
var _result_label: Label
var _result_serial := 0

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_PASS
	resized.connect(_layout)
	_ensure_nodes()
	GameManager.qi_changed.connect(func(_q): _refresh_hud())
	GameManager.realm_changed.connect(func(_ri, _lvl): _refresh_hud())
	GameManager.achievement_unlocked.connect(func(_id): _refresh_hud())
	_refresh_hud()
	_layout()

func setup(entries: Array, background: Texture2D = null, character: Texture2D = null) -> void:
	_ensure_nodes()
	if background != null:
		_background.texture = background
	if character != null:
		_character.texture = character
	_entries.clear()
	for item in entries:
		if typeof(item) != TYPE_DICTIONARY:
			push_warning("RadialMenu: entry is not a Dictionary and was ignored.")
			continue
		var label := str(item.get("label", "")).strip_edges()
		if label.is_empty():
			push_warning("RadialMenu: entry has no label and was ignored.")
			continue
		var callback = item.get("callback", Callable())
		if typeof(callback) == TYPE_CALLABLE and not callback.is_valid():
			push_warning("RadialMenu: entry '%s' has an invalid callback." % label)
			callback = Callable()
		_entries.append({
			"id": StringName(item.get("id", label.to_snake_case())),
			"label": label,
			"tooltip": str(item.get("tooltip", label)),
			"icon": item.get("icon", null),
			"callback": callback,
		})
	_rebuild()

func setup_main_menu(background: Texture2D = null, character: Texture2D = null) -> void:
	if background == null:
		background = GameManager.load_image_texture("res://assets/images/bg_main.jpg")
	if character == null:
		character = GameManager.load_image_texture("res://assets/images/character_cultivating.png")
	var entries := [
		{"id": "cultivate", "label": tr("MENU_CULTIVATE"), "icon": _icon("cultivate"), "callback": Callable(GameManager, "cultivate_click")},
		{"id": "level_up", "label": tr("MENU_LEVEL_UP"), "icon": _icon("level_up"), "callback": Callable(GameManager, "level_up")},
		{"id": "breakthrough", "label": tr("MENU_BREAKTHROUGH"), "icon": _icon("breakthrough"), "callback": Callable(GameManager, "breakthrough")},
		{"id": "use_pill", "label": tr("BTN_USE"), "tooltip": "Use a breakthrough pill", "icon": _icon("pill"), "callback": func(): GameManager.use_pill("breakthrough_pill")},
		{"id": "use_item", "label": tr("BTN_USE"), "tooltip": "Use an item to increase breakthrough chance", "icon": _icon("essence"), "callback": _use_breakthrough_item},
		{"id": "upgrades", "label": tr("LABEL_UPGRADES"), "icon": _icon("click"), "callback": func(): ScreenStack.push("res://scenes/upgrades.tscn")},
		{"id": "sect", "label": tr("LABEL_GUILD"), "icon": _icon("sect"), "callback": func(): ScreenStack.push("res://scenes/sect.tscn")},
		{"id": "mentor", "label": tr("SCREEN_MENTOR"), "icon": _icon("meditation"), "callback": func(): ScreenStack.push("res://scenes/mentor.tscn")},
		{"id": "realm_path", "label": tr("MENU_REALM_PATH"), "icon": _icon("realm_path"), "callback": func(): ScreenStack.push("res://scenes/realm_path.tscn")},
		{"id": "tournament", "label": tr("MENU_TOURNAMENT"), "icon": _icon("tournament"), "callback": _run_tournament},
		{"id": "ruins", "label": tr("MENU_RUINS"), "tooltip": "Explore ruins", "icon": _icon("ruins"), "callback": _run_ruins},
		{"id": "shop", "label": tr("MENU_SHOP"), "icon": _icon("shop"), "callback": func(): ScreenStack.push("res://scenes/shop.tscn")},
		{"id": "spiritual_stones", "label": "Stones", "icon": _icon("spiritual_stone"), "callback": func(): ScreenStack.push("res://scenes/spiritual_stones.tscn")},
		{"id": "stats", "label": "Stats", "icon": _icon("stats"), "callback": func(): ScreenStack.push("res://scenes/stats.tscn")},
		{"id": "tutorial", "label": "Tutorial", "icon": _icon("meditation"), "callback": func(): ScreenStack.push("res://scenes/tutorial.tscn")},
		{"id": "pill_craft", "label": tr("MENU_PILL"), "icon": _icon("pill"), "callback": func(): ScreenStack.push("res://scenes/pill_craft.tscn")},
		{"id": "library", "label": tr("MENU_LIBRARY"), "icon": _icon("library"), "callback": func(): ScreenStack.push("res://scenes/library.tscn")},
		{"id": "dungeon", "label": tr("MENU_DUNGEON"), "icon": _icon("dungeon"), "callback": func(): ScreenStack.push("res://scenes/dungeon.tscn")},
		{"id": "monster", "label": tr("MENU_CAPTURE"), "tooltip": "Capture a monster", "icon": _icon("common"), "callback": func(): ScreenStack.push("res://scenes/monster_capture.tscn")},
		{"id": "prestige", "label": tr("MENU_PRESTIGE"), "icon": _icon("prestige"), "callback": Callable(GameManager, "prestige")},
		{"id": "settings", "label": tr("MENU_SETTINGS"), "icon": _icon("settings"), "callback": func(): ScreenStack.push("res://scenes/settings.tscn")},
	]
	setup(entries, background, character)

func focus_first() -> void:
	if not _buttons.is_empty():
		_buttons[0].grab_focus()

func save_snapshot(path: String) -> void:
	if path.is_empty():
		return
	await RenderingServer.frame_post_draw
	var image := get_viewport().get_texture().get_image()
	var error := image.save_png(path)
	if error != OK:
		push_error("RadialMenu: could not save snapshot to %s." % path)

func _ensure_nodes() -> void:
	if _background == null:
		_background = TextureRect.new()
		_background.name = "Background"
		_background.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		_background.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		_background.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
		_background.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(_background)
	if _character == null:
		_character = TextureRect.new()
		_character.name = "Character"
		_character.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		_character.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		_character.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(_character)
	if _hud == null:
		_build_hud()

func _build_hud() -> void:
	_hud = PanelContainer.new()
	_hud.name = "HUD"
	_hud.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.03, 0.05, 0.12, 0.82)
	style.border_color = Color(0.1, 0.7, 1.0)
	style.set_border_width_all(2)
	style.set_corner_radius_all(16)
	_hud.add_theme_stylebox_override("panel", style)
	add_child(_hud)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 6)
	_hud.add_child(box)
	var stats := HBoxContainer.new()
	stats.add_theme_constant_override("separation", 24)
	_qi_label = _make_hud_label("Qi: 0")
	_level_label = _make_hud_label("Level: 1 / 10")
	stats.add_child(_qi_label)
	stats.add_child(_level_label)
	box.add_child(stats)
	# O reino com a etapa nao cabe junto de Qi e nivel: ganha linha propria.
	_realm_label = _make_hud_label("Realm: Qi Condensation")
	_realm_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_realm_label.clip_text = false
	_realm_label.custom_minimum_size = Vector2(0, 84)
	box.add_child(_realm_label)
	# Barra de progresso ate o proximo nivel. No teto do reino, vai ate o avanco.
	var prog_row := HBoxContainer.new()
	prog_row.add_theme_constant_override("separation", 16)
	_progress_bar = ProgressBar.new()
	_progress_bar.min_value = 0.0
	_progress_bar.max_value = 100.0
	_progress_bar.show_percentage = false
	_progress_bar.custom_minimum_size = Vector2(0, 26)
	_progress_bar.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_progress_bar.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	var fundo := StyleBoxFlat.new()
	fundo.bg_color = Color(0.05, 0.08, 0.16, 0.95)
	fundo.set_corner_radius_all(12)
	fundo.set_border_width_all(1)
	fundo.border_color = Color(0.1, 0.7, 1.0, 0.6)
	var enchendo := StyleBoxFlat.new()
	enchendo.bg_color = Color(0.1, 0.7, 1.0)
	enchendo.set_corner_radius_all(12)
	_progress_bar.add_theme_stylebox_override("background", fundo)
	_progress_bar.add_theme_stylebox_override("fill", enchendo)
	prog_row.add_child(_progress_bar)
	_progress_label = _make_hud_label("")
	_progress_label.size_flags_horizontal = Control.SIZE_SHRINK_END
	_progress_label.custom_minimum_size = Vector2(260, 0)
	prog_row.add_child(_progress_label)
	box.add_child(prog_row)
	var chance_row := HBoxContainer.new()
	chance_row.add_theme_constant_override("separation", 16)
	_achievements_label = _make_hud_label("Achievements: 0")
	_chance_label = _make_hud_label("Chance: 0%")
	_chance_bar = ProgressBar.new()
	_chance_bar.min_value = 0.0
	_chance_bar.max_value = 100.0
	_chance_bar.value = 0.0
	_chance_bar.show_percentage = false
	_chance_bar.custom_minimum_size = Vector2(220, 20)
	_chance_bar.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	chance_row.add_child(_achievements_label)
	chance_row.add_child(_chance_label)
	chance_row.add_child(_chance_bar)
	box.add_child(chance_row)
	_cooldown_label = _make_hud_label("Tournament: ready")
	box.add_child(_cooldown_label)
	_stones_label = _make_hud_label("Stones: 0")
	box.add_child(_stones_label)
	_event_banner_label = _make_hud_label("")
	_event_banner_label.custom_minimum_size = Vector2(0, 32)
	box.add_child(_event_banner_label)
	# Altura fixa: a linha de resultado nunca muda o tamanho do HUD nem move os botoes.
	_result_label = _make_hud_label("")
	_result_label.custom_minimum_size = Vector2(0, 40)
	_result_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	box.add_child(_result_label)

func _make_hud_label(text: String) -> Label:
	var label := Label.new()
	label.text = text
	label.add_theme_font_size_override("font_size", label_font_size)
	label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	label.clip_text = true
	label.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	return label

func _refresh_hud() -> void:
	if _qi_label == null:
		return
	_qi_label.text = tr("HUD_QI") % str(snapped(GameManager.qi, 0.01))
	var realm: Dictionary = GameManager.REALMS[GameManager.realm_index]
	var etapa := GameManager.realm_stage_name()
	_realm_label.text = tr("HUD_REALM") % (str(realm["name"]) + ((" - " + etapa) if etapa != "" else ""))
	_level_label.text = tr("HUD_LEVEL") % [GameManager.level, int(realm["max_level"])]
	_achievements_label.text = tr("HUD_ACHIEVEMENTS") % GameManager.unlocked_achievements.size()
	var chance := int(round(GameManager.breakthrough_chance * 100.0))
	_chance_label.text = tr("HUD_CHANCE") % chance
	_chance_bar.value = chance
	_stones_label.text = "Stones: %d" % GameManager.spiritual_stones
	var alvo := progress_target()
	var fracao := 0.0 if alvo <= 0.0 else clampf(GameManager.qi / alvo, 0.0, 1.0)
	_progress_bar.value = fracao * 100.0
	_progress_label.text = _fmt_num(GameManager.qi) + " / " + _fmt_num(alvo)

## Qi necessario para o proximo passo: nivel enquanto ha nivel, depois o avanco.
func progress_target() -> float:
	var reino: Dictionary = GameManager.REALMS[GameManager.realm_index]
	if GameManager.level < int(reino["max_level"]):
		return GameManager.level_up_cost()
	var custo: float = reino["breakthrough_cost"]
	if GameManager.realm_index == GameManager.REALMS.size() - 1:
		custo *= pow(10.0, GameManager.cycle)
	return custo

func _fmt_num(valor: float) -> String:
	if valor >= 1000000.0:
		return String.num_scientific(valor)
	if valor >= 1000.0:
		return "%.0f" % valor
	return str(snapped(valor, 0.01))

func _rebuild() -> void:
	for button in _buttons:
		button.queue_free()
	_buttons.clear()
	_rings.clear()
	for item in _entries:
		var button := Button.new()
		button.name = "Option_" + String(item["id"])
		button.text = String(item["label"])
		button.tooltip_text = String(item["tooltip"])
		button.icon = item["icon"]
		button.expand_icon = true
		button.clip_text = true
		# Sem quebra: a altura fica fixa e o anel nao invade o vizinho.
		button.autowrap_mode = TextServer.AUTOWRAP_OFF
		button.focus_mode = Control.FOCUS_ALL
		button.add_theme_font_size_override("font_size", label_font_size)
		UIHelper.style_button(button)
		button.pressed.connect(_activate.bind(item))
		add_child(button)
		_buttons.append(button)
	_split_rings()
	for ring in _rings:
		for i in ring.size():
			var button: Button = ring[i]
			var next: Button = ring[(i + 1) % ring.size()]
			var prev: Button = ring[(i - 1 + ring.size()) % ring.size()]
			button.focus_neighbor_right = next.get_path()
			button.focus_neighbor_left = prev.get_path()
	_layout()

## Telas estreitas nao comportam 18 botoes de 88 px em anel. Usa grade rolavel.
func _layout_grade(clearance: float) -> void:
	_character.visible = false
	if _grade == null:
		_grade = ScrollContainer.new()
		_grade.name = "Grade"
		add_child(_grade)
		_grade_box = GridContainer.new()
		_grade_box.columns = clampi(int((size.x - 32.0) / 360.0), 2, 4)
		_grade_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		_grade_box.add_theme_constant_override("h_separation", 12)
		_grade_box.add_theme_constant_override("v_separation", 12)
		_grade.add_child(_grade_box)
	_grade.visible = true
	_grade_box.columns = clampi(int((size.x - 32.0) / 360.0), 2, 4)
	_grade.position = Vector2(16.0, clearance)
	_grade.size = Vector2(size.x - 32.0, size.y - clearance - 16.0)
	for button in _buttons:
		if button.get_parent() != _grade_box:
			button.reparent(_grade_box)
		button.add_theme_font_size_override("font_size", 28)
		button.clip_text = true
		button.autowrap_mode = TextServer.AUTOWRAP_OFF
		button.custom_minimum_size = Vector2(0, 88)
		button.size_flags_horizontal = Control.SIZE_EXPAND_FILL

func _fechar_grade() -> void:
	_character.visible = true
	if _grade != null:
		_grade.visible = false
	for button in _buttons:
		if button.get_parent() != self:
			button.reparent(self)

func _split_rings() -> void:
	if _buttons.is_empty():
		return
	var count := _buttons.size()
	var ring_count := 1 if count <= 10 else 2
	var per_ring := int(ceil(float(count) / float(ring_count)))
	for r in ring_count:
		var start := r * per_ring
		var end := mini(start + per_ring, count)
		if start < end:
			_rings.append(_buttons.slice(start, end))

func _layout() -> void:
	if _character == null:
		return
	var hud_width := minf(size.x - 32.0, 1040.0)
	_hud.custom_minimum_size.x = hud_width
	_hud.size = Vector2(hud_width, _hud.get_combined_minimum_size().y)
	_hud.position = Vector2((size.x - hud_width) * 0.5, 12.0)
	var clearance := _hud.size.y + 24.0
	var play_height := maxf(1.0, size.y - clearance)
	var center := Vector2(size.x * 0.5, clearance + play_height * 0.5)
	var min_side := minf(size.x, play_height)
	if min_side <= 0.0:
		return
	if min_side < 880.0 or _buttons.size() > 18:
		_layout_grade(clearance)
		return
	_fechar_grade()
	var character_side := clampf(min_side * character_scale, 180.0, 520.0)
	_character.size = Vector2(character_side, character_side)
	_character.position = center - _character.size * 0.5
	var passo := 12.0
	if _rings.is_empty():
		return
	var limite := min_side * 0.5 - 8.0
	var larg := minf(button_size.x, maxf(150.0, min_side * 0.22))
	var alt := maxf(96.0, larg * 0.56)
	# Largura pela circunferencia, altura pela faixa livre entre o personagem e a borda.
	# Nenhum anel encosta no vizinho nem no personagem.
	for _tentativa in 8:
		var faixa := limite - character_side * 0.5 - 8.0
		var alt_max := (faixa - passo * float(_rings.size() - 1)) / float(_rings.size())
		alt = minf(alt, maxf(48.0, alt_max))
		larg = minf(larg, alt / 0.56)
		var novo := larg
		for r in _rings.size():
			var raio := character_side * 0.5 + 8.0 + alt * 0.5 + (alt + passo) * float(r)
			novo = minf(novo, (TAU * raio) / float(_rings[r].size()) - passo)
		if novo <= 0.0:
			break
		larg = maxf(48.0, minf(larg, novo))
		alt = larg * 0.56
	var actual_size := Vector2(larg, alt)
	# Cada anel precisa de raio para a circunferencia e para nao invadir o anterior.
	# Se o anel de fora passa da borda, o botao encolhe ate caber.
	var raios: Array[float] = []
	for _tentativa in 20:
		raios.clear()
		var cursor := character_side * 0.5 + 8.0
		# Vao minimo entre aneis: a caixa e mais larga que alta, entao nos lados
		# o vaor radial precisa passar da largura, nao so da altura.
		var vao := maxf(alt * 1.7, larg + 32.0)
		for r in _rings.size():
			var n := float(_rings[r].size())
			var radius := maxf(cursor + alt * 0.5, n * (larg + passo) / TAU)
			raios.append(radius)
			cursor = radius + vao - alt * 0.5
		if raios[raios.size() - 1] + alt * 0.5 <= limite or larg <= 96.0:
			break
		larg = maxf(96.0, larg - 4.0)
		alt = maxf(96.0, larg * 0.56)
		actual_size = Vector2(larg, alt)
	for r in _rings.size():
		var ring: Array = _rings[r]
		for i in ring.size():
			var button: Button = ring[i]
			# Fonte menor para o texto caber: a largura minima do texto inflava o botao.
			var fonte := label_font_size
			var faces := button.get_theme_font("font")
			while fonte > 28 and faces.get_string_size(button.text, HORIZONTAL_ALIGNMENT_LEFT, -1, fonte).x > larg - 40.0:
				fonte -= 1
			button.add_theme_font_size_override("font_size", fonte)
			button.custom_minimum_size = actual_size
			button.size = actual_size
			var angle := start_angle + TAU * float(i) / float(ring.size())
			button.position = center + Vector2(cos(angle), sin(angle)) * raios[r] - actual_size * 0.5
	if not _buttons.is_empty() and get_viewport().gui_get_focus_owner() == null:
		_buttons[0].grab_focus()

func _process(_delta: float) -> void:
	if _cooldown_label == null:
		return
	var texto := "Tournament: ready"
	if GameManager.tournament_cooldown > 0.0:
		texto = "Tournament: wait %d s" % int(ceil(GameManager.tournament_cooldown))
	if _cooldown_label.text != texto:
		_cooldown_label.text = texto
		_layout()
	_stones_label.text = "Stones: %d" % GameManager.spiritual_stones
	# Banner de evento aleatorio com timer.
	var banner := ""
	if GameManager.event_name != "":
		var nome := GameManager.event_name
		if GameManager.event_timer > 0.0:
			banner = "Event: %s (%d s)" % [nome, int(ceil(GameManager.event_timer))]
		else:
			banner = "Event: %s" % nome
	if _event_banner_label.text != banner:
		_event_banner_label.text = banner
		_layout()

func _show_result(texto: String, cor: Color) -> void:
	if _result_label == null:
		return
	_result_serial += 1
	var serial := _result_serial
	_result_label.text = texto
	_result_label.add_theme_color_override("font_color", cor)
	await get_tree().create_timer(4.0).timeout
	if serial == _result_serial and _result_label != null:
		_result_label.text = ""

func _run_tournament() -> void:
	var preview := GameManager.tournament_preview()
	if not preview["ok"]:
		if preview["reason"] == "cooldown":
			_show_result("Tournament: wait %d s before the next bout" % int(ceil(float(preview["seconds"]))), Color(1.0, 0.8, 0.3))
		else:
			_show_result("Tournament: needs %d Qi" % int(preview["cost"]), Color(1.0, 0.5, 0.5))
		return
	_show_result("Tournament win: +%d Qi" % int(preview["reward"]), Color(0.5, 1.0, 0.6))
	await get_tree().create_timer(0.8).timeout
	if GameManager.tournament():
		AudioManager.play_success()
	else:
		AudioManager.play_error()
	_refresh_hud()

func _run_ruins() -> void:
	var roll := randf()
	var preview := GameManager.ruins_preview(roll)
	if not preview["ok"]:
		_show_result("Ruins: needs %d Qi" % int(preview["cost"]), Color(1.0, 0.5, 0.5))
		return
	_show_result(String(preview["text"]), Color(0.8, 0.95, 1.0))
	await get_tree().create_timer(0.8).timeout
	if GameManager.explore_ruins(roll):
		AudioManager.play_success()
	else:
		AudioManager.play_error()
	_refresh_hud()

func _activate(item: Dictionary) -> void:
	var callback = item.get("callback", Callable())
	if typeof(callback) == TYPE_CALLABLE and callback.is_valid():
		callback.call()
	option_pressed.emit(StringName(item["id"]))

func _use_breakthrough_item() -> void:
	if GameManager.use_item_for_breakthrough("essence"):
		return
	if GameManager.use_item_for_breakthrough("stone"):
		return
	GameManager.use_item_for_breakthrough("herb")

func _icon(key: String) -> Texture2D:
	return GameManager.load_image_texture(GameManager.icon_path(key))