class_name PackEditorView
extends Control

signal closed
signal saved

const ASSET_PICKER_SCENE := preload("res://src/parent_zone/AssetPicker.tscn")

const FORM_TYPES := [
	{"id": "choice", "label": "Text-Auswahl"},
	{"id": "image_prompt", "label": "Bild → Wort"},
	{"id": "image_choice", "label": "Bild-Auswahl"},
	{"id": "animal_sound", "label": "Geräusch (Hören → Bild)"},
	{"id": "dictation", "label": "Diktat"},
	{"id": "numpad", "label": "Zahleneingabe"},
	{"id": "other", "label": "Anderer Typ (nur Text)"}
]

var _pack: Dictionary = {}
var _section_index := 0
var _tasks: Array = []
var _editing_index := -1
var _prompt_image := ""
var _choice_rows: Array[Dictionary] = []
var _asset_picker: AssetPicker

var _title_label: Label
var _subtitle_label: Label
var _section_row: HBoxContainer
var _section_select: OptionButton
var _task_list: VBoxContainer
var _type_select: OptionButton
var _type_note: Label
var _prompt_edit: TextEdit
var _spoken_edit: LineEdit
var _hint_edit: LineEdit
var _answer_box: VBoxContainer
var _answer_edit: LineEdit
var _image_row: HBoxContainer
var _image_button: Button
var _image_preview: TextureRect
var _image_clear: Button
var _sound_row: HBoxContainer
var _sound_select: OptionButton
var _sound_play: Button
var _sound_animals: Array[Dictionary] = []
var _choices_box: VBoxContainer
var _choices_label: Label
var _add_choice_button: Button
var _apply_button: Button
var _delete_button: Button
var _status: Label


func _ready() -> void:
	theme = FillTheme.get_theme()
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	_build()


func setup(pack: Dictionary) -> void:
	_pack = pack.duplicate(true)
	_title_label.text = "Paket bearbeiten"
	_refresh_subtitle()
	_build_section_select()
	_load_section(0)


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		_close()


