extends Control

## Tela de reinos sem rolagem: os 14 reinos cabem na altura da tela.

const CURTO := {
	"Initial": "Ini", "Intermediate": "Int", "Final": "Fin", "Peak": "Peak",
}
const COR_ATUAL := Color(0.35, 0.9, 1.0)
const COR_NOME := Color(0.86, 0.9, 0.98)
const COR_DETALHE := Color(0.62, 0.7, 0.85)
const COR_ATUAL_DETALHE := Color(0.3, 0.78, 0.9)
const FONTE_TITULO := 52
const FONTE_MAX := 52
const FONTE_MIN := 28

@onready var bg: TextureRect = $BG
@onready var title: Label = $Margin/VBox/Title
@onready var list_container: VBoxContainer = $Margin/VBox/List
@onready var back_button: Button = $Margin/VBox/BackButton

func _ready() -> void:
	bg.texture = GameManager.load_image_texture("res://assets/images/realm_path_bg.jpg")
	back_button.pressed.connect(func(): ScreenStack.pop())
	UIHelper.style_button(back_button)
	back_button.grab_focus()
	title.add_theme_color_override("font_color", COR_NOME)
	title.add_theme_font_size_override("font_size", FONTE_TITULO)
	_ajustar_chrome()
	_refresh()
	_ajustar()
	resized.connect(_refazer)

## Reconstroi porque o numero de linhas por reino muda com a orientacao.
func _refazer() -> void:
	_ajustar_chrome()
	_refresh()
	_ajustar()

## Tela baixa gasta menos margem e titulo menor, para os 14 reinos caberem.
var _margem := 24.0

func _ajustar_chrome() -> void:
	var baixa := size.y < 1400.0
	_margem = 8.0 if baixa else 24.0
	var margem := int(_margem)
	for lado in ["margin_left", "margin_top", "margin_right", "margin_bottom"]:
		$Margin.add_theme_constant_override(lado, margem)
	title.add_theme_font_size_override("font_size", 28 if baixa else FONTE_TITULO)
	list_container.add_theme_constant_override("separation", 0 if baixa else 2)
	$Margin/VBox.add_theme_constant_override("separation", 2 if baixa else 8)
	back_button.custom_minimum_size.y = 88.0 if baixa else 96.0

func _compacto() -> bool:
	return size.x > size.y

func _refresh() -> void:
	for c in list_container.get_children():
		c.queue_free()
	for i in GameManager.REALMS.size():
		var r: Dictionary = GameManager.REALMS[i]
		var atual := i == GameManager.realm_index
		var item := VBoxContainer.new()
		item.add_theme_constant_override("separation", 2)
		var nome_cor := COR_ATUAL if atual else COR_NOME
		var det_cor := COR_ATUAL_DETALHE if atual else COR_DETALHE
		var prefixo := ">> " if atual else "   "
		if _compacto():
			var linha := Label.new()
			linha.text = prefixo + str(r["name"]) + " - " + _detalhe(r)
			linha.clip_text = true
			linha.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
			linha.add_theme_color_override("font_color", nome_cor)
			item.add_child(linha)
		else:
			var nome := Label.new()
			nome.text = prefixo + str(r["name"])
			nome.clip_text = true
			nome.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
			nome.add_theme_color_override("font_color", nome_cor)
			item.add_child(nome)
			var detalhe := Label.new()
			detalhe.text = _detalhe(r)
			detalhe.clip_text = true
			detalhe.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
			detalhe.add_theme_color_override("font_color", det_cor)
			item.add_child(detalhe)
		list_container.add_child(item)

func _detalhe(r: Dictionary) -> String:
	var partes := ["Lv." + str(r["max_level"])]
	var stages: Array = r["stages"]
	if not stages.is_empty():
		var siglas: Array[String] = []
		for s in stages:
			siglas.append(str(CURTO.get(str(s), str(s))))
		partes.append("/".join(siglas))
	partes.append("BT " + _custo(float(r["breakthrough_cost"])))
	return " - ".join(partes)

func _custo(valor: float) -> String:
	if valor >= 1000000.0:
		return String.num_scientific(valor)
	return str(int(round(valor)))

## Escolhe a fonte que faz as 14 linhas caberem na altura livre da tela.
func _ajustar() -> void:
	if list_container == null or list_container.get_child_count() == 0:
		return
	var livre := _altura_livre()
	if livre <= 0.0:
		return
	var fonte := FONTE_MAX
	while fonte > FONTE_MIN:
		_aplicar_fonte(fonte, maxi(FONTE_MIN, fonte - 6))
		if list_container.get_combined_minimum_size().y <= livre + 0.5:
			return
		fonte -= 2
	_aplicar_fonte(FONTE_MIN, FONTE_MIN)

func _altura_livre() -> float:
	var separacoes: float = float($Margin/VBox.get_theme_constant("separation")) * 2.0
	return size.y - _margem * 2.0 - separacoes - title.get_combined_minimum_size().y - back_button.get_combined_minimum_size().y

func _aplicar_fonte(fonte_nome: int, fonte_detalhe: int) -> void:
	for item in list_container.get_children():
		var nome := item.get_child(0) as Label
		nome.add_theme_font_size_override("font_size", fonte_nome)
		if item.get_child_count() > 1:
			(item.get_child(1) as Label).add_theme_font_size_override("font_size", fonte_detalhe)
