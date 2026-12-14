@tool
extends EditorPlugin

var DOCK_SCENE: PackedScene
var dock: Control
var ai_button: Button
var ai_menu: PopupMenu
var _toolbar_added: bool = false
var _tools_menu_added: bool = false
var _top_menu_added: bool = false

func _enter_tree() -> void:
	# Carrega a cena do dock em tempo de execucao para nao quebrar silenciosamente
	# se o arquivo estiver ausente.
	DOCK_SCENE = load("res://addons/ai_assistant/ai_dock.tscn")
	if DOCK_SCENE == null:
		push_error("AI Assistant: nao foi possivel carregar res://addons/ai_assistant/ai_dock.tscn. Verifique se a pasta addons/ai_assistant existe.")
		print("AI Assistant plugin FAILED to load dock scene")
		return
	dock = DOCK_SCENE.instantiate()
	if dock == null:
		push_error("AI Assistant: falha ao instanciar ai_dock.tscn")
		print("AI Assistant plugin FAILED to instantiate dock")
		return
	add_control_to_dock(DOCK_SLOT_RIGHT_UL, dock)
	print("AI Assistant plugin loaded")

	# Botao na barra de ferramentas principal
	ai_button = Button.new()
	ai_button.text = "AI"
	ai_button.tooltip_text = "Abrir assistente de IA"
	ai_button.pressed.connect(_show_dock)
	add_control_to_container(CONTAINER_TOOLBAR, ai_button)
	_toolbar_added = true
	print("AI Assistant: toolbar button ADDED")

	# Item no menu Ferramentas
	add_tool_menu_item("AI Assistant", _show_dock)
	_tools_menu_added = true
	print("AI Assistant: Tools menu item ADDED")

	# Menu de topo ao lado de Ajuda (melhor esforco)
	_add_top_menu()

func _exit_tree() -> void:
	if dock:
		remove_control_from_docks(dock)
		dock.queue_free()
		dock = null
	if ai_button:
		remove_control_from_container(CONTAINER_TOOLBAR, ai_button)
		ai_button.queue_free()
		ai_button = null
		_toolbar_added = false
	remove_tool_menu_item("AI Assistant")
	_tools_menu_added = false
	_remove_top_menu()

func _show_dock() -> void:
	if dock:
		dock.show()

func _on_menu_pressed(id: int) -> void:
	if id == 0:
		_show_dock()

func _find_menu_bar(node: Node) -> MenuBar:
	if node is MenuBar:
		return node
	for c in node.get_children():
		var r = _find_menu_bar(c)
		if r:
			return r
	return null

func _add_top_menu() -> void:
	var base = get_editor_interface().get_base_control()
	var mb = _find_menu_bar(base)
	if mb == null:
		print("AI Assistant: top menu NOT added (MenuBar not found)")
		_top_menu_added = false
		return
	ai_menu = PopupMenu.new()
	ai_menu.name = "AI"
	ai_menu.add_item("Abrir Assistente de IA", 0)
	ai_menu.id_pressed.connect(_on_menu_pressed)
	var help_idx = -1
	for i in range(mb.get_child_count()):
		var c = mb.get_child(i)
		if c is PopupMenu and String(c.name).to_lower() == "help":
			help_idx = i
			break
	mb.add_child(ai_menu)
	if help_idx >= 0:
		mb.move_child(ai_menu, help_idx)
	_top_menu_added = true
	print("AI Assistant: top menu ADDED (next to Help=" + str(help_idx >= 0) + ")")

func _remove_top_menu() -> void:
	if ai_menu and is_instance_valid(ai_menu):
		if ai_menu.get_parent():
			ai_menu.get_parent().remove_child(ai_menu)
		ai_menu.queue_free()
		ai_menu = null
	_top_menu_added = false
