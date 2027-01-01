class_name LearningReport
extends Control

## Lernbericht im Elternbereich.
##
## Oben steht das Wichtigste in Alltagssprache (Ampel, Fächer, Stärken und
## Übungsbedarf, Lernwoche). Wochenplan, einzelne Aufgaben, Klassen-Übersicht
## und Export liegen unter "Mehr Details".

const DAYS := 7
const HEAT_COLUMNS := ["Vorschule", "Klasse 1", "Klasse 2", "Klasse 3", "Klasse 4"]
const GRADE_LABELS := ["Vorschule", "Klasse 1", "Klasse 2", "Klasse 3", "Klasse 4"]

const MASCOTS := {
	"super": preload("res://assets/mascot/fill_cheer.png"),
	"good": preload("res://assets/mascot/fill_wave.png"),
	"practice": preload("res://assets/mascot/fill_thinking.png"),
	"help": preload("res://assets/mascot/fill_point.png"),
	"none": preload("res://assets/mascot/fill_idle.png"),
}

var _content: VBoxContainer
var _target: VBoxContainer
var _report_scroll: TouchScrollContainer
var _details_box: VBoxContainer
var _details_button: Button
var _details_expanded := false
var _export_status: Label
var _last_export_path := ""
var _last_markdown := ""
var _building := false
var _rebuild_queued := false
var _weak_entries: Array[Dictionary] = []
var _weak_list_box: VBoxContainer
var _weak_toggle_button: Button
var _weak_tasks_expanded := false
var _plan_minutes_option: OptionButton

const REPORT_ICONS := {
	"fill_deutsch": preload("res://assets/ui/home/icons/animated/deutsch.png"),
	"fill_math": preload("res://assets/ui/home/icons/animated/mathe.png"),
	"fill_english": preload("res://assets/ui/home/icons/animated/englisch.png"),
	"fill_sachunterricht": preload("res://assets/ui/home/icons/animated/sach.png"),
	"fill_code": preload("res://assets/ui/home/icons/animated/code_small.png"),
	"fill_medienkompetenz": preload("res://assets/ui/home/icons/animated/medien.png"),
}


func _ready() -> void:
	theme = FillTheme.get_theme()
	SaveManager.children_changed.connect(_request_rebuild)
	SaveManager.data_loaded.connect(_request_rebuild)
	SaveManager.data_reset.connect(_request_rebuild)
	if SaveManager.has_signal("child_switched"):
		SaveManager.child_switched.connect(_on_child_switched)
	AnalyticsManager.analytics_updated.connect(_on_analytics_updated)
	ReviewManager.review_changed.connect(_request_rebuild)
	_rebuild()


func _on_analytics_updated(_subject_id: String) -> void:
	_request_rebuild()


func _on_child_switched(_child_id: String) -> void:
	_last_export_path = ""
	_request_rebuild()


func _request_rebuild() -> void:
	if _building or _rebuild_queued:
		return
	_rebuild_queued = true
	call_deferred("_rebuild")


func _rebuild() -> void:
	if _building:
		return
	_rebuild_queued = false
	_building = true
	var previous_scroll := 0
	if is_instance_valid(_report_scroll):
		previous_scroll = _report_scroll.scroll_vertical
	for child in get_children():
		remove_child(child)
		child.queue_free()
	_report_scroll = TouchScrollContainer.new()
	_report_scroll.name = "ReportScroll"
	_report_scroll.deadzone = 10
	_report_scroll.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_report_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_report_scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_AUTO
	add_child(_report_scroll)
	var margin := MarginContainer.new()
	margin.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	margin.add_theme_constant_override("margin_left", 4)
	margin.add_theme_constant_override("margin_right", 16)
	margin.add_theme_constant_override("margin_top", 4)
	margin.add_theme_constant_override("margin_bottom", 20)
	_report_scroll.add_child(margin)
	_content = VBoxContainer.new()
	_content.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_content.add_theme_constant_override("separation", 16)
	margin.add_child(_content)
	_target = _content

	_build_summary()
	_build_subjects()
	_build_strengths_needs()
	_build_code_concepts()
	_build_trend()
	_build_details_toggle()

	_details_box = VBoxContainer.new()
	_details_box.name = "Details"
	_details_box.add_theme_constant_override("separation", 16)
	_details_box.visible = _details_expanded
	_content.add_child(_details_box)
	_target = _details_box
	_build_weekly_plan()
	_build_weak_tasks()
	_build_heatmap()
	_build_export_card()
	_target = _content
	_building = false
	if previous_scroll > 0:
		_restore_scroll.call_deferred(previous_scroll)


func _restore_scroll(value: int) -> void:
	if is_instance_valid(_report_scroll):
		_report_scroll.scroll_vertical = value


func _subjects() -> Array[Dictionary]:
	var subjects := SubjectRegistry.get_active_subjects()
	subjects.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		return _subject_order(str(a.get("id", ""))) < _subject_order(str(b.get("id", "")))
	)
	return subjects


func _subject_order(subject_id: String) -> int:
	var order := [
		"fill_deutsch", "fill_math", "fill_english",
		"fill_sachunterricht", "fill_code", "fill_medienkompetenz"
	]
	var index := order.find(subject_id)
	return index if index >= 0 else 99


func _subject_name(subject_id: String) -> String:
	var subject := SubjectRegistry.get_subject(subject_id)
	return FillTheme.subject_display_name(subject_id, str(subject.get("display_name", subject_id)))


func _report_icon(subject_id: String) -> Texture2D:
	return REPORT_ICONS.get(subject_id, FillTheme.subject_icon(subject_id)) as Texture2D


func _supported_grade(subject_id: String, grade: int) -> int:
	if SubjectRegistry.is_grade_supported(subject_id, grade):
		return clampi(grade, 0, 4)
	return SubjectRegistry.nearest_supported_grade(subject_id, grade)


func _current_grade() -> int:
	return clampi(SaveManager.get_selected_grade(), 0, 4)


func _grade_label(grade: int) -> String:
	return GRADE_LABELS[clampi(grade, 0, 4)]


func _card(color: Color = Color.WHITE) -> PanelContainer:
	var card := PanelContainer.new()
	card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	card.add_theme_stylebox_override("panel", ParentUI.card_style(color))
	return card


# --- ① Das Wichtigste in einem Satz -------------------------------------------

func _week_numbers(days: Array[Dictionary]) -> Dictionary:
	var result := {"questions": 0, "correct": 0, "time_seconds": 0, "active_days": 0}
	for day in days:
		var q := int(day.get("questions", 0))
		var t := int(day.get("time_seconds", 0))
		result["questions"] = int(result["questions"]) + q
		result["correct"] = int(result["correct"]) + int(day.get("correct", 0))
		result["time_seconds"] = int(result["time_seconds"]) + t
		if q > 0 or t > 0:
			result["active_days"] = int(result["active_days"]) + 1
	return result


func _summary_data() -> Dictionary:
	var all_days := SaveManager.get_recent_days(DAYS * 2)
	var previous: Array[Dictionary] = []
	var current: Array[Dictionary] = []
	for index in all_days.size():
		if index < all_days.size() - DAYS:
			previous.append(all_days[index])
		else:
			current.append(all_days[index])
	var now := _week_numbers(current)
	var before := _week_numbers(previous)
	var questions := int(now["questions"])
	var correct := int(now["correct"])
	var accuracy := 0.0 if questions <= 0 else float(correct) / float(questions)
	var name := SaveManager.get_profile_name()
	var key := "none"
	var headline := ""
	if questions <= 0 and int(now["time_seconds"]) <= 0:
		if AnalyticsManager.get_total_questions() <= 0:
			headline = "Noch keine Lerndaten"
		else:
			key = "practice"
			headline = "%s hat diese Woche noch nicht gelernt." % name
	elif questions < ParentUI.MIN_QUESTIONS:
		key = "good"
		headline = "%s hat diese Woche angefangen." % name
	else:
		key = ParentUI.rating_key(accuracy, questions)
		match key:
			"super":
				headline = "%s macht das super!" % name
			"good":
				headline = "%s ist gut dabei!" % name
			"practice":
				headline = "%s übt fleißig – manches braucht noch Zeit." % name
			_:
				headline = "%s braucht gerade etwas Unterstützung." % name
	var detail := ""
	if questions <= 0 and int(now["time_seconds"]) <= 0:
		if AnalyticsManager.get_total_questions() <= 0:
			detail = "Sobald %s die ersten Aufgaben löst, steht hier, wie es läuft." % name
		else:
			detail = "Schon 5 bis 10 Minuten am Tag helfen beim Dranbleiben."
	else:
		detail = "An %d von %d Tagen gelernt · %d von %d Antworten richtig" % [
			int(now["active_days"]), DAYS, correct, questions
		]
	var trend := ""
	var trend_color := FillTheme.MUTED
	var before_time := int(before["time_seconds"])
	var now_time := int(now["time_seconds"])
	if before_time > 0 or int(before["questions"]) > 0:
		if now_time > int(before_time * 1.15) + 30:
			trend = "↑ Mehr gelernt als letzte Woche"
			trend_color = Color("#1E6B40")
		elif now_time < int(before_time * 0.85) - 30:
			trend = "↓ Weniger gelernt als letzte Woche"
			trend_color = Color("#9B3A2A")
		else:
			trend = "→ Etwa so viel gelernt wie letzte Woche"
		var before_q := int(before["questions"])
		if before_q >= ParentUI.MIN_QUESTIONS and questions >= ParentUI.MIN_QUESTIONS:
			var before_accuracy := float(int(before["correct"])) / float(before_q)
			if accuracy - before_accuracy >= 0.05:
				trend += " · öfter richtig"
			elif before_accuracy - accuracy >= 0.05:
				trend += " · öfter falsch"
	return {
		"key": key,
		"headline": headline,
		"detail": detail,
		"trend": trend,
		"trend_color": trend_color,
		"accuracy": accuracy,
		"questions": questions,
		"active_days": int(now["active_days"]),
		"time_seconds": now_time,
	}


