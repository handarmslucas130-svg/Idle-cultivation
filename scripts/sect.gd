extends Control

@onready var bg: TextureRect = $BG
@onready var disciples_label: Label = $VBox/DisciplesLabel
@onready var passive_label: Label = $VBox/PassiveLabel
@onready var cost_label: Label = $VBox/CostLabel
@onready var hire_button: Button = $VBox/HireButton
@onready var beast_label: Label = $VBox/BeastLabel
@onready var capture_beast_button: Button = $VBox/CaptureBeastButton
@onready var guild_label: Label = $VBox/GuildLabel
@onready var join_guild_button: Button = $VBox/JoinGuildButton
@onready var upgrade_guild_button: Button = $VBox/UpgradeGuildButton
@onready var sect_upgrades_list: VBoxContainer = $VBox/SectUpgradesList
@onready var back_button: Button = $VBox/BackButton

func _ready() -> void:
	bg.texture = GameManager.load_image_texture("res://assets/images/sect_bg.jpg")
	back_button.pressed.connect(func(): ScreenStack.pop())
	UIHelper.apply_safe_area(self, $VBox)
	_style_button(back_button)
	_style_button(hire_button)
	_style_button(capture_beast_button)
	_style_button(join_guild_button)
	_style_button(upgrade_guild_button)
	hire_button.pressed.connect(_on_hire)
	capture_beast_button.pressed.connect(_on_capture_beast)
	join_guild_button.pressed.connect(_on_join_guild)
	upgrade_guild_button.pressed.connect(_on_upgrade_guild)
	GameManager.qi_changed.connect(func(_q): _refresh())
	GameManager.disciple_hired.connect(func(_id): _refresh())
	GameManager.upgrade_purchased.connect(func(_id): _refresh())
	_refresh()
	hire_button.grab_focus()

func _refresh() -> void:
	disciples_label.text = "Disciples: " + str(GameManager.disciples)
	beast_label.text = "Beasts: " + str(GameManager.beasts.size()) + " (x" + str(snapped(GameManager.beast_bonus, 0.01)) + ")"
	if GameManager.guild_level > 0:
		guild_label.text = "Guild Lv." + str(GameManager.guild_level) + " (x" + str(snapped(GameManager.guild_bonus, 0.01)) + ")"
	else:
		guild_label.text = "Guild: None"
	var rate := (GameManager.passive_rate * GameManager.disciples + GameManager.auto_click_rate) * GameManager.prestige_multiplier * GameManager.sect_multiplier
	passive_label.text = "Passive gain: " + str(snapped(rate, 0.01)) + " Qi/s"
	var cost := 50.0 * pow(1.4, GameManager.disciples)
	cost_label.text = "Hire cost: " + str(snapped(cost, 0.01))
	hire_button.disabled = GameManager.qi < cost
	capture_beast_button.disabled = not GameManager.can_capture_beast()
	join_guild_button.disabled = not GameManager.can_join_guild()
	join_guild_button.visible = GameManager.guild_level == 0
	upgrade_guild_button.disabled = not GameManager.can_upgrade_guild()
	upgrade_guild_button.visible = GameManager.guild_level > 0
	_build_sect_upgrades()

func _build_sect_upgrades() -> void:
	for c in sect_upgrades_list.get_children():
		c.queue_free()
	for id in ["sect_bonus"]:
		var u = GameManager.UPGRADES[id]
		var lvl = GameManager.upgrades[id]
		var cost = GameManager.upgrade_cost(id)
		var hb := HBoxContainer.new()
		var icon := TextureRect.new()
		icon.custom_minimum_size = Vector2(48, 48)
		icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		icon.texture = GameManager.load_image_texture("res://assets/images/up_sect.png")
		hb.add_child(icon)
		var name_lbl := Label.new()
		name_lbl.text = u["name"] + " Lv." + str(lvl) + "/" + str(u["max_level"])
		name_lbl.custom_minimum_size.x = 260
		hb.add_child(name_lbl)
		var cost_lbl := Label.new()
		cost_lbl.text = "Cost: " + str(snapped(cost, 0.01))
		cost_lbl.custom_minimum_size.x = 160
		hb.add_child(cost_lbl)
		var btn := Button.new()
		btn.text = "Buy"
		btn.disabled = not GameManager.can_upgrade(id)
		btn.pressed.connect(func(): _buy(id))
		_style_button(btn)
		hb.add_child(btn)
		sect_upgrades_list.add_child(hb)

func _buy(id: String) -> void:
	if GameManager.purchase_upgrade(id):
		AudioManager.play_success()
		if OS.has_feature("mobile"):
			Input.vibrate_handheld(40)
	else:
		AudioManager.play_error()
	_refresh()
	hire_button.grab_focus()

func _on_hire() -> void:
	GameManager.hire_disciple()
	AudioManager.play_success()
	if OS.has_feature("mobile"):
		Input.vibrate_handheld(40)
	_refresh()
	hire_button.grab_focus()

func _on_capture_beast() -> void:
	if GameManager.capture_beast():
		AudioManager.play_success()
		if OS.has_feature("mobile"):
			Input.vibrate_handheld(40)
	else:
		AudioManager.play_error()
	_refresh()
	hire_button.grab_focus()

func _on_join_guild() -> void:
	if GameManager.join_guild():
		AudioManager.play_success()
		if OS.has_feature("mobile"):
			Input.vibrate_handheld(40)
	else:
		AudioManager.play_error()
	_refresh()
	hire_button.grab_focus()

func _on_upgrade_guild() -> void:
	if GameManager.upgrade_guild():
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
