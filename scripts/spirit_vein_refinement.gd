extends Control

@onready var bg: TextureRect = $BG
@onready var title_lbl: Label = $Scroll/VBox/Title
@onready var info_lbl: Label = $Scroll/VBox/Info
@onready var action_button: Button = $Scroll/VBox/ActionButton
@onready var back_button: Button = $Scroll/VBox/BackButton

func _ready() -> void:
	bg.texture = GameManager.load_image_texture("res://assets/images/bg_mechanics.png")
	UIHelper.apply_safe_area(self, $Scroll)
	modulate.a = 0.0
	var tw := create_tween()
	tw.tween_property(self, "modulate:a", 1.0, 0.25)
	action_button.pressed.connect(func():
		if GameManager.refine_spirit_vein():
			AudioManager.play_success()
		else:
			AudioManager.play_error()
		_refresh())
	back_button.pressed.connect(func():
		AudioManager.play_click()
		ScreenStack.pop())
	UIHelper.style_button(action_button)
	UIHelper.style_button(back_button)
	back_button.grab_focus()
	GameManager.qi_changed.connect(func(_q): _refresh())
	GameManager.mastery_changed.connect(func(): _refresh())
	_refresh()

func _refresh() -> void:
	title_lbl.text = tr("SCREEN_SPIRIT_VEIN_REFINEMENT")
	info_lbl.text = tr("LABEL_SPIRIT_VEIN_REFINEMENT") % [GameManager.spirit_vein_refinement_level, 1.0 + 0.03 * float(GameManager.spirit_vein_refinement_level)]
	action_button.text = tr("BTN_SPIRIT_VEIN_REFINEMENT") + " (4 Stones)"
	action_button.disabled = not GameManager.can_refine_spirit_vein()