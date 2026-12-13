extends Control

@onready var bg: TextureRect = $BG
@onready var mats_lbl: Label = $Scroll/VBox/Mats
@onready var list_container: VBoxContainer = $Scroll/VBox/List
@onready var back_button: Button = $Scroll/VBox/BackButton

var _mat_labels: Dictionary = {}

func _ready() -> void:
	bg.texture = GameManager.load_image_texture("res://assets/images/pill_craft_bg.jpg")
	UIHelper.apply_safe_area(self, $Scroll)
	modulate.a = 0.0
	var tw := create_tween()
	tw.tween_property(self, "modulate:a", 1.0, 0.25)
	back_button.pressed.connect(func(): ScreenStack.pop())
	back_button.pressed.connect(func(): AudioManager.play_click())
	_style_button(back_button)
	back_button.grab_focus()
	var mats_row := HBoxContainer.new()
	mats_row.alignment = BoxContainer.ALIGNMENT_CENTER
	mats_row.add_theme_constant_override("separation", 8)
	for pair in [{"key":"herb","icon":"mat_herb.png"},{"key":"stone","icon":"mat_stone.png"},{"key":"essence","icon":"mat_essence.png"}]:
		var box := HBoxContainer.new()
		var ic := TextureRect.new()
		ic.custom_minimum_size = Vector2(32, 32)
		ic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		ic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		ic.texture = GameManager.load_image_texture(GameManager.icon_path(pair["key"]))
		box.add_child(ic)
		var lbl := Label.new()
		lbl.text = "0"
		box.add_child(lbl)
		_mat_labels[pair["key"]] = lbl
		mats_row.add_child(box)
	$Scroll/VBox.add_child(mats_row)
	$Scroll/VBox.move_child(mats_row, 2)
	GameManager.qi_changed.connect(func(_q): _refresh())
	_refresh()
	back_button.grab_focus()

func _refresh() -> void:
	mats_lbl.text = "Herb: %d  Stone: %d  Essence: %d" % [GameManager.materials.get("herb",0), GameManager.materials.get("stone",0), GameManager.materials.get("essence",0)]
	if _mat_labels.has("herb"):
		_mat_labels["herb"].text = str(GameManager.materials.get("herb",0))
	if _mat_labels.has("stone"):
		_mat_labels["stone"].text = str(GameManager.materials.get("stone",0))
	if _mat_labels.has("essence"):
		_mat_labels["essence"].text = str(GameManager.materials.get("essence",0))
	for c in list_container.get_children():
		c.queue_free()
	for id in GameManager.PILL_RECIPES:
		var recipe = GameManager.PILL_RECIPES[id]
		var hb := HBoxContainer.new()
		hb.add_theme_constant_override("separation", 16)
		var icon := TextureRect.new()
		icon.custom_minimum_size = Vector2(96, 96)
		icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		icon.texture = GameManager.load_image_texture(GameManager.icon_path(id))
		hb.add_child(icon)
		var info := VBoxContainer.new()
		info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var name_lbl := Label.new()
		name_lbl.text = recipe["name"] + " (x%d)" % GameManager.pills.get(id,0)
		name_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		name_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		info.add_child(name_lbl)
		var mats: Dictionary = recipe["materials"]
		var mat_lbl := Label.new()
		var parts := []
		for m in mats:
			parts.append("%s:%d" % [m, mats[m]])
		mat_lbl.text = "Needs: " + ", ".join(parts)
		mat_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		mat_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		info.add_child(mat_lbl)
		hb.add_child(info)
		var actions := VBoxContainer.new()
		actions.add_theme_constant_override("separation", 8)
		var btn := Button.new()
		btn.text = "Craft"
		btn.custom_minimum_size = Vector2(200, 96)
		btn.pressed.connect(func(): _craft(id))
		_style_button(btn)
		actions.add_child(btn)
		var use_btn := Button.new()
		use_btn.text = "Use"
		use_btn.custom_minimum_size = Vector2(200, 96)
		use_btn.disabled = GameManager.pills.get(id,0) <= 0
		use_btn.pressed.connect(func(): _use(id))
		_style_button(use_btn)
		actions.add_child(use_btn)
		hb.add_child(actions)
		list_container.add_child(hb)

func _craft(id: String) -> void:
	if GameManager.craft_pill(id):
		AudioManager.play_success()
		if OS.has_feature("mobile"):
			Input.vibrate_handheld(40)
	else:
		AudioManager.play_error()
	_refresh()

func _use(id: String) -> void:
	if GameManager.use_pill(id):
		AudioManager.play_success()
		if OS.has_feature("mobile"):
			Input.vibrate_handheld(40)
	else:
		AudioManager.play_error()
	_refresh()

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