func _build_summary() -> void:
	var data := _summary_data()
	var level: Dictionary = ParentUI.LEVELS.get(str(data["key"]), ParentUI.LEVELS["none"])
	var card := _card(level["soft"] as Color)
	card.name = "SummaryCard"
	_target.add_child(card)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 18)
	card.add_child(row)
	var mascot := ParentUI.icon(MASCOTS.get(str(data["key"]), MASCOTS["none"]) as Texture2D, 104)
	mascot.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	row.add_child(mascot)
	var text_box := VBoxContainer.new()
	text_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	text_box.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	text_box.add_theme_constant_override("separation", 4)
	row.add_child(text_box)
	var eyebrow := ParentUI.hint_label("Diese Woche · %s · %s" % [SaveManager.get_profile_name(), _grade_label(_current_grade())], ParentUI.SIZE_SMALL)
	text_box.add_child(eyebrow)
	var headline := Label.new()
	headline.text = str(data["headline"])
	headline.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	FillTheme.style_title(headline, 26, level["text"] as Color if str(data["key"]) != "none" else FillTheme.TEAL_DEEP)
	text_box.add_child(headline)
	text_box.add_child(ParentUI.body_label(str(data["detail"]), 16, FillTheme.INK))
	if not str(data["trend"]).is_empty():
		var trend := ParentUI.title_label(str(data["trend"]), ParentUI.SIZE_BODY, data["trend_color"] as Color)
		text_box.add_child(trend)

	if int(data["questions"]) > 0 or int(data["time_seconds"]) > 0:
		var facts := HBoxContainer.new()
		facts.add_theme_constant_override("separation", 10)
		facts.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		row.add_child(facts)
		facts.add_child(_fact_tile("%d/%d" % [int(data["active_days"]), DAYS], "Tage gelernt", FillTheme.TEAL_DEEP))
		facts.add_child(_fact_tile(ParentUI.format_minutes(int(round(float(data["time_seconds"]) / float(DAYS)))), "pro Tag", FillTheme.PURPLE))
		var accuracy_level := ParentUI.rating(float(data["accuracy"]), int(data["questions"]))
		var accuracy_color: Color = accuracy_level["text"] if str(accuracy_level["key"]) != "none" else FillTheme.TEAL_DEEP
		facts.add_child(_fact_tile("%d %%" % int(round(float(data["accuracy"]) * 100.0)), "richtig", accuracy_color))


func _fact_tile(value_text: String, caption: String, color: Color) -> PanelContainer:
	var tile := PanelContainer.new()
	tile.custom_minimum_size = Vector2(112, 0)
	tile.add_theme_stylebox_override("panel", FillTheme.rounded_style(Color(1, 1, 1, 0.85), 18, 12, 10))
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 0)
	tile.add_child(box)
	var value := Label.new()
	value.text = value_text
	value.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	FillTheme.style_title(value, 24, color)
	box.add_child(value)
	var label := Label.new()
	label.text = caption
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	FillTheme.style_label(label, ParentUI.SIZE_SMALL, FillTheme.MUTED, false)
	box.add_child(label)
	return tile


# --- ② Fächer auf einen Blick -------------------------------------------------

func _subject_overview() -> Array[Dictionary]:
	var grade := _current_grade()
	var result: Array[Dictionary] = []
	for subject in _subjects():
		var subject_id := str(subject.get("id", ""))
		var subject_grade := _supported_grade(subject_id, grade)
		var stats := AnalyticsManager.get_grade_stats(subject_id, subject_grade)
		var questions := int(stats.get("total_questions", 0))
		var correct := int(stats.get("correct_answers", 0))
		var accuracy := 0.0 if questions <= 0 else float(correct) / float(questions)
		var total := SubjectRegistry.get_section_count(subject_id, subject_grade)
		var done := clampi(SaveManager.get_section_index(subject_id, subject_grade), 0, maxi(0, total))
		result.append({
			"subject_id": subject_id,
			"name": _subject_name(subject_id),
			"grade": subject_grade,
			"questions": questions,
			"accuracy": accuracy,
			"done": done,
			"total": total,
			"due": _pending_for_subject(subject_id),
			"time_seconds": int(stats.get("total_time_seconds", 0)),
			"level": ParentUI.rating(accuracy, questions),
		})
	return result


func _build_subjects() -> void:
	var card := ParentUI.make_card(
		"So läuft es in den Fächern",
		"Grün: sitzt  ·  Gelb: übt noch  ·  Rot: braucht Hilfe  ·  Balken: geschaffte Themen"
	)
	card.name = "SubjectsCard"
	_target.add_child(card)
	var body := ParentUI.card_body(card)
	var rows := VBoxContainer.new()
	rows.add_theme_constant_override("separation", 4)
	body.add_child(rows)
	var overview := _subject_overview()
	if overview.is_empty():
		rows.add_child(ParentUI.hint_label("Keine Fächer aktiv."))
		return
	for index in overview.size():
		if index > 0:
			rows.add_child(ParentUI.divider())
		rows.add_child(_subject_row(overview[index]))


func _subject_row(entry: Dictionary) -> Control:
	var level: Dictionary = entry["level"]
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 14)
	row.custom_minimum_size = Vector2(0, 56)
	row.mouse_filter = Control.MOUSE_FILTER_PASS
	var questions := int(entry["questions"])
	var done := int(entry["done"])
	var total := int(entry["total"])
	row.tooltip_text = "%s · %s\n%d von %d Themen geschafft\n%s\n%s Lernzeit" % [
		str(entry["name"]), _grade_label(int(entry["grade"])), done, total,
		"%d Aufgaben · %d %% richtig" % [questions, int(round(float(entry["accuracy"]) * 100.0))] if questions > 0 else "Noch keine Aufgaben",
		_format_short_time(int(entry["time_seconds"]))
	]
	row.add_child(ParentUI.icon(_report_icon(str(entry["subject_id"])), 40))
	var name_label := ParentUI.title_label(str(entry["name"]), 17, FillTheme.INK)
	name_label.custom_minimum_size = Vector2(150, 0)
	name_label.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	row.add_child(name_label)
	var middle := VBoxContainer.new()
	middle.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	middle.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	middle.add_theme_constant_override("separation", 4)
	row.add_child(middle)
	var ratio := 0.0 if total <= 0 else float(done) / float(total)
	middle.add_child(ParentUI.bar(ratio, level["color"] as Color, 14))
	var parts: Array[String] = []
	if total > 0:
		parts.append("%d von %d Themen geschafft" % [done, total])
	if questions > 0:
		parts.append("%d %% richtig" % int(round(float(entry["accuracy"]) * 100.0)))
	else:
		parts.append("noch keine Aufgaben gelöst")
	if int(entry["due"]) > 0:
		parts.append("%d zum Wiederholen" % int(entry["due"]))
	middle.add_child(ParentUI.hint_label(" · ".join(parts), ParentUI.SIZE_SMALL))
	var pill_box := HBoxContainer.new()
	pill_box.custom_minimum_size = Vector2(160, 0)
	pill_box.alignment = BoxContainer.ALIGNMENT_END
	pill_box.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	row.add_child(pill_box)
	pill_box.add_child(ParentUI.rating_pill(level, ParentUI.SIZE_BODY))
	return row


