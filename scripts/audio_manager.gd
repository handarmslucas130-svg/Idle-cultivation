extends Node

var click_player: AudioStreamPlayer
var success_player: AudioStreamPlayer
var error_player: AudioStreamPlayer

func _ready() -> void:
	click_player = AudioStreamPlayer.new()
	click_player.stream = _make_tone(880.0, 0.08)
	add_child(click_player)
	success_player = AudioStreamPlayer.new()
	success_player.stream = _make_tone(660.0, 0.15)
	add_child(success_player)
	error_player = AudioStreamPlayer.new()
	error_player.stream = _make_tone(220.0, 0.2)
	add_child(error_player)

func play_click() -> void:
	click_player.play()

func play_success() -> void:
	success_player.play()

func play_error() -> void:
	error_player.play()

func _make_tone(freq: float, dur: float) -> AudioStreamWAV:
	var stream := AudioStreamWAV.new()
	stream.format = AudioStreamWAV.FORMAT_16_BITS
	stream.mix_rate = 22050
	stream.stereo = false
	var data := PackedByteArray()
	var samples := int(22050 * dur)
	for i in samples:
		var t := float(i) / 22050.0
		var v := sin(t * freq * TAU) * (1.0 - t / dur)
		var s := int(clamp(v, -1.0, 1.0) * 32767)
		data.append(s & 0xFF)
		data.append((s >> 8) & 0xFF)
	stream.data = data
	return stream