func _build() -> void:
	var dim := ColorRect.new()
	dim.color = Color(0.04, 0.10, 0.12, 0.68)
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	dim.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(dim)

	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	center.offset_left = 20
	center.offset_top = 14
	center.offset_right = -20
	center.offset_bottom = -14
	add_child(center)

	var card := PanelContainer.new()
	card.custom_minimum_size = Vector2(1120, 640)
	card.add_theme_stylebox_override("panel", FillTheme.card_style())
	center.add_child(card)

	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 8)
	card.add_child(box)

	var header := HBoxContainer.new()
	header.add_theme_constant_override("separation", 12)
	box.add_child(header)
	var title_box := VBoxContainer.new()
	title_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title_box.add_theme_constant_override("separation", 2)
	header.add_child(title_box)
	_title_label = Label.new()
	FillTheme.style_title(_title_label, 24, FillTheme.TEAL_DEEP)
	title_box.add_child(_title_label)
	_subtitle_label = Label.new()
	FillTheme.style_label(_subtitle_label, 13, FillTheme.MUTED, false)
	_subtitle_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	title_box.add_child(_subtitle_label)

	var save_button := Button.new()
	save_button.text = "Paket speichern"
	save_button.custom_minimum_size = Vector2(180, 46)
	save_button.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	save_button.focus_mode = Control.FOCUS_ALL
	save_button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	FillTheme.apply_button_skin(save_button, FillTheme.SUCCESS, FillTheme.WHITE, 18)
	FillTheme.style_button_text(save_button, 15, FillTheme.WHITE)
	save_button.pressed.connect(_save_pack)
	header.add_child(save_button)

	var close_button := Button.new()
	close_button.text = "Zurück"
	close_button.custom_minimum_size = Vector2(120, 46)
	close_button.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	close_button.focus_mode = Control.FOCUS_ALL
	close_button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	FillTheme.apply_button_skin(close_button, Color("#E4E9EC"), FillTheme.INK, 18)
	FillTheme.style_button_text(close_button, 15, FillTheme.INK)
	close_button.pressed.connect(_close)
	header.add_child(close_button)

	_section_row = HBoxContainer.new()
	_section_row.add_theme_constant_override("separation", 10)
	box.add_child(_section_row)
	var section_label := Label.new()
	section_label.text = "Abschnitt"
	FillTheme.style_label(section_label, 13, FillTheme.MUTED, true)
	_section_row.add_child(section_label)
	_section_select = OptionButton.new()
	_section_select.custom_minimum_size = Vector2(340, 40)
	_section_select.focus_mode = Control.FOCUS_ALL
	_section_select.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	FillTheme.apply_button_skin(_section_select, FillTheme.WHITE, FillTheme.TEAL_DEEP, 14)
	_section_select.item_selected.connect(_on_section_selected)
	_section_row.add_child(_section_select)

	var divider := ColorRect.new()
	divider.custom_minimum_size = Vector2(0, 1)
	divider.mouse_filter = Control.MOUSE_FILTER_IGNORE
	divider.color = Color("#DCE5E8")
	box.add_child(divider)

	var main := HBoxContainer.new()
	main.size_flags_vertical = Control.SIZE_EXPAND_FILL
	main.add_theme_constant_override("separation", 14)
	box.add_child(main)

	var left := VBoxContainer.new()
	left.custom_minimum_size = Vector2(320, 0)
	left.add_theme_constant_override("separation", 8)
	main.add_child(left)
	var list_title := Label.new()
	list_title.text = "Aufgaben"
	FillTheme.style_title(list_title, 18, FillTheme.TEAL_DEEP)
	left.add_child(list_title)
	var list_scroll := TouchScrollContainer.new()
	list_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	list_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	left.add_child(list_scroll)
	_task_list = VBoxContainer.new()
	_task_list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_task_list.add_theme_constant_override("separation", 6)
	list_scroll.add_child(_task_list)
	var new_button := Button.new()
	new_button.text = "Neue Aufgabe"
	new_button.custom_minimum_size = Vector2(0, 44)
	new_button.focus_mode = Control.FOCUS_ALL
	new_button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	FillTheme.apply_button_skin(new_button, FillTheme.TEAL_STRONG, FillTheme.WHITE, 16)
	FillTheme.style_button_text(new_button, 15, FillTheme.WHITE)
	new_button.pressed.connect(_new_task)
	left.add_child(new_button)

	var right_scroll := TouchScrollContainer.new()
	right_scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	right_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	main.add_child(right_scroll)
	var form := VBoxContainer.new()
	form.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	form.add_theme_constant_override("separation", 6)
	right_scroll.add_child(form)

	var type_row := HBoxContainer.new()
	type_row.add_theme_constant_override("separation", 10)
	form.add_child(type_row)
	var type_label := Label.new()
	type_label.text = "Typ"
	type_label.custom_minimum_size = Vector2(60, 0)
	FillTheme.style_label(type_label, 13, FillTheme.MUTED, true)
	type_row.add_child(type_label)
	_type_select = OptionButton.new()
	_type_select.custom_minimum_size = Vector2(260, 42)
	_type_select.focus_mode = Control.FOCUS_ALL
	_type_select.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	FillTheme.apply_button_skin(_type_select, FillTheme.WHITE, FillTheme.TEAL_DEEP, 14)
	for entry in FORM_TYPES:
		_type_select.add_item(str(entry.get("label", entry.get("id"))))
	_type_select.item_selected.connect(_on_type_selected)
	type_row.add_child(_type_select)
	_type_note = Label.new()
	_type_note.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_type_note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	FillTheme.style_label(_type_note, 12, FillTheme.MUTED, false)
	type_row.add_child(_type_note)

	_add_field_label(form, "Frage / Aufgabe")
	_prompt_edit = TextEdit.new()
	_prompt_edit.custom_minimum_size = Vector2(0, 72)
	_prompt_edit.wrap_mode = TextEdit.LINE_WRAPPING_BOUNDARY
	_prompt_edit.add_theme_font_size_override("font_size", 15)
	form.add_child(_prompt_edit)

	var two_col := HBoxContainer.new()
	two_col.add_theme_constant_override("separation", 12)
	form.add_child(two_col)
	var spoken_col := VBoxContainer.new()
	spoken_col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	two_col.add_child(spoken_col)
	_add_field_label(spoken_col, "Vorlesetext (optional)")
	_spoken_edit = _make_line_edit(spoken_col)
	var hint_col := VBoxContainer.new()
	hint_col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	two_col.add_child(hint_col)
	_add_field_label(hint_col, "Hinweis (optional)")
	_hint_edit = _make_line_edit(hint_col)

	_image_row = HBoxContainer.new()
	_image_row.add_theme_constant_override("separation", 10)
	form.add_child(_image_row)
	var image_label := Label.new()
	image_label.text = "Bild"
	image_label.custom_minimum_size = Vector2(60, 0)
	FillTheme.style_label(image_label, 13, FillTheme.MUTED, true)
	_image_row.add_child(image_label)
	_image_preview = TextureRect.new()
	_image_preview.custom_minimum_size = Vector2(56, 56)
	_image_preview.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_image_preview.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_image_row.add_child(_image_preview)
	_image_button = Button.new()
	_image_button.text = "Bild wählen"
	_image_button.custom_minimum_size = Vector2(150, 46)
	_image_button.focus_mode = Control.FOCUS_ALL
	_image_button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	FillTheme.apply_button_skin(_image_button, FillTheme.WHITE, FillTheme.TEAL_DEEP, 14)
	FillTheme.style_button_text(_image_button, 14, FillTheme.TEAL_DEEP)
	_image_button.pressed.connect(_pick_prompt_image)
	_image_row.add_child(_image_button)
	_image_clear = Button.new()
	_image_clear.text = "Entfernen"
	_image_clear.custom_minimum_size = Vector2(110, 46)
	_image_clear.focus_mode = Control.FOCUS_ALL
	_image_clear.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	FillTheme.apply_button_skin(_image_clear, Color("#E4E9EC"), FillTheme.INK, 14)
	FillTheme.style_button_text(_image_clear, 14, FillTheme.INK)
	_image_clear.pressed.connect(_clear_prompt_image)
	_image_row.add_child(_image_clear)

	_sound_row = HBoxContainer.new()
	_sound_row.add_theme_constant_override("separation", 10)
	form.add_child(_sound_row)
	var sound_label := Label.new()
	sound_label.text = "Geräusch"
	sound_label.custom_minimum_size = Vector2(60, 0)
	FillTheme.style_label(sound_label, 13, FillTheme.MUTED, true)
	_sound_row.add_child(sound_label)
	_sound_select = OptionButton.new()
	_sound_select.custom_minimum_size = Vector2(260, 46)
	_sound_select.focus_mode = Control.FOCUS_ALL
	_sound_select.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	FillTheme.apply_button_skin(_sound_select, FillTheme.WHITE, FillTheme.TEAL_DEEP, 14)
	_sound_row.add_child(_sound_select)
	_sound_animals = AnimalSounds.all()
	if _sound_animals.is_empty():
		_sound_select.add_item("Keine Geräusche gefunden")
		_sound_select.disabled = true
	else:
		for animal in _sound_animals:
			var index := _sound_select.item_count
			_sound_select.add_item(AnimalSounds.menu_label(str(animal.get("id", "")), "de"))
			_sound_select.set_item_metadata(index, str(animal.get("id", "")))
		_sound_select.select(0)
	_sound_select.item_selected.connect(_on_sound_selected)
	_sound_play = Button.new()
	_sound_play.text = "Anhören"
	_sound_play.custom_minimum_size = Vector2(140, 46)
	_sound_play.focus_mode = Control.FOCUS_ALL
	_sound_play.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	_sound_play.disabled = _sound_animals.is_empty()
	FillTheme.apply_button_skin(_sound_play, Color("#DDF4F7"), FillTheme.TEAL_DEEP, 14)
	FillTheme.style_button_text(_sound_play, 14, FillTheme.TEAL_DEEP)
	_sound_play.pressed.connect(func() -> void:
		var animal_id := _selected_animal_id()
		if not animal_id.is_empty():
			AnimalSounds.play(animal_id)
	)
	_sound_row.add_child(_sound_play)

	_choices_box = VBoxContainer.new()
	_choices_box.add_theme_constant_override("separation", 6)
	form.add_child(_choices_box)
	_choices_label = Label.new()
	_choices_label.text = "Antworten"
	FillTheme.style_label(_choices_label, 13, FillTheme.MUTED, true)
	_choices_box.add_child(_choices_label)
	_add_choice_button = Button.new()
	_add_choice_button.text = "+ Antwort"
	_add_choice_button.custom_minimum_size = Vector2(130, 38)
	_add_choice_button.focus_mode = Control.FOCUS_ALL
	_add_choice_button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	FillTheme.apply_button_skin(_add_choice_button, Color("#E6EEF1"), FillTheme.TEAL_DEEP, 14)
	FillTheme.style_button_text(_add_choice_button, 14, FillTheme.TEAL_DEEP)
	_add_choice_button.pressed.connect(_add_choice)
	_choices_box.add_child(_add_choice_button)

	_answer_box = VBoxContainer.new()
	form.add_child(_answer_box)
	_add_field_label(_answer_box, "Richtige Antwort")
	_answer_edit = _make_line_edit(_answer_box)

	var actions := HBoxContainer.new()
	actions.add_theme_constant_override("separation", 10)
	form.add_child(actions)
	_apply_button = Button.new()
	_apply_button.text = "Aufgabe übernehmen"
	_apply_button.custom_minimum_size = Vector2(210, 44)
	_apply_button.focus_mode = Control.FOCUS_ALL
	_apply_button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	FillTheme.apply_button_skin(_apply_button, FillTheme.TEAL_STRONG, FillTheme.WHITE, 16)
	FillTheme.style_button_text(_apply_button, 15, FillTheme.WHITE)
	_apply_button.pressed.connect(_apply_task)
	actions.add_child(_apply_button)
	_delete_button = Button.new()
	_delete_button.text = "Aufgabe löschen"
	_delete_button.custom_minimum_size = Vector2(170, 44)
	_delete_button.focus_mode = Control.FOCUS_ALL
	_delete_button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	FillTheme.apply_button_skin(_delete_button, Color("#FBE9E9"), FillTheme.ERROR, 16)
	FillTheme.style_button_text(_delete_button, 15, FillTheme.ERROR)
	_delete_button.pressed.connect(_delete_task)
	actions.add_child(_delete_button)

	_status = Label.new()
	_status.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	FillTheme.style_label(_status, 13, FillTheme.MUTED, false)
	box.add_child(_status)


