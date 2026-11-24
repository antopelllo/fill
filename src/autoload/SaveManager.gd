extends Node

signal data_loaded
signal data_saved
signal data_reset

const SAVE_PATH := "user://save_data.json"
const TMP_PATH := "user://save_data.json.tmp"
const BAK_PATH := "user://save_data.bak"
const SAVE_VERSION := 1
const DAILY_GOAL_TASKS := 3
const PROFILE_AVATARS := ["girl", "boy", "neutral"]

const SUBJECT_STATS_DEFAULTS := {
	"sections_completed": 0,
	"sections_attempted": 0,
	"total_questions": 0,
	"correct_answers": 0,
	"total_time_seconds": 0,
	"last_played": 0
}

var _data: Dictionary = {}
var _save_timer: Timer


func _ready() -> void:
	_save_timer = Timer.new()
	_save_timer.name = "SaveDebounce"
	_save_timer.one_shot = true
	_save_timer.wait_time = 0.4
	_save_timer.timeout.connect(save_data)
	add_child(_save_timer)
	load_data()


func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_CLOSE_REQUEST or what == NOTIFICATION_APPLICATION_PAUSED:
		if not _data.is_empty():
			save_data()


func load_data() -> void:
	var loaded: Variant = null
	var source := ""
	loaded = _read_json(SAVE_PATH)
	if loaded is Dictionary:
		source = SAVE_PATH
	if not (loaded is Dictionary):
		loaded = _read_json(BAK_PATH)
		if loaded is Dictionary:
			source = BAK_PATH
	if not (loaded is Dictionary):
		loaded = _read_json(TMP_PATH)
		if loaded is Dictionary:
			source = TMP_PATH
	if loaded is Dictionary:
		_data = _merge_dicts(loaded as Dictionary, _build_defaults())
		var migrated := _migrate_data()
		if source != SAVE_PATH or migrated:
			save_data()
	else:
		_data = _build_defaults()
		save_data()
	data_loaded.emit()


func _migrate_data() -> bool:
	var changed := false
	var scores: Dictionary = get_section("highscores")
	if scores.has("flappy_fill"):
		if not scores.has("fill_flight"):
			scores["fill_flight"] = scores["flappy_fill"]
		scores.erase("flappy_fill")
		_data["highscores"] = scores
		changed = true
	return changed


func save_data() -> bool:
	if _data.is_empty():
		return false
	if _save_timer != null:
		_save_timer.stop()
	var file := FileAccess.open(TMP_PATH, FileAccess.WRITE)
	if file == null:
		push_error("SaveManager: Kann %s nicht schreiben." % TMP_PATH)
		return false
	file.store_string(JSON.stringify(_data, "\t", false))
	file.flush()
	file.close()
	var verify: Variant = _read_json(TMP_PATH)
	if not (verify is Dictionary):
		push_error("SaveManager: Temporäre Speicherdatei ist ungültig.")
		return false
	if FileAccess.file_exists(SAVE_PATH):
		if FileAccess.file_exists(BAK_PATH):
			DirAccess.remove_absolute(BAK_PATH)
		var backup_error := DirAccess.copy_absolute(SAVE_PATH, BAK_PATH)
		if backup_error != OK:
			push_warning("SaveManager: Backup fehlgeschlagen (%s)." % error_string(backup_error))
		if FileAccess.file_exists(SAVE_PATH):
			DirAccess.remove_absolute(SAVE_PATH)
	var rename_error := DirAccess.rename_absolute(TMP_PATH, SAVE_PATH)
	if rename_error != OK:
		var fallback := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
		if fallback == null:
			push_error("SaveManager: Speichern fehlgeschlagen (%s)." % error_string(rename_error))
			return false
		fallback.store_string(JSON.stringify(_data, "\t", false))
		fallback.flush()
		fallback.close()
		if FileAccess.file_exists(TMP_PATH):
			DirAccess.remove_absolute(TMP_PATH)
	data_saved.emit()
	return true


