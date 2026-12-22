extends Node

## Baut einen adaptiven Wochenplan aus drei Signalen:
## 1. fällige/offene Wiederholungen (ReviewManager),
## 2. nächstes Lernziel je Fach/Klasse (SubjectRegistry + SaveManager),
## 3. verfügbares Zeitbudget pro Tag (Eltern-Einstellung).
##
## Der Plan wird bei Bedarf neu berechnet und ist damit immer aktuell.

const DAY_COUNT := 7
const MINUTES_PER_REVIEW := 1
const MINUTES_PER_SECTION := 6
const MAX_NEW_SECTIONS_PER_DAY := 2
const SUBJECT_ORDER := [
	"fill_deutsch", "fill_math", "fill_english",
	"fill_sachunterricht", "fill_code", "fill_medienkompetenz"
]
const WEEKDAYS := ["So", "Mo", "Di", "Mi", "Do", "Fr", "Sa"]


func build_weekly_plan(day_count: int = DAY_COUNT) -> Dictionary:
	var safe_days := maxi(1, day_count)
	var daily_minutes := SaveManager.get_daily_learning_minutes()
	var now := int(Time.get_unix_time_from_system())
	var today_key := Time.get_date_string_from_unix_time(now)
	var days: Array[Dictionary] = []
	var date_to_index: Dictionary = {}
	for offset in range(safe_days):
		var timestamp := now + offset * 86400
		var date_key := Time.get_date_string_from_unix_time(timestamp)
		var datetime := Time.get_datetime_dict_from_unix_time(timestamp)
		var weekday: String = str(WEEKDAYS[clampi(int(datetime.get("weekday", 0)), 0, 6)])
		date_to_index[date_key] = offset
		days.append({
			"date": date_key,
			"weekday": weekday,
			"is_today": offset == 0,
			"label": "Heute" if offset == 0 else weekday,
			"reviews": [],
			"sections": [],
			"review_minutes": 0,
			"new_minutes": 0,
			"total_minutes": 0,
			"buffer_minutes": 0,
			"rest": false,
			"carry_reviews": 0
		})

	# Wiederholungen nach Fälligkeit auf die Plantage verteilen.
	var buckets: Array[Array] = []
	for _i in range(safe_days):
		buckets.append([])
	var later_reviews := 0
	for entry in ReviewManager.get_pending_entries(false, 500):
		var due := int(entry.get("due", 0))
		var due_key := Time.get_date_string_from_unix_time(due)
		var target := 0
		if due_key <= today_key:
			target = 0
		elif date_to_index.has(due_key):
			target = int(date_to_index[due_key])
		else:
			later_reviews += 1
			continue
		(buckets[target] as Array).append(entry)

	var candidates := _new_section_candidates()
	var next_indices: Dictionary = {}
	var last_planned: Dictionary = {}
	for candidate in candidates:
		var subject_id := str(candidate.get("subject_id", ""))
		next_indices[subject_id] = int(candidate.get("next_index", 0))
		last_planned[subject_id] = int(candidate.get("last_played", 0))

	var carried: Array = []
	var total_reviews := 0
	var total_sections := 0
	var total_minutes := 0
	var unscheduled_reviews := 0
	for day_index in range(safe_days):
		var day: Dictionary = days[day_index]
		var due_today: Array = []
		due_today.append_array(carried)
		due_today.append_array(buckets[day_index] as Array)
		carried = []
		due_today.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
			if int(a.get("lapses", 1)) != int(b.get("lapses", 1)):
				return int(a.get("lapses", 1)) > int(b.get("lapses", 1))
			return int(a.get("due", 0)) < int(b.get("due", 0))
		)

		var has_new_section := _has_remaining_sections(candidates, next_indices)
		var reserve_for_new := MINUTES_PER_SECTION if has_new_section and daily_minutes > MINUTES_PER_SECTION else 0
		var review_cap := maxi(0, daily_minutes - reserve_for_new)
		var review_budget := 0
		if review_cap > 0:
			if reserve_for_new > 0:
				review_budget = mini(review_cap, maxi(1, int(ceil(float(daily_minutes) * 0.5))))
			else:
				review_budget = review_cap
		var planned_reviews: Array[Dictionary] = []
		for entry in due_today:
			if planned_reviews.size() >= review_budget:
				carried.append(entry)
				continue
			var task_entry: Dictionary = (entry as Dictionary).duplicate(true)
			task_entry["subject_name"] = _subject_name(str(task_entry.get("subject", "")))
			planned_reviews.append(task_entry)
		day["reviews"] = planned_reviews
		day["carry_reviews"] = carried.size()
		day["review_minutes"] = planned_reviews.size() * MINUTES_PER_REVIEW

		var remaining_minutes := daily_minutes - int(day["review_minutes"])
		var planned_sections: Array[Dictionary] = []
		var max_new_today := MAX_NEW_SECTIONS_PER_DAY
		while remaining_minutes >= MINUTES_PER_SECTION and planned_sections.size() < max_new_today:
			var candidate := _pick_next_candidate(candidates, next_indices, last_planned)
			if candidate.is_empty():
				break
			var subject_id := str(candidate.get("subject_id", ""))
			var grade := int(candidate.get("grade", 0))
			var total := int(candidate.get("total", 0))
			var section_index := int(next_indices.get(subject_id, 0))
			if section_index >= total:
				next_indices[subject_id] = total
				continue
			planned_sections.append({
				"subject_id": subject_id,
				"subject_name": _subject_name(subject_id),
				"grade": grade,
				"section_index": section_index,
				"section_title": SubjectRegistry.get_section_title(subject_id, grade, section_index),
				"total": total
			})
			next_indices[subject_id] = section_index + 1
			last_planned[subject_id] = now + day_index * 86400 + 1
			remaining_minutes -= MINUTES_PER_SECTION
		day["sections"] = planned_sections
		day["new_minutes"] = planned_sections.size() * MINUTES_PER_SECTION
		day["total_minutes"] = int(day["review_minutes"]) + int(day["new_minutes"])
		day["buffer_minutes"] = maxi(0, daily_minutes - int(day["total_minutes"]))
		day["rest"] = planned_reviews.is_empty() and planned_sections.is_empty()
		total_reviews += planned_reviews.size()
		total_sections += planned_sections.size()
		total_minutes += int(day["total_minutes"])
		days[day_index] = day

	for entry in carried:
		unscheduled_reviews += 1
	unscheduled_reviews += later_reviews

	var open_tasks := ReviewManager.get_pending_count("", false)
	return {
		"days": days,
		"day_count": safe_days,
		"daily_minutes": daily_minutes,
		"minutes_per_review": MINUTES_PER_REVIEW,
		"minutes_per_section": MINUTES_PER_SECTION,
		"totals": {
			"reviews": total_reviews,
			"new_sections": total_sections,
			"minutes": total_minutes,
			"open_reviews": open_tasks,
			"unscheduled_reviews": unscheduled_reviews
		},
		"today": days[0],
		"code_focus": get_code_focus()
	}


