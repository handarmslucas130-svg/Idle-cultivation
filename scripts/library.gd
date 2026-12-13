extends Control


@onready var bg: TextureRect = $BG
@onready var list_container: VBoxContainer = $Scroll/VBox/List
@onready var back_button: Button = $Scroll/VBox/BackButton

func _ready() -> void:
	bg.texture = GameManager.load_image_texture("res://assets/images/library_bg.jpg")
	UIHelper.apply_safe_area(self, $Scroll)
	back_button.pressed.connect(func(): ScreenStack.pop())
	UIHelper.style_button(back_button)
	back_button.grab_focus()
	GameManager.qi_changed.connect(func(_q): _refresh())
	_refresh()

func _refresh() -> void:
	for c in list_container.get_children():
		c.queue_free()
	for id in GameManager.TECHNIQUES:
		var tech = GameManager.TECHNIQUES[id]
		var learned = GameManager.learned_techniques.has(id)
		var row_data := UIHelper.build_row(
			GameManager.load_image_texture(GameManager.icon_path(id)),
			tech["name"] + (" (Learned)" if learned else ""),
			"Cost: " + str(tech["cost"]),
			"Learned" if learned else "Learn",
			func(): _learn(id),
			learned or GameManager.qi < float(tech["cost"])
		)
		UIHelper.style_button(row_data[1])
		list_container.add_child(row_data[0])
	UIHelper.focus_first_button.call_deferred(list_container)

func _learn(id: String) -> void:
	GameManager.learn_technique(id)
	_refresh()

