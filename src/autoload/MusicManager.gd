extends Node

## Leiser Hintergrund-Loop für die Lern-App.
##
## Die Musik läuft über einen eigenen Player, unabhängig von SFX und
## Tierstimmen. Die Lautstärke kommt aus settings.music_volume und wird im
## Elternbereich unter „Ton“ eingestellt. Beim Start blendet der Loop sanft
## ein, damit er nicht hart über dem Begrüßungsbild einsetzt.

const MUSIC_PATH := "res://assets/audio/music/fill_study_loop.ogg"
const BASE_GAIN_DB := -9.0
const SILENCE_DB := -80.0
const FADE_IN_SECONDS := 2.5

var _player: AudioStreamPlayer
var _volume := 1.0
var _fade_tween: Tween
var _headless := false


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_headless = DisplayServer.get_name() == "headless"
	_player = AudioStreamPlayer.new()
	_player.name = "MusicPlayer"
	add_child(_player)

	var stream := load(MUSIC_PATH) as AudioStream
	if stream == null:
		push_warning("MusicManager: Musikdatei fehlt: " + MUSIC_PATH)
		return
	if stream is AudioStreamOggVorbis:
		var ogg := stream as AudioStreamOggVorbis
		ogg.loop = true
		ogg.loop_offset = 0.0
	_player.stream = stream
	_volume = SaveManager.get_music_volume()
	_player.volume_db = _target_db()
	if not _headless:
		_player.volume_db = SILENCE_DB
		_player.play()
		_fade_to(_target_db(), FADE_IN_SECONDS)
	SaveManager.data_loaded.connect(_refresh_volume)
	SaveManager.data_reset.connect(_refresh_volume)


func set_volume(value: float) -> void:
	_volume = clampf(value, 0.0, 1.0)
	SaveManager.set_music_volume(_volume)
	_fade_to(_target_db(), 0.18)


func get_volume() -> float:
	return _volume


func _refresh_volume() -> void:
	_volume = SaveManager.get_music_volume()
	_fade_to(_target_db(), 0.35)


func _exit_tree() -> void:
	if _fade_tween != null and _fade_tween.is_valid():
		_fade_tween.kill()
	if _player != null:
		_player.stop()
		_player.stream = null


func _target_db() -> float:
	if _volume <= 0.001:
		return SILENCE_DB
	return linear_to_db(_volume) + BASE_GAIN_DB


func _fade_to(target_db: float, duration: float) -> void:
	if _player == null or _player.stream == null:
		return
	if _fade_tween != null and _fade_tween.is_valid():
		_fade_tween.kill()
	if _headless or duration <= 0.0:
		_player.volume_db = target_db
		return
	_fade_tween = create_tween()
	_fade_tween.set_trans(Tween.TRANS_SINE)
	_fade_tween.set_ease(Tween.EASE_OUT)
	_fade_tween.tween_property(_player, "volume_db", target_db, duration)