func _add_field_label(parent: VBoxContainer, text: String) -> void:
	var label := Label.new()
	label.text = text
	FillTheme.style_label(label, 13, FillTheme.MUTED, true)
	parent.add_child(label)


func _make_line_edit(parent: VBoxContainer) -> LineEdit:
	var edit := LineEdit.new()
	edit.custom_minimum_size = Vector2(0, 40)
	edit.add_theme_font_size_override("font_size", 14)
	parent.add_child(edit)
	return edit


func _refresh_subtitle() -> void:
	var title := str(_pack.get("title", ""))
	var version := str(_pack.get("version", ""))
	_subtitle_label.text = "%s · Version %s · %d Abschnitt(e)" % [title, version, (_pack.get("sections", []) as Array).size()]


func _build_section_select() -> void:
	var sections: Array = _pack.get("sections", [])
	_section_select.clear()
	for index in sections.size():
		var entry: Dictionary = sections[index] as Dictionary
		_section_select.add_item(_section_label(entry, index))
	_section_row.visible = sections.size() > 1


func _section_label(entry: Dictionary, index: int) -> String:
	var subject := str(entry.get("subject", ""))
	var grade := int(entry.get("grade", 0))
	var section: Dictionary = entry.get("section", {}) as Dictionary
	return "%d · %s · %s · %s" % [
		index + 1,
		FillTheme.subject_display_name(subject, subject),
		_grade_label(grade),
		str(section.get("title", "Abschnitt"))
	]


