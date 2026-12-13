extends Node

signal data_loaded
signal data_saved
signal data_reset

const SAVE_PATH := "user://save_data.json"
const TMP_PATH := "user://save_data.json.tmp"
const BAK_PATH := "user://save_data.bak"
const SAVE_VERSION := 1
const DAILY_GOAL_TASKS := 10
const LEGACY_AVATARS := ["girl", "boy", "neutral"]
const PIN_HASH_VERSION := 2
const PIN_ITERATIONS := 50000
const PIN_SALT_BYTES := 16
const PIN_MAX_ATTEMPTS := 5
const PIN_LOCK_START_SECONDS := 30
const PIN_LOCK_MAX_SECONDS := 300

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
var _save_path := SAVE_PATH
var _tmp_path := TMP_PATH
var _bak_path := BAK_PATH


func _ready() -> void:
	_apply_test_paths()
	_save_timer = Timer.new()
	_save_timer.name = "SaveDebounce"
	_save_timer.one_shot = true
	_save_timer.wait_time = 0.4
	_save_timer.timeout.connect(save_data)
	add_child(_save_timer)
	load_data()


func _apply_test_paths() -> void:
	# Test-Seam: Tools/check_save.gd setzt FILL_SAVE_DIR auf ein temporäres
	# Verzeichnis, damit Tests den echten Spielstand nicht anfassen.
	var test_dir := OS.get_environment("FILL_SAVE_DIR")
	if test_dir.is_empty():
		return
	DirAccess.make_dir_recursive_absolute(test_dir)
	_save_path = test_dir.path_join("save_data.json")
	_tmp_path = test_dir.path_join("save_data.json.tmp")
	_bak_path = test_dir.path_join("save_data.bak")


func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_CLOSE_REQUEST or what == NOTIFICATION_APPLICATION_PAUSED:
		if not _data.is_empty():
			save_data()


func load_data() -> void:
	var loaded: Variant = null
	var source := ""
	loaded = _read_json(_save_path)
	if loaded is Dictionary:
		source = _save_path
	if not (loaded is Dictionary):
		loaded = _read_json(_bak_path)
		if loaded is Dictionary:
			source = _bak_path
	if not (loaded is Dictionary):
		loaded = _read_json(_tmp_path)
		if loaded is Dictionary:
			source = _tmp_path
	if loaded is Dictionary:
		_data = _merge_dicts(loaded as Dictionary, _build_defaults())
		var migrated := _migrate_data()
		if source != _save_path or migrated:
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
	# Alte Spielstände speicherten die PIN im Klartext. Beim Laden einmalig
	# durch Salt + PBKDF2-Hash ersetzen.
	var parent: Dictionary = get_section("parent_settings")
	var legacy_pin := str(parent.get("pin", "")).strip_edges()
	if not legacy_pin.is_empty():
		parent.erase("pin")
		parent.merge(_make_pin_record(legacy_pin), true)
		parent["pin_setup_completed"] = true
		parent["pin_failed_attempts"] = 0
		parent["pin_lock_until"] = 0
		_data["parent_settings"] = parent
		changed = true
	elif parent.has("pin"):
		parent.erase("pin")
		_data["parent_settings"] = parent
		changed = true
	return changed


func save_data() -> bool:
	if _data.is_empty():
		return false
	if _save_timer != null:
		_save_timer.stop()
	var file := FileAccess.open(_tmp_path, FileAccess.WRITE)
	if file == null:
		push_error("SaveManager: Kann %s nicht schreiben." % _tmp_path)
		return false
	file.store_string(JSON.stringify(_data, "\t", false))
	file.flush()
	file.close()
	var verify: Variant = _read_json(_tmp_path)
	if not (verify is Dictionary):
		push_error("SaveManager: Temporäre Speicherdatei ist ungültig.")
		return false
	if FileAccess.file_exists(_save_path):
		if FileAccess.file_exists(_bak_path):
			DirAccess.remove_absolute(_bak_path)
		var backup_error := DirAccess.copy_absolute(_save_path, _bak_path)
		if backup_error != OK:
			push_warning("SaveManager: Backup fehlgeschlagen (%s)." % error_string(backup_error))
		if FileAccess.file_exists(_save_path):
			DirAccess.remove_absolute(_save_path)
	var rename_error := DirAccess.rename_absolute(_tmp_path, _save_path)
	if rename_error != OK:
		push_error("SaveManager: Atomares Umbenennen fehlgeschlagen (%s)." % error_string(rename_error))
		# Nie direkt über den alten Spielstand schreiben: Backup zurückholen und
		# die geprüfte .tmp-Datei für den nächsten Start liegen lassen.
		if FileAccess.file_exists(_bak_path) and not FileAccess.file_exists(_save_path):
			var restore_error := DirAccess.copy_absolute(_bak_path, _save_path)
			if restore_error != OK:
				push_error("SaveManager: Backup-Wiederherstellung fehlgeschlagen (%s)." % error_string(restore_error))
		return false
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
	_data["certificates"] = {}
	_data["fuehrerscheine"] = {}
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


