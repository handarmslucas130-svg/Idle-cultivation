extends Control

@onready var bg: TextureRect = $BG
@onready var title_lbl: Label = $Scroll/VBox/Title
@onready var list_container: VBoxContainer = $Scroll/VBox/List
@onready var back_button: Button = $Scroll/VBox/BackButton

var _prev_realm: int = 0
var _prev_bt: int = 0
var _prev_pr: int = 0
var _row_realm: Label
var _row_bt: Label
var _row_pr: Label

func _ready() -> void:
	bg.texture = GameManager.load_image_texture("res://assets/images/bg_mechanics.png")
	title_lbl.text = tr("SCREEN_MASTERY")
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
	GameManager.mastery_changed.connect(func(): _refresh())
	_prev_realm = GameManager.max_realm_reached
	_prev_bt = GameManager.breakthrough_mastery
	_prev_pr = GameManager.prestige_count
	_refresh()

func _refresh() -> void:
	for c in list_container.get_children():
		c.queue_free()
	var realm_m := 1.0 + 0.05 * float(GameManager.max_realm_reached)
	_row_realm = Label.new()
	_row_realm.text = tr("LABEL_REALM_MASTERY") % [GameManager.max_realm_reached, realm_m]
	list_container.add_child(_row_realm)
	var bt_m := 1.0 + 0.05 * float(GameManager.breakthrough_mastery)
	_row_bt = Label.new()
	_row_bt.text = tr("LABEL_BREAKTHROUGH_MASTERY") % [GameManager.breakthrough_mastery, bt_m]
	list_container.add_child(_row_bt)
	var pr_m := 1.0 + 0.05 * float(GameManager.prestige_count)
	_row_pr = Label.new()
	_row_pr.text = tr("LABEL_PRESTIGE_MASTERY") % [GameManager.prestige_count, pr_m]
	list_container.add_child(_row_pr)
	# animate on unlock
	if GameManager.max_realm_reached > _prev_realm:
		_pulse(_row_realm)
	if GameManager.breakthrough_mastery > _prev_bt:
		_pulse(_row_bt)
	if GameManager.prestige_count > _prev_pr:
		_pulse(_row_pr)
	_prev_realm = GameManager.max_realm_reached
	_prev_bt = GameManager.breakthrough_mastery
	_prev_pr = GameManager.prestige_count

func _pulse(lbl: Label) -> void:
	if lbl == null:
		return
	lbl.pivot_offset = lbl.size * 0.5
	var tw := create_tween()
	tw.tween_property(lbl, "scale", Vector2(1.3, 1.3), 0.15)
	tw.tween_property(lbl, "scale", Vector2(1.0, 1.0), 0.15)