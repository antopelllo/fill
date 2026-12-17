extends Node

signal data_loaded
signal data_saved
signal data_reset
signal child_switched(child_id: String)
signal children_changed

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
const CHILD_LIMIT := 4
const DAILY_HISTORY_DAYS := 90
const CHILD_SCOPED_KEYS := [
	"profile", "coins", "selected_grade", "last_lesson", "completed_sections",
	"daily_stats", "daily_history", "section_progress", "subject_analytics",
	"grade_analytics", "highscores", "review_queue", "review_history",
	"stickers", "certificates", "fuehrerscheine", "weekly_quest", "weekly_stats",
	"wimmel", "daily_learning_minutes"
]

const SUBJECT_STATS_DEFAULTS := {
	"sections_completed": 0,
	"sections_attempted": 0,
	"total_questions": 0,
	"correct_answers": 0,
	"total_time_seconds": 0,
	"last_played": 0
}

const GRADE_STATS_DEFAULTS := {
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
		_migrate_data()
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
	# Mehrmand-Spielstände und neue Auswertungen für alte Saves ergänzen.
	var legacy_parent := get_section("parent_settings")
	if legacy_parent.has("daily_learning_minutes"):
		_data["daily_learning_minutes"] = clampi(int(legacy_parent.get("daily_learning_minutes", 15)), 5, 60)
		legacy_parent.erase("daily_learning_minutes")
		_data["parent_settings"] = legacy_parent
		changed = true
	if not (_data.has("daily_learning_minutes")):
		_data["daily_learning_minutes"] = 15
		changed = true
	if not (_data.get("daily_history", null) is Dictionary):
		_data["daily_history"] = {}
		changed = true
	if (_data.get("daily_history", {}) as Dictionary).is_empty():
		var current_day := get_section("daily_stats")
		if str(current_day.get("date", "")) == _today_key():
			var day_questions := int(current_day.get("questions", 0))
			var day_time := int(current_day.get("time_seconds", 0))
			if day_questions > 0 or day_time > 0 or int(current_day.get("sections", 0)) > 0:
				var seeded := _daily_defaults()
				seeded["date"] = _today_key()
				seeded["questions"] = day_questions
				seeded["correct"] = int(current_day.get("correct", 0))
				seeded["sections"] = int(current_day.get("sections", 0))
				seeded["time_seconds"] = day_time
				_data["daily_history"] = {_today_key(): seeded}
				changed = true
	if not (_data.get("grade_analytics", null) is Dictionary):
		_data["grade_analytics"] = {}
		changed = true
	if (_data.get("grade_analytics", {}) as Dictionary).is_empty():
		var subject_stats := get_section("subject_analytics")
		if not subject_stats.is_empty():
			var seeded_grades := {}
			for subject_id in subject_stats.keys():
				var subject_entry: Variant = subject_stats[subject_id]
				if subject_entry is Dictionary:
					seeded_grades[str(subject_id)] = {str(get_selected_grade()): (subject_entry as Dictionary).duplicate(true)}
			if not seeded_grades.is_empty():
				_data["grade_analytics"] = seeded_grades
				changed = true
	if not (_data.get("child_snapshots", null) is Dictionary):
		_data["child_snapshots"] = {}
		changed = true
	var children_value: Variant = _data.get("children", [])
	if not (children_value is Array) or (children_value as Array).is_empty():
		var active_id := _new_child_id()
		var profile := get_section("profile")
		var child := {
			"id": active_id,
			"name": str(profile.get("name", "")).strip_edges(),
			"avatar": str(profile.get("avatar", "avatar_001")),
			"grade": get_selected_grade(),
			"created": int(Time.get_unix_time_from_system())
		}
		if str(child.get("name", "")).is_empty():
			child["name"] = "Kind 1"
		_data["children"] = [child]
		_data["active_child_id"] = active_id
		changed = true
	else:
		var children := children_value as Array
		var active_id := str(_data.get("active_child_id", ""))
		var valid_ids: Array[String] = []
		for entry in children:
			if entry is Dictionary:
				var id := str((entry as Dictionary).get("id", ""))
				if not id.is_empty():
					valid_ids.append(id)
		if active_id.is_empty() or not valid_ids.has(active_id):
			_data["active_child_id"] = valid_ids[0] if not valid_ids.is_empty() else ""
			changed = true
	_sync_active_child_meta()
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
	_migrate_data()
	save_data()
	data_reset.emit()
	data_loaded.emit()


func reset_progress() -> void:
	_data["coins"] = 0
	_data["selected_grade"] = 0
	_data["completed_sections"] = 0
	_data["section_progress"] = {}
	_data["subject_analytics"] = {}
	_data["grade_analytics"] = {}
	_data["highscores"] = {}
	_data["review_queue"] = {}
	_data["review_history"] = {}
	_data["stickers"] = {}
	_data["certificates"] = {}
	_data["fuehrerscheine"] = {}
	_data["weekly_quest"] = {"week": 0, "sections": 0, "rewarded": false}
	_data["weekly_stats"] = {"week": 0, "questions": 0, "correct": 0, "sections": 0, "time_seconds": 0}
	_data["daily_stats"] = {"date": "", "questions": 0, "correct": 0, "sections": 0, "time_seconds": 0}
	_data["daily_history"] = {}
	_sync_active_child_meta()
	save_data()
	data_reset.emit()
	data_loaded.emit()


func get_child_profiles() -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	var raw: Variant = _data.get("children", [])
	if not (raw is Array):
		return result
	var active_id := get_active_child_id()
	var profile := get_profile()
	var profile_name := str(profile.get("name", "")).strip_edges()
	for entry in raw as Array:
		if not (entry is Dictionary):
			continue
		var child := (entry as Dictionary).duplicate(true)
		if str(child.get("id", "")) == active_id:
			if not profile_name.is_empty():
				child["name"] = profile_name
			child["avatar"] = get_profile_avatar()
			child["grade"] = get_selected_grade()
			child["active"] = true
		else:
			child["active"] = false
		result.append(child)
	return result


func get_active_child_id() -> String:
	return str(_data.get("active_child_id", ""))


func get_child_limit() -> int:
	return CHILD_LIMIT


func get_active_child() -> Dictionary:
	var active_id := get_active_child_id()
	for child in get_child_profiles():
		if str(child.get("id", "")) == active_id:
			return child
	return {}


func add_child_profile(display_name: String, avatar: String = "avatar_001", grade: int = 0) -> String:
	var children := get_child_profiles()
	if children.size() >= CHILD_LIMIT:
		return ""
	_store_active_child()
	var id := _new_child_id()
	var safe_name := display_name.strip_edges().substr(0, 18)
	if safe_name.is_empty():
		safe_name = "Kind %d" % (children.size() + 1)
	var snapshot := _default_child_snapshot(safe_name, avatar, grade)
	var snapshots: Dictionary = _data.get("child_snapshots", {})
	snapshots[id] = snapshot
	_data["child_snapshots"] = snapshots
	var raw: Array = _data.get("children", [])
	raw.append({
		"id": id,
		"name": safe_name,
		"avatar": avatar if is_valid_avatar(avatar) and avatar != "custom" else "avatar_001",
		"grade": clampi(grade, 0, 4),
		"created": int(Time.get_unix_time_from_system())
	})
	_data["children"] = raw
	_data["active_child_id"] = id
	_apply_child_snapshot(snapshot)
	save_data()
	children_changed.emit()
	child_switched.emit(id)
	data_loaded.emit()
	return id


func switch_child(child_id: String) -> bool:
	if child_id.is_empty() or child_id == get_active_child_id():
		return false
	var snapshots: Dictionary = _data.get("child_snapshots", {})
	if not snapshots.has(child_id):
		return false
	_store_active_child()
	snapshots = _data.get("child_snapshots", {})
	var snapshot: Variant = snapshots.get(child_id, {})
	if not (snapshot is Dictionary):
		return false
	_apply_child_snapshot(snapshot as Dictionary)
	_data["active_child_id"] = child_id
	_sync_active_child_meta()
	save_data()
	children_changed.emit()
	child_switched.emit(child_id)
	data_loaded.emit()
	return true


func remove_child_profile(child_id: String) -> bool:
	if child_id.is_empty():
		return false
	var raw: Variant = _data.get("children", [])
	if not (raw is Array):
		return false
	var children := raw as Array
	if children.size() <= 1:
		return false
	var remove_index := -1
	for index in children.size():
		if children[index] is Dictionary and str((children[index] as Dictionary).get("id", "")) == child_id:
			remove_index = index
			break
	if remove_index < 0:
		return false
	var was_active := child_id == get_active_child_id()
	if not was_active:
		_store_active_child()
	var snapshots: Dictionary = _data.get("child_snapshots", {})
	snapshots.erase(child_id)
	children.remove_at(remove_index)
	_data["children"] = children
	_data["child_snapshots"] = snapshots
	if was_active:
		var next_id := ""
		for entry in children:
			if entry is Dictionary:
				next_id = str((entry as Dictionary).get("id", ""))
				if not next_id.is_empty():
					break
		if next_id.is_empty():
			return false
		_data["active_child_id"] = next_id
		var next_snapshot_value: Variant = snapshots.get(next_id, {})
		var next_snapshot: Dictionary = next_snapshot_value if next_snapshot_value is Dictionary else {}
		_apply_child_snapshot(next_snapshot)
		_sync_active_child_meta()
		save_data()
		children_changed.emit()
		child_switched.emit(next_id)
		data_loaded.emit()
	else:
		_sync_active_child_meta()
		save_data()
		children_changed.emit()
	return true


func _store_active_child() -> void:
	var active_id := get_active_child_id()
	if active_id.is_empty():
		return
	var snapshot: Dictionary = {}
	for key in CHILD_SCOPED_KEYS:
		var value: Variant = _data.get(key, null)
		snapshot[key] = value.duplicate(true) if value is Dictionary or value is Array else value
	var snapshots: Dictionary = _data.get("child_snapshots", {})
	snapshots[active_id] = snapshot
	_data["child_snapshots"] = snapshots
	_sync_active_child_meta()


func _apply_child_snapshot(snapshot: Dictionary) -> void:
	var defaults := _build_defaults()
	for key in CHILD_SCOPED_KEYS:
		var value: Variant = snapshot.get(key, defaults.get(key, null))
		_data[key] = value.duplicate(true) if value is Dictionary or value is Array else value
	_data["profile"] = _merge_dicts(
		_data.get("profile", {}) as Dictionary if _data.get("profile", {}) is Dictionary else {},
		defaults.get("profile", {}) as Dictionary
	)


func _default_child_snapshot(display_name: String, avatar: String, grade: int) -> Dictionary:
	var defaults := _build_defaults()
	var snapshot: Dictionary = {}
	for key in CHILD_SCOPED_KEYS:
		var value: Variant = defaults.get(key, null)
		snapshot[key] = value.duplicate(true) if value is Dictionary or value is Array else value
	var safe_avatar := avatar if is_valid_avatar(avatar) and avatar != "custom" else "avatar_001"
	snapshot["profile"] = {
		"name": display_name.strip_edges().substr(0, 18),
		"avatar": safe_avatar,
		"onboarded": true
	}
	snapshot["selected_grade"] = clampi(grade, 0, 4)
	return snapshot


func _sync_active_child_meta() -> void:
	var active_id := get_active_child_id()
	if active_id.is_empty():
		return
	var raw: Variant = _data.get("children", [])
	if not (raw is Array):
		return
	var children := raw as Array
	var profile := get_profile()
	var profile_name := str(profile.get("name", "")).strip_edges()
	for index in children.size():
		if not (children[index] is Dictionary):
			continue
		var entry := children[index] as Dictionary
		if str(entry.get("id", "")) != active_id:
			continue
		if not profile_name.is_empty():
			entry["name"] = profile_name
		entry["avatar"] = get_profile_avatar()
		entry["grade"] = get_selected_grade()
		children[index] = entry
		break
	_data["children"] = children


func _new_child_id() -> String:
	var raw: Variant = _data.get("children", [])
	var highest := 0
	if raw is Array:
		for entry in raw as Array:
			if not (entry is Dictionary):
				continue
			var id := str((entry as Dictionary).get("id", ""))
			if id.begins_with("child_") and id.substr(6).is_valid_int():
				highest = maxi(highest, int(id.substr(6)))
	return "child_%d" % (highest + 1)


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
	_sync_active_child_meta()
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
	_sync_active_child_meta()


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
	_sync_active_child_meta()


func get_profile_avatar_config() -> Dictionary:
	var profile := get_profile()
	var value: Variant = profile.get("avatar_config", {})
	return (value as Dictionary).duplicate(true) if value is Dictionary else {}


func set_profile_avatar_config(config: Dictionary) -> void:
	set_section_value("profile", "avatar_config", config.duplicate(true), false)
	_sync_active_child_meta()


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
	_sync_active_child_meta()
	save_data()


func _today_key() -> String:
	return Time.get_date_string_from_system()


func _daily_defaults() -> Dictionary:
	return {"date": "", "questions": 0, "correct": 0, "sections": 0, "time_seconds": 0}


func get_daily_stats() -> Dictionary:
	var stats: Dictionary = get_section("daily_stats")
	if str(stats.get("date", "")) != _today_key():
		stats = _daily_defaults()
		stats["date"] = _today_key()
		_data["daily_stats"] = stats
		request_save()
	for key in _daily_defaults().keys():
		if not stats.has(key):
			stats[key] = _daily_defaults()[key]
	return stats.duplicate(true)


func _daily_history_entry(history: Dictionary, date_key: String) -> Dictionary:
	var entry: Variant = history.get(date_key, null)
	if not (entry is Dictionary):
		entry = _daily_defaults()
		(entry as Dictionary)["date"] = date_key
	return (entry as Dictionary).duplicate(true)


func _store_daily_history(date_key: String, entry: Dictionary) -> void:
	var history: Dictionary = get_root("daily_history", {})
	if not (history is Dictionary):
		history = {}
	history[date_key] = entry.duplicate(true)
	var keys: Array = history.keys()
	keys.sort()
	while keys.size() > DAILY_HISTORY_DAYS:
		history.erase(str(keys[0]))
		keys.pop_front()
	_data["daily_history"] = history


func record_daily_answer(correct: bool) -> void:
	var stats := get_daily_stats()
	stats["questions"] = int(stats.get("questions", 0)) + 1
	if correct:
		stats["correct"] = int(stats.get("correct", 0)) + 1
	_data["daily_stats"] = stats
	var date_key := _today_key()
	var history: Dictionary = get_root("daily_history", {})
	if not (history is Dictionary):
		history = {}
	var day := _daily_history_entry(history, date_key)
	day["questions"] = int(day.get("questions", 0)) + 1
	if correct:
		day["correct"] = int(day.get("correct", 0)) + 1
	_store_daily_history(date_key, day)
	request_save()


func record_daily_section() -> void:
	var stats := get_daily_stats()
	stats["sections"] = int(stats.get("sections", 0)) + 1
	_data["daily_stats"] = stats
	var date_key := _today_key()
	var history: Dictionary = get_root("daily_history", {})
	if not (history is Dictionary):
		history = {}
	var day := _daily_history_entry(history, date_key)
	day["sections"] = int(day.get("sections", 0)) + 1
	_store_daily_history(date_key, day)
	request_save()


func record_daily_time(seconds: float) -> void:
	var rounded := maxi(0, int(round(seconds)))
	if rounded <= 0:
		return
	var stats := get_daily_stats()
	stats["time_seconds"] = int(stats.get("time_seconds", 0)) + rounded
	_data["daily_stats"] = stats
	var date_key := _today_key()
	var history: Dictionary = get_root("daily_history", {})
	if not (history is Dictionary):
		history = {}
	var day := _daily_history_entry(history, date_key)
	day["time_seconds"] = int(day.get("time_seconds", 0)) + rounded
	_store_daily_history(date_key, day)
	request_save()


func get_daily_history() -> Dictionary:
	var value: Variant = get_root("daily_history", {})
	return (value as Dictionary).duplicate(true) if value is Dictionary else {}


func get_recent_days(day_count: int = 7) -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	var history := get_daily_history()
	var now := int(Time.get_unix_time_from_system())
	var zone := Time.get_time_zone_from_system()
	var bias_seconds := int(zone.get("bias", 0)) * 60
	var weekday_labels := ["So", "Mo", "Di", "Mi", "Do", "Fr", "Sa"]
	for offset in range(maxi(1, day_count) - 1, -1, -1):
		var local_unix_day := now + bias_seconds - offset * 86400
		var date_key := Time.get_date_string_from_unix_time(local_unix_day)
		var entry := _daily_history_entry(history, date_key)
		var datetime := Time.get_datetime_dict_from_unix_time(local_unix_day)
		entry["date"] = date_key
		entry["weekday"] = weekday_labels[clampi(int(datetime.get("weekday", 0)), 0, 6)]
		result.append(entry)
	return result


func get_recent_totals(day_count: int = 7) -> Dictionary:
	var totals := {"questions": 0, "correct": 0, "sections": 0, "time_seconds": 0, "active_days": 0}
	for day in get_recent_days(day_count):
		var questions := int(day.get("questions", 0))
		var time_seconds := int(day.get("time_seconds", 0))
		if questions <= 0 and time_seconds <= 0 and int(day.get("sections", 0)) <= 0:
			continue
		totals["questions"] += questions
		totals["correct"] += int(day.get("correct", 0))
		totals["sections"] += int(day.get("sections", 0))
		totals["time_seconds"] += time_seconds
		totals["active_days"] += 1
	return totals


func get_daily_goal() -> int:
	return DAILY_GOAL_TASKS


func get_daily_learning_minutes() -> int:
	return clampi(int(_data.get("daily_learning_minutes", 15)), 5, 60)


func set_daily_learning_minutes(minutes: int) -> void:
	_data["daily_learning_minutes"] = clampi(minutes, 5, 60)
	request_save()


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
	return clampf(float(get_section_value("settings", "sfx_volume", 0.2)), 0.0, 1.0)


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
	return clampf(float(get_section_value("settings", "music_volume", 0.2)), 0.0, 1.0)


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


func get_grade_stats(subject_id: String, grade: int) -> Dictionary:
	var analytics: Dictionary = get_section("grade_analytics")
	var subject_entry: Variant = analytics.get(subject_id, {})
	var stored: Variant = (subject_entry as Dictionary).get(str(clampi(grade, 0, 4)), {}) if subject_entry is Dictionary else {}
	var stats: Dictionary = GRADE_STATS_DEFAULTS.duplicate(true)
	if stored is Dictionary:
		for key in (stored as Dictionary).keys():
			stats[key] = (stored as Dictionary)[key]
	return stats


func set_grade_stats(subject_id: String, grade: int, stats: Dictionary) -> void:
	if subject_id.is_empty():
		return
	var analytics: Dictionary = get_section("grade_analytics")
	var subject_entry: Dictionary = {}
	var existing: Variant = analytics.get(subject_id, {})
	if existing is Dictionary:
		subject_entry = (existing as Dictionary).duplicate(true)
	subject_entry[str(clampi(grade, 0, 4))] = stats.duplicate(true)
	analytics[subject_id] = subject_entry
	_data["grade_analytics"] = analytics
	request_save()


func clear_grade_stats(subject_id: String) -> void:
	var analytics: Dictionary = get_section("grade_analytics")
	if analytics.has(subject_id):
		analytics.erase(subject_id)
		_data["grade_analytics"] = analytics
		request_save()


func _build_defaults() -> Dictionary:
	return {
		"save_version": SAVE_VERSION,
		"coins": 0,
		"selected_grade": 0,
		"daily_learning_minutes": 15,
		"last_lesson": {},
		"completed_sections": 0,
		"profile": {
			"name": "",
			"avatar": "avatar_001",
			"onboarded": false
		},
		"children": [],
		"active_child_id": "",
		"child_snapshots": {},
		"daily_stats": {
			"date": "",
			"questions": 0,
			"correct": 0,
			"sections": 0,
			"time_seconds": 0
		},
		"daily_history": {},
		"section_progress": {},
		"grade_analytics": {},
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
		"wimmel": {"missions": {}, "album": {}},
		"settings": {
			"tts_enabled": true,
			"tts_autoplay": false,
			"reduced_motion": false,
			"break_reminder_minutes": 0,
			"neural_voice_enabled": false,
			"neural_voice_initialized": false,
			"sfx_volume": 0.2,
			"tts_volume": 1.0,
			"media_volume": 1.0,
			"music_volume": 0.2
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