func _grade_label(grade: int) -> String:
	return ["Vorschule", "Klasse 1", "Klasse 2", "Klasse 3", "Klasse 4"][clampi(grade, 0, 4)]


func _on_section_selected(index: int) -> void:
	if index == _section_index:
		return
	_load_section(index)


func _load_section(index: int) -> void:
	var sections: Array = _pack.get("sections", [])
	if index < 0 or index >= sections.size():
		return
	_section_index = index
	var entry: Dictionary = sections[index] as Dictionary
	var section: Dictionary = entry.get("section", {}) as Dictionary
	var tasks_value: Variant = section.get("tasks", [])
	_tasks = tasks_value as Array if tasks_value is Array else []
	_section_select.select(index)
	_editing_index = -1
	_load_task(-1)
	_refresh_task_list()
	_set_status("", false)


func _current_section() -> Dictionary:
	var sections: Array = _pack.get("sections", [])
	if _section_index < 0 or _section_index >= sections.size():
		return {}
	var entry: Dictionary = sections[_section_index] as Dictionary
	var value: Variant = entry.get("section", {})
	return value as Dictionary if value is Dictionary else {}


func _refresh_task_list() -> void:
	for child in _task_list.get_children():
		_task_list.remove_child(child)
		child.queue_free()
	if _tasks.is_empty():
		var empty := Label.new()
		empty.text = "Noch keine Aufgabe. Links „Neue Aufgabe“."
		FillTheme.style_label(empty, 14, FillTheme.MUTED, false)
		empty.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		_task_list.add_child(empty)
		return
	for index in _tasks.size():
		var task: Dictionary = _tasks[index] as Dictionary
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 8)
		var button := Button.new()
		button.custom_minimum_size = Vector2(0, 52)
		button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		button.focus_mode = Control.FOCUS_ALL
		button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		button.text = "%d. %s\n%s" % [
			index + 1,
			str(task.get("prompt", "(ohne Frage)")),
			_type_label(_list_type_label(task))
		]
		button.alignment = HORIZONTAL_ALIGNMENT_LEFT
		FillTheme.apply_button_skin(button, FillTheme.WHITE if index != _editing_index else Color("#EAF6F7"), FillTheme.INK, 14)
		FillTheme.style_button_text(button, 13, FillTheme.INK)
		button.pressed.connect(_load_task.bind(index))
		row.add_child(button)
		var remove := Button.new()
		remove.text = "🗑"
		remove.custom_minimum_size = Vector2(44, 52)
		remove.focus_mode = Control.FOCUS_ALL
		remove.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		FillTheme.apply_button_skin(remove, Color("#FBE9E9"), FillTheme.ERROR, 12)
		FillTheme.style_button_text(remove, 16, FillTheme.ERROR)
		remove.pressed.connect(_delete_task_at.bind(index))
		row.add_child(remove)
		_task_list.add_child(row)


