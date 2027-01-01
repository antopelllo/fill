extends Node

signal speak_started(text: String)
signal speak_loading
signal speak_finished
signal speak_unavailable(reason: String)

const WATCHDOG_SECONDS := 45.0
const WEB_WATCHDOG_SECONDS := 120.0
const TTS_INPUT_PATH := "user://fill_tts_input.txt"
const TTS_OUTPUT_PATH := "user://fill_tts_output.wav"
const PIPER_USER_BASE := "user://piper"
const PIPER_DEV_BASE := "res://assets/tts/piper"
const PIPER_BINARY_REL := "linux-x86_64/piper"
const PIPER_VOICE_DIR_REL := "voices"
const PIPER_VOICE_FILES := {
	"de": "de_DE-thorsten-high.onnx",
	"en": "en_GB-cori-high.onnx"
}
const PIPER_WRAPPER_PATH := "user://fill_piper_wrapper.sh"
const NATIVE_VOLUME_MAX := 70.0

# Arbeitsdateien der klaren Stimme. Prüfläufe (FILL_SAVE_DIR gesetzt) nutzen eigene Dateien,
# damit sie nie die Sprachausgabe eines gleichzeitig laufenden Spiels stören.
var _input_path := TTS_INPUT_PATH
var _output_path := TTS_OUTPUT_PATH
var _wrapper_path := PIPER_WRAPPER_PATH
var _speaking := false
var _volume := 1.0
var _started_at_ms := 0
var _watchdog: Timer
var _native_available := true
var _spd_available := false
var _external_pid := 0
var _web_poll_elapsed := 0.0
var _web_started_emitted := false
var _web_pending_text := ""
# Weitere Teile einer Ansage mit eigener Sprache (z. B. deutsche Anweisung, dann
# englisches Hörwort). `stop()` leert die Schlange.
var _queue: Array = []

var _piper_available := false
var _piper_dir := ""
var _piper_voices: Dictionary = {}
var _piper_wrapper := ""
var _piper_pid := 0
var _piper_processing := false
var _piper_playback := false
var _piper_player: AudioStreamPlayer


func _ready() -> void:
	var test_dir := OS.get_environment("FILL_SAVE_DIR")
	if not test_dir.is_empty():
		DirAccess.make_dir_recursive_absolute(test_dir)
		_input_path = test_dir.path_join("fill_tts_input.txt")
		_output_path = test_dir.path_join("fill_tts_output.wav")
		_wrapper_path = test_dir.path_join("fill_piper_wrapper.sh")
	_watchdog = Timer.new()
	_watchdog.name = "TTSWatchdog"
	_watchdog.one_shot = true
	_watchdog.wait_time = WATCHDOG_SECONDS
	_watchdog.timeout.connect(_on_watchdog_timeout)
	add_child(_watchdog)
	_piper_player = AudioStreamPlayer.new()
	_piper_player.name = "PiperPlayback"
	add_child(_piper_player)
	_refresh_volume()
	SaveManager.data_loaded.connect(_refresh_volume)
	SaveManager.data_reset.connect(_refresh_volume)
	_native_available = _detect_native_tts()
	_spd_available = _detect_spd_say()
	_piper_available = _detect_piper()
	_apply_neural_voice_default()
	set_process(false)
	if OS.has_feature("web"):
		call_deferred("_preload_web_tts")


func _process(delta: float) -> void:
	if not _speaking:
		set_process(false)
		return
	if OS.has_feature("web"):
		_web_poll_elapsed += delta
		if _web_poll_elapsed < 0.1:
			return
		_web_poll_elapsed = 0.0
		var bridge := _web_bridge()
		if bridge == null:
			_finish()
			return
		var state := str(bridge.call("eval", "window.fillTTSState||''", true))
		if state == "speaking" and not _web_started_emitted:
			_web_started_emitted = true
			speak_started.emit(_web_pending_text)
		elif state == "error":
			speak_unavailable.emit("web_speech_unsupported")
			_finish()
		elif state == "done" or state == "idle":
			_finish()
		return
	if _piper_processing:
		if _piper_pid > 0 and OS.is_process_running(_piper_pid):
			return
		_piper_pid = 0
		_piper_processing = false
		if _start_piper_playback():
			_piper_playback = true
			return
		_finish()
		return
	if _piper_playback:
		if _piper_player.playing:
			return
		_finish()
		return
	if _external_pid > 0:
		if OS.is_process_running(_external_pid):
			return
		_external_pid = 0
		_finish()
		return
	if Time.get_ticks_msec() - _started_at_ms < 200:
		return
	if not DisplayServer.tts_is_speaking():
		_finish()


