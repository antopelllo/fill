extends Node

signal rewards_changed
signal sticker_unlocked(sticker: Dictionary)

const WEEK_SECONDS := 604800
const QUEST_TARGET := 3
const QUEST_COINS := 3
const WEEKLY_TROPHY_ARTS := [
	"res://assets/ui/stickers/weekly_trophy.png",
	"res://assets/ui/stickers/weekly_trophy_alt.png"
]
const STICKER_CATALOG := "res://data/stickers.json"
const COLLECTIBLE_KINDS := ["subject_grade", "grade", "mastery", "code_stars"]
const SUBJECT_IDS := {
	"math": "fill_math",
	"deutsch": "fill_deutsch",
	"english": "fill_english",
	"sach": "fill_sachunterricht",
	"code": "fill_code",
	"medien": "fill_medienkompetenz"
}
const LESSON_PREFIXES := {
	"fill_deutsch": "deutsch",
	"fill_english": "english",
	"fill_sachunterricht": "sachunterricht",
	"fill_medienkompetenz": "medien"
}

var _catalog: Array[Dictionary] = []
var _catalog_by_id: Dictionary = {}
var _catalog_order: Dictionary = {}
var _catalog_loaded := false
var _base_cache: Dictionary = {}
var _migrating := false


func _ready() -> void:
	_ensure_catalog()
	SaveManager.data_loaded.connect(_on_data_loaded)
	SaveManager.data_reset.connect(_on_data_reset)
	call_deferred("_migrate_legacy_stickers")


func _on_data_loaded() -> void:
	_ensure_catalog()
	call_deferred("_migrate_legacy_stickers")


func _on_data_reset() -> void:
	rewards_changed.emit()


func _ensure_catalog() -> void:
	if _catalog_loaded:
		return
	_catalog_loaded = true
	_catalog.clear()
	_catalog_by_id.clear()
	_catalog_order.clear()
	if not FileAccess.file_exists(STICKER_CATALOG):
		return
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(STICKER_CATALOG))
	if not (parsed is Dictionary):
		return
	var entries: Variant = (parsed as Dictionary).get("stickers", [])
	if not (entries is Array):
		return
	for entry in entries:
		if not (entry is Dictionary):
			continue
		var data := (entry as Dictionary).duplicate(true)
		var sticker_id := str(data.get("id", ""))
		if sticker_id.is_empty():
			continue
		_catalog.append(data)
		_catalog_by_id[sticker_id] = data
		_catalog_order[sticker_id] = _catalog_order.size()


func get_catalog() -> Array[Dictionary]:
	_ensure_catalog()
	var result: Array[Dictionary] = []
	for entry in _catalog:
		result.append(entry.duplicate(true))
	return result


func get_catalog_entry(sticker_id: String) -> Dictionary:
	_ensure_catalog()
	var entry: Variant = _catalog_by_id.get(sticker_id, null)
	return (entry as Dictionary).duplicate(true) if entry is Dictionary else {}


func get_total_sticker_count() -> int:
	_ensure_catalog()
	return _catalog.size()


func _now() -> int:
	return int(Time.get_unix_time_from_system())


func _week() -> int:
	return int(_now() / WEEK_SECONDS)


func _weekly_quest() -> Dictionary:
	var quest: Dictionary = SaveManager.get_root("weekly_quest", {})
	var week := _week()
	if int(quest.get("week", -1)) != week:
		quest = {"week": week, "sections": 0, "rewarded": false}
		SaveManager.set_root("weekly_quest", quest)
	return quest


func _weekly_stats() -> Dictionary:
	var stats: Dictionary = SaveManager.get_root("weekly_stats", {})
	var week := _week()
	if int(stats.get("week", -1)) != week:
		stats = {"week": week, "questions": 0, "correct": 0, "sections": 0, "time_seconds": 0}
		SaveManager.set_root("weekly_stats", stats)
	return stats


func record_answer(correct: bool) -> void:
	var stats := _weekly_stats()
	stats["questions"] = int(stats.get("questions", 0)) + 1
	if correct:
		stats["correct"] = int(stats.get("correct", 0)) + 1
	SaveManager.set_root("weekly_stats", stats)
	SaveManager.record_daily_answer(correct)
	rewards_changed.emit()