# --- ③ Stärken und Übungsbedarf ----------------------------------------------

func _weak_topic_keys() -> Dictionary:
	var keys := {}
	for entry in ReviewManager.get_pending_entries(false, 500):
		keys["%s|%s" % [str(entry.get("subject", "")), str(entry.get("section_title", "")).strip_edges()]] = true
	return keys


func _strength_topics() -> Array[Dictionary]:
	var weak_keys := _weak_topic_keys()
	var per_subject: Array = []
	var overview := _subject_overview()
	overview.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		return float(a["accuracy"]) > float(b["accuracy"])
	)
	for entry in overview:
		var key := str((entry["level"] as Dictionary)["key"])
		if key == "help" or key == "practice":
			continue
		var subject_id := str(entry["subject_id"])
		var topics: Array[Dictionary] = []
		for index in range(int(entry["done"]) - 1, -1, -1):
			var title := SubjectRegistry.get_section_title(subject_id, int(entry["grade"]), index).strip_edges()
			if title.is_empty() or weak_keys.has("%s|%s" % [subject_id, title]):
				continue
			topics.append({"subject_id": subject_id, "title": title, "caption": "%s · Thema geschafft" % str(entry["name"])})
			if topics.size() >= 2:
				break
		if topics.is_empty() and (key == "super" or key == "good"):
			topics.append({
				"subject_id": subject_id,
				"title": str(entry["name"]),
				"caption": "%d %% richtig" % int(round(float(entry["accuracy"]) * 100.0))
			})
		per_subject.append(topics)
	var result: Array[Dictionary] = []
	var round_index := 0
	while result.size() < 4:
		var added := false
		for topics in per_subject:
			if round_index < (topics as Array).size() and result.size() < 4:
				result.append((topics as Array)[round_index])
				added = true
		if not added:
			break
		round_index += 1
	return result


func _need_topics() -> Array[Dictionary]:
	var groups := {}
	for entry in ReviewManager.get_weakest_entries(500):
		var subject_id := str(entry.get("subject", ""))
		var title := str(entry.get("section_title", "")).strip_edges()
		if title.is_empty():
			title = "Gemischte Aufgaben"
		var key := "%s|%s" % [subject_id, title]
		if not groups.has(key):
			groups[key] = {"subject_id": subject_id, "title": title, "tasks": 0, "lapses": 0}
		var group: Dictionary = groups[key]
		group["tasks"] = int(group["tasks"]) + 1
		group["lapses"] = int(group["lapses"]) + int(entry.get("lapses", 1))
	var list: Array[Dictionary] = []
	for value in groups.values():
		list.append(value as Dictionary)
	list.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		if int(a["lapses"]) != int(b["lapses"]):
			return int(a["lapses"]) > int(b["lapses"])
		return int(a["tasks"]) > int(b["tasks"])
	)
	var result: Array[Dictionary] = []
	var subjects_seen := {}
	for group in list:
		if result.size() >= 4:
			break
		var subject_id := str(group["subject_id"])
		var tasks := int(group["tasks"])
		var subject_name := _subject_name(subject_id) if not subject_id.is_empty() else "Aufgaben"
		result.append({
			"subject_id": subject_id,
			"title": str(group["title"]),
			"caption": "%s · %d %s noch nicht sicher" % [subject_name, tasks, "Aufgabe" if tasks == 1 else "Aufgaben"],
		})
		subjects_seen[subject_id] = true
	for entry in _subject_overview():
		if result.size() >= 5:
			break
		var key := str((entry["level"] as Dictionary)["key"])
		if key != "help" and key != "practice":
			continue
		if subjects_seen.has(str(entry["subject_id"])):
			continue
		result.append({
			"subject_id": str(entry["subject_id"]),
			"title": "%s allgemein" % str(entry["name"]),
			"caption": "Nur %d %% richtig – kurz gemeinsam üben" % int(round(float(entry["accuracy"]) * 100.0)),
		})
	return result


func _next_topic_tip() -> String:
	var subject_id := AnalyticsManager.get_last_subject_id()
	if subject_id.is_empty() or not SubjectRegistry.has_subject(subject_id):
		var subjects := _subjects()
		subject_id = str(subjects[0].get("id", "fill_math")) if not subjects.is_empty() else "fill_math"
	var grade := _supported_grade(subject_id, _current_grade())
	var title := SubjectRegistry.get_section_title(subject_id, grade, SaveManager.get_section_index(subject_id, grade))
	if title.is_empty():
		return "5 Minuten %s mit Fill." % _subject_name(subject_id)
	return "Als Nächstes wartet in %s: „%s“." % [_subject_name(subject_id), title]


func _build_strengths_needs() -> void:
	var name := SaveManager.get_profile_name()
	var strengths := _strength_topics()
	var needs := _need_topics()
	var row := HBoxContainer.new()
	row.name = "InsightRow"
	row.add_theme_constant_override("separation", 16)
	_target.add_child(row)
	row.add_child(_topic_card(
		"Das kann %s schon gut" % name,
		strengths,
		ParentUI.LEVELS["super"] as Dictionary,
		"Sobald %s Themen schafft, stehen sie hier." % name
	))
	row.add_child(_topic_card(
		"Hier braucht %s noch Übung" % name,
		needs,
		ParentUI.LEVELS["help"] as Dictionary,
		"Gerade hakt nichts – prima!"
	))
	var tip := PanelContainer.new()
	tip.name = "TipCard"
	tip.add_theme_stylebox_override("panel", FillTheme.rounded_style(Color("#FFF6D8"), 18, 18, 12))
	_target.add_child(tip)
	var tip_row := HBoxContainer.new()
	tip_row.add_theme_constant_override("separation", 12)
	tip.add_child(tip_row)
	tip_row.add_child(ParentUI.pill("Tipp für heute", FillTheme.YELLOW, FillTheme.TEAL_DEEP, ParentUI.SIZE_SMALL))
	var tip_text := ""
	if not needs.is_empty():
		tip_text = "Übt heute 5 Minuten „%s“ zusammen – Fill wiederholt die Aufgaben automatisch." % str(needs[0]["title"])
	else:
		tip_text = _next_topic_tip()
	var tip_label := ParentUI.body_label(tip_text, ParentUI.SIZE_BODY, FillTheme.INK)
	tip_label.name = "TipLabel"
	tip_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	tip_label.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	tip_row.add_child(tip_label)


## Karte „Programmieren genauer“: Ampel je Konzept, ein Satz in Alltagssprache, Übungstipp.
func _build_code_concepts() -> void:
	var rows := CodeConcepts.report_rows()
	if rows.is_empty():
		return
	var name := SaveManager.get_profile_name()
	var card := _card(Color.WHITE)
	card.name = "CodeConceptsCard"
	_target.add_child(card)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 10)
	card.add_child(box)
	box.add_child(ParentUI.title_label("Programmieren genauer", ParentUI.SIZE_CARD_TITLE, FillTheme.TEAL_DEEP))
	var summary := ParentUI.body_label(CodeConcepts.sentence(name, rows), ParentUI.SIZE_BODY, FillTheme.INK)
	summary.name = "CodeConceptsSentence"
	summary.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	box.add_child(summary)
	for row in rows:
		var level: Dictionary = ParentUI.LEVELS[str(row["level"])] as Dictionary
		var line := HBoxContainer.new()
		line.name = "Concept_%s" % str(row["id"])
		line.add_theme_constant_override("separation", 12)
		box.add_child(line)
		var dot := Panel.new()
		dot.custom_minimum_size = Vector2(14, 14)
		dot.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		dot.add_theme_stylebox_override("panel", FillTheme.rounded_style(level["color"] as Color, 7, 0, 0))
		line.add_child(dot)
		var text := VBoxContainer.new()
		text.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		text.add_theme_constant_override("separation", 0)
		line.add_child(text)
		text.add_child(ParentUI.title_label(str(row["label"]), ParentUI.SIZE_ROW_TITLE, FillTheme.INK))
		text.add_child(ParentUI.hint_label(_concept_caption(row), ParentUI.SIZE_SMALL))
		line.add_child(ParentUI.pill(_concept_state_text(row), level["soft"] as Color, level["text"] as Color, ParentUI.SIZE_SMALL))
	var focus := WeeklyPlanManager.get_code_focus()
	if not focus.is_empty():
		var tip := "Nächster Übungstipp: „%s“" % str(focus.get("label", ""))
		if focus.has("section_title"):
			tip += " – zum Beispiel im Abschnitt „%s“." % str(focus["section_title"])
		else:
			tip += "."
		var tip_label := ParentUI.hint_label(tip, ParentUI.SIZE_BODY)
		tip_label.name = "CodeFocusTip"
		tip_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		box.add_child(tip_label)


