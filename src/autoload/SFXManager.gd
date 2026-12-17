extends Node

const SAMPLE_RATE := 22050
const PLAYER_POOL_SIZE := 6
const ANIMAL_DIR := "res://assets/audio/animals/"
const SOUND_DIR := "res://assets/audio/sounds/"

var _players: Array[AudioStreamPlayer] = []
var _next_player := 0
var _cache: Dictionary = {}
var _volume := 0.2
var _media_volume := 1.0


func _ready() -> void:
	for index in PLAYER_POOL_SIZE:
		var player := AudioStreamPlayer.new()
		player.name = "SFXPlayer%d" % index
		add_child(player)
		_players.append(player)
	_build_builtin_sounds()
	_refresh_volume()
	SaveManager.data_loaded.connect(_refresh_volume)
	SaveManager.data_reset.connect(_refresh_volume)


func play(sound_name: String, extra_volume_db: float = 0.0) -> void:
	var stream := _get_stream(sound_name)
	if stream == null:
		return
	_play_stream(stream, extra_volume_db)


## Spielt eine Tierstimme oder ein Geräusch aus data/animal_sounds.json
## (z. B. "hund", "auto", "feuerwehrmann"). Ohne Datei passiert nichts.
func play_animal(sound_id: String, extra_volume_db: float = 0.0) -> void:
	var stream := _get_animal_stream(sound_id)
	if stream == null:
		return
	# Tierstimmen, Geräusche und Audio-Aufgaben haben einen eigenen Medien-Regler.
	_play_stream(stream, extra_volume_db, _media_volume)


func has_animal(sound_id: String) -> bool:
	return ResourceLoader.exists(_sound_path(sound_id))


func _play_stream(stream: AudioStream, extra_volume_db: float, volume_override: float = -1.0) -> void:
	if _players.is_empty():
		return
	var player := _players[_next_player]
	_next_player = (_next_player + 1) % _players.size()
	var volume := volume_override if volume_override >= 0.0 else _volume
	player.stream = stream
	if volume <= 0.001:
		player.volume_db = -80.0
	else:
		player.volume_db = linear_to_db(volume) + extra_volume_db
	player.play()


func set_volume(value: float) -> void:
	_volume = clampf(value, 0.0, 1.0)
	SaveManager.set_sfx_volume(_volume)


func set_media_volume(value: float) -> void:
	_media_volume = clampf(value, 0.0, 1.0)
	SaveManager.set_media_volume(_media_volume)


func get_media_volume() -> float:
	return _media_volume


func play_click() -> void:
	play("click")


func play_pop() -> void:
	play("pop")


func play_success() -> void:
	play("success")


func play_error() -> void:
	play("error")


func play_coin() -> void:
	play("coin")


func _get_stream(sound_name: String) -> AudioStream:
	if _cache.has(sound_name):
		return _cache[sound_name] as AudioStream
	var custom := _load_custom_stream(sound_name)
	if custom != null:
		_cache[sound_name] = custom
		return custom
	return null


func _get_animal_stream(sound_id: String) -> AudioStream:
	var key := "animal:" + sound_id
	if _cache.has(key):
		return _cache[key] as AudioStream
	var path := _sound_path(sound_id)
	if ResourceLoader.exists(path):
		var resource := load(path)
		if resource is AudioStream:
			_cache[key] = resource
			return resource as AudioStream
	return null


## Löst die Datei über das Manifest auf. Fällt auf die alten Tierpfade zurück,
## falls AnimalSounds noch nicht bereit ist.
func _sound_path(sound_id: String) -> String:
	var animals := get_node_or_null("/root/AnimalSounds")
	if animals != null and animals.has_method("audio_path"):
		var resolved := str(animals.call("audio_path", sound_id))
		if not resolved.is_empty():
			return resolved
	var animal_path := ANIMAL_DIR + sound_id + ".ogg"
	if ResourceLoader.exists(animal_path):
		return animal_path
	return SOUND_DIR + sound_id + ".ogg"


func _refresh_volume() -> void:
	_volume = SaveManager.get_sfx_volume()
	_media_volume = SaveManager.get_media_volume()