func record_time(seconds: float) -> void:
	if seconds <= 0.0:
		return
	var stats := _weekly_stats()
	stats["time_seconds"] = int(stats.get("time_seconds", 0)) + maxi(1, int(round(seconds)))
	SaveManager.set_root("weekly_stats", stats)
	rewards_changed.emit()


func _subject_key(subject_id: String) -> String:
	for key in SUBJECT_IDS:
		if str(SUBJECT_IDS[key]) == subject_id:
			return str(key)
	return subject_id.trim_prefix("fill_")


func _base_section_ids(subject_id: String, grade: int) -> Array[String]:
	var cache_key := "%s:%d" % [subject_id, clampi(grade, 0, 4)]
	if _base_cache.has(cache_key):
		return _base_cache[cache_key] as Array[String]
	var sections: Array = []
	if subject_id == "fill_math":
		sections = MathGenerator.get_sections(clampi(grade, 0, 4))
	else:
		var prefix := str(LESSON_PREFIXES.get(subject_id, subject_id.trim_prefix("fill_")))
		var path := "res://data/lessons/%s_k%d.json" % [prefix, clampi(grade, 0, 4)]
		if FileAccess.file_exists(path):
			var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(path))
			if parsed is Dictionary:
				var raw: Variant = (parsed as Dictionary).get("sections", [])
				if raw is Array:
					sections = raw as Array
	var ids: Array[String] = []
	for entry in sections:
		if entry is Dictionary:
			var section_id := str((entry as Dictionary).get("id", ""))
			if not section_id.is_empty() and not ids.has(section_id):
				ids.append(section_id)
	_base_cache[cache_key] = ids
	return ids


func _grade_for_section(subject_id: String, section_id: String) -> int:
	for grade in range(5):
		if not SubjectRegistry.is_grade_supported(subject_id, grade):
			continue
		if _base_section_ids(subject_id, grade).has(section_id):
			return grade
	return -1


func _completed_section_ids() -> Dictionary:
	var done: Dictionary = {}
	var stickers_value: Variant = SaveManager.get_root("stickers", {})
	if stickers_value is Dictionary:
		for key in (stickers_value as Dictionary):
			var entry: Variant = (stickers_value as Dictionary)[key]
			if entry is Dictionary:
				var kind := str((entry as Dictionary).get("kind", ""))
				if kind.is_empty() or kind == "section":
					done[str(key)] = true
	for subject in SubjectRegistry.get_active_subjects():
		var subject_id := str(subject.get("id", ""))
		for grade in range(5):
			if not SubjectRegistry.is_grade_supported(subject_id, grade):
				continue
			var index := SaveManager.get_section_index(subject_id, grade)
			var ids := _base_section_ids(subject_id, grade)
			for offset in range(mini(index, ids.size())):
				done[ids[offset]] = true
	return done


func _set_complete(subject_id: String, grade: int, done: Dictionary) -> bool:
	var ids := _base_section_ids(subject_id, grade)
	if ids.is_empty():
		return false
	for section_id in ids:
		if not done.has(section_id):
			return false
	return true


func _grade_complete(grade: int, stickers: Dictionary) -> bool:
	var found := false
	for entry in _catalog:
		if str(entry.get("kind", "")) != "subject_grade" or int(entry.get("grade", -1)) != grade:
			continue
		found = true
		if not stickers.has(str(entry.get("id", ""))):
			return false
	return found


func _mastery_complete(subject_key: String, stickers: Dictionary) -> bool:
	var found := false
	for entry in _catalog:
		if str(entry.get("kind", "")) != "subject_grade" or str(entry.get("subject_key", "")) != subject_key:
			continue
		found = true
		if not stickers.has(str(entry.get("id", ""))):
			return false
	return found


func _award_entry(stickers: Dictionary, entry: Dictionary, silent: bool) -> bool:
	var sticker_id := str(entry.get("id", ""))
	if sticker_id.is_empty() or stickers.has(sticker_id):
		return false
	var data := entry.duplicate(true)
	data["date"] = _now()
	data["seen"] = silent
	stickers[sticker_id] = data
	if not silent:
		var coins := int(entry.get("coins", 0))
		if coins > 0:
			CoinManager.add_coins(coins)
		sticker_unlocked.emit(data)
	return true