## Macht Aufgabentexte vorlesbar: Lücken („___“, „toll_“) werden zur Pause „…“,
## Pfeile („gehen → ging“) zum Gedankenstrich, damit keine Stimme „Unterstrich“
## oder „Pfeil“ sagt.
static func clean_for_speech(text: String) -> String:
	var underscores := RegEx.create_from_string("_+")
	var cleaned := underscores.sub(text, " … ", true)
	cleaned = cleaned.replace("→", " – ")
	var spaces := RegEx.create_from_string("[ \\t]{2,}")
	cleaned = spaces.sub(cleaned, " ", true)
	var before_punct := RegEx.create_from_string(" +([.,!?:;“])")
	cleaned = before_punct.sub(cleaned, "$1", true)
	return cleaned.strip_edges()


func speak(text: String, language: String = "de") -> void:
	_queue.clear()
	_speak_now(text, language)


## Liest mehrere Teile nacheinander, jeden in seiner Sprache: [[Text, Sprache], …].
func speak_sequence(parts: Array) -> void:
	var pending: Array = []
	for part in parts:
		if part is Array and (part as Array).size() >= 2 and not str(part[0]).strip_edges().is_empty():
			pending.append([str(part[0]), str(part[1])])
	if pending.is_empty():
		return
	if _speaking:
		stop()
	_queue = pending
	_continue_queue()


func _continue_queue() -> void:
	while not _queue.is_empty() and not _speaking:
		var part: Array = _queue.pop_front()
		_speak_now(str(part[0]), str(part[1]))
	if not _speaking:
		speak_finished.emit()


func _speak_now(text: String, language: String) -> void:
	var cleaned := clean_for_speech(text)
	if cleaned.is_empty():
		return
	if not SaveManager.is_tts_enabled():
		speak_unavailable.emit("tts_disabled")
		return
	if _volume <= 0.001:
		return
	if _speaking:
		stop()
	if OS.has_feature("web"):
		if not _speak_web(cleaned, language):
			speak_unavailable.emit("web_speech_unsupported")
			return
	elif OS.get_name() == "Linux":
		var started := false
		if SaveManager.is_neural_voice_enabled() and _piper_available and _piper_voices.has(_language_key(language)):
			started = _speak_piper(cleaned, language)
		if not started and _spd_available:
			started = _speak_spd(cleaned, language)
		if not started:
			speak_unavailable.emit("no_voice")
			return
	else:
		if not _native_available:
			speak_unavailable.emit("no_voice")
			return
		var voice := _find_voice(language)
		if voice.is_empty():
			speak_unavailable.emit("no_voice")
			return
		DisplayServer.tts_speak(cleaned, voice, int(round(_volume * NATIVE_VOLUME_MAX)))
	_speaking = true
	_started_at_ms = Time.get_ticks_msec()
	_web_poll_elapsed = 0.0
	_web_started_emitted = false
	_web_pending_text = cleaned
	if OS.has_feature("web"):
		speak_loading.emit()
	else:
		speak_started.emit(cleaned)
	_watchdog.start(WEB_WATCHDOG_SECONDS if OS.has_feature("web") else WATCHDOG_SECONDS)
	set_process(true)


func stop() -> void:
	_queue.clear()
	if not _speaking:
		return
	if OS.has_feature("web"):
		_cancel_web()
	elif _piper_processing or _piper_playback:
		_cancel_piper()
	elif _external_pid > 0:
		_cancel_spd()
	else:
		DisplayServer.tts_stop()
	_finish()


func is_speaking() -> bool:
	return _speaking


func set_volume(value: float) -> void:
	_volume = clampf(value, 0.0, 1.0)
	SaveManager.set_tts_volume(_volume)
	_apply_player_volume()


func get_volume() -> float:
	return _volume


func _refresh_volume() -> void:
	_volume = SaveManager.get_tts_volume()
	_apply_player_volume()


func _apply_player_volume() -> void:
	if _piper_player == null:
		return
	if _volume <= 0.001:
		_piper_player.volume_db = -80.0
	else:
		_piper_player.volume_db = linear_to_db(_volume)


func _finish() -> void:
	_watchdog.stop()
	if _piper_player != null:
		_piper_player.stop()
	_speaking = false
	_external_pid = 0
	_piper_pid = 0
	_piper_processing = false
	_piper_playback = false
	_web_poll_elapsed = 0.0
	_web_started_emitted = false
	set_process(false)
	if not _queue.is_empty():
		# Nächsten Teil erst im nächsten Frame starten, damit die Stimme sauber wechselt.
		_continue_queue.call_deferred()
		return
	speak_finished.emit()


func _on_watchdog_timeout() -> void:
	if not _speaking:
		return
	if OS.has_feature("web"):
		_cancel_web()
		speak_unavailable.emit("web_speech_unsupported")
	elif _piper_processing or _piper_playback:
		_cancel_piper()
	elif _external_pid > 0:
		_cancel_spd()
	else:
		DisplayServer.tts_stop()
	_finish()