func _load_task(index: int) -> void:
	_editing_index = index
	var task: Dictionary = {}
	if index >= 0 and index < _tasks.size():
		task = (_tasks[index] as Dictionary).duplicate(true)
	if task.is_empty():
		task = _new_task_data()
	var form_type := _form_type_for_task(task)
	_select_type(form_type)
	if form_type == "animal_sound":
		_select_animal(str(task.get("animal", "")))
	_prompt_edit.text = str(task.get("prompt", ""))
	_spoken_edit.text = str(task.get("spoken", ""))
	_hint_edit.text = str(task.get("hint", ""))
	_prompt_image = str(task.get("prompt_image", ""))
	_answer_edit.text = str(task.get("answer", "")) if form_type != "image_choice" else ""
	_update_prompt_image()
	_rebuild_choices(_task_choices(task, form_type))
	_update_form_visibility()
	_delete_button.disabled = index < 0
	_apply_button.text = "Aufgabe aktualisieren" if index >= 0 else "Aufgabe übernehmen"
	_refresh_task_list()


func _form_type_for_task(task: Dictionary) -> String:
	var type := str(task.get("type", "choice")).to_lower()
	if type == "dictation" or type == "numpad":
		return type
	if type == "audio" and not str(task.get("animal", "")).strip_edges().is_empty():
		return "animal_sound"
	if type != "choice":
		return "other"
	var choices: Variant = task.get("choices", [])
	if choices is Array and not (choices as Array).is_empty():
		var first: Variant = (choices as Array)[0]
		if first is Dictionary:
			return "image_choice"
	if not str(task.get("prompt_image", "")).strip_edges().is_empty():
		return "image_prompt"
	return "choice"


func _list_type_label(task: Dictionary) -> String:
	var type_id := str(task.get("type", "choice")).to_lower()
	if type_id == "audio" and not str(task.get("animal", "")).strip_edges().is_empty():
		return "animal_sound"
	return type_id


func _type_label(type_id: String) -> String:
	match type_id:
		"dictation": return "Diktat"
		"numpad": return "Zahleneingabe"
		"choice": return "Auswahl"
		"audio": return "Hören"
		"animal_sound": return "Geräusch"
		"code": return "Code"
		"drag": return "Drag"
		"order": return "Reihenfolge"
		"match_pairs", "memory": return "Paare"
		"sort_bins": return "Sortieren"
		_: return type_id


func _select_type(form_type: String) -> void:
	for index in FORM_TYPES.size():
		if str(FORM_TYPES[index].get("id", "")) == form_type:
			_type_select.select(index)
			return
	_type_select.select(FORM_TYPES.size() - 1)


func _on_type_selected(_index: int) -> void:
	_update_form_visibility()
	if _selected_form_type() == "animal_sound":
		_autofill_animal_choices()
	else:
		_rebuild_choices([])


func _update_form_visibility() -> void:
	var form_type := _selected_form_type()
	var has_choices := form_type in ["choice", "image_prompt", "image_choice", "animal_sound"]
	_choices_box.visible = has_choices
	_answer_box.visible = not has_choices
	_image_row.visible = form_type in ["choice", "image_prompt"]
	if is_instance_valid(_sound_row):
		_sound_row.visible = form_type == "animal_sound"
	_type_note.text = ""
	if form_type == "animal_sound":
		_type_note.text = ("Das Kind hört das Geräusch und wählt das passende Bild. "
			+ "Die vier Antworten werden aus der Bildbibliothek gefüllt; das gewählte Geräusch ist die Lösung.")
	elif form_type == "other":
		var task: Dictionary = _tasks[_editing_index] if _editing_index >= 0 and _editing_index < _tasks.size() else {}
		var original := str(task.get("type", "other"))
		_type_note.text = "Typ „%s“: Frage, Vorlesetext und Hinweis bearbeiten; Spezialfelder bleiben erhalten." % _type_label(original)


func _selected_form_type() -> String:
	var index := _type_select.selected
	if index < 0 or index >= FORM_TYPES.size():
		return "choice"
	return str(FORM_TYPES[index].get("id", "choice"))


func _selected_animal_id() -> String:
	if not is_instance_valid(_sound_select) or _sound_select.selected < 0:
		return ""
	return str(_sound_select.get_item_metadata(_sound_select.selected))


func _select_animal(animal_id: String) -> void:
	if not is_instance_valid(_sound_select) or _sound_select.item_count == 0:
		return
	for index in _sound_select.item_count:
		if str(_sound_select.get_item_metadata(index)) == animal_id:
			_sound_select.select(index)
			return
	_sound_select.select(0)


func _on_sound_selected(_index: int) -> void:
	if _selected_form_type() == "animal_sound":
		_autofill_animal_choices()