func _award_completed(subject_id: String, grade: int, stickers: Dictionary, done: Dictionary, silent: bool) -> bool:
	if grade < 0 or grade > 4:
		return false
	var subject_key := _subject_key(subject_id)
	var changed := false
	for entry in _catalog:
		if str(entry.get("kind", "")) == "subject_grade":
			if str(entry.get("subject_key", "")) != subject_key:
				continue
			if int(entry.get("grade", -1)) != grade:
				continue
			if _set_complete(subject_id, grade, done) and _award_entry(stickers, entry, silent):
				changed = true
	for entry in _catalog:
		if str(entry.get("kind", "")) == "grade":
			if int(entry.get("grade", -1)) == grade and _grade_complete(grade, stickers):
				if _award_entry(stickers, entry, silent):
					changed = true
	for entry in _catalog:
		if str(entry.get("kind", "")) == "mastery":
			if str(entry.get("subject_key", "")) == subject_key and _mastery_complete(subject_key, stickers):
				if _award_entry(stickers, entry, silent):
					changed = true
	return changed


func _migrate_legacy_stickers() -> void:
	if _migrating:
		return
	_ensure_catalog()
	if _catalog.is_empty():
		return
	_migrating = true
	var stickers_value: Variant = SaveManager.get_root("stickers", {})
	var stickers: Dictionary = stickers_value if stickers_value is Dictionary else {}
	var done := _completed_section_ids()
	var changed := false
	# Erst die Fach-Sticker, damit Klassen- und Meister-Sticker darauf aufbauen.
	for entry in _catalog:
		if str(entry.get("kind", "")) != "subject_grade":
			continue
		var subject_id := str(entry.get("subject_id", ""))
		var grade := int(entry.get("grade", -1))
		if _set_complete(subject_id, grade, done):
			if _award_entry(stickers, entry, true):
				changed = true
	for entry in _catalog:
		var kind := str(entry.get("kind", ""))
		if kind == "grade" and _grade_complete(int(entry.get("grade", -1)), stickers):
			if _award_entry(stickers, entry, true):
				changed = true
		elif kind == "mastery" and _mastery_complete(str(entry.get("subject_key", "")), stickers):
			if _award_entry(stickers, entry, true):
				changed = true
	for key in stickers:
		var entry: Variant = stickers[key]
		if not (entry is Dictionary):
			continue
		if str((entry as Dictionary).get("kind", "")) != "quest":
			continue
		if (entry as Dictionary).has("seen"):
			continue
		(entry as Dictionary)["seen"] = true
		stickers[key] = entry
		changed = true
	if changed:
		SaveManager.set_root("stickers", stickers)
	_migrating = false
	rewards_changed.emit()


## Code-Sterne-Sticker einer Klasse: jeder Abschnitt mit fester Level-Karte hat
## mindestens `min_stars` Sterne. Wird nach jedem Level geprüft.
func check_code_star_stickers(grade: int) -> bool:
	_ensure_catalog()
	var stickers_value: Variant = SaveManager.get_root("stickers", {})
	var stickers: Dictionary = stickers_value if stickers_value is Dictionary else {}
	var changed := false
	for entry in _catalog:
		if str(entry.get("kind", "")) != "code_stars" or int(entry.get("grade", -1)) != grade:
			continue
		if stickers.has(str(entry.get("id", ""))):
			continue
		if _code_stars_complete(grade, int(entry.get("min_stars", 25))) and _award_entry(stickers, entry, false):
			changed = true
	if changed:
		SaveManager.set_root("stickers", stickers)
		rewards_changed.emit()
	return changed


