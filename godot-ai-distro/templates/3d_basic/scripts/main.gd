extends Node3D

func _ready() -> void:
	print("Jogo 3D iniciado!")
	if has_node("/root/AIHelper"):
		var ai = get_node("/root/AIHelper")
		ai.ask("Gere um nome para um jogo 3D de aventura", func(response: String):
			print("IA sugere: ", response)
		)