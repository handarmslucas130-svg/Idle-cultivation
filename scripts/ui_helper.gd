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

static func style_button(b: Button) -> void:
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

static func focus_first_button(container: Node) -> void:
	for no in container.get_children():
		var achado := _first_button(no)
		if achado != null:
			achado.grab_focus()
			return

static func _first_button(no: Node) -> Button:
	if no is Button:
		return no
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