## Wie weit ein Sticker ist: {"done", "total", "unit"} – z. B. 3 von 8
## Abschnitten für einen Fach-Sticker. Fürs Stickerbuch („Noch 2 Abschnitte!“).
func get_sticker_progress(sticker_id: String) -> Dictionary:
	_ensure_catalog()
	var entry: Variant = _catalog_by_id.get(sticker_id, null)
	if not (entry is Dictionary):
		return {}
	var data := entry as Dictionary
	var stickers_value: Variant = SaveManager.get_root("stickers", {})
	var stickers: Dictionary = stickers_value if stickers_value is Dictionary else {}
	match str(data.get("kind", "")):
		"subject_grade":
			var ids := _base_section_ids(str(data.get("subject_id", "")), int(data.get("grade", -1)))
			var done_ids := _completed_section_ids()
			var done := 0
			for section_id in ids:
				if done_ids.has(section_id):
					done += 1
			return {"done": done, "total": ids.size(), "unit": "Abschnitte"}
		"grade", "mastery":
			var total := 0
			var earned := 0
			for other in _catalog:
				if str(other.get("kind", "")) != "subject_grade":
					continue
				if str(data.get("kind", "")) == "grade" and int(other.get("grade", -1)) != int(data.get("grade", -1)):
					continue
				if str(data.get("kind", "")) == "mastery" and str(other.get("subject_key", "")) != str(data.get("subject_key", "")):
					continue
				total += 1
				if stickers.has(str(other.get("id", ""))):
					earned += 1
			return {"done": earned, "total": total, "unit": "Fach-Sticker"}
		"code_stars":
			var progress := _code_star_progress(int(data.get("grade", -1)), int(data.get("min_stars", 25)))
			return {"done": progress.x, "total": progress.y, "unit": "Code-Abschnitte"}
	return {}


func _code_star_progress(grade: int, min_stars: int) -> Vector2i:
	var loader: Variant = load("res://src/subjects/fill_code/CodeLessonLoader.gd")
	var sections: int = int(loader.get_section_count(grade))
	var done := 0
	for section_index in sections:
		var tasks: Array = loader.load_tasks(grade, section_index)
		var total := 0
		for task in tasks:
			total += SaveManager.get_code_stars(str((task as Dictionary).get("id", "")))
		if total >= min_stars:
			done += 1
	return Vector2i(done, maxi(sections, 0))


func _code_stars_complete(grade: int, min_stars: int) -> bool:
	var loader: Variant = load("res://src/subjects/fill_code/CodeLessonLoader.gd")
	var sections: int = int(loader.get_section_count(grade))
	if sections <= 0:
		return false
	for section_index in sections:
		var tasks: Array = loader.load_tasks(grade, section_index)
		if tasks.is_empty() or int((tasks[0] as Dictionary).get("map", 0)) <= 0:
			return false
		var total := 0
		for task in tasks:
			total += SaveManager.get_code_stars(str((task as Dictionary).get("id", "")))
		if total < min_stars:
			return false
	return true


func record_section_completed(subject_id: String, section_id: String, section_title: String, grade: int = -1) -> void:
	if section_id.is_empty():
		return
	# Alte Abschnitts-Sticker zuerst still in Sets überführen, damit für
	# bereits vollständige Sets keine rückwirkenden Münzen vergeben werden.
	if not _migrating:
		_migrate_legacy_stickers()
	var stickers_value: Variant = SaveManager.get_root("stickers", {})
	var stickers: Dictionary = stickers_value if stickers_value is Dictionary else {}
	var changed := false
	if not stickers.has(section_id):
		stickers[section_id] = {
			"subject": subject_id,
			"title": section_title if not section_title.is_empty() else section_id,
			"kind": "section",
			"date": _now()
		}
		changed = true
	var actual_grade := grade
	if actual_grade < 0:
		actual_grade = _grade_for_section(subject_id, section_id)
	var done := _completed_section_ids()
	done[section_id] = true
	if _award_completed(subject_id, actual_grade, stickers, done, false):
		changed = true
	var quest := _weekly_quest()
	quest["sections"] = int(quest.get("sections", 0)) + 1
	var stats := _weekly_stats()
	stats["sections"] = int(stats.get("sections", 0)) + 1
	SaveManager.set_root("weekly_stats", stats)
	SaveManager.record_daily_section()
	if not bool(quest.get("rewarded", false)) and int(quest.get("sections", 0)) >= QUEST_TARGET:
		var week := int(quest.get("week", 0))
		var quest_id := "quest_%d" % week
		if not stickers.has(quest_id):
			stickers[quest_id] = {
				"subject": "quest",
				"title": "Wochen-Trophäe",
				"kind": "quest",
				"date": _now(),
				"seen": false,
				"art": weekly_trophy_art(week),
				"coins": QUEST_COINS
			}
			quest["rewarded"] = true
			CoinManager.add_coins(QUEST_COINS)
			sticker_unlocked.emit(stickers[quest_id])
			changed = true
	SaveManager.set_root("weekly_quest", quest)
	SaveManager.set_root("stickers", stickers)
	rewards_changed.emit()


