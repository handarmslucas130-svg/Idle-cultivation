class_name RadialHud
extends RefCounted

static func make_label(m: Control, text: String) -> Label:
	var label := Label.new()
	label.text = text
	label.add_theme_font_size_override("font_size", m.label_font_size)
	label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	label.clip_text = true
	label.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	return label

static func build_hud(m: Control) -> void:
	m._hud = PanelContainer.new()
	m._hud.name = "HUD"
	m._hud.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.03, 0.05, 0.12, 0.82)
	style.border_color = Color(0.1, 0.7, 1.0)
	style.set_border_width_all(2)
	style.set_corner_radius_all(16)
	m._hud.add_theme_stylebox_override("panel", style)
	m.add_child(m._hud)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 6)
	m._hud.add_child(box)
	var stats := HBoxContainer.new()
	stats.add_theme_constant_override("separation", 24)
	m._qi_label = make_label(m, "Qi: 0")
	m._level_label = make_label(m, "Level: 1 / 10")
	stats.add_child(m._qi_label)
	stats.add_child(m._level_label)
	box.add_child(stats)
	m._realm_label = make_label(m, "Realm: Qi Condensation")
	m._realm_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	m._realm_label.clip_text = false
	m._realm_label.custom_minimum_size = Vector2(0, 84)
	box.add_child(m._realm_label)
	var prog_row := HBoxContainer.new()
	prog_row.add_theme_constant_override("separation", 16)
	m._progress_bar = ProgressBar.new()
	m._progress_bar.min_value = 0.0
	m._progress_bar.max_value = 100.0
	m._progress_bar.show_percentage = false
	m._progress_bar.custom_minimum_size = Vector2(0, 26)
	m._progress_bar.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	m._progress_bar.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	var fundo := StyleBoxFlat.new()
	fundo.bg_color = Color(0.05, 0.08, 0.16, 0.95)
	fundo.set_corner_radius_all(12)
	fundo.set_border_width_all(1)
	fundo.border_color = Color(0.1, 0.7, 1.0, 0.6)
	var enchendo := StyleBoxFlat.new()
	enchendo.bg_color = Color(0.1, 0.7, 1.0)
	enchendo.set_corner_radius_all(12)
	m._progress_bar.add_theme_stylebox_override("background", fundo)
	m._progress_bar.add_theme_stylebox_override("fill", enchendo)
	prog_row.add_child(m._progress_bar)
	m._progress_label = make_label(m, "")
	m._progress_label.size_flags_horizontal = Control.SIZE_SHRINK_END
	m._progress_label.custom_minimum_size = Vector2(260, 0)
	prog_row.add_child(m._progress_label)
	box.add_child(prog_row)
	var chance_row := HBoxContainer.new()
	chance_row.add_theme_constant_override("separation", 16)
	m._achievements_label = make_label(m, "Achievements: 0")
	m._chance_label = make_label(m, "Chance: 0%")
	m._chance_bar = ProgressBar.new()
	m._chance_bar.min_value = 0.0
	m._chance_bar.max_value = 100.0
	m._chance_bar.value = 0.0
	m._chance_bar.show_percentage = false
	m._chance_bar.custom_minimum_size = Vector2(220, 20)
	m._chance_bar.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	chance_row.add_child(m._achievements_label)
	chance_row.add_child(m._chance_label)
	chance_row.add_child(m._chance_bar)
	box.add_child(chance_row)
	m._cooldown_label = make_label(m, "Tournament: ready")
	box.add_child(m._cooldown_label)
	m._stones_label = make_label(m, "Stones: 0")
	box.add_child(m._stones_label)
	m._event_banner_label = make_label(m, "")
	m._event_banner_label.custom_minimum_size = Vector2(0, 32)
	box.add_child(m._event_banner_label)
	m._result_label = make_label(m, "")
	m._result_label.custom_minimum_size = Vector2(0, 40)
	m._result_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	box.add_child(m._result_label)

static func refresh_hud(m: Control) -> void:
	if m._qi_label == null:
		return
	m._qi_label.text = TranslationServer.translate("HUD_QI") % str(snapped(GameManager.qi, 0.01))
	var realm: Dictionary = GameManager.REALMS[GameManager.realm_index]
	var etapa := GameManager.realm_stage_name()
	m._realm_label.text = TranslationServer.translate("HUD_REALM") % (str(realm["name"]) + ((" - " + etapa) if etapa != "" else ""))
	m._level_label.text = TranslationServer.translate("HUD_LEVEL") % [GameManager.level, int(realm["max_level"])]
	m._achievements_label.text = TranslationServer.translate("HUD_ACHIEVEMENTS") % GameManager.unlocked_achievements.size()
	var chance := int(round(GameManager.breakthrough_chance * 100.0))
	m._chance_label.text = TranslationServer.translate("HUD_CHANCE") % chance
	m._chance_bar.value = chance
	var alvo: float = m.progress_target()
	var fracao := 0.0 if alvo <= 0.0 else clampf(GameManager.qi / alvo, 0.0, 1.0)
	m._progress_bar.value = fracao * 100.0
	m._progress_label.text = m._fmt_num(GameManager.qi) + " / " + m._fmt_num(alvo)