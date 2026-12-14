@tool
extends Control

const PROVIDERS = {
	"Groq": {"url": "https://api.groq.com/openai/v1", "model": "llama-3.3-70b-versatile", "key_env": "GROQ_API_KEY"},
	"Gemini": {"url": "https://generativelanguage.googleapis.com/v1beta/openai/", "model": "gemini-2.0-flash", "key_env": "GEMINI_API_KEY"},
	"OpenRouter": {"url": "https://openrouter.ai/api/v1", "model": "meta-llama/llama-3.3-70b-instruct:free", "key_env": "OPENROUTER_API_KEY"},
	"Kilo (sem chave)": {"url": "https://api.kilocode.ai/v1", "model": "gpt-4o-mini", "key_env": ""},
	"LLM7 (sem chave)": {"url": "https://api.llm7.io/v1", "model": "gpt-4o-mini", "key_env": ""},
	"Freebuff": {"url": "https://api.freebuff.page/v1", "model": "deepseek/deepseek-v4-flash", "key_env": "FREEBUFF_API_KEY", "default_key": "fb-free-0000000000000000"},
}

var http: HTTPRequest
var provider_select: OptionButton
var model_input: LineEdit
var key_input: LineEdit
var url_input: LineEdit
var chat_output: RichTextLabel
var chat_input: TextEdit
var send_btn: Button

func _ready() -> void:
	_build_ui()
	http = HTTPRequest.new()
	add_child(http)
	http.request_completed.connect(_on_response)

func _build_ui() -> void:
	var vbox = VBoxContainer.new()
	vbox.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(vbox)

	# Provider row
	var prow = HBoxContainer.new()
	vbox.add_child(prow)
	var plabel = Label.new()
	plabel.text = "Provedor:"
	prow.add_child(plabel)
	provider_select = OptionButton.new()
	for p in PROVIDERS.keys():
		provider_select.add_item(p)
	prow.add_child(provider_select)
	provider_select.item_selected.connect(_on_provider_changed)

	# URL
	var url_row = HBoxContainer.new()
	vbox.add_child(url_row)
	var url_label = Label.new()
	url_label.text = "URL:"
	url_row.add_child(url_label)
	url_input = LineEdit.new()
	url_input.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	url_row.add_child(url_input)

	# Model
	var model_row = HBoxContainer.new()
	vbox.add_child(model_row)
	var model_label = Label.new()
	model_label.text = "Modelo:"
	model_row.add_child(model_label)
	model_input = LineEdit.new()
	model_input.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	model_row.add_child(model_input)

	# Key
	var key_row = HBoxContainer.new()
	vbox.add_child(key_row)
	var key_label = Label.new()
	key_label.text = "Chave:"
	key_row.add_child(key_label)
	key_input = LineEdit.new()
	key_input.secret = true
	key_input.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	key_row.add_child(key_input)

	# Chat output
	chat_output = RichTextLabel.new()
	chat_output.size_flags_vertical = Control.SIZE_EXPAND_FILL
	chat_output.bbcode_enabled = true
	vbox.add_child(chat_output)

	# Chat input
	chat_input = TextEdit.new()
	chat_input.custom_minimum_size = Vector2(0, 60)
	vbox.add_child(chat_input)

	# Buttons
	var btn_row = HBoxContainer.new()
	vbox.add_child(btn_row)
	send_btn = Button.new()
	send_btn.text = "Enviar"
	btn_row.add_child(send_btn)
	send_btn.pressed.connect(_send)
	var test_btn = Button.new()
	test_btn.text = "Testar chave"
	btn_row.add_child(test_btn)
	test_btn.pressed.connect(_test_key)

	# Init
	_on_provider_changed(0)

func _on_provider_changed(idx: int) -> void:
	var name = provider_select.get_item_text(idx)
	var info = PROVIDERS[name]
	url_input.text = info["url"]
	model_input.text = info["model"]
	var env_key = info["key_env"]
	if env_key != "" and OS.has_environment(env_key):
		key_input.text = OS.get_environment(env_key)
	elif info.has("default_key"):
		key_input.text = info["default_key"]
	else:
		key_input.text = ""

func _send() -> void:
	var text = chat_input.text.strip_edges()
	if text == "":
		return
	chat_input.text = ""
	_append_msg("Você", text, Color(0.5, 0.7, 1.0))
	var body = {
		"model": model_input.text,
		"messages": [
			{"role": "system", "content": "Você é um assistente de desenvolvimento Godot/GDScript. Responda em português quando o usuário escrever em português. Seja conciso e prático. Forneça código GDScript quando apropriado."},
			{"role": "user", "content": text}
		],
		"max_tokens": 1024,
		"temperature": 0.7
	}
	var headers = ["Content-Type: application/json", "User-Agent: godot-ai-distro/0.1"]
	if key_input.text != "":
		headers.append("Authorization: Bearer " + key_input.text)
	var err = http.request(url_input.text.rstrip("/") + "/chat/completions", headers, HTTPClient.METHOD_POST, JSON.stringify(body))
	if err != OK:
		_append_msg("Sistema", "Erro ao enviar: " + str(err), Color(1, 0.3, 0.3))

func _on_response(result: int, code: int, headers: PackedStringArray, body: PackedByteArray) -> void:
	var text = body.get_string_from_utf8()
	if code != 200:
		_append_msg("Sistema", "Erro HTTP " + str(code) + ": " + text.substr(0, 200), Color(1, 0.3, 0.3))
		return
	var json = JSON.new()
	var err = json.parse(text)
	if err != OK:
		_append_msg("Sistema", "Resposta inválida", Color(1, 0.3, 0.3))
		return
	var data = json.get_data()
	var reply = data.get("choices", [{}])[0].get("message", {}).get("content", "(sem resposta)")
	_append_msg("IA", reply, Color(0.6, 1.0, 0.6))

func _test_key() -> void:
	_append_msg("Sistema", "Testando chave...", Color(0.8, 0.8, 0.8))
	var body = {"model": model_input.text, "messages": [{"role": "user", "content": "Diga olá em uma frase."}], "max_tokens": 30}
	var headers = ["Content-Type: application/json", "User-Agent: godot-ai-distro/0.1"]
	if key_input.text != "":
		headers.append("Authorization: Bearer " + key_input.text)
	http.request(url_input.text.rstrip("/") + "/chat/completions", headers, HTTPClient.METHOD_POST, JSON.stringify(body))

func _append_msg(who: String, text: String, color: Color) -> void:
	chat_output.append_text("[color=#%s][b]%s:[/b][/color] %s\n\n" % [color.to_html(false), who, text])