func _detect_native_tts() -> bool:
	if OS.has_feature("web"):
		return true
	if OS.get_name() == "Linux":
		return false
	return true


func _detect_spd_say() -> bool:
	if OS.get_name() != "Linux":
		return false
	var output: Array = []
	return OS.execute("which", PackedStringArray(["spd-say"]), output, true) == 0


func _detect_piper() -> bool:
	if OS.get_name() != "Linux":
		return false
	_piper_voices.clear()
	for base in [PIPER_USER_BASE, PIPER_DEV_BASE]:
		if _load_piper_base(base):
			return true
	return false


func _load_piper_base(base: String) -> bool:
	var binary_path := base + "/" + PIPER_BINARY_REL
	if not FileAccess.file_exists(binary_path):
		return false
	var voices: Dictionary = {}
	for language_key in PIPER_VOICE_FILES.keys():
		var file_name := str(PIPER_VOICE_FILES[language_key])
		var model_path := base + "/" + PIPER_VOICE_DIR_REL + "/" + file_name
		if FileAccess.file_exists(model_path) and FileAccess.file_exists(model_path + ".json"):
			voices[str(language_key)] = {
				"model": ProjectSettings.globalize_path(model_path),
				"config": ProjectSettings.globalize_path(model_path + ".json")
			}
	if voices.is_empty():
		return false
	_piper_dir = ProjectSettings.globalize_path(base + "/linux-x86_64")
	_piper_wrapper = ProjectSettings.globalize_path(_wrapper_path)
	_write_piper_wrapper()
	if not FileAccess.file_exists(_wrapper_path):
		return false
	_piper_voices = voices
	return true


func _apply_neural_voice_default() -> void:
	if SaveManager.is_neural_voice_initialized():
		return
	var available := _piper_available
	if OS.has_feature("web"):
		# Der Web-Release bündelt Piper-WASM; die Brücke nutzt zuerst die
		# Browser-Stimme und fällt auf Piper zurück.
		available = true
	SaveManager.set_neural_voice_enabled(available)
	SaveManager.set_neural_voice_initialized()


func is_piper_available() -> bool:
	return _piper_available


func get_piper_language_codes() -> Array[String]:
	var codes: Array[String] = []
	for language_key in _piper_voices.keys():
		codes.append(str(language_key))
	codes.sort()
	return codes


func is_neural_voice_active() -> bool:
	if not SaveManager.is_neural_voice_enabled():
		return false
	if OS.has_feature("web"):
		return true
	return _piper_available


func refresh_neural_voice() -> void:
	if OS.has_feature("web") and SaveManager.is_neural_voice_enabled():
		_preload_web_tts()


func _write_piper_wrapper() -> void:
	var content := "#!/bin/sh\nexport LD_LIBRARY_PATH=\"$1${LD_LIBRARY_PATH:+:$LD_LIBRARY_PATH}\"\nexport ESPEAK_DATA_PATH=\"$1/espeak-ng-data\"\ncat \"$2\" | \"$1/piper\" -q --espeak_data \"$1/espeak-ng-data\" --length_scale 1.05 -m \"$3\" -c \"$4\" -f \"$5\" >/dev/null 2>&1\n"
	# Nur schreiben, wenn sich etwas ändert: ein Skript, das gerade läuft, wird nie überschrieben.
	if FileAccess.file_exists(_wrapper_path) and FileAccess.get_file_as_string(_wrapper_path) == content:
		return
	var file := FileAccess.open(_wrapper_path, FileAccess.WRITE)
	if file == null:
		return
	file.store_string(content)
	file.close()


func _speak_piper(text: String, language: String) -> bool:
	var language_key := _language_key(language)
	if not _piper_voices.has(language_key):
		return false
	var voice: Dictionary = _piper_voices[language_key]
	var input_file := FileAccess.open(_input_path, FileAccess.WRITE)
	if input_file == null:
		return false
	input_file.store_string(text)
	input_file.close()
	if FileAccess.file_exists(_output_path):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(_output_path))
	var input_abs := ProjectSettings.globalize_path(_input_path)
	var output_abs := ProjectSettings.globalize_path(_output_path)
	var pid := OS.create_process("/bin/sh", PackedStringArray([
		_piper_wrapper,
		_piper_dir,
		input_abs,
		str(voice.get("model", "")),
		str(voice.get("config", "")),
		output_abs
	]))
	if pid <= 0:
		return false
	_piper_pid = pid
	_piper_processing = true
	_piper_playback = false
	return true


func _start_piper_playback() -> bool:
	if not FileAccess.file_exists(_output_path):
		return false
	var stream := AudioStreamWAV.load_from_file(ProjectSettings.globalize_path(_output_path))
	if stream == null:
		return false
	_piper_player.stream = stream
	_apply_player_volume()
	_piper_player.play()
	return true