func request_save() -> void:
	if _save_timer == null:
		return
	_save_timer.start()


func reset_data() -> void:
	_data = _build_defaults()
	save_data()
	data_reset.emit()
	data_loaded.emit()


func reset_progress() -> void:
	_data["coins"] = 0
	_data["selected_grade"] = 0
	_data["completed_sections"] = 0
	_data["section_progress"] = {}
	_data["subject_analytics"] = {}
	_data["highscores"] = {}
	_data["review_queue"] = {}
	_data["review_history"] = {}
	_data["stickers"] = {}
	_data["weekly_quest"] = {"week": 0, "sections": 0, "rewarded": false}
	_data["weekly_stats"] = {"week": 0, "questions": 0, "correct": 0, "sections": 0, "time_seconds": 0}
	_data["daily_stats"] = {"date": "", "questions": 0, "correct": 0, "sections": 0}
	save_data()
	data_reset.emit()
	data_loaded.emit()


func get_data() -> Dictionary:
	return _data.duplicate(true)


func get_root(key: String, default_value: Variant = null) -> Variant:
	return _data.get(key, default_value)


func set_root(key: String, value: Variant, save_now: bool = false) -> void:
	_data[key] = value
	if save_now:
		save_data()
	else:
		request_save()


func get_section(section: String) -> Dictionary:
	var value: Variant = _data.get(section, {})
	if value is Dictionary:
		return (value as Dictionary).duplicate(true)
	return {}


func get_section_value(section: String, key: String, default_value: Variant = null) -> Variant:
	var section_data := get_section(section)
	return section_data.get(key, default_value)


func set_section_value(section: String, key: String, value: Variant, save_now: bool = false) -> void:
	var section_data: Dictionary = get_section(section)
	section_data[key] = value
	_data[section] = section_data
	if save_now:
		save_data()
	else:
		request_save()


func get_selected_grade() -> int:
	return clampi(int(_data.get("selected_grade", 0)), 0, 4)


func set_selected_grade(grade: int) -> void:
	_data["selected_grade"] = clampi(grade, 0, 4)
	request_save()


func get_profile() -> Dictionary:
	var profile: Dictionary = get_section("profile")
	return profile.duplicate(true)


func get_profile_name() -> String:
	var profile := get_profile()
	var name := str(profile.get("name", "")).strip_edges()
	return name if not name.is_empty() else "Freund"


func set_profile_name(name: String) -> void:
	var cleaned := name.strip_edges().substr(0, 18)
	set_section_value("profile", "name", cleaned, false)


func get_profile_avatar() -> String:
	var profile := get_profile()
	var avatar := str(profile.get("avatar", "girl"))
	return avatar if PROFILE_AVATARS.has(avatar) else "girl"


func set_profile_avatar(avatar: String) -> void:
	var safe_avatar := avatar if PROFILE_AVATARS.has(avatar) else "girl"
	set_section_value("profile", "avatar", safe_avatar, false)


func is_profile_onboarded() -> bool:
	var profile := get_profile()
	return bool(profile.get("onboarded", false))


func complete_profile_setup(name: String, avatar: String, grade: int) -> void:
	var cleaned := name.strip_edges().substr(0, 18)
	if cleaned.is_empty():
		cleaned = "Freund"
	var safe_avatar := avatar if PROFILE_AVATARS.has(avatar) else "girl"
	_data["profile"] = {
		"name": cleaned,
		"avatar": safe_avatar,
		"onboarded": true
	}
	_data["selected_grade"] = clampi(grade, 0, 4)
	save_data()


func _today_key() -> String:
	return Time.get_date_string_from_system()


func get_daily_stats() -> Dictionary:
	var stats: Dictionary = get_section("daily_stats")
	if str(stats.get("date", "")) != _today_key():
		stats = {"date": _today_key(), "questions": 0, "correct": 0, "sections": 0}
		_data["daily_stats"] = stats
		request_save()
	return stats.duplicate(true)


