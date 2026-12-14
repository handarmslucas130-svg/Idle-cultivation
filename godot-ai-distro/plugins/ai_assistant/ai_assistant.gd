@tool
extends EditorPlugin

const DOCK_SCENE = preload("res://addons/ai_assistant/ai_dock.tscn")

var dock: Control

func _enter_tree() -> void:
	var base = get_editor_interface().get_base_control()
	dock = DOCK_SCENE.instantiate()
	add_control_to_dock(DOCK_SLOT_RIGHT_UL, dock)
	print("AI Assistant plugin loaded")

func _exit_tree() -> void:
	if dock:
		remove_control_from_docks(dock)
		dock.queue_free()
		dock = null
