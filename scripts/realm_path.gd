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
		var detalhe := "Lv." + str(r["max_level"])
		if not stages.is_empty():
			detalhe += " - " + "/".join(stages)
		var lbl := Label.new()
		lbl.text = marker + r["name"] + " (" + detalhe + ")\nBT: " + str(snapped(r["breakthrough_cost"], 0.01))
		lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		list_container.add_child(lbl)
