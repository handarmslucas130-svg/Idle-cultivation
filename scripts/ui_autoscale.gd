extends Node

const MIN_BUTTON_HEIGHT := 96.0
## Único dono do tamanho do ícone. Nenhuma tela define icon_max_width.
const ICON_MAX_WIDTH := 48

func _ready() -> void:
	get_tree().node_added.connect(_on_node_added)
	call_deferred("_apply_existing")

func _on_node_added(node: Node) -> void:
	if _is_common_button(node):
		_apply(node)

func _apply(button: Button) -> void:
	button.custom_minimum_size.y = maxf(button.custom_minimum_size.y, MIN_BUTTON_HEIGHT)
	button.add_theme_constant_override("icon_max_width", ICON_MAX_WIDTH)

func _apply_existing() -> void:
	_walk(get_tree().root)

func _walk(node: Node) -> void:
	for child in node.get_children():
		if _is_common_button(child):
			_apply(child)
		_walk(child)

func _is_common_button(node: Node) -> bool:
	return node is Button and not node is CheckBox and not node is OptionButton