func _autofill_animal_choices() -> void:
	var animal_id := _selected_animal_id()
	if animal_id.is_empty():
		return
	var others: Array[Dictionary] = []
	for animal in _sound_animals:
		if str(animal.get("id", "")) != animal_id:
			others.append(animal)
	others.shuffle()
	var picked: Array[Dictionary] = [AnimalSounds.entry(animal_id)]
	for index in mini(3, others.size()):
		picked.append(others[index])
	picked.shuffle()
	var choices: Array[Dictionary] = []
	for animal in picked:
		var id := str(animal.get("id", ""))
		choices.append({
			"label": AnimalSounds.label(id),
			"image": AnimalSounds.image_path(id),
			"correct": id == animal_id,
		})
	_rebuild_choices(choices)
	_answer_edit.text = AnimalSounds.label(animal_id)
	_set_status("Geräusch gewählt: %s. Antworten kannst du unten anpassen." % AnimalSounds.label(animal_id), false)


func _task_choices(task: Dictionary, form_type: String) -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	var raw: Variant = task.get("choices", [])
	var answer := str(task.get("answer", ""))
	if raw is Array:
		for value in (raw as Array):
			if value is Dictionary:
				var label := str((value as Dictionary).get("value", (value as Dictionary).get("label", "")))
				result.append({
					"label": label,
					"image": str((value as Dictionary).get("image", "")),
					"correct": label == answer
				})
			else:
				var label := str(value)
				result.append({"label": label, "image": "", "correct": label == answer})
	if result.is_empty() and form_type in ["choice", "image_prompt", "image_choice", "animal_sound"]:
		result.append({"label": "", "image": "", "correct": true})
		result.append({"label": "", "image": "", "correct": false})
	return result


func _rebuild_choices(choices: Array) -> void:
	for child in _choice_rows:
		if is_instance_valid(child.get("row")):
			(child.get("row") as Node).queue_free()
	_choice_rows.clear()
	for choice in choices:
		_add_choice_row(choice as Dictionary)
	if _choice_rows.is_empty():
		_add_choice_row({"label": "", "image": "", "correct": true})
		_add_choice_row({"label": "", "image": "", "correct": false})


func _add_choice_row(choice: Dictionary) -> void:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 8)
	_choices_box.add_child(row)
	var check := CheckBox.new()
	check.button_pressed = bool(choice.get("correct", false))
	check.custom_minimum_size = Vector2(34, 34)
	check.focus_mode = Control.FOCUS_ALL
	row.add_child(check)
	var label := LineEdit.new()
	label.text = str(choice.get("label", ""))
	label.placeholder_text = "Antwort"
	label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	label.custom_minimum_size = Vector2(0, 38)
	row.add_child(label)
	var image_button := Button.new()
	image_button.text = "Bild"
	image_button.visible = _selected_form_type() in ["image_choice", "animal_sound"]
	image_button.custom_minimum_size = Vector2(110, 38)
	image_button.focus_mode = Control.FOCUS_ALL
	image_button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	FillTheme.apply_button_skin(image_button, FillTheme.WHITE, FillTheme.TEAL_DEEP, 12)
	FillTheme.style_button_text(image_button, 13, FillTheme.TEAL_DEEP)
	row.add_child(image_button)
	var image_ref := [str(choice.get("image", ""))]
	var update_image := func(path: String) -> void:
		image_ref[0] = path
		image_button.text = "Bild" if path.is_empty() else path.get_file()
		image_button.icon = load(path) as Texture2D if not path.is_empty() else null
		image_button.expand_icon = true
	image_button.pressed.connect(func() -> void: _pick_image(update_image))
	update_image.call(image_ref[0])
	var remove := Button.new()
	remove.text = "×"
	remove.custom_minimum_size = Vector2(38, 38)
	remove.focus_mode = Control.FOCUS_ALL
	remove.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	FillTheme.apply_button_skin(remove, Color("#EEF2F4"), FillTheme.ERROR, 10)
	row.add_child(remove)
	var record := {
		"row": row,
		"check": check,
		"label": label,
		"image_button": image_button,
		"image_ref": image_ref
	}
	_choice_rows.append(record)
	remove.pressed.connect(func() -> void:
		if _choice_rows.size() <= 1:
			_set_status("Mindestens eine Antwort.", true)
			return
		_choice_rows.erase(record)
		row.queue_free()
	)
	check.toggled.connect(func(pressed: bool) -> void:
		if not pressed:
			return
		for other in _choice_rows:
			if other != record:
				(other.get("check") as CheckBox).set_pressed_no_signal(false)
	)


func _add_choice() -> void:
	if _choice_rows.size() >= 6:
		_set_status("Maximal 6 Antworten.", true)
		return
	_add_choice_row({"label": "", "image": "", "correct": false})
	if _choice_rows.size() == 1:
		(_choice_rows[0].get("check") as CheckBox).button_pressed = true