func get_stickers() -> Array[Dictionary]:
	var stickers: Dictionary = SaveManager.get_root("stickers", {})
	var result: Array[Dictionary] = []
	for key in stickers:
		var entry: Variant = stickers[key]
		if entry is Dictionary:
			var copy := (entry as Dictionary).duplicate(true)
			copy["id"] = str(key)
			if str(copy.get("kind", "")) == "quest" and str(copy.get("art", "")).is_empty():
				copy["art"] = weekly_trophy_art(_quest_week(str(key)))
			result.append(copy)
	result.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		return int(a.get("date", 0)) < int(b.get("date", 0))
	)
	return result


func get_collectible_stickers() -> Array[Dictionary]:
	var stickers := get_stickers()
	var result: Array[Dictionary] = []
	for sticker in stickers:
		if COLLECTIBLE_KINDS.has(str(sticker.get("kind", ""))):
			result.append(sticker)
	result.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		var index_a := int(_catalog_order.get(str(a.get("id", "")), 9999))
		var index_b := int(_catalog_order.get(str(b.get("id", "")), 9999))
		if index_a == index_b:
			return int(a.get("date", 0)) < int(b.get("date", 0))
		return index_a < index_b
	)
	return result


func get_recent_stickers(limit: int = 3) -> Array[Dictionary]:
	var stickers := get_collectible_stickers()
	stickers.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		return int(a.get("date", 0)) > int(b.get("date", 0))
	)
	if limit > 0 and stickers.size() > limit:
		stickers.resize(limit)
	return stickers


func get_quest_stickers() -> Array[Dictionary]:
	var stickers := get_stickers()
	var result: Array[Dictionary] = []
	for sticker in stickers:
		if str(sticker.get("kind", "")) == "quest":
			result.append(sticker)
	result.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		return int(a.get("date", 0)) > int(b.get("date", 0))
	)
	return result


func get_sticker_count() -> int:
	var stickers: Dictionary = SaveManager.get_root("stickers", {})
	var count := 0
	for entry in _catalog:
		if stickers.has(str(entry.get("id", ""))):
			count += 1
	return count


func get_new_sticker_count() -> int:
	var stickers: Dictionary = SaveManager.get_root("stickers", {})
	var count := 0
	for key in stickers:
		var entry: Variant = stickers[key]
		if not (entry is Dictionary):
			continue
		var kind := str((entry as Dictionary).get("kind", ""))
		if not COLLECTIBLE_KINDS.has(kind) and kind != "quest":
			continue
		if not bool((entry as Dictionary).get("seen", true)):
			count += 1
	return count


func has_sticker(sticker_id: String) -> bool:
	var stickers: Dictionary = SaveManager.get_root("stickers", {})
	return stickers.has(sticker_id)


func mark_sticker_seen(sticker_id: String) -> void:
	var stickers_value: Variant = SaveManager.get_root("stickers", {})
	if not (stickers_value is Dictionary):
		return
	var stickers := stickers_value as Dictionary
	var entry: Variant = stickers.get(sticker_id, null)
	if not (entry is Dictionary):
		return
	if bool((entry as Dictionary).get("seen", true)):
		return
	(entry as Dictionary)["seen"] = true
	stickers[sticker_id] = entry
	SaveManager.set_root("stickers", stickers)
	rewards_changed.emit()


func get_weekly_quest() -> Dictionary:
	return _weekly_quest().duplicate(true)


func weekly_trophy_art(week: int) -> String:
	return str(WEEKLY_TROPHY_ARTS[posmod(week, WEEKLY_TROPHY_ARTS.size())])


func _quest_week(sticker_id: String) -> int:
	if sticker_id.begins_with("quest_"):
		return sticker_id.trim_prefix("quest_").to_int()
	return 0


func get_weekly_stats() -> Dictionary:
	var stats := _weekly_stats()
	var questions := int(stats.get("questions", 0))
	stats["accuracy"] = 0.0 if questions <= 0 else clampf(float(int(stats.get("correct", 0))) / float(questions), 0.0, 1.0)
	return stats