func set_last_lesson(subject_id: String, grade: int, section_id: String, section_title: String, mode: String = "regular") -> void:
	if subject_id.is_empty():
		return
	_data["last_lesson"] = {
		"subject_id": subject_id,
		"grade": clampi(grade, 0, 4),
		"section_id": section_id,
		"section_title": section_title,
		"mode": mode,
		"at": int(Time.get_unix_time_from_system())
	}
	request_save()


func get_last_lesson() -> Dictionary:
	var value: Variant = _data.get("last_lesson", {})
	return (value as Dictionary).duplicate(true) if value is Dictionary else {}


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


func is_valid_avatar(avatar: String) -> bool:
	if LEGACY_AVATARS.has(avatar) or avatar == "custom":
		return true
	if not avatar.begins_with("avatar_"):
		return false
	var number := avatar.substr(7)
	return number.length() == 3 and number.is_valid_int() and int(number) >= 1 and int(number) <= 300


func get_profile_avatar() -> String:
	var profile := get_profile()
	var avatar := str(profile.get("avatar", "girl"))
	return avatar if is_valid_avatar(avatar) else "girl"


func set_profile_avatar(avatar: String) -> void:
	var safe_avatar := avatar if is_valid_avatar(avatar) else "girl"
	set_section_value("profile", "avatar", safe_avatar, false)
	if safe_avatar != "custom":
		var profile := get_section("profile")
		if profile is Dictionary and profile.has("avatar_config"):
			profile.erase("avatar_config")
			set_section_value("profile", "avatar_config", null, false)


func get_profile_avatar_config() -> Dictionary:
	var profile := get_profile()
	var value: Variant = profile.get("avatar_config", {})
	return (value as Dictionary).duplicate(true) if value is Dictionary else {}


func set_profile_avatar_config(config: Dictionary) -> void:
	set_section_value("profile", "avatar_config", config.duplicate(true), false)


func is_profile_onboarded() -> bool:
	var profile := get_profile()
	return bool(profile.get("onboarded", false))


func complete_profile_setup(name: String, avatar: String, grade: int, avatar_config: Dictionary = {}) -> void:
	var cleaned := name.strip_edges().substr(0, 18)
	if cleaned.is_empty():
		cleaned = "Freund"
	var safe_avatar := avatar if is_valid_avatar(avatar) else "girl"
	var profile_data := {
		"name": cleaned,
		"avatar": safe_avatar,
		"onboarded": true
	}
	if not avatar_config.is_empty():
		profile_data["avatar"] = "custom"
		profile_data["avatar_config"] = avatar_config.duplicate(true)
	elif safe_avatar == "custom":
		profile_data["avatar"] = "girl"
	_data["profile"] = profile_data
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
	return not str(parent.get("pin_hash", "")).is_empty() or not str(parent.get("pin", "")).is_empty()


func set_pin(pin: String) -> bool:
	var cleaned := pin.strip_edges()
	if cleaned.length() != 4 or not cleaned.is_valid_int():
		return false
	var parent: Dictionary = get_section("parent_settings")
	parent.erase("pin")
	parent.merge(_make_pin_record(cleaned), true)
	parent["pin_setup_completed"] = true
	parent["pin_failed_attempts"] = 0
	parent["pin_lock_until"] = 0
	_data["parent_settings"] = parent
	save_data()
	return true


func verify_pin(pin: String) -> bool:
	var parent: Dictionary = get_section("parent_settings")
	if not bool(parent.get("pin_setup_completed", false)):
		return true
	var legacy := str(parent.get("pin", "")).strip_edges()
	if not legacy.is_empty():
		# Fallback, falls die Migration beim Laden nicht lief.
		if constant_time_compare_str(legacy, pin.strip_edges()):
			set_pin(pin)
			return true
		return false
	if _pin_lock_remaining(parent) > 0:
		return false
	var salt := Marshalls.base64_to_raw(str(parent.get("pin_salt", "")))
	var expected := Marshalls.base64_to_raw(str(parent.get("pin_hash", "")))
	if salt.is_empty() or expected.is_empty():
		return false
	var iterations := maxi(1, int(parent.get("pin_iterations", PIN_ITERATIONS)))
	var actual := _pbkdf2_sha256(pin.strip_edges(), salt, iterations)
	return constant_time_compare_bytes(expected, actual)


func reset_pin_failures() -> void:
	var parent: Dictionary = get_section("parent_settings")
	if int(parent.get("pin_failed_attempts", 0)) == 0 and int(parent.get("pin_lock_until", 0)) == 0:
		return
	parent["pin_failed_attempts"] = 0
	parent["pin_lock_until"] = 0
	_data["parent_settings"] = parent
	request_save()


func register_pin_failure() -> int:
	var parent: Dictionary = get_section("parent_settings")
	_expire_pin_lock(parent)
	var attempts := int(parent.get("pin_failed_attempts", 0)) + 1
	parent["pin_failed_attempts"] = attempts
	var lock_seconds := 0
	if attempts >= PIN_MAX_ATTEMPTS:
		var stage := attempts - PIN_MAX_ATTEMPTS + 1
		lock_seconds = mini(PIN_LOCK_START_SECONDS * int(pow(2.0, stage - 1)), PIN_LOCK_MAX_SECONDS)
		parent["pin_lock_until"] = int(Time.get_unix_time_from_system()) + lock_seconds
	_data["parent_settings"] = parent
	save_data()
	return lock_seconds