## Das schwächste Programmier-Konzept samt passendem Abschnitt der aktuellen Klasse, sonst {}.
func get_code_focus() -> Dictionary:
	var weakest := CodeConcepts.weakest(CodeConcepts.report_rows())
	if weakest.is_empty():
		return {}
	var grade := clampi(SaveManager.get_selected_grade(), 0, 4)
	if not SubjectRegistry.is_grade_supported("fill_code", grade):
		grade = SubjectRegistry.nearest_supported_grade("fill_code", grade)
	var focus := {"concept": str(weakest.get("id", "")), "label": str(weakest.get("label", "")), "state": str(weakest.get("state", ""))}
	var section := CodeConcepts.section_for_concept(str(focus["concept"]), grade)
	if not section.is_empty():
		focus["section_title"] = str(section.get("section_title", ""))
		focus["section_index"] = int(section.get("section_index", 0))
		focus["grade"] = grade
	return focus


func _new_section_candidates() -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	var current_grade := SaveManager.get_selected_grade()
	for subject in SubjectRegistry.get_active_subjects():
		var subject_id := str(subject.get("id", ""))
		var grade := current_grade
		if not SubjectRegistry.is_grade_supported(subject_id, grade):
			grade = SubjectRegistry.nearest_supported_grade(subject_id, grade)
		var total := SubjectRegistry.get_section_count(subject_id, grade)
		var next_index := clampi(SaveManager.get_section_index(subject_id, grade), 0, total)
		if total <= 0 or next_index >= total:
			continue
		var stats := AnalyticsManager.get_grade_stats(subject_id, grade)
		var questions := int(stats.get("total_questions", 0))
		var accuracy := 0.0 if questions <= 0 else float(int(stats.get("correct_answers", 0))) / float(questions)
		result.append({
			"subject_id": subject_id,
			"grade": grade,
			"next_index": next_index,
			"total": total,
			"last_played": int(stats.get("last_played", 0)),
			"accuracy": accuracy,
			"questions": questions,
			"order": SUBJECT_ORDER.find(subject_id) if SUBJECT_ORDER.has(subject_id) else 99
		})
	result.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		return int(a.get("order", 99)) < int(b.get("order", 99))
	)
	return result


func _has_remaining_sections(candidates: Array[Dictionary], next_indices: Dictionary) -> bool:
	for candidate in candidates:
		var subject_id := str(candidate.get("subject_id", ""))
		if int(next_indices.get(subject_id, 0)) < int(candidate.get("total", 0)):
			return true
	return false


func _pick_next_candidate(candidates: Array[Dictionary], next_indices: Dictionary, last_planned: Dictionary) -> Dictionary:
	var best: Dictionary = {}
	var best_key := 9999999999999
	var best_order := 99
	for candidate in candidates:
		var subject_id := str(candidate.get("subject_id", ""))
		if int(next_indices.get(subject_id, 0)) >= int(candidate.get("total", 0)):
			continue
		var key := maxi(int(candidate.get("last_played", 0)), int(last_planned.get(subject_id, 0)))
		var order := int(candidate.get("order", 99))
		if best.is_empty() or key < best_key or (key == best_key and order < best_order):
			best = candidate
			best_key = key
			best_order = order
	return best


func _subject_name(subject_id: String) -> String:
	var subject := SubjectRegistry.get_subject(subject_id)
	if subject.is_empty():
		return subject_id
	return FillTheme.subject_display_name(subject_id, str(subject.get("display_name", subject_id)))
