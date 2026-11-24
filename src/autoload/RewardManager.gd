extends Node

signal rewards_changed

const WEEK_SECONDS := 604800
const QUEST_TARGET := 3


func _ready() -> void:
	SaveManager.data_reset.connect(func() -> void: rewards_changed.emit())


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


func record_section_completed(subject_id: String, section_id: String, section_title: String) -> void:
	if section_id.is_empty():
		return
	var stickers: Dictionary = SaveManager.get_root("stickers", {})
	var changed := false
	if not stickers.has(section_id):
		stickers[section_id] = {
			"subject": subject_id,
			"title": section_title if not section_title.is_empty() else section_id,
			"kind": "section",
			"date": _now()
		}
		changed = true
	var quest := _weekly_quest()
	quest["sections"] = int(quest.get("sections", 0)) + 1
	var stats := _weekly_stats()
	stats["sections"] = int(stats.get("sections", 0)) + 1
	SaveManager.set_root("weekly_stats", stats)
	SaveManager.record_daily_section()
	if not bool(quest.get("rewarded", false)) and int(quest.get("sections", 0)) >= QUEST_TARGET:
		var quest_id := "quest_%d" % int(quest.get("week", 0))
		if not stickers.has(quest_id):
			stickers[quest_id] = {
				"subject": "quest",
				"title": "Wochenauftrag geschafft",
				"kind": "quest",
				"date": _now()
			}
			quest["rewarded"] = true
			CoinManager.add_coins(1)
			changed = true
	SaveManager.set_root("weekly_quest", quest)
	SaveManager.set_root("stickers", stickers)
	if changed:
		rewards_changed.emit()
	else:
		rewards_changed.emit()


func get_stickers() -> Array[Dictionary]:
	var stickers: Dictionary = SaveManager.get_root("stickers", {})
	var result: Array[Dictionary] = []
	for key in stickers:
		var entry: Variant = stickers[key]
		if entry is Dictionary:
			var copy := (entry as Dictionary).duplicate(true)
			copy["id"] = str(key)
			result.append(copy)
	result.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		return int(a.get("date", 0)) < int(b.get("date", 0))
	)
	return result


func get_sticker_count() -> int:
	return (SaveManager.get_root("stickers", {}) as Dictionary).size()


func get_weekly_quest() -> Dictionary:
	return _weekly_quest().duplicate(true)


func get_weekly_stats() -> Dictionary:
	var stats := _weekly_stats().duplicate(true)
	var questions := int(stats.get("questions", 0))
	stats["accuracy"] = 0.0 if questions <= 0 else clampf(float(int(stats.get("correct", 0))) / float(questions), 0.0, 1.0)
	return stats
