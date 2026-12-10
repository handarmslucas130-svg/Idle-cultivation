extends Node

var _stack: Array[String] = []

func push(scene_path: String) -> void:
	var current := ""
	if get_tree().current_scene != null:
		current = get_tree().current_scene.scene_file_path
	if current != "":
		_stack.append(current)
	get_tree().change_scene_to_file(scene_path)

func pop() -> void:
	if _stack.is_empty():
		get_tree().change_scene_to_file("res://scenes/main.tscn")
		return
	var prev: String = _stack.pop_back()
	get_tree().change_scene_to_file(prev)