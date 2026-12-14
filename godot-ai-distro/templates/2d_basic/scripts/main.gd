extends Node2D

func _ready() -> void:
	print("Jogo 2D iniciado!")
	# IA: exemplo de uso do helper de IA
	if has_node("/root/AIHelper"):
		var ai = get_node("/root/AIHelper")
		ai.ask("Gere um nome para um jogo 2D de aventura", func(response: String):
			print("IA sugere: ", response)
		)
