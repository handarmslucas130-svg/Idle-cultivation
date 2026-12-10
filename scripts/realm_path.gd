extends Control

@onready var bg: TextureRect = $BG
@onready var list_container: VBoxContainer = $VBox/List
@onready var back_button: Button = $VBox/BackButton

func _ready() -> void:
	bg.texture = GameManager.load_image_texture("res://assets/images/realm_path_bg.jpg")
	back_button.pressed.connect(func(): ScreenStack.pop())
	UIHelper.apply_safe_area(self, $VBox)
	_style_button(back_button)
	back_button.grab_focus()
	_refresh()

func _refresh() -> void:
	for c in list_container.get_children():
		c.queue_free()
	for i in GameManager.REALMS.size():
		var r = GameManager.REALMS[i]
		var hb := HBoxContainer.new()
		var lbl := Label.new()
		var marker := ">> " if i == GameManager.realm_index else "   "
		lbl.text = marker + r["name"] + " (Lv." + str(r["max_level"]) + ")"
		lbl.custom_minimum_size.x = 280
		hb.add_child(lbl)
		var cost_lbl := Label.new()
		cost_lbl.text = "BT: " + str(snapped(r["breakthrough_cost"], 0.01))
		cost_lbl.custom_minimum_size.x = 160
		hb.add_child(cost_lbl)
		list_container.add_child(hb)
func _style_button(b: Button) -> void:
	var tex := GameManager.load_image_texture("res://assets/images/button_base.jpg")
	if tex == null:
		return
	var normal := StyleBoxTexture.new()
	normal.texture = tex
	var hover := StyleBoxTexture.new()
	hover.texture = tex
	hover.modulate_color = Color(1.1, 1.1, 1.1)
	var pressed := StyleBoxTexture.new()
	pressed.texture = tex
	pressed.modulate_color = Color(0.8, 0.8, 0.8)
	b.add_theme_stylebox_override("normal", normal)
	b.add_theme_stylebox_override("hover", hover)
	b.add_theme_stylebox_override("pressed", pressed)
	b.add_theme_constant_override("icon_max_width", 24)
