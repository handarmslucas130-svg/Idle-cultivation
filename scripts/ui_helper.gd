class_name UIHelper
extends RefCounted

static func apply_safe_area(root: Control, container: Control) -> void:
	container.add_theme_constant_override("separation", 12)
	_fit_container(root, container)
	if not root.has_meta("responsive_connected"):
		root.set_meta("responsive_connected", true)
		root.resized.connect(func(): apply_safe_area(root, container))
	if not OS.has_feature("mobile"):
		return
	var safe := Rect2(DisplayServer.get_display_safe_area())
	var win := Rect2(Rect2i(DisplayServer.window_get_position(), DisplayServer.window_get_size()))
	var inner := safe.intersection(win)
	var to_ui := root.get_viewport_rect().size / win.size
	container.offset_left += int((inner.position.x - win.position.x) * to_ui.x)
	container.offset_top += int((inner.position.y - win.position.y) * to_ui.y)
	container.offset_right -= int((win.end.x - inner.end.x) * to_ui.x)
	container.offset_bottom -= int((win.end.y - inner.end.y) * to_ui.y)

const CORNER_RADIUS := 20
const CORNER_PAD := 16.0

static func _rounded_style(bg: Color, border: Color) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = bg
	sb.border_color = border
	sb.set_border_width_all(2)
	sb.set_corner_radius_all(CORNER_RADIUS)
	sb.content_margin_left = CORNER_PAD
	sb.content_margin_right = CORNER_PAD
	sb.content_margin_top = 8.0
	sb.content_margin_bottom = 8.0
	return sb

static func style_button(b: Button) -> void:
	# StyleBoxTexture nao arredonda canto. StyleBoxFlat arredonda e aceita foco.
	b.add_theme_stylebox_override("normal", _rounded_style(Color(0.08, 0.12, 0.25, 0.92), Color(0.1, 0.7, 1.0)))
	b.add_theme_stylebox_override("hover", _rounded_style(Color(0.12, 0.18, 0.35, 0.96), Color(0.7, 0.2, 1.0)))
	b.add_theme_stylebox_override("pressed", _rounded_style(Color(0.05, 0.08, 0.18, 0.96), Color(0.1, 0.7, 1.0)))
	b.add_theme_stylebox_override("disabled", _rounded_style(Color(0.06, 0.08, 0.14, 0.8), Color(0.25, 0.3, 0.4)))
	var foco := _rounded_style(Color(0.12, 0.18, 0.35, 0.96), Color(1.0, 0.85, 0.3))
	foco.set_border_width_all(3)
	b.add_theme_stylebox_override("focus", foco)

static func focus_first_button(container: Node) -> void:
	for no in container.get_children():
		var achado := _first_button(no)
		if achado != null:
			achado.grab_focus()
			return

static func _first_button(no: Node) -> Button:
	# Botao desabilitado nao aceita foco: pular para o proximo.
	if no is Button and not (no as Button).disabled:
		return no
	elif no is Button:
		return null
	for filho in no.get_children():
		var achado := _first_button(filho)
		if achado != null:
			return achado
	return null

static func build_row(icon_tex: Texture2D, title: String, subtitle: String, action_text: String, action: Callable, disabled: bool = false) -> Array:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 12)
	var icon := TextureRect.new()
	icon.custom_minimum_size = Vector2(64, 64)
	icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	icon.texture = icon_tex
	row.add_child(icon)
	var info := VBoxContainer.new()
	info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	info.add_theme_constant_override("separation", 2)
	var title_lbl := Label.new()
	title_lbl.text = title
	title_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	title_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	info.add_child(title_lbl)
	if subtitle != "":
		var sub_lbl := Label.new()
		sub_lbl.text = subtitle
		sub_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		sub_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		sub_lbl.add_theme_font_size_override("font_size", 48)
		info.add_child(sub_lbl)
	row.add_child(info)
	var btn := Button.new()
	btn.text = action_text
	btn.custom_minimum_size = Vector2(240, 96)
	btn.disabled = disabled
	if action.is_valid():
		btn.pressed.connect(action)
	row.add_child(btn)
	return [row, btn]

static func _fit_container(root: Control, container: Control) -> void:
	var vp := root.get_viewport_rect().size
	var landscape := vp.x > vp.y
	var width: float
	var height: float
	if landscape:
		width = minf(vp.x * 0.48, 860.0)
		height = minf(vp.y * 0.86, 900.0)
	else:
		width = minf(vp.x * 0.84, 760.0)
		height = minf(vp.y * 0.86, 1500.0)
	container.anchor_left = 0.0
	container.anchor_right = 0.0
	container.anchor_top = 0.5
	container.anchor_bottom = 0.5
	var margin := 32.0
	container.offset_left = margin
	container.offset_right = margin + width
	container.offset_top = -height * 0.5
	container.offset_bottom = height * 0.5