func _cancel_piper() -> void:
	if _piper_pid > 0 and OS.is_process_running(_piper_pid):
		OS.kill(_piper_pid)
	_piper_pid = 0
	_piper_processing = false
	_piper_playback = false
	if _piper_player != null:
		_piper_player.stop()


func _language_key(language: String) -> String:
	var normalized := language.strip_edges().to_lower()
	if normalized.begins_with("en"):
		return "en"
	if normalized.begins_with("de"):
		return "de"
	return normalized.substr(0, 2)


func _find_voice(language: String) -> String:
	var voices := DisplayServer.tts_get_voices_for_language(language)
	if not voices.is_empty():
		return voices[0]
	var language_key := _language_key(language)
	if language_key != language:
		voices = DisplayServer.tts_get_voices_for_language(language_key)
		if not voices.is_empty():
			return voices[0]
	if language_key != "en":
		var fallback := DisplayServer.tts_get_voices_for_language("en")
		if not fallback.is_empty():
			return fallback[0]
	return ""


func _speak_spd(text: String, language: String) -> bool:
	var level := int(round((_volume - 1.0) * 100.0))
	var pid := OS.create_process("spd-say", PackedStringArray(["-w", "-l", language, "-i", str(level), text]))
	if pid <= 0:
		return false
	_external_pid = pid
	return true


func _cancel_spd() -> void:
	if _external_pid > 0:
		OS.kill(_external_pid)
		_external_pid = 0
	OS.create_process("spd-say", PackedStringArray(["-C"]))


func _preload_web_tts() -> void:
	if not SaveManager.is_neural_voice_enabled():
		return
	var bridge := _web_bridge()
	if bridge == null:
		return
	bridge.call("eval", "if(window.FILL_PIPER_BUNDLED){window.FILL_PIPER_ENABLED=true;}", true)
	bridge.call("eval", "if(window.fillTTS&&window.fillTTS.preload){window.fillTTS.preload();}", true)


func _speak_web(text: String, language: String) -> bool:
	var bridge := _web_bridge()
	if bridge == null:
		return false
	var has_bridge := bool(bridge.call("eval", "!!window.fillTTS", true))
	if has_bridge:
		# Piper nur nutzen, wenn das Paket im Build liegt und die neuronale
		# Stimme im Elternbereich aktiviert ist. Sonst bleibt es bei der
		# Browser-Stimme; die Brücke meldet den Fortschritt über fillTTSState.
		var gate := "if(window.FILL_PIPER_BUNDLED){window.FILL_PIPER_ENABLED=%s;}" % ("true" if SaveManager.is_neural_voice_enabled() else "false")
		bridge.call("eval", gate, true)
		var script := "window.fillTTS.speak(%s,%s,%s);true;" % [JSON.stringify(text), JSON.stringify(language), str(_volume)]
		bridge.call("eval", script, true)
		return true
	return _speak_web_browser(bridge, text, language)


func _speak_web_browser(bridge: Object, text: String, language: String) -> bool:
	var script := """
(function(){try{
var key=String(%s||'de').toLowerCase().indexOf('en')===0?'en':'de';
var pref=key==='en'?'en-gb':'de-de';
var synth=window.speechSynthesis;
if(!synth){return false;}
function code(v){return String(v.lang||'').toLowerCase().replace('_','-');}
function findVoice(){
  var voices=synth.getVoices?synth.getVoices():[];
  if(!voices||!voices.length){return null;}
  return voices.find(function(v){return code(v).indexOf(pref)===0;})||
         voices.find(function(v){return code(v).indexOf(key)===0;})||null;
}
function say(){
  var pick=findVoice();
  if(!pick){return false;}
  var u=new SpeechSynthesisUtterance(String(%s));
  u.lang=pick.lang||pref;u.voice=pick;u.rate=0.95;u.pitch=1.05;u.volume=Number(%s);
  synth.cancel();synth.speak(u);return true;
}
if(say()){return true;}
synth.addEventListener('voiceschanged',function(){say();},{once:true});
return true;
}catch(e){return false;}})()
""" % [JSON.stringify(language), JSON.stringify(text), str(_volume)]
	return bool(bridge.call("eval", script, true))


func _cancel_web() -> void:
	var bridge := _web_bridge()
	if bridge == null:
		return
	bridge.call("eval", "if(window.fillTTS&&window.fillTTS.stop){window.fillTTS.stop();}if(window.speechSynthesis){window.speechSynthesis.cancel();}", true)


func _web_bridge() -> Object:
	if not Engine.has_singleton("JavaScriptBridge"):
		return null
	return Engine.get_singleton("JavaScriptBridge")