func _concept_state_text(row: Dictionary) -> String:
	match str(row.get("state", "none")):
		"sitzt":
			return "Sitzt"
		"uebt":
			return "Übt noch"
		"hakt":
			return "Hakt"
	return "Noch wenig geübt"


func _concept_caption(row: Dictionary) -> String:
	var tasks := int(row.get("tasks", 0))
	var caption := "%d von %d im ersten Versuch" % [int(row.get("first_try", 0)), tasks]
	if int(row.get("hint_tasks", 0)) > 0:
		caption += " · %d× mit Tipps" % int(row.get("hint_tasks", 0))
	if int(row.get("shown", 0)) > 0:
		caption += " · %d× Lösung gezeigt" % int(row.get("shown", 0))
	return caption


func _topic_card(title_text: String, entries: Array[Dictionary], level: Dictionary, empty_text: String) -> PanelContainer:
	var card := _card(Color.WHITE)
	var style := ParentUI.card_style(Color.WHITE)
	style.border_color = level["color"] as Color
	style.border_width_top = 5
	card.add_theme_stylebox_override("panel", style)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 10)
	card.add_child(box)
	box.add_child(ParentUI.title_label(title_text, ParentUI.SIZE_CARD_TITLE, level["text"] as Color))
	if entries.is_empty():
		box.add_child(ParentUI.hint_label(empty_text, ParentUI.SIZE_BODY))
		return card
	for entry in entries:
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 12)
		box.add_child(row)
		var dot := Panel.new()
		dot.custom_minimum_size = Vector2(10, 10)
		dot.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		dot.add_theme_stylebox_override("panel", FillTheme.rounded_style(level["color"] as Color, 5, 0, 0))
		row.add_child(dot)
		row.add_child(ParentUI.icon(_report_icon(str(entry.get("subject_id", ""))), 32))
		var text_box := VBoxContainer.new()
		text_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		text_box.add_theme_constant_override("separation", 0)
		row.add_child(text_box)
		var topic := ParentUI.title_label(str(entry.get("title", "")), ParentUI.SIZE_ROW_TITLE, FillTheme.INK)
		topic.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		text_box.add_child(topic)
		text_box.add_child(ParentUI.hint_label(str(entry.get("caption", "")), ParentUI.SIZE_SMALL))
	return card


func _build_details_toggle() -> void:
	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	_target.add_child(row)
	_details_button = ParentUI.button("", "outline", 46)
	_details_button.name = "DetailsButton"
	_details_button.custom_minimum_size = Vector2(340, 46)
	_details_button.pressed.connect(_on_details_pressed)
	row.add_child(_details_button)
	_update_details_button()


func _update_details_button() -> void:
	if _details_button == null:
		return
	_details_button.text = "Details ausblenden  ▲" if _details_expanded else "Mehr Details: Wochenplan, Aufgaben, Export  ▼"
	_details_button.custom_minimum_size.x = 260 if _details_expanded else 440


func _on_details_pressed() -> void:
	SFXManager.play_click()
	set_details_expanded(not _details_expanded)
	if _details_expanded and is_instance_valid(_report_scroll) and is_instance_valid(_details_box):
		await get_tree().process_frame
		if is_instance_valid(_report_scroll) and is_instance_valid(_details_button):
			_report_scroll.scroll_vertical = maxi(0, int(_details_button.get_parent().position.y) - 12)


func set_details_expanded(expanded: bool) -> void:
	_details_expanded = expanded
	if is_instance_valid(_details_box):
		_details_box.visible = expanded
	_update_details_button()


func _build_export_card() -> void:
	var card := ParentUI.make_card(
		"Bericht speichern",
		"Als Datei für Lehrkräfte oder zum Aufheben. Alle Daten bleiben auf diesem Gerät."
	)
	card.name = "ExportCard"
	_target.add_child(card)
	var body := ParentUI.card_body(card)
	var buttons := HBoxContainer.new()
	buttons.add_theme_constant_override("separation", 10)
	body.add_child(buttons)
	var export_button := ParentUI.button("Bericht exportieren", "primary")
	export_button.custom_minimum_size.x = 220
	export_button.pressed.connect(_export_report)
	buttons.add_child(export_button)
	var copy_button := ParentUI.button("Als Text kopieren", "soft")
	copy_button.custom_minimum_size.x = 200
	copy_button.pressed.connect(_copy_report)
	buttons.add_child(copy_button)
	_export_status = ParentUI.hint_label("")
	body.add_child(_export_status)
	if _last_export_path.is_empty():
		_export_status.text = "Noch nicht exportiert."
	else:
		_export_status.text = "Zuletzt exportiert: %s" % _last_export_path


func _build_weekly_plan() -> void:
	var plan: Dictionary = WeeklyPlanManager.build_weekly_plan(7)
	var card := _card(Color.WHITE)
	_target.add_child(card)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 8)
	card.add_child(box)
	var header := HBoxContainer.new()
	header.add_theme_constant_override("separation", 10)
	box.add_child(header)
	var title_box := VBoxContainer.new()
	title_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title_box.add_theme_constant_override("separation", 1)
	header.add_child(title_box)
	var title := Label.new()
	title.text = "Wochenplan"
	FillTheme.style_title(title, 20, FillTheme.TEAL_DEEP)
	title_box.add_child(title)
	var subtitle := Label.new()
	subtitle.text = "Fill plant zuerst Wiederholungen, dann neue Themen – passend zur Zeit pro Tag."
	FillTheme.style_label(subtitle, 14, FillTheme.MUTED, false)
	title_box.add_child(subtitle)
	var time_box := VBoxContainer.new()
	time_box.custom_minimum_size = Vector2(122, 0)
	time_box.add_theme_constant_override("separation", 2)
	header.add_child(time_box)
	var time_label := Label.new()
	time_label.text = "Zeit pro Tag"
	FillTheme.style_label(time_label, 13, FillTheme.MUTED, true)
	time_box.add_child(time_label)
	var minutes_option := OptionButton.new()
	_plan_minutes_option = minutes_option
	minutes_option.custom_minimum_size = Vector2(122, 38)
	minutes_option.focus_mode = Control.FOCUS_ALL
	minutes_option.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	minutes_option.add_theme_font_override("font", FillTheme.bold_font())
	minutes_option.add_theme_font_size_override("font_size", 14)
	minutes_option.add_theme_color_override("font_color", FillTheme.TEAL_DEEP)
	minutes_option.add_theme_stylebox_override("normal", FillTheme.rounded_style(Color("#F1F7F8"), 16, 10, 3))
	minutes_option.add_theme_stylebox_override("hover", FillTheme.rounded_style(Color("#E4F2F4"), 16, 10, 3))
	minutes_option.add_theme_stylebox_override("pressed", FillTheme.rounded_style(Color("#D5EAED"), 16, 10, 3))
	var minute_values := [5, 10, 15, 20, 30]
	var current_minutes := SaveManager.get_daily_learning_minutes()
	var selected_minutes := 0
	var nearest_distance := 999
	for index in minute_values.size():
		var value: int = int(minute_values[index])
		minutes_option.add_item("%d Min" % value)
		if absi(value - current_minutes) < nearest_distance:
			nearest_distance = absi(value - current_minutes)
			selected_minutes = index
	minutes_option.select(selected_minutes)
	minutes_option.item_selected.connect(_on_plan_minutes_selected.bind(minutes_option))
	time_box.add_child(minutes_option)

	var totals: Dictionary = plan.get("totals", {})
	var summary := Label.new()
	summary.text = "Diese Woche: %d Wiederholungen · %d neue Themen · %d Minuten geplant%s" % [
		int(totals.get("reviews", 0)),
		int(totals.get("new_sections", 0)),
		int(totals.get("minutes", 0)),
		" · %d Aufgaben warten noch" % int(totals.get("unscheduled_reviews", 0)) if int(totals.get("unscheduled_reviews", 0)) > 0 else ""
	]
	summary.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	FillTheme.style_label(summary, 14, FillTheme.MUTED, true)
	box.add_child(summary)

	for day in plan.get("days", []):
		box.add_child(_build_plan_day_row(day))


func _on_plan_minutes_selected(index: int, option: OptionButton) -> void:
	var values := [5, 10, 15, 20, 30]
	if index < 0 or index >= values.size():
		return
	SFXManager.play_click()
	SaveManager.set_daily_learning_minutes(int(values[index]))
	option.release_focus()
	_request_rebuild()