func get_pin_lock_remaining() -> int:
	return _pin_lock_remaining(get_section("parent_settings"))


func get_pin_attempts_left() -> int:
	var parent: Dictionary = get_section("parent_settings")
	_expire_pin_lock(parent)
	return maxi(0, PIN_MAX_ATTEMPTS - int(parent.get("pin_failed_attempts", 0)))


func _pin_lock_remaining(parent: Dictionary) -> int:
	var lock_until := int(parent.get("pin_lock_until", 0))
	if lock_until <= 0:
		return 0
	var now := int(Time.get_unix_time_from_system())
	return maxi(0, lock_until - now)


func _expire_pin_lock(parent: Dictionary) -> void:
	if int(parent.get("pin_lock_until", 0)) <= 0:
		return
	var now := int(Time.get_unix_time_from_system())
	if now < int(parent.get("pin_lock_until", 0)):
		return
	parent["pin_lock_until"] = 0
	parent["pin_failed_attempts"] = 0
	_data["parent_settings"] = parent
	request_save()


func _make_pin_record(pin: String) -> Dictionary:
	var salt := Crypto.new().generate_random_bytes(PIN_SALT_BYTES)
	var digest := _pbkdf2_sha256(pin, salt, PIN_ITERATIONS)
	return {
		"pin_salt": Marshalls.raw_to_base64(salt),
		"pin_hash": Marshalls.raw_to_base64(digest),
		"pin_iterations": PIN_ITERATIONS,
		"pin_version": PIN_HASH_VERSION
	}


func _pbkdf2_sha256(password: String, salt: PackedByteArray, iterations: int) -> PackedByteArray:
	var crypto := Crypto.new()
	var key := password.to_utf8_buffer()
	var block_salt := salt.duplicate()
	block_salt.append_array(PackedByteArray([0, 0, 0, 1]))
	var u := crypto.hmac_digest(HashingContext.HASH_SHA256, key, block_salt)
	var result := u.duplicate()
	for i in range(1, iterations):
		u = crypto.hmac_digest(HashingContext.HASH_SHA256, key, u)
		for j in result.size():
			result[j] = result[j] ^ u[j]
	return result


func constant_time_compare_bytes(a: PackedByteArray, b: PackedByteArray) -> bool:
	if a.size() != b.size():
		return false
	var diff := 0
	for i in a.size():
		diff |= int(a[i]) ^ int(b[i])
	return diff == 0


func constant_time_compare_str(a: String, b: String) -> bool:
	return constant_time_compare_bytes(a.to_utf8_buffer(), b.to_utf8_buffer())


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


func is_tts_autoplay() -> bool:
	var settings: Dictionary = get_section("settings")
	return bool(settings.get("tts_autoplay", false))


func set_tts_autoplay(enabled: bool) -> void:
	set_section_value("settings", "tts_autoplay", enabled, true)


func is_reduced_motion() -> bool:
	var settings: Dictionary = get_section("settings")
	return bool(settings.get("reduced_motion", false))


func set_reduced_motion(enabled: bool) -> void:
	set_section_value("settings", "reduced_motion", enabled, true)


func get_break_reminder_minutes() -> int:
	var settings: Dictionary = get_section("settings")
	return clampi(int(settings.get("break_reminder_minutes", 0)), 0, 120)


func set_break_reminder_minutes(minutes: int) -> void:
	set_section_value("settings", "break_reminder_minutes", clampi(minutes, 0, 120), true)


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


func get_media_volume() -> float:
	return clampf(float(get_section_value("settings", "media_volume", 1.0)), 0.0, 1.0)


func set_media_volume(volume: float) -> void:
	set_section_value("settings", "media_volume", clampf(volume, 0.0, 1.0))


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
		"last_lesson": {},
		"completed_sections": 0,
		"profile": {
			"name": "",
			"avatar": "avatar_001",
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
			"pin_hash": "",
			"pin_salt": "",
			"pin_iterations": PIN_ITERATIONS,
			"pin_version": PIN_HASH_VERSION,
			"pin_failed_attempts": 0,
			"pin_lock_until": 0,
			"pin_setup_completed": false,
			"minigames_enabled": true,
			"task_generator_enabled": false
		},
		"subject_analytics": {},
		"highscores": {},
		"review_queue": {},
		"review_history": {},
		"stickers": {},
		"certificates": {},
		"fuehrerscheine": {},
		"weekly_quest": {"week": 0, "sections": 0, "rewarded": false},
		"weekly_stats": {"week": 0, "questions": 0, "correct": 0, "sections": 0, "time_seconds": 0},
		"settings": {
			"tts_enabled": true,
			"tts_autoplay": false,
			"reduced_motion": false,
			"break_reminder_minutes": 0,
			"neural_voice_enabled": false,
			"neural_voice_initialized": false,
			"sfx_volume": 1.0,
			"tts_volume": 1.0,
			"media_volume": 1.0,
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
