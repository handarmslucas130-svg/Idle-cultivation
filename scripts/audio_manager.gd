extends Node

var click_player: AudioStreamPlayer
var success_player: AudioStreamPlayer
var error_player: AudioStreamPlayer
var music_player: AudioStreamPlayer

var _streams: Dictionary = {}
var _sfx_pool: Array[AudioStreamPlayer] = []
const SFX_POOL_SIZE := 8

func _ready() -> void:
	_load_stream("click_sfx")
	_load_stream("level_up_sfx")
	_load_stream("breakthrough_success_sfx")
	_load_stream("breakthrough_fail_sfx")
	_load_stream("buy_sfx")
	_load_stream("error_sfx")
	_load_stream("capture_beast_sfx")
	_load_stream("prestige_sfx")
	_load_stream("main_music")
	_load_stream("sect_music")
	_load_stream("upgrades_music")
	_load_stream("shop_music")
	_load_stream("dungeon_music")
	_load_stream("library_music")
	_load_stream("mentor_music")
	_load_stream("monster_capture_music")
	_load_stream("pill_craft_music")
	_load_stream("realm_path_music")
	_load_stream("settings_music")
	_load_stream("title_music")

	click_player = AudioStreamPlayer.new()
	click_player.bus = "UI"
	click_player.stream = _stream_or("click_sfx", _make_tone(880.0, 0.08))
	click_player.max_polyphony = 4
	add_child(click_player)

	success_player = AudioStreamPlayer.new()
	success_player.bus = "SFX"
	success_player.stream = _stream_or("level_up_sfx", _make_tone(660.0, 0.15))
	add_child(success_player)

	error_player = AudioStreamPlayer.new()
	error_player.bus = "SFX"
	error_player.stream = _stream_or("error_sfx", _make_tone(220.0, 0.2))
	add_child(error_player)

	music_player = AudioStreamPlayer.new()
	music_player.bus = "Music"
	music_player.volume_db = -6.0
	music_player.stream = _stream_or("main_music", null)
	add_child(music_player)

	GameManager.realm_changed.connect(_on_realm_changed)

func _load_stream(id: String) -> void:
	var path := "res://assets/audio/%s.wav" % id
	if not ResourceLoader.exists(path):
		return
	var res := load(path)
	if res is AudioStream:
		_streams[id] = res

func _stream_or(id: String, fallback) -> AudioStream:
	if _streams.has(id):
		return _streams[id]
	_load_stream(id)
	if _streams.has(id):
		return _streams[id]
	return fallback

func _on_realm_changed(_ri: int, _lvl: int) -> void:
	if music_player and music_player.playing and music_player.stream != null:
		music_player.pitch_scale = 1.0 + GameManager.realm_index * 0.05 + GameManager.cycle * 0.05

func play_click() -> void:
	click_player.play()

func play_success() -> void:
	success_player.play()

func play_error() -> void:
	error_player.play()

func play_sfx(id: String) -> void:
	var stream: AudioStream = _stream_or(id, null)
	if stream == null:
		return
	var p := _acquire_sfx_player()
	p.stream = stream
	p.play()
	p.finished.connect(func(): _release_sfx_player(p), CONNECT_ONE_SHOT)

func _acquire_sfx_player() -> AudioStreamPlayer:
	for p in _sfx_pool:
		if not p.playing:
			return p
	if _sfx_pool.size() < SFX_POOL_SIZE:
		var p := AudioStreamPlayer.new()
		p.bus = "SFX"
		add_child(p)
		_sfx_pool.append(p)
		return p
	return _sfx_pool[0]

func _release_sfx_player(p: AudioStreamPlayer) -> void:
	p.stop()
	p.stream = null

func play_music(id: String) -> void:
	var stream: AudioStream = _stream_or(id, null)
	if stream == null:
		if music_player.playing:
			_fade_out(music_player, 0.3)
		return
	if music_player.stream == stream and music_player.playing:
		return
	# Crossfade: fade out current, fade in new
	if music_player.playing:
		_fade_out(music_player, 0.3)
	music_player.stream = stream
	music_player.volume_db = -40.0
	music_player.pitch_scale = 1.0 + GameManager.realm_index * 0.05 + GameManager.cycle * 0.05
	music_player.play()
	_fade_in(music_player, 0.5, -6.0)

func _fade_out(player: AudioStreamPlayer, duration: float) -> void:
	var tween := create_tween()
	tween.tween_property(player, "volume_db", -40.0, duration)
	tween.tween_callback(func(): player.stop())

func _fade_in(player: AudioStreamPlayer, duration: float, target_db: float) -> void:
	var tween := create_tween()
	tween.tween_property(player, "volume_db", target_db, duration)

func stop_music() -> void:
	if music_player:
		music_player.stop()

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