func _build_plan_day_row(day: Dictionary) -> PanelContainer:
	var row_panel := PanelContainer.new()
	var is_today := bool(day.get("is_today", false))
	var background := Color("#E6F5F2") if is_today else Color("#F7FAFB")
	var style := FillTheme.rounded_style(background, 14, 10, 6)
	if is_today:
		style.border_color = FillTheme.TEAL_STRONG
		style.border_width_left = 2
		style.border_width_right = 2
		style.border_width_top = 2
		style.border_width_bottom = 2
	row_panel.add_theme_stylebox_override("panel", style)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 10)
	row_panel.add_child(row)
	var day_box := VBoxContainer.new()
	day_box.custom_minimum_size = Vector2(52, 0)
	day_box.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	day_box.add_theme_constant_override("separation", 0)
	row.add_child(day_box)
	var day_label := Label.new()
	day_label.text = str(day.get("label", "?"))
	day_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	FillTheme.style_title(day_label, 14, FillTheme.TEAL_DEEP if is_today else FillTheme.INK)
	day_box.add_child(day_label)
	var date_label := Label.new()
	date_label.text = _format_date_key(str(day.get("date", ""))).substr(0, 5)
	date_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	FillTheme.style_label(date_label, 13, FillTheme.MUTED, false)
	day_box.add_child(date_label)
	var items := HBoxContainer.new()
	items.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	items.add_theme_constant_override("separation", 6)
	items.alignment = BoxContainer.ALIGNMENT_BEGIN
	row.add_child(items)
	var reviews: Array = day.get("reviews", [])
	var sections: Array = day.get("sections", [])
	if bool(day.get("rest", false)):
		var rest_label := Label.new()
		rest_label.text = "Frei / Spielen"
		FillTheme.style_label(rest_label, 14, FillTheme.MUTED, false)
		items.add_child(rest_label)
	else:
		if not reviews.is_empty():
			var carry := int(day.get("carry_reviews", 0))
			var review_text := "Wiederholen: %d" % reviews.size()
			if carry > 0:
				review_text += " (+%d offen)" % carry
			items.add_child(_plan_chip(review_text, Color("#FCEBD8"), Color("#8A4B16")))
		for section in sections:
			var section_dict := section as Dictionary
			var subject_name := str(section_dict.get("subject_name", "Fach"))
			var section_title := str(section_dict.get("section_title", "Abschnitt"))
			var chip_text := "%s: %s" % [subject_name, section_title]
			if chip_text.length() > 42:
				chip_text = chip_text.substr(0, 39).strip_edges() + "…"
			var chip := _plan_chip(chip_text, Color("#E2F2F4"), FillTheme.TEAL_DEEP)
			chip.tooltip_text = "%s · %s · Abschnitt %d/%d" % [
				subject_name, section_title,
				int(section_dict.get("section_index", 0)) + 1,
				int(section_dict.get("total", 0))
			]
			items.add_child(chip)
	var total_minutes := int(day.get("total_minutes", 0))
	var time_label := Label.new()
	time_label.text = "%d Min" % total_minutes if total_minutes > 0 else "–"
	time_label.custom_minimum_size = Vector2(50, 0)
	time_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	time_label.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	FillTheme.style_title(time_label, 14, FillTheme.TEAL_DEEP if is_today else FillTheme.MUTED)
	row.add_child(time_label)
	return row_panel


func _plan_chip(text: String, background: Color, color: Color) -> PanelContainer:
	var chip := PanelContainer.new()
	chip.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	chip.add_theme_stylebox_override("panel", FillTheme.rounded_style(background, 11, 8, 3))
	var label := Label.new()
	label.text = text
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	FillTheme.style_title(label, 13, color)
	chip.add_child(label)
	return chip


func _build_trend() -> void:
	var card := _card(Color.WHITE)
	_target.add_child(card)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 8)
	card.add_child(box)
	var header := HBoxContainer.new()
	header.add_theme_constant_override("separation", 10)
	box.add_child(header)
	var title := Label.new()
	title.text = "Lernzeit der letzten 7 Tage"
	FillTheme.style_title(title, 20, FillTheme.TEAL_DEEP)
	header.add_child(title)
	var spacer := Control.new()
	spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	header.add_child(spacer)
	var hint := Label.new()
	hint.text = "Ø %s pro Tag · Ziel %d Min" % [ParentUI.format_minutes(int(round(float(SaveManager.get_recent_totals(DAYS).get("time_seconds", 0)) / float(DAYS)))), SaveManager.get_daily_learning_minutes()]
	FillTheme.style_label(hint, 14, FillTheme.MUTED, false)
	header.add_child(hint)

	var days := SaveManager.get_recent_days(DAYS)
	var max_seconds := 60
	for day in days:
		max_seconds = maxi(max_seconds, int(day.get("time_seconds", 0)))
	var chart := HBoxContainer.new()
	chart.add_theme_constant_override("separation", 8)
	chart.custom_minimum_size = Vector2(0, 146)
	box.add_child(chart)
	for day in days:
		var seconds := int(day.get("time_seconds", 0))
		var questions := int(day.get("questions", 0))
		var correct := int(day.get("correct", 0))
		var col := VBoxContainer.new()
		col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		col.add_theme_constant_override("separation", 4)
		col.mouse_filter = Control.MOUSE_FILTER_PASS
		col.tooltip_text = "%s: %s · %d Aufgaben · %d richtig" % [
			str(day.get("date", "")), _format_short_time(seconds), questions, correct
		]
		chart.add_child(col)
		var value_label := Label.new()
		value_label.text = "%d Min" % int(round(float(seconds) / 60.0)) if seconds >= 60 else "%d s" % seconds if seconds > 0 else "–"
		value_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		FillTheme.style_label(value_label, 13, FillTheme.MUTED, false)
		col.add_child(value_label)
		var holder := Control.new()
		holder.custom_minimum_size = Vector2(0, 92)
		holder.size_flags_vertical = Control.SIZE_EXPAND_FILL
		holder.mouse_filter = Control.MOUSE_FILTER_IGNORE
		col.add_child(holder)
		var bar_height := 6.0
		if seconds > 0:
			bar_height = clampf(12.0 + 74.0 * float(seconds) / float(max_seconds), 12.0, 86.0)
		var bar := Panel.new()
		bar.anchor_left = 0.5
		bar.anchor_right = 0.5
		bar.anchor_top = 1.0
		bar.anchor_bottom = 1.0
		bar.offset_left = -12.0
		bar.offset_right = 12.0
		bar.offset_top = -bar_height
		bar.offset_bottom = 0.0
		bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var bar_color := FillTheme.TEAL_STRONG if str(day.get("date", "")) == Time.get_date_string_from_system() else Color("#8BC5C8")
		if seconds <= 0:
			bar_color = Color("#E3ECEF")
		bar.add_theme_stylebox_override("panel", FillTheme.rounded_style(bar_color, 7, 0, 0))
		holder.add_child(bar)
		var day_label := Label.new()
		day_label.text = str(day.get("weekday", "?"))
		day_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		FillTheme.style_label(day_label, 14, FillTheme.TEAL_DEEP, true)
		col.add_child(day_label)

	if int(SaveManager.get_recent_totals(DAYS).get("time_seconds", 0)) <= 0:
		var empty := Label.new()
		empty.text = "Noch keine Lernzeit erfasst – sobald eine Lektion beendet ist, wächst der Balken."
		FillTheme.style_label(empty, 14, FillTheme.MUTED, false)
		box.add_child(empty)


func _subject_summaries(strong: bool) -> Array[Dictionary]:
	var grade := _current_grade()
	var candidates: Array[Dictionary] = []
	for subject in _subjects():
		var subject_id := str(subject.get("id", ""))
		var subject_grade := _supported_grade(subject_id, grade)
		var stats := AnalyticsManager.get_grade_stats(subject_id, subject_grade)
		var questions := int(stats.get("total_questions", 0))
		if questions <= 0:
			continue
		var correct := int(stats.get("correct_answers", 0))
		var accuracy := 0.0 if questions <= 0 else float(correct) / float(questions)
		var total := SubjectRegistry.get_section_count(subject_id, subject_grade)
		var done := clampi(SaveManager.get_section_index(subject_id, subject_grade), 0, maxi(0, total))
		var due := _pending_for_subject(subject_id)
		var entry := {
			"subject_id": subject_id,
			"name": _subject_name(subject_id),
			"accuracy": accuracy,
			"questions": questions,
			"done": done,
			"total": total,
			"due": due
		}
		var is_secure := questions >= 3 and accuracy >= 0.65
		if strong:
			if is_secure:
				candidates.append(entry)
		else:
			if (questions >= 2 and accuracy < 0.65) or (due >= 3 and not is_secure):
				candidates.append(entry)
	candidates.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		if strong:
			if not is_equal_approx(float(a["accuracy"]), float(b["accuracy"])):
				return float(a["accuracy"]) > float(b["accuracy"])
			return int(a["questions"]) > int(b["questions"])
		if int(a["due"]) != int(b["due"]):
			return int(a["due"]) > int(b["due"])
		return float(a["accuracy"]) < float(b["accuracy"])
	)
	if candidates.size() > 3:
		candidates.resize(3)
	return candidates