func record_daily_answer(correct: bool) -> void:
	var stats := get_daily_stats()
	stats["questions"] = int(stats.get("questions", 0)) + 1
	if correct:
		stats["correct"] = int(stats.get("correct", 0)) + 1
	_data["daily_stats"] = stats
	request_save()


func record_daily_section() -> void:
	var stats := get_daily_stats()
	stats["sections"] = int(stats.get("sections", 0)) + 1
	_data["daily_stats"] = stats
	request_save()


func get_daily_goal() -> int:
	return DAILY_GOAL_TASKS


func get_completed_sections() -> int:
	return int(_data.get("completed_sections", 0))


func set_completed_sections(value: int) -> void:
	_data["completed_sections"] = maxi(0, value)
	request_save()


func get_section_index(subject_id: String, grade: int) -> int:
	var progress := get_section("section_progress")
	var subject_progress: Variant = progress.get(subject_id, {})
	if not (subject_progress is Dictionary):
		return 0
	var stored: Variant = (subject_progress as Dictionary).get(str(clampi(grade, 0, 4)), 0)
	return maxi(0, int(stored))


func advance_section(subject_id: String, grade: int) -> int:
	if subject_id.is_empty():
		return 0
	var safe_grade := clampi(grade, 0, 4)
	var next_index := get_section_index(subject_id, safe_grade) + 1
	var progress := get_section("section_progress")
	var subject_progress: Dictionary = {}
	var existing: Variant = progress.get(subject_id, {})
	if existing is Dictionary:
		subject_progress = (existing as Dictionary).duplicate(true)
	subject_progress[str(safe_grade)] = next_index
	progress[subject_id] = subject_progress
	_data["section_progress"] = progress
	request_save()
	return next_index


func is_pin_set() -> bool:
	var parent: Dictionary = get_section("parent_settings")
	if not bool(parent.get("pin_setup_completed", false)):
		return false
	return not str(parent.get("pin", "")).is_empty()


func set_pin(pin: String) -> bool:
	var cleaned := pin.strip_edges()
	if cleaned.length() != 4 or not cleaned.is_valid_int():
		return false
	set_section_value("parent_settings", "pin", cleaned)
	set_section_value("parent_settings", "pin_setup_completed", true, true)
	return true


func verify_pin(pin: String) -> bool:
	var parent: Dictionary = get_section("parent_settings")
	if not bool(parent.get("pin_setup_completed", false)):
		return true
	return str(parent.get("pin", "")) == pin.strip_edges()


func is_minigames_enabled() -> bool:
	var parent: Dictionary = get_section("parent_settings")
	return bool(parent.get("minigames_enabled", true))


func set_minigames_enabled(enabled: bool) -> void:
	set_section_value("parent_settings", "minigames_enabled", enabled, true)


func is_task_generator_enabled() -> bool:
	var parent: Dictionary = get_section("parent_settings")
	return bool(parent.get("task_generator_enabled", false))


func set_task_generator_enabled(enabled: bool) -> void:
	set_section_value("parent_settings", "task_generator_enabled", enabled, true)


func is_tts_enabled() -> bool:
	var settings: Dictionary = get_section("settings")
	return bool(settings.get("tts_enabled", true))


func set_tts_enabled(enabled: bool) -> void:
	set_section_value("settings", "tts_enabled", enabled, true)


func is_neural_voice_enabled() -> bool:
	var settings: Dictionary = get_section("settings")
	return bool(settings.get("neural_voice_enabled", false))


func set_neural_voice_enabled(enabled: bool) -> void:
	set_section_value("settings", "neural_voice_enabled", enabled, false)
	set_section_value("settings", "neural_voice_initialized", true, true)


func is_neural_voice_initialized() -> bool:
	var settings: Dictionary = get_section("settings")
	return bool(settings.get("neural_voice_initialized", false))


func set_neural_voice_initialized() -> void:
	set_section_value("settings", "neural_voice_initialized", true, true)


func get_sfx_volume() -> float:
	return clampf(float(get_section_value("settings", "sfx_volume", 1.0)), 0.0, 1.0)


