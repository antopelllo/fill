extends SceneTree

## Golden-Master-Test für SaveManager nach der Auslagerung in SaveStore,
## PinService, ProfileStore und DailyStatsStore.
##
## Aufruf:
##   FILL_SAVE_DIR=/tmp/fill-save-roundtrip godot --headless --path . \
##     --script res://tools/check_save_roundtrip.gd
## Golden neu schreiben:
##   ... --script res://tools/check_save_roundtrip.gd -- --write-golden

const GOLDEN_PATH := "res://tools/fixtures/save_roundtrip_golden.json"

var _sm: Variant


func _init() -> void:
	_run.call_deferred()


func _canonical(value: Variant) -> String:
	if value is Dictionary:
		var keys: Array[String] = []
		for key in (value as Dictionary).keys():
			keys.append(str(key))
		keys.sort()
		var parts: Array[String] = []
		for key in keys:
			parts.append(JSON.stringify(key) + ":" + _canonical((value as Dictionary)[key]))
		return "{" + ",".join(parts) + "}"
	if value is Array:
		var parts: Array[String] = []
		for item in (value as Array):
			parts.append(_canonical(item))
		return "[" + ",".join(parts) + "]"
	if value is float and is_finite(value) and value == floor(value) and absf(value) < 1e15:
		return str(int(value))
	return JSON.stringify(value)


func _normalize(value: Variant, today: String) -> Variant:
	if value is Dictionary:
		var result := {}
		for raw_key in (value as Dictionary).keys():
			var key := str(raw_key)
			var out_key := "<TODAY>" if key == today else key
			if key in ["created", "at", "last_played", "updated_at"]:
				result[out_key] = "<DYNAMIC>"
			elif key in ["pin_salt", "pin_hash"]:
				result[out_key] = "<PIN>"
			elif key == "weekday" and (value as Dictionary)[raw_key] is String:
				result[out_key] = "<WEEKDAY>"
			elif key == "date" and (value as Dictionary)[raw_key] is String:
				result[out_key] = "<TODAY>" if str((value as Dictionary)[raw_key]) == today else "<DATE>"
			else:
				result[out_key] = _normalize((value as Dictionary)[raw_key], today)
		return result
	if value is Array:
		var result: Array = []
		for item in (value as Array):
			result.append(_normalize(item, today))
		return result
	if value is String and value == today:
		return "<TODAY>"
	return value


func _snapshot() -> Dictionary:
	_sm.call("reset_data")
	_sm.call("complete_profile_setup", "Mia", "avatar_002", 2, {})
	_sm.call("set_last_lesson", "fill_math", 2, "math_k2_place_value", "Stellenwerte", "regular")
	_sm.call("set_selected_grade", 2)
	_sm.call("set_pin", "1234")
	_sm.call("reset_pin_failures")
	_sm.call("record_daily_answer", true)
	_sm.call("record_daily_answer", false)
	_sm.call("record_daily_section")
	_sm.call("record_daily_time", 120.0)
	_sm.call("set_daily_learning_minutes", 25)
	_sm.call("set_subject_stats", "fill_math", {
		"sections_completed": 2, "sections_attempted": 3,
		"total_questions": 10, "correct_answers": 8,
		"total_time_seconds": 300, "last_played": 123
	})
	_sm.call("set_grade_stats", "fill_math", 2, {
		"sections_completed": 1, "sections_attempted": 2,
		"total_questions": 5, "correct_answers": 4,
		"total_time_seconds": 150, "last_played": 123
	})
	_sm.call("submit_highscore", "fill_flight", 15)
	_sm.call("set_section_value", "parent_settings", "tts_enabled", false, false)
	_sm.call("set_section_value", "parent_settings", "minigames_enabled", true, false)
	var second_id: String = _sm.call("add_child_profile", "Ben", "avatar_003", 1)
	_sm.call("set_section_value", "parent_settings", "daily_goal_tasks", 5, false)
	var first_id := str(_sm.call("get_child_profiles")[0].get("id", ""))
	_sm.call("switch_child", first_id)
	_sm.call("add_child_profile", "Clara", "girl", 3)
	_sm.call("save_data")
	_sm.call("save_data")
	var today: String = _sm.call("_today_key")
	var last_lesson: Dictionary = _sm.call("get_last_lesson")
	last_lesson.erase("at")
	return _normalize({
		"profile_name": _sm.call("get_profile_name"),
		"profile_avatar": _sm.call("get_profile_avatar"),
		"onboarded": _sm.call("is_profile_onboarded"),
		"selected_grade": _sm.call("get_selected_grade"),
		"pin_set": _sm.call("is_pin_set"),
		"pin_verify": _sm.call("verify_pin", "1234"),
		"pin_reject": _sm.call("verify_pin", "0000"),
		"children": _sm.call("get_child_profiles"),
		"active_child": _sm.call("get_active_child_id"),
		"second_id": second_id,
		"daily_stats": _sm.call("get_daily_stats"),
		"daily_history": _sm.call("get_daily_history"),
		"recent_days": _sm.call("get_recent_days", 7),
		"recent_totals": _sm.call("get_recent_totals", 7),
		"daily_goal": _sm.call("get_daily_goal"),
		"daily_learning_minutes": _sm.call("get_daily_learning_minutes"),
		"last_lesson": last_lesson,
		"subject_stats": _sm.call("get_subject_stats", "fill_math"),
		"grade_stats": _sm.call("get_grade_stats", "fill_math", 2),
		"highscore": _sm.call("get_highscore", "fill_flight"),
		"tts_enabled": _sm.call("is_tts_enabled"),
		"minigames_enabled": _sm.call("is_minigames_enabled"),
	}, today)


