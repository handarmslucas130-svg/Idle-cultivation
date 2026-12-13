extends Control

@onready var bg: TextureRect = $BG
@onready var title_lbl: Label = $Scroll/VBox/Title
@onready var chart_box: HBoxContainer = $Scroll/VBox/ChartBox
@onready var back_button: Button = $Scroll/VBox/BackButton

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
	_refresh()

func _refresh() -> void:
	title_lbl.text = tr("SCREEN_PROGRESS_CHART")
	for c in chart_box.get_children():
		c.queue_free()
	if GameManager.qi_history.is_empty():
		var lbl := Label.new()
		lbl.text = tr("LABEL_NO_DATA")
		chart_box.add_child(lbl)
		return
	var maxv: float = 1.0
	for v in GameManager.qi_history:
		maxv = max(maxv, float(v))
	for v in GameManager.qi_history:
		var bar := ColorRect.new()
		bar.color = Color(0.4, 0.8, 1.0)
		var h: float = (float(v) / maxv) * 160.0
		bar.custom_minimum_size = Vector2(14, max(h, 4.0))
		chart_box.add_child(bar)