func set_sfx_volume(volume: float) -> void:
	set_section_value("settings", "sfx_volume", clampf(volume, 0.0, 1.0))


func get_tts_volume() -> float:
	return clampf(float(get_section_value("settings", "tts_volume", 1.0)), 0.0, 1.0)


func set_tts_volume(volume: float) -> void:
	set_section_value("settings", "tts_volume", clampf(volume, 0.0, 1.0))


func get_music_volume() -> float:
	return clampf(float(get_section_value("settings", "music_volume", 1.0)), 0.0, 1.0)


func set_music_volume(volume: float) -> void:
	set_section_value("settings", "music_volume", clampf(volume, 0.0, 1.0))


func get_highscore(game_id: String) -> int:
	var scores: Dictionary = get_section("highscores")
	return int(scores.get(game_id, 0))


func submit_highscore(game_id: String, score: int) -> bool:
	if game_id.is_empty():
		return false
	var scores: Dictionary = get_section("highscores")
	var current := int(scores.get(game_id, 0))
	if score <= current:
		return false
	scores[game_id] = score
	_data["highscores"] = scores
	request_save()
	return true


func get_subject_stats(subject_id: String) -> Dictionary:
	var analytics: Dictionary = get_section("subject_analytics")
	var stored: Variant = analytics.get(subject_id, {})
	var stats: Dictionary = SUBJECT_STATS_DEFAULTS.duplicate(true)
	if stored is Dictionary:
		for key in (stored as Dictionary).keys():
			stats[key] = (stored as Dictionary)[key]
	return stats


func set_subject_stats(subject_id: String, stats: Dictionary) -> void:
	if subject_id.is_empty():
		return
	var analytics: Dictionary = get_section("subject_analytics")
	analytics[subject_id] = stats.duplicate(true)
	_data["subject_analytics"] = analytics
	request_save()


func clear_subject_stats(subject_id: String) -> void:
	var analytics: Dictionary = get_section("subject_analytics")
	if analytics.has(subject_id):
		analytics.erase(subject_id)
		_data["subject_analytics"] = analytics
		request_save()


func _build_defaults() -> Dictionary:
	return {
		"save_version": SAVE_VERSION,
		"coins": 0,
		"selected_grade": 0,
		"completed_sections": 0,
		"profile": {
			"name": "",
			"avatar": "girl",
			"onboarded": false
		},
		"daily_stats": {
			"date": "",
			"questions": 0,
			"correct": 0,
			"sections": 0
		},
		"section_progress": {},
		"parent_settings": {
			"pin": "",
			"pin_setup_completed": false,
			"minigames_enabled": true,
			"task_generator_enabled": false
		},
		"subject_analytics": {},
		"highscores": {},
		"review_queue": {},
		"review_history": {},
		"stickers": {},
		"weekly_quest": {"week": 0, "sections": 0, "rewarded": false},
		"weekly_stats": {"week": 0, "questions": 0, "correct": 0, "sections": 0, "time_seconds": 0},
		"settings": {
			"tts_enabled": true,
			"neural_voice_enabled": false,
			"neural_voice_initialized": false,
			"sfx_volume": 1.0,
			"tts_volume": 1.0,
			"music_volume": 1.0
		}
	}


func _merge_dicts(loaded: Dictionary, defaults: Dictionary) -> Dictionary:
	var merged := defaults.duplicate(true)
	for key in loaded.keys():
		var loaded_value: Variant = loaded[key]
		if merged.has(key) and merged[key] is Dictionary and loaded_value is Dictionary:
			merged[key] = _merge_dicts(loaded_value as Dictionary, merged[key] as Dictionary)
		else:
			merged[key] = loaded_value
	return merged


func _read_json(path: String) -> Variant:
	if not FileAccess.file_exists(path):
		return null
	var file := FileAccess.open(path, FileAccess.READ)
	if file == null:
		return null
	var text := file.get_as_text()
	file.close()
	return JSON.parse_string(text)
