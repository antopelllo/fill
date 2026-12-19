extends Node

## Hintergrund-Musik für die Lern-App und die Mini-Games.
##
## Die Musik läuft über einen eigenen Player, unabhängig von SFX und
## Tierstimmen. Die Lautstärke kommt aus settings.music_volume und wird im
## Elternbereich unter „Ton“ eingestellt. Beim Start blendet der Lern-Loop
## sanft ein, damit er nicht hart über dem Begrüßungsbild einsetzt.
## Die Mini-Games wechseln über play_track() auf ihren eigenen Loop und am
## Ende (im _exit_tree) zurück auf den Lern-Loop.

const MUSIC_PATH := "res://assets/audio/music/fill_study_loop.ogg"
const TRACKS := {
	"study": "res://assets/audio/music/fill_study_loop.ogg",
	"flight": "res://assets/audio/music/minigame_flight_loop.ogg",
	"jump": "res://assets/audio/music/minigame_jump_loop.ogg",
	"catcher": "res://assets/audio/music/minigame_catcher_loop.ogg",
}
const BASE_GAIN_DB := -9.0
const SILENCE_DB := -80.0
const FADE_IN_SECONDS := 2.5
const TRACK_FADE_SECONDS := 0.22

var _player: AudioStreamPlayer
var _volume := 0.2
var _fade_tween: Tween
var _headless := false
var _current_track := "study"


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_headless = DisplayServer.get_name() == "headless"
	_player = AudioStreamPlayer.new()
	_player.name = "MusicPlayer"
	add_child(_player)

	var stream := _load_track_stream("study")
	if stream == null:
		push_warning("MusicManager: Musikdatei fehlt: " + MUSIC_PATH)
		return
	_current_track = "study"
	_player.stream = stream
	_volume = SaveManager.get_music_volume()
	_player.volume_db = _target_db()
	if not _headless:
		_player.volume_db = SILENCE_DB
		_player.play()
		_fade_to(_target_db(), FADE_IN_SECONDS)
	SaveManager.data_loaded.connect(_refresh_volume)
	SaveManager.data_reset.connect(_refresh_volume)


## Wechselt zwischen Lern-Loop ("study") und den Mini-Game-Loops
## ("flight", "jump", "catcher"). Unbekannte IDs oder fehlende Dateien
## lassen die aktuelle Musik unverändert.
func play_track(track_id: String) -> void:
	if not TRACKS.has(track_id):
		return
	if track_id == _current_track and _player.stream != null:
		return
	var stream := _load_track_stream(track_id)
	if stream == null:
		push_warning("MusicManager: Musikdatei fehlt: " + str(TRACKS[track_id]))
		return
	_current_track = track_id
	if _fade_tween != null and _fade_tween.is_valid():
		_fade_tween.kill()
	_player.stop()
	_player.stream = stream
	if _headless:
		_player.volume_db = _target_db()
		return
	_player.volume_db = SILENCE_DB
	_player.play()
	_fade_to(_target_db(), TRACK_FADE_SECONDS)


func get_current_track() -> String:
	return _current_track


func _load_track_stream(track_id: String) -> AudioStream:
	var path := str(TRACKS.get(track_id, ""))
	if path.is_empty() or not ResourceLoader.exists(path):
		return null
	var stream := load(path) as AudioStream
	if stream == null:
		return null
	if stream is AudioStreamOggVorbis:
		var ogg := stream as AudioStreamOggVorbis
		ogg.loop = true
		ogg.loop_offset = 0.0
	return stream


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
