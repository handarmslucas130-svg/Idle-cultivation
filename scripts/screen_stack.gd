extends Node

var _stack: Array[String] = []

func push(scene_path: String) -> void:
	var current := ""
	if get_tree().current_scene != null:
		current = get_tree().current_scene.scene_file_path
	if current != "":
		_stack.append(current)
	get_tree().change_scene_to_file(scene_path)
	_play_music_for(scene_path)

func pop() -> void:
	if _stack.is_empty():
		get_tree().change_scene_to_file("res://scenes/main.tscn")
		_play_music_for("res://scenes/main.tscn")
		return
	var prev: String = _stack.pop_back()
	get_tree().change_scene_to_file(prev)
	_play_music_for(prev)

func _play_music_for(scene_path: String) -> void:
	var name := scene_path.get_file().get_basename()
	AudioManager.play_music(name + "_music")