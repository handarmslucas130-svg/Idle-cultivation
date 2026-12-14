extends Control

@onready var bg: TextureRect = $BG
@onready var title_lbl: Label = $Scroll/VBox/Title
@onready var info_lbl: Label = $Scroll/VBox/Info
@onready var action_button: Button = $Scroll/VBox/ActionButton
@onready var back_button: Button = $Scroll/VBox/BackButton

var _tick := 0.0

func _ready() -> void:
	bg.texture = GameManager.load_image_texture("res://assets/images/bg_mechanics.png")
	UIHelper.apply_safe_area(self, $Scroll)
	modulate.a = 0.0
	var tw := create_tween()
	tw.tween_property(self, "modulate:a", 1.0, 0.25)
	action_button.pressed.connect(func():
		var ok := false
		if GameManager.reliquary_stored > 0.0:
			ok = GameManager.withdraw_reliquary()
		else:
			ok = GameManager.store_reliquary_qi()
		if ok:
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

func _process(delta: float) -> void:
	if GameManager.reliquary_stored <= 0.0:
		return
	_tick += delta
	if _tick >= 0.5:
		_tick = 0.0
		_refresh()

func _refresh() -> void:
	title_lbl.text = tr("SCREEN_QI_RELIQUARY")
	var stored := GameManager.reliquary_stored
	if stored <= 0.0:
		info_lbl.text = tr("LABEL_QI_RELIQUARY_EMPTY")
		action_button.text = tr("BTN_QI_RELIQUARY_STORE")
		action_button.disabled = not GameManager.can_store_reliquary_qi()
	elif GameManager.can_withdraw_reliquary():
		info_lbl.text = tr("LABEL_QI_RELIQUARY_READY") % [stored, GameManager.reliquary_payout()]
		action_button.text = tr("BTN_QI_RELIQUARY_WITHDRAW")
		action_button.disabled = false
	else:
		info_lbl.text = tr("LABEL_QI_RELIQUARY_WAIT") % [stored, GameManager.reliquary_seconds_left()]
		action_button.text = tr("BTN_QI_RELIQUARY_WAIT")
		action_button.disabled = true