func _read_choices() -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	for record in _choice_rows:
		var check := record.get("check") as CheckBox
		var label := (record.get("label") as LineEdit).text.strip_edges()
		var image := str((record.get("image_ref") as Array)[0]) if record.get("image_ref") is Array else ""
		result.append({"label": label, "image": image, "correct": check.button_pressed})
	return result


func _pick_prompt_image() -> void:
	_pick_image(func(path: String) -> void:
		_prompt_image = path
		_update_prompt_image()
	)


func _clear_prompt_image() -> void:
	_prompt_image = ""
	_update_prompt_image()


func _update_prompt_image() -> void:
	_image_preview.texture = load(_prompt_image) as Texture2D if not _prompt_image.is_empty() else null
	_image_button.text = "Bild wählen" if _prompt_image.is_empty() else _prompt_image.get_file()
	_image_button.icon = _image_preview.texture
	_image_button.expand_icon = true
	_image_clear.disabled = _prompt_image.is_empty()


func _pick_image(callback: Callable) -> void:
	if is_instance_valid(_asset_picker):
		return
	_asset_picker = ASSET_PICKER_SCENE.instantiate() as AssetPicker
	if _asset_picker == null:
		return
	add_child(_asset_picker)
	_asset_picker.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_asset_picker.z_index = 220
	_asset_picker.asset_selected.connect(func(path: String) -> void:
		callback.call(path)
		_close_asset_picker()
	)
	_asset_picker.cancelled.connect(_close_asset_picker)
	_asset_picker.open("image")


func _close_asset_picker() -> void:
	if is_instance_valid(_asset_picker):
		_asset_picker.queue_free()
	_asset_picker = null


func _new_task_data() -> Dictionary:
	return {"id": "", "type": "choice", "prompt": "", "choices": ["", ""], "answer": ""}


func _new_task() -> void:
	_load_task(-1)
	_prompt_edit.grab_focus()


func _apply_task() -> void:
	var task := _read_form()
	if task.is_empty():
		return
	if _editing_index >= 0 and _editing_index < _tasks.size():
		_tasks[_editing_index] = task
	else:
		_tasks.append(task)
		_editing_index = _tasks.size() - 1
	_refresh_task_list()
	_load_task(_editing_index)
	_set_status("Aufgabe übernommen. Zum Übernehmen ins Paket „Paket speichern“.", false)


func _read_form() -> Dictionary:
	var form_type := _selected_form_type()
	var existing: Dictionary = {}
	if _editing_index >= 0 and _editing_index < _tasks.size():
		existing = (_tasks[_editing_index] as Dictionary).duplicate(true)
	var same_type := _form_type_for_task(existing) == form_type if not existing.is_empty() else false
	var task: Dictionary = existing.duplicate(true) if same_type else {}
	var prompt := _prompt_edit.text.strip_edges()
	if prompt.is_empty():
		_set_status("Die Frage fehlt.", true)
		return {}
	task["prompt"] = prompt
	task["spoken"] = _spoken_edit.text.strip_edges()
	task["hint"] = _hint_edit.text.strip_edges()
	if task["spoken"].is_empty():
		task.erase("spoken")
	if task["hint"].is_empty():
		task.erase("hint")
	match form_type:
		"choice", "image_prompt", "image_choice":
			task["type"] = "choice"
			var choices := _read_choices()
			var filled: Array[Dictionary] = []
			for choice in choices:
				if not str(choice.get("label", "")).is_empty():
					filled.append(choice)
			if filled.size() < 2:
				_set_status("Mindestens zwei Antworten eintragen.", true)
				return {}
			var correct := ""
			for choice in filled:
				if bool(choice.get("correct", false)):
					correct = str(choice.get("label", ""))
					break
			if correct.is_empty():
				_set_status("Richtige Antwort ankreuzen.", true)
				return {}
			if form_type == "image_choice":
				task.erase("prompt_image")
				var values: Array = []
				for choice in filled:
					var value := {"value": str(choice.get("label", "")), "label": str(choice.get("label", ""))}
					if not str(choice.get("image", "")).is_empty():
						value["image"] = str(choice.get("image"))
					values.append(value)
				task["choices"] = values
			else:
				var values: Array = []
				for choice in filled:
					values.append(str(choice.get("label", "")))
				task["choices"] = values
				if form_type == "image_prompt" and not _prompt_image.is_empty():
					task["prompt_image"] = _prompt_image
				elif form_type == "choice" and not _prompt_image.is_empty():
					task["prompt_image"] = _prompt_image
				else:
					task.erase("prompt_image")
			task["answer"] = correct
		"dictation":
			task["type"] = "dictation"
			task.erase("choices")
			task["answer"] = _answer_edit.text.strip_edges()
			if task["answer"].is_empty() or task["spoken"].is_empty():
				_set_status("Diktat braucht Lösung und Vorlesetext.", true)
				return {}
		"numpad":
			task["type"] = "numpad"
			task.erase("choices")
			task["answer"] = _answer_edit.text.strip_edges()
			if not str(task["answer"]).is_valid_int():
				_set_status("Zahleneingabe braucht eine Zahl als Lösung.", true)
				return {}
		"animal_sound":
			var animal_id := _selected_animal_id()
			if animal_id.is_empty() or not AnimalSounds.has_sound(animal_id):
				_set_status("Bitte ein Geräusch wählen.", true)
				return {}
			var wanted := AnimalSounds.label(animal_id)
			task["type"] = "audio"
			task["animal"] = animal_id
			task.erase("audio_path")
			task.erase("audio")
			task.erase("prompt_image")
			var entries: Array = []
			var found := false
			for choice in _read_choices():
				var choice_label := str(choice.get("label", "")).strip_edges()
				if choice_label.is_empty():
					continue
				var value := {"value": choice_label, "label": choice_label}
				if not str(choice.get("image", "")).is_empty():
					value["image"] = str(choice.get("image"))
				entries.append(value)
				if choice_label == wanted:
					found = true
			if entries.size() < 2:
				_set_status("Mindestens zwei Bilder als Antworten eintragen.", true)
				return {}
			if not found:
				_set_status("Das gewählte Geräusch muss unter den Antworten sein.", true)
				return {}
			task["choices"] = entries
			task["answer"] = wanted
		"other":
			task["type"] = str(existing.get("type", "choice"))
			if _answer_edit.text.strip_edges().is_empty():
				task.erase("answer")
			else:
				task["answer"] = _answer_edit.text.strip_edges()
	var new_id := str(task.get("id", "")).strip_edges()
	if new_id.is_empty():
		new_id = _next_task_id()
		task["id"] = new_id
	return task