func _run() -> void:
	_sm = root.get_node_or_null("/root/SaveManager")
	if _sm == null:
		printerr("check_save_roundtrip: SaveManager-Autoload fehlt.")
		quit(1)
		return
	var snapshot := _snapshot()
	var save_path := str(_sm.get("_save_path"))
	var bak_path := str(_sm.get("_bak_path"))
	var tmp_path := str(_sm.get("_tmp_path"))
	var errors: Array[String] = []
	if not FileAccess.file_exists(save_path):
		errors.append("Save-Datei fehlt.")
	if not FileAccess.file_exists(bak_path):
		errors.append("Backup-Datei fehlt.")
	if FileAccess.file_exists(tmp_path):
		errors.append(".tmp-Datei blieb liegen.")
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(save_path)) if FileAccess.file_exists(save_path) else null
	if not (parsed is Dictionary):
		errors.append("Save-Datei ist kein gültiges JSON-Objekt.")
	# Zweiter SaveManager-Ladevorgang aus derselben Datei muss dieselben Daten liefern.
	_sm.call("load_data")
	var after_reload: Dictionary = _sm.call("get_daily_stats")
	if str(after_reload.get("date", "")) != str(_sm.call("_today_key")):
		errors.append("Tagesstatistik-Datum nach Neuladen falsch.")
	if not bool(_sm.call("verify_pin", "1234")):
		errors.append("PIN nach Neuladen nicht mehr gültig.")
	if errors.is_empty() and not _snapshot_matches(snapshot):
		errors.append("Daten nach load_data weichen vom Snapshot ab.")
	var serialized := JSON.stringify(JSON.parse_string(_canonical(snapshot)), "\t", false) + "\n"
	if OS.get_cmdline_user_args().has("--write-golden"):
		DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://tools/fixtures"))
		var out := FileAccess.open(GOLDEN_PATH, FileAccess.WRITE)
		out.store_string(serialized)
		out.close()
		print("check_save_roundtrip: Golden geschrieben (%d Bytes)." % serialized.length())
		quit(0)
		return
	if not FileAccess.file_exists(GOLDEN_PATH):
		errors.append("Golden fehlt: %s" % GOLDEN_PATH)
	else:
		var expected := FileAccess.get_file_as_string(GOLDEN_PATH)
		if expected != serialized:
			errors.append("Golden weicht ab (erwartet %d, aktuell %d Bytes)." % [expected.length(), serialized.length()])
	if not errors.is_empty():
		for error in errors:
			printerr("check_save_roundtrip: " + error)
		quit(1)
		return
	print("check_save_roundtrip: OK (Golden identisch, Reload stabil).")
	quit(0)


func _snapshot_matches(expected_snapshot: Dictionary) -> bool:
	var today: String = _sm.call("_today_key")
	var last_lesson: Dictionary = _sm.call("get_last_lesson")
	last_lesson.erase("at")
	var actual: Dictionary = _normalize({
		"profile_name": _sm.call("get_profile_name"),
		"profile_avatar": _sm.call("get_profile_avatar"),
		"onboarded": _sm.call("is_profile_onboarded"),
		"selected_grade": _sm.call("get_selected_grade"),
		"pin_set": _sm.call("is_pin_set"),
		"pin_verify": _sm.call("verify_pin", "1234"),
		"pin_reject": _sm.call("verify_pin", "0000"),
		"children": _sm.call("get_child_profiles"),
		"active_child": _sm.call("get_active_child_id"),
		"daily_stats": _sm.call("get_daily_stats"),
		"daily_history": _sm.call("get_daily_history"),
		"recent_days": _sm.call("get_recent_days", 7),
		"recent_totals": _sm.call("get_recent_totals", 7),
		"daily_goal": _sm.call("get_daily_goal"),
		"daily_learning_minutes": _sm.call("get_daily_learning_minutes"),
		"last_lesson": last_lesson,
		"subject_stats": _sm.call("get_subject_stats", "fill_math"),
		"grade_stats": _sm.call("get_grade_stats", "fill_math", 2),
		"highscore": _sm.call("get_highscore", "fill_flight"),
		"tts_enabled": _sm.call("is_tts_enabled"),
		"minigames_enabled": _sm.call("is_minigames_enabled"),
	}, today)
	for key in ["profile_name", "profile_avatar", "onboarded", "selected_grade", "pin_set", "pin_verify", "pin_reject", "children", "daily_stats", "daily_history", "recent_days", "recent_totals", "daily_goal", "daily_learning_minutes", "last_lesson", "subject_stats", "grade_stats", "highscore", "tts_enabled", "minigames_enabled"]:
		if _canonical(actual.get(key)) != _canonical(expected_snapshot.get(key)):
			printerr("check_save_roundtrip: Abweichung nach Neuladen bei " + key)
			printerr("  erwartet: " + _canonical(expected_snapshot.get(key)))
			printerr("  aktuell:  " + _canonical(actual.get(key)))
			return false
	return true
