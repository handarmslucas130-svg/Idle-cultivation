extends Control

@onready var bg: TextureRect = $BG
@onready var title_lbl: Label = $Scroll/VBox/Title
@onready var info_lbl: Label = $Scroll/VBox/Info
@onready var list_container: VBoxContainer = $Scroll/VBox/List
@onready var back_button: Button = $Scroll/VBox/BackButton

const VEINS := ["spring", "peak", "valley"]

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
	GameManager.mastery_changed.connect(func(): _refresh())
	_refresh()

func _refresh() -> void:
	title_lbl.text = tr("SCREEN_SPIRIT_VEIN")
	if GameManager.spirit_vein != "none":
		info_lbl.text = tr("LABEL_SPIRIT_VEIN_CURRENT") % GameManager.spirit_vein
	else:
		info_lbl.text = tr("LABEL_SPIRIT_VEIN_CHOOSE")
	for c in list_container.get_children():
		c.queue_free()
	if GameManager.spirit_vein != "none":
		return
	for vein_id in VEINS:
		var btn := Button.new()
		btn.text = tr("BTN_VEIN_" + vein_id.to_upper())
		btn.custom_minimum_size = Vector2(0, 60)
		btn.pressed.connect(func():
			if GameManager.choose_spirit_vein(vein_id):
				AudioManager.play_success()
			else:
				AudioManager.play_error()
			_refresh())
		UIHelper.style_button(btn)
		list_container.add_child(btn)