extends SceneTree
## Mede o enquadramento das telas sem GPU.
##
## Instancia cada tela em várias resoluções e procura: controle fora da tela,
## tamanho zero, texto maior que o próprio retângulo, alvo de toque pequeno e
## fonte pequena. Conteúdo dentro de ScrollContainer é ignorado nesses dois
## primeiros testes, porque rolar é o comportamento correto.
##
## Uso: godot --headless --path . --script res://tools/layout_audit.gd
##      godot --headless --path . --script res://tools/layout_audit.gd -- --size=1920x1080

## Retrato, paisagem e aparelho pequeno. O jogo gira a tela.
const TAMANHOS := [Vector2i(1080, 1920), Vector2i(1920, 1080), Vector2i(720, 1280)]
const TOQUE_MIN := 88.0
const FONTE_MIN := 28

const TELAS := [
	"res://scenes/main.tscn",
	"res://scenes/sect.tscn",
	"res://scenes/upgrades.tscn",
	"res://scenes/shop.tscn",
	"res://scenes/dungeon.tscn",
	"res://scenes/library.tscn",
	"res://scenes/mentor.tscn",
	"res://scenes/monster_capture.tscn",
	"res://scenes/pill_craft.tscn",
	"res://scenes/realm_path.tscn",
	"res://scenes/settings.tscn",
]

var tela := Rect2(0, 0, 1080, 1920)
var total_falhas := 0
var controles := 0

func _initialize() -> void:
	await process_frame
	var tamanhos := _tamanhos_do_argumento()
	# Sem isso o stretch do projeto transforma 1920x1080 em 3413x1920 de tela virtual
	# e a medida deixa de ser em pixel de tela.
	get_root().content_scale_mode = Window.CONTENT_SCALE_MODE_DISABLED
	for tamanho in tamanhos:
		tela = Rect2(0, 0, tamanho.x, tamanho.y)
		get_root().size = tamanho
		await process_frame
		await process_frame
		print("=== viewport %dx%d" % [tamanho.x, tamanho.y])
		for caminho in TELAS:
			if not ResourceLoader.exists(caminho):
				print("[pular] %s nao existe" % caminho)
				continue
			await auditar(caminho)
	print("TOTAL_FALHAS=%d" % total_falhas)
	quit(0 if total_falhas == 0 else 1)

func _tamanhos_do_argumento() -> Array:
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--size="):
			var partes := arg.trim_prefix("--size=").split("x")
			if partes.size() == 2:
				return [Vector2i(int(partes[0]), int(partes[1]))]
	return TAMANHOS

func auditar(caminho: String) -> void:
	var cena: PackedScene = load(caminho)
	if cena == null:
		print("[erro] nao carregou %s" % caminho)
		total_falhas += 1
		return
	var raiz: Node = cena.instantiate()
	get_root().add_child(raiz)
	await process_frame
	await process_frame

	controles = 0
	var achados: Array[String] = []
	_medir(raiz, achados, false)
	print("--- %s | %dx%d | controles=%d | falhas=%d" % [
		caminho.get_file(), int(tela.size.x), int(tela.size.y), controles, achados.size()])
	for linha in achados:
		print("    ", linha)
	total_falhas += achados.size()
	raiz.queue_free()
	await process_frame

func _medir(no: Node, achados: Array[String], em_rolagem: bool) -> void:
	if no is ScrollContainer:
		em_rolagem = true
	if no is Control and no.is_visible_in_tree():
		controles += 1
		var c: Control = no
		var r := c.get_global_rect()
		var nome := String(c.get_path())

		if r.size.x <= 1.0 or r.size.y <= 1.0:
			achados.append("TAMANHO_ZERO %s" % nome)
		elif not em_rolagem:
			if not tela.encloses(r):
				achados.append("FORA_DA_TELA %s %s" % [nome, _fmt(r)])
			var pai := c.get_parent()
			if pai is Control and not pai is ScrollContainer:
				var rp: Control = pai
				var rrp := rp.get_global_rect()
				if rrp.size.x > 1.0 and rrp.size.y > 1.0 and not rrp.encloses(r):
					achados.append("VAZA_DO_PAI %s %s > %s" % [nome, _fmt(r), _fmt(rrp)])

		if c is BaseButton and not c is CheckBox:
			if r.size.x < TOQUE_MIN or r.size.y < TOQUE_MIN:
				achados.append("TOQUE_PEQUENO %s %s" % [nome, _fmt(r)])

		if c is Label or c is Button:
			var fonte := c.get_theme_font_size("font_size")
			if fonte < FONTE_MIN:
				achados.append("FONTE_PEQUENA %s %d" % [nome, fonte])
			var minimo := c.get_combined_minimum_size()
			if minimo.x > r.size.x + 1.0 or minimo.y > r.size.y + 1.0:
				achados.append("TEXTO_CORTADO %s precisa %.0fx%.0f tem %.0fx%.0f" % [
					nome, minimo.x, minimo.y, r.size.x, r.size.y])

	for filho in no.get_children():
		_medir(filho, achados, em_rolagem)

func _fmt(r: Rect2) -> String:
	return "(%.0f,%.0f %.0fx%.0f)" % [r.position.x, r.position.y, r.size.x, r.size.y]
