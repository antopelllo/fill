class_name CollectionBrowser
extends PanelContainer

signal collection_selected(path: String)
signal new_collection_requested

var filter_hint: Label
var collection_list: VBoxContainer
var collection_buttons: Dictionary = {}


func _init() -> void:
	custom_minimum_size = Vector2(330, 0)
	add_theme_stylebox_override("panel", FillTheme.card_style())
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 8)
	add_child(box)
	var title := Label.new()
	title.text = "Eigene Aufgabensammlungen"
	FillTheme.style_title(title, 21, FillTheme.TEAL_DEEP)
	box.add_child(title)
	filter_hint = Label.new()
	filter_hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	FillTheme.style_label(filter_hint, 13, FillTheme.MUTED, false)
	box.add_child(filter_hint)
	var scroll := TouchScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	box.add_child(scroll)
	collection_list = VBoxContainer.new()
	collection_list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	collection_list.add_theme_constant_override("separation", 6)
	scroll.add_child(collection_list)
	var new_button := Button.new()
	new_button.text = "+ Neue Sammlung"
	new_button.custom_minimum_size = Vector2(0, 48)
	new_button.focus_mode = Control.FOCUS_ALL
	new_button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	new_button.tooltip_text = "Neue Aufgabensammlung für das gewählte Fach anlegen"
	FillTheme.apply_button_skin(new_button, FillTheme.TEAL_STRONG, FillTheme.WHITE, 18)
	FillTheme.style_button_text(new_button, 17, FillTheme.WHITE)
	new_button.pressed.connect(func() -> void: new_collection_requested.emit())
	box.add_child(new_button)
	var hint := Label.new()
	hint.text = "Jede Sammlung wird gespeichert und dem Fach hinzugefügt."
	hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	FillTheme.style_label(hint, 12, FillTheme.MUTED, false)
	box.add_child(hint)


func refresh(subject_id: String, grade: int, subject_display: String, grade_label: String, current_path: String) -> void:
	for child in collection_list.get_children():
		collection_list.remove_child(child)
		child.queue_free()
	collection_buttons.clear()
	filter_hint.text = "%s · %s" % [subject_display, grade_label]
	var collections := TaskLibrary.get_collections(subject_id, grade)
	if collections.is_empty():
		var empty := Label.new()
		empty.text = "Noch keine eigene Sammlung für dieses Fach."
		empty.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		FillTheme.style_label(empty, 14, FillTheme.MUTED, false)
		collection_list.add_child(empty)
		return
	for payload in collections:
		var path := str(payload.get("_generated_path", ""))
		var sections: Variant = payload.get("sections", [])
		if not (sections is Array) or (sections as Array).is_empty():
			continue
		var section := (sections as Array)[0] as Dictionary
		var task_count := 0
		var raw_tasks: Variant = section.get("tasks", [])
		if raw_tasks is Array:
			task_count = (raw_tasks as Array).size()
		var button := Button.new()
		button.text = "%s  ·  %d %s" % [str(section.get("title", "Sammlung")), task_count, "Aufgabe" if task_count == 1 else "Aufgaben"]
		button.custom_minimum_size = Vector2(0, 48)
		button.focus_mode = Control.FOCUS_ALL
		button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		button.tooltip_text = path
		button.alignment = HORIZONTAL_ALIGNMENT_LEFT
		button.pressed.connect(func() -> void: collection_selected.emit(path))
		collection_list.add_child(button)
		collection_buttons[path] = button
	update_styles(current_path)


func update_styles(current_path: String) -> void:
	for path in collection_buttons.keys():
		var button := collection_buttons[path] as Button
		if button == null:
			continue
		var selected := str(path) == current_path
		FillTheme.apply_button_skin(button, FillTheme.TEAL_STRONG if selected else FillTheme.WHITE, FillTheme.WHITE if selected else FillTheme.INK, 14)
		FillTheme.style_button_text(button, 14, FillTheme.WHITE if selected else FillTheme.INK)
