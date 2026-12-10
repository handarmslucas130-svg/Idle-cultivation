class_name UIHelper
extends RefCounted

static func apply_safe_area(root: Control, container: Control) -> void:
	container.add_theme_constant_override("separation", 12)
	if not OS.has_feature("mobile"):
		return
	var safe := Rect2(DisplayServer.get_display_safe_area())
	var win := Rect2(Rect2i(DisplayServer.window_get_position(), DisplayServer.window_get_size()))
	var inner := safe.intersection(win)
	var to_ui := root.get_viewport_rect().size / win.size
	container.offset_left = int((inner.position.x - win.position.x) * to_ui.x)
	container.offset_top = int((inner.position.y - win.position.y) * to_ui.y)
	container.offset_right = -int((win.end.x - inner.end.x) * to_ui.x)
	container.offset_bottom = -int((win.end.y - inner.end.y) * to_ui.y)