extends Control


@onready var bg: TextureRect = $BG
@onready var list_container: VBoxContainer = $Scroll/VBox/List
@onready var back_button: Button = $Scroll/VBox/BackButton

func _ready() -> void:
	bg.texture = GameManager.load_image_texture("res://assets/images/realm_path_bg.jpg")
	back_button.pressed.connect(func(): ScreenStack.pop())
	UIHelper.apply_safe_area(self, $Scroll)
	UIHelper.style_button(back_button)
	back_button.grab_focus()
	_refresh()

func _refresh() -> void:
	for c in list_container.get_children():
		c.queue_free()
	for i in GameManager.REALMS.size():
		var r = GameManager.REALMS[i]
		var marker := ">> " if i == GameManager.realm_index else "   "
		var stages: Array = r["stages"]
		var item := VBoxContainer.new()
		item.add_theme_constant_override("separation", 2)
		var nome := Label.new()
		nome.text = marker + r["name"]
		nome.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		nome.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		item.add_child(nome)
		var detalhe := Label.new()
		var partes := ["Lv." + str(r["max_level"])]
		if not stages.is_empty():
			partes.append("/".join(stages))
		partes.append("BT " + str(snapped(r["breakthrough_cost"], 0.01)))
		detalhe.text = " - ".join(partes)
		detalhe.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		detalhe.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		detalhe.add_theme_font_size_override("font_size", 48)
		item.add_child(detalhe)
		list_container.add_child(item)
