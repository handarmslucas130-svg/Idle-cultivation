extends Node

# Helper de IA para projetos Godot.
# Use variáveis de ambiente: GROQ_API_KEY, GEMINI_API_KEY, OPENROUTER_API_KEY

const DEFAULT_PROVIDER_URL = "https://api.groq.com/openai/v1"
const DEFAULT_MODEL = "llama-3.3-70b-versatile"

var http: HTTPRequest
var pending_callbacks: Array = []

func _ready() -> void:
	http = HTTPRequest.new()
	add_child(http)
	http.request_completed.connect(_on_response)

func ask(prompt: String, callback: Callable) -> void:
	pending_callbacks.append(callback)
	var key = ""
	if OS.has_environment("GROQ_API_KEY"):
		key = OS.get_environment("GROQ_API_KEY")
	elif OS.has_environment("GEMINI_API_KEY"):
		key = OS.get_environment("GEMINI_API_KEY")
	elif OS.has_environment("OPENROUTER_API_KEY"):
		key = OS.get_environment("OPENROUTER_API_KEY")

	var url = DEFAULT_PROVIDER_URL
	var model = DEFAULT_MODEL
	if key == "" and OS.has_environment("GEMINI_API_KEY"):
		url = "https://generativelanguage.googleapis.com/v1beta/openai/"
		model = "gemini-2.0-flash"

	var body = {
		"model": model,
		"messages": [{"role": "user", "content": prompt}],
		"max_tokens": 512
	}
	var headers = ["Content-Type: application/json"]
	if key != "":
		headers.append("Authorization: Bearer " + key)
	http.request(url.rstrip("/") + "/chat/completions", headers, HTTPClient.METHOD_POST, JSON.stringify(body))

func _on_response(result: int, code: int, headers: PackedStringArray, body: PackedByteArray) -> void:
	var text = body.get_string_from_utf8()
	var reply = ""
	if code == 200:
		var json = JSON.new()
		if json.parse(text) == OK:
			reply = json.get_data().get("choices", [{}])[0].get("message", {}).get("content", "")
	if pending_callbacks.size() > 0:
		var cb = pending_callbacks.pop_front()
		cb.call(reply)
