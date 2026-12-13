extends Control

@onready var bg: TextureRect = $BG
@onready var title_lbl: Label = $Scroll/VBox/Title
@onready var list_container: VBoxContainer = $Scroll/VBox/List
@onready var back_button: Button = $Scroll/VBox/BackButton

var _zones := [
	{"id": "none", "name": "ZONE_NONE", "desc": "ZONE_NONE_DESC"},
	{"id": "spring", "name": "ZONE_SPRING", "desc": "ZONE_SPRING_DESC"},
	{"id": "peak", "name": "ZONE_PEAK", "desc": "ZONE_PEAK_DESC"},
	{"id": "forest", "name": "ZONE_FOREST", "desc": "ZONE_FOREST_DESC"},
]

func _ready() -> void:
	bg.texture = GameManager.load_image_texture("res://assets/images/bg_mechanics.png")
	UIHelper.apply_safe_area(self, $Scroll)
	modulate.a = 0.0
	var tw := create_tween()
	tw.tween_property(self, "modulate:a", 1.0, 0.25)
	back_button.pressed.connect(func():
		AudioManager.play_click()
		ScreenStack.pop())
	UIHelper.style_button(back_button)
	back_button.grab_focus()
	GameManager.qi_changed.connect(func(_q): _refresh())
	_refresh()

func _refresh() -> void:
	title_lbl.text = tr("SCREEN_ZONES")
	for c in list_container.get_children():
		c.queue_free()
	for z in _zones:
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 16)
		var info := VBoxContainer.new()
		info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var name_lbl := Label.new()
		name_lbl.text = tr(z["name"])
		info.add_child(name_lbl)
		var desc_lbl := Label.new()
		desc_lbl.text = tr(z["desc"])
		desc_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		info.add_child(desc_lbl)
		row.add_child(info)
		var btn := Button.new()
		btn.text = tr("BTN_SELECT") if GameManager.current_zone != z["id"] else tr("LABEL_SELECTED")
		btn.disabled = GameManager.current_zone == z["id"]
		btn.pressed.connect(func(): _select(z["id"]))
		UIHelper.style_button(btn)
		row.add_child(btn)
		list_container.add_child(row)
	UIHelper.focus_first_button(list_container)

func _select(id: String) -> void:
	GameManager.current_zone = id
	AudioManager.play_success()
	_refresh()