func _build_builtin_sounds() -> void:
	_cache["click"] = _sequence([
		{"frequency": 880.0, "end_frequency": 1320.0, "duration": 0.05, "wave": "square", "volume": 0.22}
	])
	_cache["pop"] = _sequence([
		{"frequency": 500.0, "end_frequency": 900.0, "duration": 0.08, "wave": "sine", "volume": 0.3}
	])
	_cache["success"] = _sequence([
		{"frequency": 659.25, "end_frequency": 659.25, "duration": 0.09, "wave": "sine", "volume": 0.32},
		{"frequency": 783.99, "end_frequency": 783.99, "duration": 0.09, "wave": "sine", "volume": 0.32},
		{"frequency": 1046.5, "end_frequency": 1046.5, "duration": 0.16, "wave": "sine", "volume": 0.34}
	])
	_cache["error"] = _sequence([
		{"frequency": 330.0, "end_frequency": 160.0, "duration": 0.22, "wave": "square", "volume": 0.26}
	])
	_cache["coin"] = _sequence([
		{"frequency": 987.77, "end_frequency": 1318.51, "duration": 0.07, "wave": "square", "volume": 0.24},
		{"frequency": 1318.51, "end_frequency": 1760.0, "duration": 0.12, "wave": "square", "volume": 0.22}
	])
	_cache["jump"] = _sequence([
		{"frequency": 300.0, "end_frequency": 720.0, "duration": 0.12, "wave": "square", "volume": 0.22}
	])
	_cache["point"] = _sequence([
		{"frequency": 880.0, "end_frequency": 1180.0, "duration": 0.07, "wave": "sine", "volume": 0.25}
	])
	_cache["hit"] = _sequence([
		{"frequency": 220.0, "end_frequency": 80.0, "duration": 0.28, "wave": "square", "volume": 0.3}
	])
	_cache["spring"] = _sequence([
		{"frequency": 420.0, "end_frequency": 900.0, "duration": 0.1, "wave": "triangle", "volume": 0.24},
		{"frequency": 900.0, "end_frequency": 1180.0, "duration": 0.08, "wave": "sine", "volume": 0.2}
	])
	_cache["break"] = _sequence([
		{"frequency": 260.0, "end_frequency": 120.0, "duration": 0.1, "wave": "square", "volume": 0.26},
		{"frequency": 180.0, "end_frequency": 70.0, "duration": 0.16, "wave": "triangle", "volume": 0.22}
	])
	_cache["fall"] = _sequence([
		{"frequency": 620.0, "end_frequency": 360.0, "duration": 0.16, "wave": "sine", "volume": 0.25},
		{"frequency": 360.0, "end_frequency": 120.0, "duration": 0.32, "wave": "sine", "volume": 0.24}
	])
	_cache["catch"] = _sequence([
		{"frequency": 740.0, "end_frequency": 1040.0, "duration": 0.07, "wave": "triangle", "volume": 0.24},
		{"frequency": 1180.0, "end_frequency": 1480.0, "duration": 0.09, "wave": "triangle", "volume": 0.2}
	])
	_cache["gameover"] = _sequence([
		{"frequency": 523.25, "end_frequency": 523.25, "duration": 0.16, "wave": "triangle", "volume": 0.3},
		{"frequency": 392.0, "end_frequency": 392.0, "duration": 0.16, "wave": "triangle", "volume": 0.3},
		{"frequency": 311.13, "end_frequency": 311.13, "duration": 0.16, "wave": "triangle", "volume": 0.3},
		{"frequency": 261.63, "end_frequency": 196.0, "duration": 0.34, "wave": "sine", "volume": 0.28}
	])


func _sequence(notes: Array) -> AudioStreamWAV:
	var combined := PackedByteArray()
	for note in notes:
		var note_data: Dictionary = note as Dictionary
		var frequency := float(note_data.get("frequency", 440.0))
		combined.append_array(_render_tone(
			frequency,
			float(note_data.get("end_frequency", frequency)),
			float(note_data.get("duration", 0.1)),
			str(note_data.get("wave", "sine")),
			float(note_data.get("volume", 0.3))
		))
	return _make_stream(combined)


func _render_tone(start_frequency: float, end_frequency: float, duration: float, wave: String, volume: float) -> PackedByteArray:
	var frame_count := maxi(1, int(SAMPLE_RATE * duration))
	var bytes := PackedByteArray()
	bytes.resize(frame_count * 2)
	var phase := 0.0
	var attack := minf(0.008, duration * 0.25)
	var release := minf(0.06, duration * 0.4)
	for index in frame_count:
		var progress := float(index) / float(frame_count)
		var frequency := lerpf(start_frequency, end_frequency, progress)
		phase = fmod(phase + TAU * frequency / float(SAMPLE_RATE), TAU)
		var sample := 0.0
		match wave:
			"square":
				sample = 1.0 if sin(phase) >= 0.0 else -1.0
			"triangle":
				sample = (2.0 / PI) * asin(sin(phase))
			_:
				sample = sin(phase)
		var time := float(index) / float(SAMPLE_RATE)
		var envelope := 1.0
		if time < attack:
			envelope = time / attack
		elif time > duration - release:
			envelope = maxf(0.0, (duration - time) / release)
		sample *= volume * envelope
		var encoded := int(clampf(sample, -1.0, 1.0) * 32767.0)
		bytes.encode_s16(index * 2, encoded)
	return bytes


func _make_stream(bytes: PackedByteArray) -> AudioStreamWAV:
	var stream := AudioStreamWAV.new()
	stream.format = AudioStreamWAV.FORMAT_16_BITS
	stream.mix_rate = SAMPLE_RATE
	stream.stereo = false
	stream.data = bytes
	return stream


func _load_custom_stream(sound_name: String) -> AudioStream:
	for extension in ["ogg", "wav"]:
		var path := "res://assets/audio/%s.%s" % [sound_name, extension]
		if ResourceLoader.exists(path):
			var resource := load(path)
			if resource is AudioStream:
				return resource as AudioStream
	return null
