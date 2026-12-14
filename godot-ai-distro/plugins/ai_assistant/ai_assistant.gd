@tool
extends EditorPlugin

var DOCK_SCENE: PackedScene
var dock: Control
var ai_button: Button
var ai_menu: PopupMenu
var _window: Window
var _toolbar_added: bool = false
var _tools_menu_added: bool = false
var _top_menu_added: bool = false

func _enter_tree() -> void:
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

	# Botao na barra de ferramentas principal (sempre visivel)
	ai_button = Button.new()
	ai_button.text = "  AI  "
	ai_button.tooltip_text = "Abrir assistente de IA (Groq, Gemini, OpenRouter, Kilo, LLM7, Freebuff)"
	ai_button.pressed.connect(_show_dock)
	add_control_to_container(CONTAINER_TOOLBAR, ai_button)
	_toolbar_added = true
	print("AI Assistant: toolbar button ADDED")

	# Item no menu Ferramentas (Projeto > Ferramentas)
	add_tool_menu_item("AI Assistant", _show_dock)
	_tools_menu_added = true
	print("AI Assistant: Tools menu item ADDED (Projeto > Ferramentas > AI Assistant)")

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
	if _window and is_instance_valid(_window):
		if _window.get_parent():
			_window.get_parent().remove_child(_window)
		_window.queue_free()
		_window = null
	remove_tool_menu_item("AI Assistant")
	_tools_menu_added = false
	_remove_top_menu()

func _show_dock() -> void:
	print("AI Assistant: _show_dock called")
	if dock:
		dock.show()
		if dock.has_method("grab_focus"):
			dock.grab_focus()
	# Abrir janela flutuante para garantir feedback visual
	_open_window()

func _open_window() -> void:
	if _window != null and is_instance_valid(_window):
		_window.popup_centered()
		return
	_window = Window.new()
	_window.title = "AI Assistant (Free LLMs)"
	_window.size = Vector2i(460, 620)
	_window.wrap_controls = true
	var content = DOCK_SCENE.instantiate()
	if content == null:
		push_error("AI Assistant: falha ao instanciar dock para janela")
		return
	_window.add_child(content)
	_window.close_requested.connect(func(): _window.hide())
	get_editor_interface().get_base_control().add_child(_window)
	_window.popup_centered()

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
		print("AI Assistant: top menu NOT added (MenuBar not found). Use o botao 'AI' na barra de ferramentas ou Projeto > Ferramentas > AI Assistant.")
		_top_menu_added = false
		return
	ai_menu = PopupMenu.new()
	ai_menu.name = "AI"
	ai_menu.title = "AI"
	ai_menu.add_item("Abrir Assistente de IA", 0)
	ai_menu.id_pressed.connect(_on_menu_pressed)
	var help_idx = -1
	var popup_count = 0
	for i in range(mb.get_child_count()):
		var c = mb.get_child(i)
		if c is PopupMenu:
			popup_count += 1
			var nm = String(c.name).to_lower()
			if nm == "help" or nm == "ajuda" or nm.contains("help") or nm.contains("ajuda"):
				help_idx = i
	# Fallback: Ajuda e o ultimo menu da barra
	if help_idx < 0 and mb.get_child_count() > 0:
		for i in range(mb.get_child_count() - 1, -1, -1):
			if mb.get_child(i) is PopupMenu:
				help_idx = i
				break
	mb.add_child(ai_menu)
	if help_idx >= 0:
		mb.move_child(ai_menu, help_idx + 1)
	_top_menu_added = true
	print("AI Assistant: top menu ADDED (PopupMenus=" + str(popup_count) + ", next to Help idx=" + str(help_idx) + ")")

func _remove_top_menu() -> void:
	if ai_menu and is_instance_valid(ai_menu):
		if ai_menu.get_parent():
			ai_menu.get_parent().remove_child(ai_menu)
		ai_menu.queue_free()
		ai_menu = null
	_top_menu_added = false