func _next_task_id() -> String:
	var section := _current_section()
	var prefix := str(section.get("id", "pack_s01"))
	var highest := 0
	for raw in _tasks:
		if not (raw is Dictionary):
			continue
		var task_id := str((raw as Dictionary).get("id", ""))
		var marker := task_id.rfind("_t")
		if marker >= 0:
			var number := task_id.substr(marker + 2)
			if number.is_valid_int():
				highest = maxi(highest, int(number))
	return "%s_t%02d" % [prefix, highest + 1]


func _delete_task() -> void:
	if _editing_index >= 0:
		_delete_task_at(_editing_index)


func _delete_task_at(index: int) -> void:
	if index < 0 or index >= _tasks.size():
		return
	_tasks.remove_at(index)
	if _editing_index >= _tasks.size():
		_editing_index = _tasks.size() - 1
	_refresh_task_list()
	_load_task(_editing_index)
	_set_status("Aufgabe gelöscht. Zum Übernehmen ins Paket „Paket speichern“.", false)


func _save_pack() -> void:
	if _tasks.is_empty():
		_set_status("Das Paket braucht mindestens eine Aufgabe.", true)
		return
	# Aktuelle Formularänderung automatisch übernehmen, wenn eine Frage da ist.
	if not _prompt_edit.text.strip_edges().is_empty():
		var task := _read_form()
		if task.is_empty():
			return
		if _editing_index >= 0 and _editing_index < _tasks.size():
			_tasks[_editing_index] = task
		else:
			_tasks.append(task)
			_editing_index = _tasks.size() - 1
	var sections: Array = _pack.get("sections", [])
	if _section_index < 0 or _section_index >= sections.size():
		_set_status("Abschnitt nicht gefunden.", true)
		return
	var entry: Dictionary = sections[_section_index] as Dictionary
	var section: Dictionary = entry.get("section", {}) as Dictionary
	section["tasks"] = _tasks
	entry["section"] = section
	sections[_section_index] = entry
	_pack["sections"] = sections
	_pack["edited_at"] = Time.get_datetime_string_from_system(true)
	var validation := ContentPacks.validate_payload(_pack)
	if not bool(validation.get("ok", false)):
		_set_status(str(validation.get("message", "Paket ist ungültig.")), true)
		return
	var result := ContentPacks.install_from_text(JSON.stringify(_pack, "\t", false))
	if not bool(result.get("ok", false)):
		_set_status(str(result.get("message", "Speichern fehlgeschlagen.")), true)
		return
	SFXManager.play_success()
	_set_status("Paket gespeichert. Die Änderungen gelten nur auf diesem Gerät.", false)
	saved.emit()
	_refresh_task_list()


func _set_status(message: String, is_error: bool) -> void:
	if not is_instance_valid(_status):
		return
	_status.text = message
	_status.add_theme_color_override("font_color", FillTheme.ERROR if is_error else FillTheme.SUCCESS)


func _close() -> void:
	closed.emit()
	queue_free()
