class_name RadialLayout
extends RefCounted

static func split_rings(m: Control) -> void:
	if m._buttons.is_empty():
		return
	var count: int = m._buttons.size()
	var ring_count := 1 if count <= 10 else 2
	var per_ring := int(ceil(float(count) / float(ring_count)))
	m._rings.clear()
	for r in ring_count:
		var start := r * per_ring
		var end := mini(start + per_ring, count)
		if start < end:
			m._rings.append(m._buttons.slice(start, end))

static func layout(m: Control) -> void:
	if m._character == null:
		return
	var hud_width := minf(m.size.x - 32.0, 1040.0)
	m._hud.custom_minimum_size.x = hud_width
	m._hud.size = Vector2(hud_width, m._hud.get_combined_minimum_size().y)
	m._hud.position = Vector2((m.size.x - hud_width) * 0.5, 12.0)
	var clearance: float = m._hud.size.y + 24.0
	var play_height := maxf(1.0, m.size.y - clearance)
	var center := Vector2(m.size.x * 0.5, clearance + play_height * 0.5)
	var min_side := minf(m.size.x, play_height)
	if min_side <= 0.0:
		return
	if min_side < 880.0 or m._buttons.size() > 18:
		layout_grade(m, clearance)
		return
	fechar_grade(m)
	var character_side := clampf(min_side * m.character_scale, 180.0, 520.0)
	m._character.size = Vector2(character_side, character_side)
	m._character.position = center - m._character.size * 0.5
	var passo := 12.0
	if m._rings.is_empty():
		return
	var limite := min_side * 0.5 - 8.0
	var larg := minf(m.button_size.x, maxf(150.0, min_side * 0.22))
	var alt := maxf(96.0, larg * 0.56)
	for _tentativa in 8:
		var faixa := limite - character_side * 0.5 - 8.0
		var alt_max := (faixa - passo * float(m._rings.size() - 1)) / float(m._rings.size())
		alt = minf(alt, maxf(48.0, alt_max))
		larg = minf(larg, alt / 0.56)
		var novo := larg
		for r in m._rings.size():
			var raio := character_side * 0.5 + 8.0 + alt * 0.5 + (alt + passo) * float(r)
			novo = minf(novo, (TAU * raio) / float(m._rings[r].size()) - passo)
		if novo <= 0.0:
			break
		larg = maxf(48.0, minf(larg, novo))
		alt = larg * 0.56
	var actual_size := Vector2(larg, alt)
	var raios: Array[float] = []
	for _tentativa in 20:
		raios.clear()
		var cursor := character_side * 0.5 + 8.0
		var vao := maxf(alt * 1.7, larg + 32.0)
		for r in m._rings.size():
			var n := float(m._rings[r].size())
			var radius := maxf(cursor + alt * 0.5, n * (larg + passo) / TAU)
			raios.append(radius)
			cursor = radius + vao - alt * 0.5
		if raios[raios.size() - 1] + alt * 0.5 <= limite or larg <= 96.0:
			break
		larg = maxf(96.0, larg - 4.0)
		alt = maxf(96.0, larg * 0.56)
		actual_size = Vector2(larg, alt)
	for r in m._rings.size():
		var ring: Array = m._rings[r]
		for i in ring.size():
			var button: Button = ring[i]
			var fonte: int = m.label_font_size
			var faces := button.get_theme_font("font")
			while fonte > 28 and faces.get_string_size(button.text, HORIZONTAL_ALIGNMENT_LEFT, -1, fonte).x > larg - 40.0:
				fonte -= 1
			button.add_theme_font_size_override("font_size", fonte)
			button.custom_minimum_size = actual_size
			button.size = actual_size
			var angle: float = m.start_angle + TAU * float(i) / float(ring.size())
			button.position = center + Vector2(cos(angle), sin(angle)) * raios[r] - actual_size * 0.5
	if not m._buttons.is_empty() and m.get_viewport().gui_get_focus_owner() == null:
		m._buttons[0].grab_focus()

static func layout_grade(m: Control, clearance: float) -> void:
	m._character.visible = false
	if m._grade == null:
		m._grade = ScrollContainer.new()
		m._grade.name = "Grade"
		m.add_child(m._grade)
		m._grade_box = GridContainer.new()
		m._grade_box.columns = clampi(int((m.size.x - 32.0) / 360.0), 2, 4)
		m._grade_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		m._grade_box.add_theme_constant_override("h_separation", 12)
		m._grade_box.add_theme_constant_override("v_separation", 12)
		m._grade.add_child(m._grade_box)
	m._grade.visible = true
	m._grade_box.columns = clampi(int((m.size.x - 32.0) / 360.0), 2, 4)
	m._grade.position = Vector2(16.0, clearance)
	m._grade.size = Vector2(m.size.x - 32.0, m.size.y - clearance - 16.0)
	for button in m._buttons:
		if button.get_parent() != m._grade_box:
			button.reparent(m._grade_box)
		button.add_theme_font_size_override("font_size", 28)
		button.clip_text = true
		button.autowrap_mode = TextServer.AUTOWRAP_OFF
		button.custom_minimum_size = Vector2(0, 88)
		button.size_flags_horizontal = Control.SIZE_EXPAND_FILL

static func fechar_grade(m: Control) -> void:
	m._character.visible = true
	if m._grade != null:
		m._grade.visible = false
	for button in m._buttons:
		if button.get_parent() != m:
			button.reparent(m)