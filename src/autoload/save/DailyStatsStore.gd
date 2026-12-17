class_name DailyStatsStore
extends RefCounted

## Tagesstatistik, Tagesziel und Verlauf (daily_stats/daily_history).
## Alle Zugriffe auf den SaveManager laufen über die Host-Referenz.

var host: Variant = null


func _today_key() -> String:
	return Time.get_date_string_from_system()


func _daily_defaults() -> Dictionary:
	return {"date": "", "questions": 0, "correct": 0, "sections": 0, "time_seconds": 0}


func get_daily_stats() -> Dictionary:
	var stats: Dictionary = host.get_section("daily_stats")
	if str(stats.get("date", "")) != host._today_key():
		stats = host._daily_defaults()
		stats["date"] = host._today_key()
		host._data["daily_stats"] = stats
		host.request_save()
	for key in host._daily_defaults().keys():
		if not stats.has(key):
			stats[key] = host._daily_defaults()[key]
	return stats.duplicate(true)


func _daily_history_entry(history: Dictionary, date_key: String) -> Dictionary:
	var entry: Variant = history.get(date_key, null)
	if not (entry is Dictionary):
		entry = host._daily_defaults()
		(entry as Dictionary)["date"] = date_key
	return (entry as Dictionary).duplicate(true)


func _store_daily_history(date_key: String, entry: Dictionary) -> void:
	var history: Dictionary = host.get_root("daily_history", {})
	if not (history is Dictionary):
		history = {}
	history[date_key] = entry.duplicate(true)
	var keys: Array = history.keys()
	keys.sort()
	while keys.size() > host.DAILY_HISTORY_DAYS:
		history.erase(str(keys[0]))
		keys.pop_front()
	host._data["daily_history"] = history


func record_daily_answer(correct: bool) -> void:
	var stats = host.get_daily_stats()
	stats["questions"] = int(stats.get("questions", 0)) + 1
	if correct:
		stats["correct"] = int(stats.get("correct", 0)) + 1
	host._data["daily_stats"] = stats
	var date_key = host._today_key()
	var history: Dictionary = host.get_root("daily_history", {})
	if not (history is Dictionary):
		history = {}
	var day = host._daily_history_entry(history, date_key)
	day["questions"] = int(day.get("questions", 0)) + 1
	if correct:
		day["correct"] = int(day.get("correct", 0)) + 1
	host._store_daily_history(date_key, day)
	host.request_save()


func record_daily_section() -> void:
	var stats = host.get_daily_stats()
	stats["sections"] = int(stats.get("sections", 0)) + 1
	host._data["daily_stats"] = stats
	var date_key = host._today_key()
	var history: Dictionary = host.get_root("daily_history", {})
	if not (history is Dictionary):
		history = {}
	var day = host._daily_history_entry(history, date_key)
	day["sections"] = int(day.get("sections", 0)) + 1
	host._store_daily_history(date_key, day)
	host.request_save()


func record_daily_time(seconds: float) -> void:
	var rounded = maxi(0, int(round(seconds)))
	if rounded <= 0:
		return
	var stats = host.get_daily_stats()
	stats["time_seconds"] = int(stats.get("time_seconds", 0)) + rounded
	host._data["daily_stats"] = stats
	var date_key = host._today_key()
	var history: Dictionary = host.get_root("daily_history", {})
	if not (history is Dictionary):
		history = {}
	var day = host._daily_history_entry(history, date_key)
	day["time_seconds"] = int(day.get("time_seconds", 0)) + rounded
	host._store_daily_history(date_key, day)
	host.request_save()


func get_daily_history() -> Dictionary:
	var value: Variant = host.get_root("daily_history", {})
	return (value as Dictionary).duplicate(true) if value is Dictionary else {}


func get_recent_days(day_count: int = 7) -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	var history = host.get_daily_history()
	var now = int(Time.get_unix_time_from_system())
	var zone = Time.get_time_zone_from_system()
	var bias_seconds = int(zone.get("bias", 0)) * 60
	var weekday_labels = ["So", "Mo", "Di", "Mi", "Do", "Fr", "Sa"]
	for offset in range(maxi(1, day_count) - 1, -1, -1):
		var local_unix_day = now + bias_seconds - offset * 86400
		var date_key = Time.get_date_string_from_unix_time(local_unix_day)
		var entry = host._daily_history_entry(history, date_key)
		var datetime = Time.get_datetime_dict_from_unix_time(local_unix_day)
		entry["date"] = date_key
		entry["weekday"] = weekday_labels[clampi(int(datetime.get("weekday", 0)), 0, 6)]
		result.append(entry)
	return result


func get_recent_totals(day_count: int = 7) -> Dictionary:
	var totals = {"questions": 0, "correct": 0, "sections": 0, "time_seconds": 0, "active_days": 0}
	for day in host.get_recent_days(day_count):
		var questions = int(day.get("questions", 0))
		var time_seconds = int(day.get("time_seconds", 0))
		if questions <= 0 and time_seconds <= 0 and int(day.get("sections", 0)) <= 0:
			continue
		totals["questions"] += questions
		totals["correct"] += int(day.get("correct", 0))
		totals["sections"] += int(day.get("sections", 0))
		totals["time_seconds"] += time_seconds
		totals["active_days"] += 1
	return totals


func get_daily_goal() -> int:
	return host.DAILY_GOAL_TASKS


func get_daily_learning_minutes() -> int:
	return clampi(int(host._data.get("daily_learning_minutes", 15)), 5, 60)


func set_daily_learning_minutes(minutes: int) -> void:
	host._data["daily_learning_minutes"] = clampi(minutes, 5, 60)
	host.request_save()