func _pending_for_subject(subject_id: String) -> int:
	return ReviewManager.get_pending_count(subject_id, false)


func _build_weak_tasks() -> void:
	var card := _card(Color.WHITE)
	_target.add_child(card)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 7)
	card.add_child(box)
	var title := Label.new()
	title.text = "Diese Aufgaben klappen noch nicht"
	FillTheme.style_title(title, 20, FillTheme.TEAL_DEEP)
	box.add_child(title)
	var subtitle := Label.new()
	subtitle.text = "Fill wiederholt sie automatisch, bis sie sitzen. Oben stehen die schwierigsten."
	subtitle.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	FillTheme.style_label(subtitle, 14, FillTheme.MUTED, false)
	box.add_child(subtitle)
	_weak_entries = ReviewManager.get_weakest_entries(100)
	_weak_list_box = VBoxContainer.new()
	_weak_list_box.add_theme_constant_override("separation", 6)
	box.add_child(_weak_list_box)
	_weak_toggle_button = Button.new()
	_weak_toggle_button.focus_mode = Control.FOCUS_ALL
	_weak_toggle_button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	FillTheme.apply_button_skin(_weak_toggle_button, Color("#E8F8FA"), FillTheme.TEAL_DEEP, 16)
	FillTheme.style_button_text(_weak_toggle_button, 13, FillTheme.TEAL_DEEP)
	_weak_toggle_button.pressed.connect(_on_weak_toggle_pressed)
	box.add_child(_weak_toggle_button)
	_render_weak_list()


func _on_weak_toggle_pressed() -> void:
	_weak_tasks_expanded = not _weak_tasks_expanded
	_render_weak_list()


func _render_weak_list() -> void:
	if _weak_list_box == null:
		return
	for child in _weak_list_box.get_children():
		_weak_list_box.remove_child(child)
		child.queue_free()
	if _weak_entries.is_empty():
		var empty := Label.new()
		empty.text = "Aktuell hakt keine Aufgabe – alles sitzt."
		FillTheme.style_label(empty, 14, FillTheme.MUTED, false)
		_weak_list_box.add_child(empty)
		if _weak_toggle_button != null:
			_weak_toggle_button.visible = false
		return
	var limit := 6
	var show_count := _weak_entries.size() if _weak_tasks_expanded else mini(limit, _weak_entries.size())
	var now := int(Time.get_unix_time_from_system())
	for index in show_count:
		_weak_list_box.add_child(_build_weak_task_row(_weak_entries[index], now))
	if _weak_toggle_button != null:
		_weak_toggle_button.visible = _weak_entries.size() > limit
		_weak_toggle_button.text = "Weniger anzeigen" if _weak_tasks_expanded else "Alle %d Aufgaben anzeigen" % _weak_entries.size()


func _build_weak_task_row(entry: Dictionary, now: int) -> PanelContainer:
	var row_panel := PanelContainer.new()
	row_panel.add_theme_stylebox_override("panel", FillTheme.rounded_style(Color("#F7FAFB"), 14, 10, 7))
	var lapses := int(entry.get("lapses", 1))
	if lapses >= 2:
		row_panel.add_theme_stylebox_override("panel", FillTheme.rounded_style(Color("#FFF4EA"), 14, 10, 7))
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 9)
	row_panel.add_child(row)
	var subject_id := str(entry.get("subject", ""))
	var subject_name := _subject_name(subject_id) if not subject_id.is_empty() else "Aufgabe"
	var section_title := str(entry.get("section_title", "")).strip_edges()
	var icon := TextureRect.new()
	icon.custom_minimum_size = Vector2(28, 28)
	icon.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	icon.texture = _report_icon(subject_id)
	icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_child(icon)
	var text_box := VBoxContainer.new()
	text_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	text_box.add_theme_constant_override("separation", 1)
	row.add_child(text_box)
	var topic := Label.new()
	topic.text = "%s · %s" % [subject_name, section_title] if not section_title.is_empty() else subject_name
	topic.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	FillTheme.style_title(topic, 14, FillTheme.TEAL_DEEP)
	text_box.add_child(topic)
	var prompt := str(entry.get("prompt", "")).strip_edges()
	if prompt.is_empty():
		prompt = "Aufgabe aus %s" % (section_title if not section_title.is_empty() else subject_name)
	var prompt_label := Label.new()
	prompt_label.text = prompt
	prompt_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	FillTheme.style_label(prompt_label, 14, FillTheme.INK, false)
	text_box.add_child(prompt_label)
	var meta := Label.new()
	meta.text = "%s · %d Fehlversuch%s" % [
		_due_text(int(entry.get("due", 0)), now),
		lapses, "" if lapses == 1 else "e"
	]
	FillTheme.style_label(meta, 13, FillTheme.MUTED, false)
	text_box.add_child(meta)
	var badge := PanelContainer.new()
	badge.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	var badge_color := Color("#E98A6A") if lapses >= 2 else Color("#E6B94D")
	badge.add_theme_stylebox_override("panel", FillTheme.rounded_style(badge_color, 11, 8, 2))
	var badge_label := Label.new()
	badge_label.text = "%d× falsch" % lapses
	badge_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	FillTheme.style_title(badge_label, 13, FillTheme.WHITE if lapses >= 2 else Color("#4A3A12"))
	badge.add_child(badge_label)
	row.add_child(badge)
	return row_panel


func _due_text(due: int, now: int) -> String:
	if due <= now:
		return "Jetzt fällig"
	var days := int(ceil(float(due - now) / 86400.0))
	if days <= 1:
		return "Morgen fällig"
	return "In %d Tagen fällig" % days


func _build_heatmap() -> void:
	var card := _card(Color.WHITE)
	_target.add_child(card)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 6)
	card.add_child(box)
	var title := Label.new()
	title.text = "Alle Klassen im Überblick"
	FillTheme.style_title(title, 20, FillTheme.TEAL_DEEP)
	box.add_child(title)
	var subtitle := Label.new()
	subtitle.text = "Geschaffte Themen pro Fach und Klasse. Die aktuelle Klasse ist umrandet."
	FillTheme.style_label(subtitle, 14, FillTheme.MUTED, false)
	box.add_child(subtitle)
	var header := HBoxContainer.new()
	header.add_theme_constant_override("separation", 4)
	header.custom_minimum_size = Vector2(0, 24)
	box.add_child(header)
	var name_header := Label.new()
	name_header.text = "Fach"
	name_header.custom_minimum_size = Vector2(154, 24)
	FillTheme.style_label(name_header, 13, FillTheme.MUTED, true)
	header.add_child(name_header)
	for index in HEAT_COLUMNS.size():
		var cell := Label.new()
		cell.text = HEAT_COLUMNS[index]
		cell.custom_minimum_size = Vector2(0, 24)
		cell.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		cell.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		FillTheme.style_label(cell, 13, FillTheme.MUTED, true)
		cell.tooltip_text = GRADE_LABELS[index]
		header.add_child(cell)
	var rows := VBoxContainer.new()
	rows.add_theme_constant_override("separation", 4)
	box.add_child(rows)
	var grade_now := _current_grade()
	for subject in _subjects():
		var subject_id := str(subject.get("id", ""))
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 4)
		row.custom_minimum_size = Vector2(0, 38)
		rows.add_child(row)
		var name_box := HBoxContainer.new()
		name_box.custom_minimum_size = Vector2(154, 0)
		name_box.add_theme_constant_override("separation", 5)
		row.add_child(name_box)
		var icon := TextureRect.new()
		icon.custom_minimum_size = Vector2(24, 24)
		icon.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		icon.texture = _report_icon(subject_id)
		icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
		name_box.add_child(icon)
		var subject_label := Label.new()
		subject_label.text = _subject_name(subject_id)
		subject_label.custom_minimum_size = Vector2(0, 0)
		subject_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		subject_label.clip_text = true
		FillTheme.style_title(subject_label, 14, FillTheme.INK)
		name_box.add_child(subject_label)
		for grade in range(5):
			var supported := SubjectRegistry.is_grade_supported(subject_id, grade)
			var total := SubjectRegistry.get_section_count(subject_id, grade) if supported else 0
			var done := clampi(SaveManager.get_section_index(subject_id, grade), 0, maxi(0, total))
			var stats := AnalyticsManager.get_grade_stats(subject_id, grade)
			var questions := int(stats.get("total_questions", 0))
			var accuracy := 0.0 if questions <= 0 else float(int(stats.get("correct_answers", 0))) / float(questions)
			var heat := _heat_style(supported, total, done, accuracy, questions, grade == grade_now)
			var cell := PanelContainer.new()
			cell.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			cell.custom_minimum_size = Vector2(0, 34)
			cell.add_theme_stylebox_override("panel", heat["style"])
			cell.tooltip_text = "%s · %s\n%d/%d Abschnitte · %s\n%d Aufgaben · %s Lernzeit" % [
				_subject_name(subject_id),
				_grade_label(grade),
				done, total,
				"%d %% richtig" % int(round(accuracy * 100.0)) if questions > 0 else "noch keine Aufgaben",
				questions,
				_format_short_time(int(stats.get("total_time_seconds", 0)))
			]
			row.add_child(cell)
			var cell_label := Label.new()
			cell_label.text = str(heat["text"])
			cell_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			cell_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
			cell_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
			FillTheme.style_title(cell_label, 13, heat["text_color"])
			cell.add_child(cell_label)
	var legend := Label.new()
	legend.text = "Zahl = geschaffte Themen (z. B. 3/10). Grün = sicher · Gelb = übt noch · Rot = braucht Hilfe · Grau = noch nicht begonnen."
	legend.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	FillTheme.style_label(legend, 13, FillTheme.MUTED, false)
	box.add_child(legend)


