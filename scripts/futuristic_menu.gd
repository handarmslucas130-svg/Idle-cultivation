extends Control
class_name FuturisticMenu

const NEON_BLUE := Color(0.1, 0.7, 1.0)
const NEON_PURPLE := Color(0.7, 0.2, 1.0)
const PANEL_BG := Color(0.05, 0.08, 0.18, 0.85)

var grid: GridContainer

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	if grid == null:
		grid = GridContainer.new()
		grid.columns = 2
		add_child(grid)
	_apply_panel_style()

func build(entries: Array) -> void:
	for child in grid.get_children():
		child.queue_free()
	for entry in entries:
		var b := Button.new()
		b.text = str(entry.get("label", "Action"))
		b.custom_minimum_size = Vector2(220, 72)
		b.icon = entry.get("icon", null)
		b.pressed.connect(Callable(entry.get("callback", Callable())))
		style_button(b)
		grid.add_child(b)

func _apply_panel_style() -> void:
	var sb := StyleBoxFlat.new()
	sb.bg_color = PANEL_BG
	sb.border_color = NEON_BLUE
	sb.set_border_width_all(2)
	sb.set_corner_radius_all(12)
	sb.shadow_color = NEON_PURPLE
	sb.shadow_size = 8
	add_theme_stylebox_override("panel", sb)

func style_button(b: Button) -> void:
	var normal := StyleBoxFlat.new()
	normal.bg_color = Color(0.08, 0.12, 0.25, 0.9)
	normal.border_color = NEON_BLUE
	normal.set_border_width_all(2)
	normal.set_corner_radius_all(10)
	var hover := normal.duplicate()
	hover.bg_color = Color(0.12, 0.18, 0.35, 0.95)
	hover.border_color = NEON_PURPLE
	var pressed := normal.duplicate()
	pressed.bg_color = Color(0.05, 0.08, 0.18, 0.9)
	b.add_theme_stylebox_override("normal", normal)
	b.add_theme_stylebox_override("hover", hover)
	b.add_theme_stylebox_override("pressed", pressed)
	b.add_theme_color_override("font_color", Color(0.85, 0.95, 1.0))
	b.add_theme_constant_override("icon_max_width", 60)