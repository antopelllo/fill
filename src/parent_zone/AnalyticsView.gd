class_name AnalyticsView
extends Control

const LEARNING_REPORT_SCENE := preload("res://src/parent_zone/LearningReport.tscn")

@onready var tabs: TabContainer = $Tabs


func _ready() -> void:
	theme = FillTheme.get_theme()
	SubjectRegistry.subjects_changed.connect(_rebuild)
	SaveManager.data_reset.connect(_rebuild)
	SaveManager.child_switched.connect(_on_child_switched)
	AnalyticsManager.analytics_updated.connect(_on_analytics_updated)
	_rebuild()


func _on_analytics_updated(_subject_id: String) -> void:
	_rebuild()


func _on_child_switched(_child_id: String) -> void:
	call_deferred("_rebuild")


func _rebuild() -> void:
	var previous_tab := tabs.current_tab
	for child in tabs.get_children():
		tabs.remove_child(child)
		child.queue_free()
	var subjects := SubjectRegistry.get_subjects()
	if subjects.is_empty():
		var empty := Label.new()
		empty.text = "Keine Fächer registriert."
		FillTheme.style_label(empty, 18, FillTheme.MUTED, false)
		tabs.add_child(empty)
		return
	var report := LEARNING_REPORT_SCENE.instantiate()
	tabs.add_child(report)
	tabs.set_tab_title(tabs.get_tab_count() - 1, "Übersicht")
	for subject in subjects:
		var page := _build_subject_page(subject)
		tabs.add_child(page)
		tabs.set_tab_title(tabs.get_tab_count() - 1, _tab_title(str(subject.get("id", ""))))
	tabs.current_tab = clampi(previous_tab, 0, tabs.get_tab_count() - 1)


func _tab_title(subject_id: String) -> String:
	var titles := {
		"fill_math": "Mathe",
		"fill_deutsch": "Deutsch",
		"fill_english": "Englisch",
		"fill_code": "Code",
		"fill_sachunterricht": "Sach",
		"fill_medienkompetenz": "Medien",
	}
	return str(titles.get(subject_id, FillTheme.subject_display_name(subject_id, subject_id)))


func _build_subject_page(subject: Dictionary) -> Control:
	var subject_id := str(subject.get("id", ""))
	var base := FillTheme.subject_color(subject)
	var stats := AnalyticsManager.get_stats(subject_id)
	var accuracy := AnalyticsManager.get_accuracy(subject_id)

	var scroll := TouchScrollContainer.new()
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_AUTO
	scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL

	var content := VBoxContainer.new()
	content.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	content.add_theme_constant_override("separation", 14)
	scroll.add_child(content)

	var header := HBoxContainer.new()
	header.add_theme_constant_override("separation", 14)
	content.add_child(header)
	var icon := TextureRect.new()
	icon.custom_minimum_size = Vector2(64, 64)
	icon.texture = FillTheme.subject_icon(subject_id)
	icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	icon.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	header.add_child(icon)
	var title_box := VBoxContainer.new()
	title_box.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	title_box.add_theme_constant_override("separation", 0)
	header.add_child(title_box)
	var title_label := Label.new()
	title_label.text = FillTheme.subject_display_name(subject_id, str(subject.get("display_name", "Fach")))
	FillTheme.style_title(title_label, 26, base.darkened(0.08))
	title_box.add_child(title_label)
	var tagline := Label.new()
	tagline.text = str(FillTheme.subject_style(subject_id).get("subtitle", subject.get("tagline", "")))
	FillTheme.style_label(tagline, 15, FillTheme.MUTED, false)
	title_box.add_child(tagline)

	var grid := GridContainer.new()
	grid.columns = 3
	grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	grid.add_theme_constant_override("h_separation", 12)
	grid.add_theme_constant_override("v_separation", 12)
	content.add_child(grid)

	var attempted := int(stats.get("sections_attempted", 0))
	var completed := int(stats.get("sections_completed", 0))
	grid.add_child(_stat_card("Abschnitte", "%d / %d" % [completed, attempted], base))
	grid.add_child(_stat_card("Aufgaben", str(int(stats.get("total_questions", 0))), FillTheme.INK))
	grid.add_child(_stat_card("Richtig", str(int(stats.get("correct_answers", 0))), FillTheme.SUCCESS))
	grid.add_child(_stat_card("Erfolgsquote", "%d %%" % int(round(accuracy * 100.0)), base))
	grid.add_child(_stat_card("Lernzeit", _format_time(int(stats.get("total_time_seconds", 0))), FillTheme.PURPLE))
	grid.add_child(_stat_card("Zuletzt", _format_date(int(stats.get("last_played", 0))), FillTheme.MUTED))

	var bar_label := Label.new()
	bar_label.text = "Erfolgsquote"
	FillTheme.style_label(bar_label, 14, FillTheme.MUTED, true)
	content.add_child(bar_label)
	var bar := ProgressBar.new()
	bar.custom_minimum_size = Vector2(0, 16)
	bar.max_value = 100.0
	bar.value = accuracy * 100.0
	bar.show_percentage = false
	var bg := FillTheme.rounded_style(Color("#E3ECEF"), 8, 0, 0)
	var fill := FillTheme.rounded_style(base, 8, 0, 0)
	bar.add_theme_stylebox_override("background", bg)
	bar.add_theme_stylebox_override("fill", fill)
	content.add_child(bar)

	if int(stats.get("total_questions", 0)) == 0:
		var hint := Label.new()
		hint.text = "Noch keine Aufgaben in diesem Fach bearbeitet."
		FillTheme.style_label(hint, 15, FillTheme.MUTED, false)
		content.add_child(hint)

	return scroll


func _stat_card(label_text: String, value_text: String, accent: Color) -> PanelContainer:
	var card := PanelContainer.new()
	card.add_theme_stylebox_override("panel", FillTheme.rounded_style(Color("#F4F8F9"), 18, 16, 12))
	card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 2)
	card.add_child(box)
	var label := Label.new()
	label.text = label_text
	FillTheme.style_label(label, 14, FillTheme.MUTED, false)
	box.add_child(label)
	var value := Label.new()
	value.text = value_text
	FillTheme.style_title(value, 26, accent)
	box.add_child(value)
	return card


func _format_time(total_seconds: int) -> String:
	if total_seconds >= 3600:
		var hours := int(float(total_seconds) / 3600.0)
		var minutes := int(float(total_seconds % 3600) / 60.0)
		return "%d Std %d Min" % [hours, minutes]
	if total_seconds >= 60:
		return "%d Min" % int(float(total_seconds) / 60.0)
	return "%d Sek" % total_seconds


func _format_date(unix_time: int) -> String:
	if unix_time <= 0:
		return "–"
	var date := Time.get_datetime_dict_from_unix_time(unix_time)
	return "%02d.%02d.%d" % [int(date.get("day", 1)), int(date.get("month", 1)), int(date.get("year", 1970))]