func _heat_style(supported: bool, total: int, done: int, accuracy: float, questions: int, is_current: bool) -> Dictionary:
	if not supported or total <= 0:
		return {"style": FillTheme.rounded_style(Color("#EEF2F3"), 10, 0, 0), "text": "–", "text_color": Color("#A6B4B8")}
	var ratio := clampf(float(done) / float(total), 0.0, 1.0)
	var score := ratio
	if questions > 0:
		score = ratio * 0.6 + accuracy * 0.4
	var color := Color("#E98A6A")
	var text_color := Color.WHITE
	if score >= 0.72:
		color = Color("#5FB26B")
	elif score >= 0.42:
		color = Color("#E6B94D")
		text_color = Color("#4A3A12")
	elif score <= 0.01 and questions <= 0:
		color = Color("#E7EDF0")
		text_color = Color("#8FA0A6")
	var style := FillTheme.rounded_style(color, 10, 0, 0)
	if is_current:
		style.border_color = FillTheme.TEAL_DEEP
		style.border_width_left = 2
		style.border_width_right = 2
		style.border_width_top = 2
		style.border_width_bottom = 2
	var text := "–"
	if done > 0:
		text = "%d/%d" % [done, total]
	elif questions > 0:
		text = "%d%%" % int(round(accuracy * 100.0))
	return {"style": style, "text": text, "text_color": text_color}


func _format_short_time(total_seconds: int) -> String:
	if total_seconds >= 3600:
		return "%d Std %d Min" % [int(total_seconds / 3600), int((total_seconds % 3600) / 60)]
	if total_seconds >= 60:
		return "%d Min" % int(round(float(total_seconds) / 60.0))
	return "%d s" % maxi(0, total_seconds)


func _format_date_key(date_key: String) -> String:
	var parts := date_key.split("-")
	if parts.size() != 3:
		return date_key
	return "%s.%s.%s" % [parts[2], parts[1], parts[0]]


func _export_report() -> void:
	var report := _build_export_data()
	_last_markdown = str(report.get("markdown", ""))
	var csv_text := str(report.get("csv", ""))
	var child_name := SaveManager.get_profile_name()
	var safe_name := _safe_file_name(child_name)
	var date_key := Time.get_date_string_from_system()
	var report_dir := OS.get_environment("FILL_REPORT_DIR")
	var use_user_dir := report_dir.is_empty()
	if use_user_dir:
		report_dir = ProjectSettings.globalize_path("user://reports")
	DirAccess.make_dir_recursive_absolute(report_dir)
	var display_dir := "user://reports" if use_user_dir else report_dir
	var file_name := "lernbericht_%s_%s.csv" % [safe_name, date_key]
	var markdown_name := "lernbericht_%s_%s.md" % [safe_name, date_key]
	var file_path := report_dir.path_join(file_name)
	var markdown_path := report_dir.path_join(markdown_name)
	if OS.has_feature("web"):
		JavaScriptBridge.download_buffer(csv_text.to_utf8_buffer(), file_name, "text/csv")
		JavaScriptBridge.download_buffer(_last_markdown.to_utf8_buffer(), markdown_name, "text/markdown")
		_export_status.text = "Download gestartet: %s und %s" % [file_name, markdown_name]
		SFXManager.play_success()
		return
	var file := FileAccess.open(file_path, FileAccess.WRITE)
	if file == null:
		_export_status.text = "Export fehlgeschlagen – Speicher nicht beschreibbar."
		return
	file.store_string(csv_text)
	file.close()
	var markdown_file := FileAccess.open(markdown_path, FileAccess.WRITE)
	if markdown_file != null:
		markdown_file.store_string(_last_markdown)
		markdown_file.close()
	_last_export_path = file_path
	_export_status.text = "Gespeichert: %s  ·  Markdown: %s" % [
		display_dir.path_join(file_name),
		display_dir.path_join(markdown_name)
	]
	SFXManager.play_success()
	if use_user_dir and OS.get_name() in ["Linux", "Windows", "macOS"]:
		OS.shell_open(report_dir)


func _copy_report() -> void:
	var report := _build_export_data()
	_last_markdown = str(report.get("markdown", ""))
	DisplayServer.clipboard_set(_last_markdown)
	_export_status.text = "Bericht als Text in die Zwischenablage kopiert."
	SFXManager.play_click()


func _csv_field(value: String) -> String:
	return value.replace("\r", " ").replace("\n", " ").replace(";", ",").strip_edges()


func _safe_file_name(value: String) -> String:
	var safe := value.strip_edges().to_lower()
	for character in [" ", "/", "\\", ":", "*", "?", "\"", "<", ">", "|"]:
		safe = safe.replace(character, "_")
	return safe if not safe.is_empty() else "kind"


func _build_export_data() -> Dictionary:
	var days := SaveManager.get_recent_days(DAYS)
	var totals := SaveManager.get_recent_totals(DAYS)
	var questions := int(totals.get("questions", 0))
	var correct := int(totals.get("correct", 0))
	var accuracy := 0.0 if questions <= 0 else float(correct) / float(questions)
	var grade := _current_grade()
	var lines: Array[String] = []
	var md: Array[String] = []
	lines.append("Fill Lernbericht")
	lines.append("Kind;%s" % SaveManager.get_profile_name())
	lines.append("Klasse;%s" % _grade_label(grade))
	lines.append("Zeitraum;%s - %s" % [
		_format_date_key(str(days[0].get("date", ""))),
		_format_date_key(str(days[days.size() - 1].get("date", "")))
	])
	lines.append("Aufgaben;%d" % questions)
	lines.append("Richtig;%d %%" % int(round(accuracy * 100.0)))
	lines.append("Lernzeit;%s" % _format_short_time(int(totals.get("time_seconds", 0))))
	lines.append("Aktive Tage;%d/%d" % [int(totals.get("active_days", 0)), DAYS])
	lines.append("")
	var concept_rows := CodeConcepts.report_rows()
	if not concept_rows.is_empty():
		lines.append("Programmier-Konzept;Aufgaben;Erster Versuch;Mit Tipps;Lösung gezeigt;Einschätzung")
		for concept_row in concept_rows:
			lines.append("%s;%d;%d;%d;%d;%s" % [
				_csv_field(str(concept_row["label"])), int(concept_row["tasks"]), int(concept_row["first_try"]),
				int(concept_row["hint_tasks"]), int(concept_row["shown"]), _concept_state_text(concept_row)
			])
		lines.append("")
	lines.append("Datum;Wochentag;Aufgaben;Richtig;Abschnitte;Lernzeit (Sekunden)")
	for day in days:
		lines.append("%s;%s;%d;%d;%d;%d" % [
			_format_date_key(str(day.get("date", ""))),
			str(day.get("weekday", "")),
			int(day.get("questions", 0)),
			int(day.get("correct", 0)),
			int(day.get("sections", 0)),
			int(day.get("time_seconds", 0))
		])
	lines.append("")
	lines.append("Fach;Klasse;Abschnitte;Trefferquote;Aufgaben;Lernzeit (Sekunden)")
	for subject in _subjects():
		var subject_id := str(subject.get("id", ""))
		var subject_grade := _supported_grade(subject_id, grade)
		var stats := AnalyticsManager.get_grade_stats(subject_id, subject_grade)
		var subject_questions := int(stats.get("total_questions", 0))
		var subject_accuracy := 0.0 if subject_questions <= 0 else float(int(stats.get("correct_answers", 0))) / float(subject_questions)
		var total := SubjectRegistry.get_section_count(subject_id, subject_grade)
		var done := clampi(SaveManager.get_section_index(subject_id, subject_grade), 0, maxi(0, total))
		lines.append("%s;%s;%d/%d;%d %%;%d;%d" % [
			_subject_name(subject_id),
			_grade_label(subject_grade),
			done, total,
			int(round(subject_accuracy * 100.0)),
			subject_questions,
			int(stats.get("total_time_seconds", 0))
		])

	var weak_task_entries := ReviewManager.get_weakest_entries(100)
	var now_export := int(Time.get_unix_time_from_system())
	var plan := WeeklyPlanManager.build_weekly_plan(7)
	lines.append("")
	lines.append("Wochenplan;Tag;Wiederholungen;Neue Abschnitte;Minuten")
	for day in plan.get("days", []):
		var day_dict := day as Dictionary
		lines.append("Wochenplan;%s;%d;%d;%d" % [
			_csv_field(str(day_dict.get("label", ""))),
			(day_dict.get("reviews", []) as Array).size(),
			(day_dict.get("sections", []) as Array).size(),
			int(day_dict.get("total_minutes", 0))
		])
	lines.append("")
	lines.append("Aufgabe;Fach;Thema;Fehlversuche;Faellig")
	for entry in weak_task_entries:
		var task_subject := str(entry.get("subject", ""))
		var task_subject_name := _subject_name(task_subject) if not task_subject.is_empty() else "Aufgabe"
		var task_prompt := str(entry.get("prompt", "")).strip_edges()
		if task_prompt.is_empty():
			task_prompt = "Aufgabe aus %s" % str(entry.get("section_title", task_subject_name))
		lines.append("%s;%s;%s;%d;%s" % [
			_csv_field(task_prompt),
			_csv_field(task_subject_name),
			_csv_field(str(entry.get("section_title", ""))),
			int(entry.get("lapses", 1)),
			_csv_field(_due_text(int(entry.get("due", 0)), now_export))
		])

	md.append("# Lernbericht – %s" % SaveManager.get_profile_name())
	md.append("")
	md.append("- **Klasse:** %s" % _grade_label(grade))
	md.append("- **Zeitraum:** %s – %s" % [
		_format_date_key(str(days[0].get("date", ""))),
		_format_date_key(str(days[days.size() - 1].get("date", "")))
	])
	md.append("- **Aufgaben:** %d" % questions)
	md.append("- **Richtig:** %d %%" % int(round(accuracy * 100.0)))
	md.append("- **Lernzeit:** %s" % _format_short_time(int(totals.get("time_seconds", 0))))
	md.append("- **Aktive Tage:** %d/%d" % [int(totals.get("active_days", 0)), DAYS])
	md.append("")
	md.append("## Wochenplan")
	md.append("")
	for day in plan.get("days", []):
		var day_dict := day as Dictionary
		var day_parts: Array[String] = []
		var review_count := (day_dict.get("reviews", []) as Array).size()
		if review_count > 0:
			day_parts.append("%d Wiederholungen" % review_count)
		for section in day_dict.get("sections", []):
			var section_dict := section as Dictionary
			day_parts.append("%s – %s" % [
				str(section_dict.get("subject_name", "Fach")),
				str(section_dict.get("section_title", "Abschnitt"))
			])
		if day_parts.is_empty():
			day_parts.append("Frei / Spielen")
		md.append("- **%s (%s):** %s (%d Min)" % [
			str(day_dict.get("label", "")),
			_format_date_key(str(day_dict.get("date", ""))),
			", ".join(day_parts),
			int(day_dict.get("total_minutes", 0))
		])
	md.append("")
	md.append("## Zeitverlauf")
	md.append("")
	md.append("| Tag | Lernzeit | Aufgaben | Richtig |")
	md.append("|---|---:|---:|---:|")
	for day in days:
		md.append("| %s (%s) | %s | %d | %d |" % [
			_format_date_key(str(day.get("date", ""))),
			str(day.get("weekday", "")),
			_format_short_time(int(day.get("time_seconds", 0))),
			int(day.get("questions", 0)),
			int(day.get("correct", 0))
		])
	md.append("")
	md.append("## Was sitzt schon?")
	md.append("")
	var strong := _subject_summaries(true)
	if strong.is_empty():
		md.append("_Noch keine sicheren Fächer._")
	else:
		for entry in strong:
			md.append("- **%s:** %d %% · %d Aufgaben · %d/%d Abschnitte" % [
				str(entry.get("name", "")),
				int(round(float(entry.get("accuracy", 0.0)) * 100.0)),
				int(entry.get("questions", 0)),
				int(entry.get("done", 0)),
				int(entry.get("total", 0))
			])
	md.append("")
	md.append("## Wo hakt es?")
	md.append("")
	var weak := _subject_summaries(false)
	if weak.is_empty():
		md.append("_Alles im grünen Bereich._")
	else:
		for entry in weak:
			md.append("- **%s:** %d %% · %d Aufgaben · %d offene Wiederholungen" % [
				str(entry.get("name", "")),
				int(round(float(entry.get("accuracy", 0.0)) * 100.0)),
				int(entry.get("questions", 0)),
				int(entry.get("due", 0))
			])
	md.append("")
	md.append("## Kompetenz-Heatmap")
	md.append("")
	md.append("| Fach | V | K1 | K2 | K3 | K4 |")
	md.append("|---|---|---|---|---|---|")
	for subject in _subjects():
		var subject_id := str(subject.get("id", ""))
		var cells: Array[String] = []
		for cell_grade in range(5):
			var supported := SubjectRegistry.is_grade_supported(subject_id, cell_grade)
			var total := SubjectRegistry.get_section_count(subject_id, cell_grade) if supported else 0
			var done := clampi(SaveManager.get_section_index(subject_id, cell_grade), 0, maxi(0, total))
			var stats := AnalyticsManager.get_grade_stats(subject_id, cell_grade)
			var cell_questions := int(stats.get("total_questions", 0))
			if not supported or total <= 0:
				cells.append("–")
			elif done > 0:
				cells.append("%d/%d" % [done, total])
			elif cell_questions > 0:
				cells.append("%d %%" % int(round(float(int(stats.get("correct_answers", 0))) / float(cell_questions) * 100.0)))
			else:
				cells.append("–")
		md.append("| %s | %s |" % [_subject_name(subject_id), " | ".join(cells)])
	var code_rows := CodeConcepts.report_rows()
	if not code_rows.is_empty():
		md.append("")
		md.append("## Programmieren genauer")
		md.append("")
		md.append(CodeConcepts.sentence(SaveManager.get_profile_name(), code_rows))
		md.append("")
		md.append("| Konzept | Aufgaben | Erster Versuch | Mit Tipps | Lösung gezeigt | Einschätzung |")
		md.append("|---|---|---|---|---|---|")
		for code_row in code_rows:
			md.append("| %s | %d | %d | %d | %d | %s |" % [
				str(code_row["label"]), int(code_row["tasks"]), int(code_row["first_try"]),
				int(code_row["hint_tasks"]), int(code_row["shown"]), _concept_state_text(code_row)
			])
	md.append("")
	md.append("## Aufgaben, die noch haken")
	md.append("")
	if weak_task_entries.is_empty():
		md.append("_Aktuell hakt keine Aufgabe._")
	else:
		for entry in weak_task_entries.slice(0, 40):
			var task_subject := str(entry.get("subject", ""))
			var task_subject_name := _subject_name(task_subject) if not task_subject.is_empty() else "Aufgabe"
			var task_section := str(entry.get("section_title", "")).strip_edges()
			var task_prompt := str(entry.get("prompt", "")).strip_edges()
			if task_prompt.is_empty():
				task_prompt = "Aufgabe aus %s" % (task_section if not task_section.is_empty() else task_subject_name)
			md.append("- **%s%s:** %s (%d× falsch, %s)" % [
				task_subject_name,
				" · " + task_section if not task_section.is_empty() else "",
				task_prompt,
				int(entry.get("lapses", 1)),
				_due_text(int(entry.get("due", 0)), now_export)
			])
	md.append("")
	md.append("_Alle Daten stammen aus dem lokalen Spielstand. Keine Cloud, kein Tracking._")
	return {"csv": "\n".join(lines) + "\n", "markdown": "\n".join(md) + "\n"}
