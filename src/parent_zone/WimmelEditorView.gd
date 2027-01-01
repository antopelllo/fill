class_name WimmelEditorView
extends Control

## Eltern-Werkstatt für eigene Wimmelbilder.
## Eigene Wimmelbilder werden ausschließlich als Lektionen in TaskLibrary
## gespeichert und erscheinen damit unter "Meine Lektionen" – nie im
## frei zugänglichen Wimmel-Katalog.

signal closed
signal saved

const GAME_SCENE := preload("res://src/minigames/wimmel/WimmelGame.tscn")
const FILL_POINT := preload("res://assets/mascot/hd/fill_point.png")

const SUBJECTS := [
	{"id": "fill_sachunterricht", "label": "Sachunterricht"},
	{"id": "fill_deutsch", "label": "Deutsch"},
	{"id": "fill_medienkompetenz", "label": "Medienkompetenz"},
	{"id": "fill_english", "label": "Englisch"},
	{"id": "fill_math", "label": "Mathematik"}
]

var _list_view: Control
var _editor_view: Control
var _list_host: VBoxContainer
var _title_label: Label
var _editor_title: Label
var _save_button: Button
var _test_button: Button

var _canvas: WimmelEditorCanvas
var _items_list: VBoxContainer
var _status_label: Label
var _list_status_label: Label
var _image_info: Label
var _storage_label: Label
var _tool_buttons: Dictionary = {}

var _title_edit: LineEdit
var _prompt_edit: TextEdit
var _hint_edit: LineEdit
var _grade_option: OptionButton
var _subject_option: OptionButton
var _selected_panel: PanelContainer
var _item_label_edit: LineEdit
var _item_fact_edit: TextEdit
var _item_more_edit: TextEdit
var _item_wrong_edit: LineEdit
var _item_target_check: CheckBox
var _item_speak_button: Button
var _item_delete_button: Button
var _item_wrong_label: Label
var _target_count_label: Label

var _file_dialog: FileDialog
var _file_purpose := "new"
var _pending_export_entry: Dictionary = {}
var _delete_dialog: ConfirmationDialog
var _pending_delete: Dictionary = {}

var _items: Array[Dictionary] = []
var _selected_item := -1
var _scene_image_path := ""
var _scene_thumb_path := ""
var _image_size := Vector2.ZERO
var _texture: Texture2D
var _pending_old_image := ""

var _existing_collection_path := ""
var _existing_section_id := ""
var _existing_task_id := ""
var _existing_task: Dictionary = {}
var _editing_subject := "fill_sachunterricht"
var _editing_grade := 0

var _test_game: WimmelGame
var _updating_fields := false
var _rights_check: CheckBox


func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_GO_BACK_REQUEST:
		if is_instance_valid(_test_game):
			return
		_on_back_pressed()


func _ready() -> void:
	theme = FillTheme.get_theme()
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	_build()
	_build_file_dialog()
	_build_delete_dialog()
	WimmelStore.cleanup_unused()
	_refresh_list()


func _build() -> void:
	var background := ColorRect.new()
	background.color = Color("#F6F1E6")
	background.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	background.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(background)

	var margin := MarginContainer.new()
	margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	margin.add_theme_constant_override("margin_left", 26)
	margin.add_theme_constant_override("margin_top", 16)
	margin.add_theme_constant_override("margin_right", 26)
	margin.add_theme_constant_override("margin_bottom", 12)
	add_child(margin)

	var root := VBoxContainer.new()
	root.add_theme_constant_override("separation", 8)
	margin.add_child(root)

	var header := HBoxContainer.new()
	header.custom_minimum_size = Vector2(0, 54)
	header.add_theme_constant_override("separation", 10)
	root.add_child(header)
	var back := _make_button("←", FillTheme.WHITE, FillTheme.TEAL_DEEP, 52)
	back.tooltip_text = "Zurück"
	back.pressed.connect(_on_back_pressed)
	header.add_child(back)
	var title_box := VBoxContainer.new()
	title_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title_box.add_theme_constant_override("separation", 0)
	header.add_child(title_box)
	_title_label = Label.new()
	_title_label.text = "Wimmel-Werkstatt"
	FillTheme.style_title(_title_label, 27, FillTheme.TEAL_DEEP)
	title_box.add_child(_title_label)
	var subtitle := Label.new()
	subtitle.text = "Eigene Bilder zu Suchbildern machen – alles bleibt auf diesem Gerät."
	FillTheme.style_label(subtitle, 13, FillTheme.MUTED, false)
	title_box.add_child(subtitle)
	_storage_label = Label.new()
	_storage_label.custom_minimum_size = Vector2(150, 0)
	_storage_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_storage_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	FillTheme.style_label(_storage_label, 12, FillTheme.MUTED, false)
	header.add_child(_storage_label)

	_list_view = _build_list_view()
	_list_view.size_flags_vertical = Control.SIZE_EXPAND_FILL
	root.add_child(_list_view)
	_editor_view = _build_editor_view()
	_editor_view.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_editor_view.visible = false
	root.add_child(_editor_view)


func _build_list_view() -> Control:
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 8)
	var top_row := HBoxContainer.new()
	top_row.add_theme_constant_override("separation", 10)
	box.add_child(top_row)
	var hint := Label.new()
	var web_note := " Bild-Upload ist derzeit für Desktop/Android vorgesehen." if OS.has_feature("web") else ""
	hint.text = "Wähle ein eigenes Wimmelbild zum Bearbeiten oder erstelle ein neues. Es erscheint anschließend unter „Meine Lektionen“." + web_note
	hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	hint.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hint.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	FillTheme.style_label(hint, 14, FillTheme.MUTED, false)
	top_row.add_child(hint)
	var import_button := _make_button("Importieren", Color("#E4F6F7"), FillTheme.TEAL_DEEP, 48)
	import_button.tooltip_text = "Ein .fillwimmel-Paket importieren"
	import_button.pressed.connect(_open_import)
	top_row.add_child(import_button)
	var new_button := _make_button("+ Neues Wimmelbild", FillTheme.YELLOW, FillTheme.TEAL_DEEP, 48)
	new_button.pressed.connect(_open_new)
	top_row.add_child(new_button)
	_rights_check = CheckBox.new()
	_rights_check.text = "Ich habe das Recht, die Bilder zu verwenden, die ich hier hochlade."
	_rights_check.add_theme_font_size_override("font_size", 12)
	_rights_check.tooltip_text = "Bitte nur eigene Bilder oder Bilder mit ausdrücklicher Erlaubnis verwenden."
	box.add_child(_rights_check)
	_list_status_label = Label.new()
	_list_status_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_list_status_label.custom_minimum_size = Vector2(0, 24)
	FillTheme.style_label(_list_status_label, 13, FillTheme.TEAL_DEEP, true)
	box.add_child(_list_status_label)

	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	box.add_child(scroll)
	_list_host = VBoxContainer.new()
	_list_host.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_list_host.add_theme_constant_override("separation", 10)
	scroll.add_child(_list_host)
	return box


func _build_editor_view() -> Control:
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 8)

	var header := HBoxContainer.new()
	header.add_theme_constant_override("separation", 8)
	box.add_child(header)
	_editor_title = Label.new()
	_editor_title.text = "Neues Wimmelbild"
	_editor_title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_editor_title.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	FillTheme.style_title(_editor_title, 21, FillTheme.TEAL_DEEP)
	header.add_child(_editor_title)
	_test_button = _make_button("Testen", Color("#E4F6F7"), FillTheme.TEAL_DEEP, 42)
	_test_button.pressed.connect(_test_current)
	header.add_child(_test_button)
	_save_button = _make_button("Speichern", FillTheme.TEAL_STRONG, FillTheme.WHITE, 42)
	_save_button.pressed.connect(_save_current)
	header.add_child(_save_button)
	var list_button := _make_button("Zur Liste", Color("#E4E9EC"), FillTheme.INK, 42)
	list_button.pressed.connect(_show_list)
	header.add_child(list_button)

	var body := HBoxContainer.new()
	body.size_flags_vertical = Control.SIZE_EXPAND_FILL
	body.add_theme_constant_override("separation", 12)
	box.add_child(body)

	var left := VBoxContainer.new()
	left.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	left.add_theme_constant_override("separation", 6)
	body.add_child(left)

	var toolbar := HBoxContainer.new()
	toolbar.add_theme_constant_override("separation", 6)
	left.add_child(toolbar)
	for tool_data in [
		{"id": "draw", "label": "Zeichnen"},
		{"id": "select", "label": "Auswählen"},
		{"id": "pan", "label": "Verschieben"}
	]:
		var tool_button := _make_button(str(tool_data["label"]), FillTheme.WHITE, FillTheme.TEAL_DEEP, 36)
		tool_button.toggle_mode = true
		tool_button.pressed.connect(_set_tool.bind(str(tool_data["id"])))
		toolbar.add_child(tool_button)
		_tool_buttons[str(tool_data["id"])] = tool_button
	var spacer := Control.new()
	spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	toolbar.add_child(spacer)
	var zoom_out := _make_button("−", FillTheme.WHITE, FillTheme.TEAL_DEEP, 36)
	zoom_out.pressed.connect(func() -> void: _canvas.zoom_by(1.0 / 1.18) if is_instance_valid(_canvas) else null)
	toolbar.add_child(zoom_out)
	var zoom_in := _make_button("+", FillTheme.WHITE, FillTheme.TEAL_DEEP, 36)
	zoom_in.pressed.connect(func() -> void: _canvas.zoom_by(1.18) if is_instance_valid(_canvas) else null)
	toolbar.add_child(zoom_in)
	var change_image := _make_button("Bild ändern", Color("#E4E9EC"), FillTheme.INK, 36)
	change_image.pressed.connect(_open_replace)
	toolbar.add_child(change_image)

	var canvas_panel := PanelContainer.new()
	canvas_panel.size_flags_vertical = Control.SIZE_EXPAND_FILL
	canvas_panel.add_theme_stylebox_override("panel", FillTheme.rounded_style(Color("#E8E2D5"), 18, 0, 0))
	left.add_child(canvas_panel)
	_canvas = WimmelEditorCanvas.new()
	_canvas.custom_minimum_size = Vector2(0, 320)
	_canvas.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_canvas.rect_drawn.connect(_on_rect_drawn)
	_canvas.item_selected.connect(_select_item)
	_canvas.item_changed.connect(_on_canvas_item_changed)
	canvas_panel.add_child(_canvas)
	var canvas_hint := Label.new()
	canvas_hint.text = "Tipp: Mit „Zeichnen“ ein Rechteck um ein Objekt ziehen. Mit „Auswählen“ verschieben oder am Eckgriff skalieren. Rechtsklick verschiebt das Bild."
	canvas_hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	FillTheme.style_label(canvas_hint, 12, FillTheme.MUTED, false)
	left.add_child(canvas_hint)
	_image_info = Label.new()
	FillTheme.style_label(_image_info, 12, FillTheme.MUTED, false)
	left.add_child(_image_info)

	var right_scroll := ScrollContainer.new()
	right_scroll.custom_minimum_size = Vector2(358, 0)
	right_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	right_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	body.add_child(right_scroll)
	var right := VBoxContainer.new()
	right.custom_minimum_size = Vector2(340, 0)
	right.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	right.add_theme_constant_override("separation", 5)
	right_scroll.add_child(right)

	_add_section(right, "Titel")
	_title_edit = _make_line_edit("z. B. Unser Garten")
	right.add_child(_title_edit)
	var grade_row := HBoxContainer.new()
	grade_row.add_theme_constant_override("separation", 8)
	right.add_child(grade_row)
	var grade_box := VBoxContainer.new()
	grade_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	grade_row.add_child(grade_box)
	_add_section(grade_box, "Stufe")
	_grade_option = OptionButton.new()
	_grade_option.custom_minimum_size = Vector2(0, 38)
	_grade_option.focus_mode = Control.FOCUS_ALL
	FillTheme.apply_button_skin(_grade_option, FillTheme.WHITE, FillTheme.TEAL_DEEP, 12)
	FillTheme.style_button_text(_grade_option, 14, FillTheme.TEAL_DEEP)
	for grade in 5:
		_grade_option.add_item(WimmelSchema.level_label(grade))
	grade_box.add_child(_grade_option)
	var subject_box := VBoxContainer.new()
	subject_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	grade_row.add_child(subject_box)
	_add_section(subject_box, "Fach")
	_subject_option = OptionButton.new()
	_subject_option.custom_minimum_size = Vector2(0, 38)
	_subject_option.focus_mode = Control.FOCUS_ALL
	FillTheme.apply_button_skin(_subject_option, FillTheme.WHITE, FillTheme.TEAL_DEEP, 12)
	FillTheme.style_button_text(_subject_option, 14, FillTheme.TEAL_DEEP)
	for subject in SUBJECTS:
		_subject_option.add_item(str(subject["label"]))
	subject_box.add_child(_subject_option)

	_add_section(right, "Auftrag / Frage")
	_prompt_edit = _make_text_edit(64)
	right.add_child(_prompt_edit)
	_add_section(right, "Tipp (optional)")
	_hint_edit = _make_line_edit("z. B. Schau unten links bei den Blumen.")
	right.add_child(_hint_edit)

	var item_header := HBoxContainer.new()
	right.add_child(item_header)
	_add_section(item_header, "Objekte")
	_target_count_label = Label.new()
	_target_count_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_target_count_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	FillTheme.style_label(_target_count_label, 12, FillTheme.MUTED, true)
	item_header.add_child(_target_count_label)
	_items_list = VBoxContainer.new()
	_items_list.add_theme_constant_override("separation", 4)
	right.add_child(_items_list)
	var empty_hint := Label.new()
	empty_hint.text = "Noch kein Objekt markiert. Wähle „Zeichnen“ und ziehe ein Rechteck um ein Ding."
	empty_hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	empty_hint.name = "EmptyHint"
	FillTheme.style_label(empty_hint, 12, FillTheme.MUTED, false)
	right.add_child(empty_hint)

	_selected_panel = PanelContainer.new()
	_selected_panel.visible = false
	_selected_panel.add_theme_stylebox_override("panel", FillTheme.rounded_style(Color("#FFFFFF"), 12, 8, 6))
	right.add_child(_selected_panel)
	var selected_box := VBoxContainer.new()
	selected_box.add_theme_constant_override("separation", 4)
	_selected_panel.add_child(selected_box)
	_add_section(selected_box, "Name des Objekts")
	_item_label_edit = _make_line_edit("z. B. die Gießkanne")
	selected_box.add_child(_item_label_edit)
	_add_section(selected_box, "Fakt (wird vorgelesen)")
	_item_fact_edit = _make_text_edit(72)
	selected_box.add_child(_item_fact_edit)
	_add_section(selected_box, "Mehr erfahren (optional)")
	_item_more_edit = _make_text_edit(54)
	selected_box.add_child(_item_more_edit)
	_item_wrong_label = Label.new()
	_item_wrong_label.text = "Hinweis, wenn kein Ziel (optional)"
	FillTheme.style_label(_item_wrong_label, 12, FillTheme.MUTED, true)
	selected_box.add_child(_item_wrong_label)
	_item_wrong_edit = _make_line_edit("z. B. Das ist ein Hund. Such weiter!")
	selected_box.add_child(_item_wrong_edit)
	_item_target_check = CheckBox.new()
	_item_target_check.text = "Zielobjekt für diesen Auftrag"
	_item_target_check.add_theme_font_size_override("font_size", 13)
	selected_box.add_child(_item_target_check)
	var item_actions := HBoxContainer.new()
	item_actions.add_theme_constant_override("separation", 6)
	selected_box.add_child(item_actions)
	_item_speak_button = _make_button("Fakt vorlesen", Color("#E4F6F7"), FillTheme.TEAL_DEEP, 34)
	_item_speak_button.pressed.connect(_speak_selected_fact)
	item_actions.add_child(_item_speak_button)
	_item_delete_button = _make_button("Objekt löschen", FillTheme.ERROR, FillTheme.WHITE, 34)
	_item_delete_button.pressed.connect(_delete_selected_item)
	item_actions.add_child(_item_delete_button)
	# Die Felder des ausgewählten Objekts stehen vor der Objektliste,
	# damit sie nach dem Zeichnen ohne Scrollen sichtbar sind.
	right.move_child(_selected_panel, item_header.get_index())

	var footer := Label.new()
	footer.text = "Eigene Wimmelbilder werden als Lektion gespeichert und erscheinen unter „Meine Lektionen“."
	footer.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	FillTheme.style_label(footer, 11, FillTheme.MUTED, false)
	right.add_child(footer)
	_status_label = Label.new()
	_status_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_status_label.custom_minimum_size = Vector2(0, 38)
	FillTheme.style_label(_status_label, 13, FillTheme.TEAL_DEEP, true)
	right.add_child(_status_label)

	_title_edit.text_changed.connect(_on_fields_changed)
	_prompt_edit.text_changed.connect(_on_fields_changed)
	_hint_edit.text_changed.connect(_on_fields_changed)
	_grade_option.item_selected.connect(_on_fields_changed)
	_subject_option.item_selected.connect(_on_fields_changed)
	_item_label_edit.text_changed.connect(_on_item_fields_changed)
	_item_fact_edit.text_changed.connect(_on_item_fields_changed)
	_item_more_edit.text_changed.connect(_on_item_fields_changed)
	_item_wrong_edit.text_changed.connect(_on_item_fields_changed)
	_item_target_check.toggled.connect(_on_item_target_toggled)
	_set_tool("draw")
	return box


func _build_file_dialog() -> void:
	_file_dialog = FileDialog.new()
	_file_dialog.file_mode = FileDialog.FILE_MODE_OPEN_FILE
	_file_dialog.access = FileDialog.ACCESS_FILESYSTEM
	_file_dialog.filters = PackedStringArray(["*.png, *.jpg, *.jpeg, *.webp ; Bilder"])
	_file_dialog.title = "Bild auswählen"
	_file_dialog.file_selected.connect(_on_file_selected)
	add_child(_file_dialog)


func _build_delete_dialog() -> void:
	_delete_dialog = ConfirmationDialog.new()
	_delete_dialog.title = "Wimmelbild löschen?"
	_delete_dialog.ok_button_text = "Löschen"
	_delete_dialog.cancel_button_text = "Abbrechen"
	_delete_dialog.confirmed.connect(_on_delete_confirmed)
	add_child(_delete_dialog)


func _refresh_list() -> void:
	if _list_host == null:
		return
	for child in _list_host.get_children():
		_list_host.remove_child(child)
		child.queue_free()
	var entries := _collect_entries()
	if entries.is_empty():
		var empty_panel := PanelContainer.new()
		empty_panel.add_theme_stylebox_override("panel", FillTheme.card_style())
		_list_host.add_child(empty_panel)
		var empty_box := VBoxContainer.new()
		empty_box.add_theme_constant_override("separation", 10)
		empty_panel.add_child(empty_box)
		var fill := TextureRect.new()
		fill.texture = FILL_POINT
		fill.custom_minimum_size = Vector2(110, 110)
		fill.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		fill.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		fill.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		empty_box.add_child(fill)
		var label := Label.new()
		label.text = "Noch kein eigenes Wimmelbild"
		label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		FillTheme.style_title(label, 22, FillTheme.TEAL_DEEP)
		empty_box.add_child(label)
		var info := Label.new()
		info.text = "Lade ein eigenes Bild hoch, markiere die Dinge und schreibe einen kurzen Fakt dazu.\nBilder bleiben auf diesem Gerät und werden nicht hochgeladen."
		info.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		info.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		FillTheme.style_label(info, 15, FillTheme.MUTED, false)
		empty_box.add_child(info)
		var start := _make_button("Erstes Wimmelbild erstellen", FillTheme.YELLOW, FillTheme.TEAL_DEEP, 50)
		start.pressed.connect(_open_new)
		empty_box.add_child(start)
	else:
		var info_panel := PanelContainer.new()
		info_panel.add_theme_stylebox_override("panel", FillTheme.rounded_style(Color("#FFFDF6"), 14, 10, 8))
		_list_host.add_child(info_panel)
		var info := Label.new()
		info.text = "Bilder bleiben auf diesem Gerät und werden nicht hochgeladen. Bitte lade nur Bilder hoch, die du verwenden darfst, und keine Fotos anderer Kinder. Importiere .fillwimmel-Pakete nur von vertrauenswürdigen Personen."
		info.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		FillTheme.style_label(info, 13, FillTheme.MUTED, false)
		info_panel.add_child(info)
		for entry in entries:
			_list_host.add_child(_build_entry_card(entry))
	_storage_label.text = "Lokaler Speicher: %s" % _format_bytes(WimmelStore.get_storage_bytes())


func _collect_entries() -> Array[Dictionary]:
	var entries: Array[Dictionary] = []
	for payload in TaskLibrary.get_all_collections():
		var path := str(payload.get("_generated_path", ""))
		var subject_id := str(payload.get("subject", "fill_sachunterricht"))
		var grade := int(payload.get("grade", 0))
		var sections_value: Variant = payload.get("sections", [])
		if not (sections_value is Array):
			continue
		for raw_section in (sections_value as Array):
			if not (raw_section is Dictionary):
				continue
			var section := raw_section as Dictionary
			var tasks_value: Variant = section.get("tasks", [])
			if not (tasks_value is Array):
				continue
			for raw_task in (tasks_value as Array):
				if not (raw_task is Dictionary):
					continue
				var task := raw_task as Dictionary
				if str(task.get("type", "")).to_lower() != "wimmel":
					continue
				entries.append({
					"task": task.duplicate(true),
					"path": path,
					"subject": subject_id,
					"grade": grade,
					"section_id": str(section.get("id", "")),
					"section_title": str(section.get("title", task.get("title", "Wimmelbild"))),
					"task_id": str(task.get("id", ""))
				})
	entries.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		var title_a := str((a.get("task", {}) as Dictionary).get("title", a.get("section_title", "")))
		var title_b := str((b.get("task", {}) as Dictionary).get("title", b.get("section_title", "")))
		return title_a.to_lower() < title_b.to_lower()
	)
	return entries


func _build_entry_card(entry: Dictionary) -> Control:
	var task: Dictionary = entry.get("task", {})
	var card := PanelContainer.new()
	card.add_theme_stylebox_override("panel", FillTheme.card_style())
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 12)
	card.add_child(row)
	var image_wrap := PanelContainer.new()
	image_wrap.custom_minimum_size = Vector2(156, 88)
	image_wrap.add_theme_stylebox_override("panel", FillTheme.rounded_style(Color("#E8E2D5"), 12, 0, 0))
	row.add_child(image_wrap)
	var image := TextureRect.new()
	image.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	image.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	image.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var thumb := _thumb_for_task(task)
	if not thumb.is_empty():
		image.texture = WimmelStore.load_texture(thumb)
	else:
		image.texture = WimmelStore.load_texture(str(task.get("scene_image", "")))
	image_wrap.add_child(image)
	var text_box := VBoxContainer.new()
	text_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	text_box.add_theme_constant_override("separation", 1)
	row.add_child(text_box)
	var title := Label.new()
	title.text = str(task.get("title", entry.get("section_title", "Wimmelbild")))
	title.clip_text = true
	title.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	FillTheme.style_title(title, 19, FillTheme.TEAL_DEEP)
	text_box.add_child(title)
	var info := Label.new()
	var targets := _target_count(task)
	info.text = "%s · %d %s · %s" % [
		WimmelSchema.level_label(int(entry.get("grade", 0))),
		targets,
		"Ziel" if targets == 1 else "Ziele",
		"gespeichert"
	]
	FillTheme.style_label(info, 12, FillTheme.MUTED, false)
	text_box.add_child(info)
	var actions := HBoxContainer.new()
	actions.add_theme_constant_override("separation", 6)
	actions.alignment = BoxContainer.ALIGNMENT_END
	row.add_child(actions)
	var edit := _make_button("Bearbeiten", FillTheme.TEAL_STRONG, FillTheme.WHITE, 36)
	edit.pressed.connect(_edit_entry.bind(entry))
	actions.add_child(edit)
	var test := _make_button("Testen", Color("#E4F6F7"), FillTheme.TEAL_DEEP, 36)
	test.pressed.connect(_test_entry.bind(entry))
	actions.add_child(test)
	var export := _make_button("Export", Color("#E4F6F7"), FillTheme.TEAL_DEEP, 36)
	export.pressed.connect(_open_export.bind(entry))
	actions.add_child(export)
	var remove := _make_button("Löschen", FillTheme.ERROR, FillTheme.WHITE, 36)
	remove.pressed.connect(_request_delete.bind(entry))
	actions.add_child(remove)
	return card


func _thumb_for_task(task: Dictionary) -> String:
	var image_path := str(task.get("scene_image", ""))
	if image_path.is_empty():
		return ""
	var dir := image_path.get_base_dir()
	var thumb := dir.path_join("thumb.png")
	return thumb if FileAccess.file_exists(thumb) else ""


func _open_new() -> void:
	if OS.has_feature("web"):
		_show_status("Bild-Upload ist im Browser noch nicht verfügbar. Bitte die App auf Desktop oder Android verwenden.", true)
		return
	if _rights_check == null or not _rights_check.button_pressed:
		_show_status("Bitte zuerst bestätigen, dass du die Rechte an den Bildern hast.", true)
		return
	_file_purpose = "new"
	_file_dialog.file_mode = FileDialog.FILE_MODE_OPEN_FILE
	_file_dialog.filters = PackedStringArray(["*.png, *.jpg, *.jpeg, *.webp ; Bilder"])
	_file_dialog.title = "Bild auswählen"
	_file_dialog.popup_centered_ratio(0.72)


func _open_replace() -> void:
	if OS.has_feature("web"):
		_show_status("Bild-Upload ist im Browser noch nicht verfügbar. Bitte die App auf Desktop oder Android verwenden.", true)
		return
	_file_purpose = "replace"
	_file_dialog.file_mode = FileDialog.FILE_MODE_OPEN_FILE
	_file_dialog.filters = PackedStringArray(["*.png, *.jpg, *.jpeg, *.webp ; Bilder"])
	_file_dialog.title = "Bild auswählen"
	_file_dialog.popup_centered_ratio(0.72)


func _open_import() -> void:
	if OS.has_feature("web"):
		_show_status("Paketimport ist im Browser noch nicht verfügbar. Bitte die App auf Desktop oder Android verwenden.", true)
		return
	_file_purpose = "import"
	_file_dialog.file_mode = FileDialog.FILE_MODE_OPEN_FILE
	_file_dialog.filters = PackedStringArray(["*.fillwimmel ; Wimmelbild-Pakete"])
	_file_dialog.title = "Wimmelbild-Paket importieren"
	_file_dialog.popup_centered_ratio(0.72)


func _open_export(entry: Dictionary) -> void:
	if OS.has_feature("web"):
		_show_status("Paketexport ist im Browser noch nicht verfügbar. Bitte die App auf Desktop oder Android verwenden.", true)
		return
	_file_purpose = "export"
	_pending_export_entry = entry
	_file_dialog.file_mode = FileDialog.FILE_MODE_SAVE_FILE
	_file_dialog.filters = PackedStringArray(["*.fillwimmel ; Wimmelbild-Paket"])
	_file_dialog.title = "Wimmelbild exportieren"
	var task: Dictionary = entry.get("task", {})
	var safe_title := str(task.get("title", "wimmelbild")).validate_filename()
	if safe_title.is_empty():
		safe_title = "wimmelbild"
	_file_dialog.current_file = "%s.fillwimmel" % safe_title
	_file_dialog.popup_centered_ratio(0.72)


func _on_file_selected(path: String) -> void:
	if _file_purpose == "export":
		_export_pack(path)
		return
	if _file_purpose == "import":
		_import_pack(path)
		return
	var result := WimmelStore.import_image_from_path(path)
	if not bool(result.get("ok", false)):
		_show_status(str(result.get("message", "Das Bild konnte nicht importiert werden.")), true)
		return
	_pending_old_image = _scene_image_path
	_scene_image_path = str(result.get("image_path", ""))
	_scene_thumb_path = str(result.get("thumbnail_path", ""))
	_image_size = Vector2(
		float((result.get("image_size", [0, 0]) as Array)[0]),
		float((result.get("image_size", [0, 0]) as Array)[1])
	)
	_texture = WimmelStore.load_texture(_scene_image_path)
	if _texture == null:
		_show_status("Das importierte Bild konnte nicht geladen werden.", true)
		return
	if _file_purpose == "new":
		_existing_collection_path = ""
		_existing_section_id = ""
		_existing_task_id = ""
		_existing_task = {}
		_items.clear()
		_selected_item = -1
		_editing_subject = "fill_sachunterricht"
		_editing_grade = SaveManager.get_selected_grade()
		_title_edit.text = "Mein Wimmelbild"
		_prompt_edit.text = "Finde die Dinge, die du spannend findest."
		_hint_edit.text = "Schau genau hin. Du kannst das Bild verschieben und zoomen."
		_show_editor()
		_show_status("Bild importiert. Jetzt Objekte markieren.", false)
	else:
		_items.clear()
		_selected_item = -1
		_show_status("Bild ersetzt. Bitte die Objekte neu markieren.", false)
		_refresh_editor()
	_refresh_list()


func _export_pack(path: String) -> void:
	if _pending_export_entry.is_empty():
		_show_status("Kein Wimmelbild zum Exportieren ausgewählt.", true)
		return
	var task: Dictionary = _pending_export_entry.get("task", {})
	var image_path := str(task.get("scene_image", ""))
	var target := path.strip_edges()
	if not target.ends_with(".fillwimmel"):
		target += ".fillwimmel"
	var result := WimmelPack.export_task(task, image_path, target)
	_pending_export_entry = {}
	_show_status(str(result.get("message", "")), not bool(result.get("ok", false)))


func _import_pack(path: String) -> void:
	var result := WimmelPack.import_pack(path, WimmelStore)
	if not bool(result.get("ok", false)):
		_show_status(str(result.get("message", "Das Paket konnte nicht importiert werden.")), true)
		return
	var task: Dictionary = (result.get("task", {}) as Dictionary).duplicate(true)
	var subject_id := str(task.get("subject", "fill_sachunterricht"))
	if not ["fill_sachunterricht", "fill_deutsch", "fill_medienkompetenz", "fill_english", "fill_math"].has(subject_id):
		subject_id = "fill_sachunterricht"
	var grade := clampi(int(task.get("grade", 0)), 0, 4)
	if subject_id == "fill_english" and grade < 1:
		subject_id = "fill_sachunterricht"
		grade = maxi(1, grade)
	var section_id := TaskLibrary.make_section_id(subject_id, grade)
	task["id"] = TaskLibrary.make_task_id(section_id, [])
	var section := {
		"id": section_id,
		"title": str(task.get("title", "Importiertes Wimmelbild")),
		"instruction": str(task.get("prompt", "")),
		"type": "wimmel",
		"tasks": [task]
	}
	var saved := TaskLibrary.save_collection(subject_id, grade, section)
	if not bool(saved.get("ok", false)):
		WimmelStore.delete_asset_if_unused(str(task.get("scene_image", "")))
		_show_status(str(saved.get("message", "Import konnte nicht gespeichert werden.")), true)
		return
	_show_status("Wimmelbild importiert und unter „Meine Lektionen“ gespeichert.", false)
	_refresh_list()


func _edit_entry(entry: Dictionary) -> void:
	var task: Dictionary = entry.get("task", {})
	_load_existing_task(
		task,
		str(entry.get("subject", "fill_sachunterricht")),
		int(entry.get("grade", 0)),
		str(entry.get("path", "")),
		str(entry.get("section_id", "")),
		str(entry.get("section_title", ""))
	)


func setup_existing(
	task: Dictionary,
	subject_id: String,
	grade: int,
	collection_path: String,
	section_id: String,
	section_title: String
) -> void:
	_load_existing_task(task, subject_id, grade, collection_path, section_id, section_title)


func _load_existing_task(
	task_value: Dictionary,
	subject_id: String,
	grade: int,
	collection_path: String,
	section_id: String,
	section_title: String
) -> void:
	var task := WimmelSchema.normalize(task_value)
	var image_path := str(task.get("scene_image", ""))
	_texture = WimmelStore.load_texture(image_path)
	if _texture == null:
		_show_status("Das Bild dieses Wimmelbilds fehlt. Bitte ein neues Bild auswählen.", true)
		return
	_scene_image_path = image_path
	_scene_thumb_path = _thumb_for_task(task)
	_image_size = Vector2.ZERO
	var image_size_value: Variant = task.get("image_size", [])
	if image_size_value is Array and (image_size_value as Array).size() >= 2:
		_image_size = Vector2(float((image_size_value as Array)[0]), float((image_size_value as Array)[1]))
	if _image_size.x <= 0.0:
		_image_size = WimmelStore.get_texture_size(_texture)
	_items = WimmelSchema.get_items(task)
	var missions := WimmelSchema.get_missions(task)
	var target_ids := {}
	if not missions.is_empty():
		var targets_value: Variant = (missions[0] as Dictionary).get("targets", [])
		if targets_value is Array:
			for raw_target in (targets_value as Array):
				target_ids[str(raw_target)] = true
	for index in _items.size():
		_items[index]["target"] = target_ids.has(str(_items[index].get("id", "")))
	_existing_collection_path = collection_path
	_existing_section_id = section_id
	_existing_task_id = str(task.get("id", ""))
	_existing_task = task.duplicate(true)
	_editing_subject = subject_id
	_editing_grade = grade
	_title_edit.text = str(task.get("title", section_title if not section_title.is_empty() else "Mein Wimmelbild"))
	var prompt := str(task.get("prompt", ""))
	if not missions.is_empty():
		prompt = str((missions[0] as Dictionary).get("prompt", prompt))
	_prompt_edit.text = prompt
	_hint_edit.text = str(task.get("hint", ""))
	_set_subject_option(subject_id)
	_grade_option.select(clampi(grade, 0, 4))
	_selected_item = 0 if not _items.is_empty() else -1
	_show_editor()
	_refresh_editor()
	_show_status("Wimmelbild geladen.", false)


func _show_editor() -> void:
	_list_view.visible = false
	_editor_view.visible = true
	_editor_title.text = "Wimmelbild bearbeiten" if not _existing_task_id.is_empty() else "Neues Wimmelbild"
	if _subject_option != null:
		_set_subject_option(_editing_subject)
		_grade_option.select(clampi(_editing_grade, 0, 4))
	_refresh_editor()


func _show_list() -> void:
	if is_instance_valid(_test_game):
		_test_game.queue_free()
		_test_game = null
	TTSManager.stop()
	_editor_view.visible = false
	_list_view.visible = true
	_refresh_list()


func _refresh_editor() -> void:
	if _canvas == null:
		return
	_canvas.set_image(_texture, _image_size)
	_canvas.set_items(_items)
	_canvas.set_selected(_selected_item)
	if _selected_item < 0 or _selected_item >= _items.size():
		_selected_panel.visible = false
	else:
		_selected_panel.visible = true
		_fill_item_fields(_items[_selected_item])
	_image_info.text = "Bild: %d × %d Pixel · %d Objekte" % [
		int(_image_size.x), int(_image_size.y), _items.size()
	]
	_refresh_items_list()
	_update_target_count()


func _refresh_items_list() -> void:
	if _items_list == null:
		return
	for child in _items_list.get_children():
		_items_list.remove_child(child)
		child.queue_free()
	var empty_hint := _editor_view.find_child("EmptyHint", true, false) as Label
	if empty_hint != null:
		empty_hint.visible = _items.is_empty()
	if _items.is_empty():
		return
	for index in _items.size():
		var item := _items[index]
		var button := Button.new()
		button.text = "%d. %s  ·  %s" % [
			index + 1,
			str(item.get("label", "Objekt")),
			"Ziel" if bool(item.get("target", true)) else "Ablenkung"
		]
		button.alignment = HORIZONTAL_ALIGNMENT_LEFT
		button.custom_minimum_size = Vector2(0, 32)
		button.focus_mode = Control.FOCUS_ALL
		button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		var selected := index == _selected_item
		FillTheme.apply_button_skin(
			button,
			FillTheme.YELLOW if selected else Color.WHITE,
			FillTheme.TEAL_DEEP if selected else FillTheme.INK,
			10
		)
		FillTheme.style_button_text(button, 12, FillTheme.TEAL_DEEP if selected else FillTheme.INK)
		button.pressed.connect(_select_item.bind(index))
		_items_list.add_child(button)


func _select_item(index: int) -> void:
	_selected_item = index
	_canvas.set_selected(index)
	_selected_panel.visible = index >= 0 and index < _items.size()
	if _selected_panel.visible:
		_fill_item_fields(_items[index])
	_refresh_items_list()


func _fill_item_fields(item: Dictionary) -> void:
	_updating_fields = true
	_item_label_edit.text = str(item.get("label", ""))
	_item_fact_edit.text = str(item.get("fact", ""))
	_item_more_edit.text = str(item.get("fact_more", ""))
	_item_wrong_edit.text = str(item.get("wrong_hint", ""))
	var is_target := bool(item.get("target", true))
	_item_target_check.button_pressed = is_target
	_item_wrong_edit.visible = not is_target
	_item_wrong_label.visible = not is_target
	_updating_fields = false


func _on_item_fields_changed() -> void:
	if _updating_fields or _selected_item < 0 or _selected_item >= _items.size():
		return
	var item := _items[_selected_item]
	item["label"] = _item_label_edit.text
	item["fact"] = _item_fact_edit.text
	item["fact_more"] = _item_more_edit.text
	item["wrong_hint"] = _item_wrong_edit.text
	_items[_selected_item] = item
	_canvas.set_items(_items)
	_refresh_items_list()
	_update_target_count()


func _on_item_target_toggled(pressed: bool) -> void:
	if _updating_fields or _selected_item < 0 or _selected_item >= _items.size():
		return
	var item := _items[_selected_item]
	item["target"] = pressed
	_items[_selected_item] = item
	_item_wrong_edit.visible = not pressed
	_item_wrong_label.visible = not pressed
	_canvas.set_items(_items)
	_refresh_items_list()
	_update_target_count()


func _on_fields_changed(_value: Variant = null) -> void:
	pass


func _on_rect_drawn(rect_value: Rect2) -> void:
	if _texture == null:
		return
	var item := {
		"id": _next_item_id(),
		"label": "Objekt %d" % (_items.size() + 1),
		"hitbox": {
			"shape": "rect",
			"rect": [
				clampf(rect_value.position.x, 0.0, 1.0),
				clampf(rect_value.position.y, 0.0, 1.0),
				clampf(rect_value.size.x, 0.005, 1.0 - clampf(rect_value.position.x, 0.0, 1.0)),
				clampf(rect_value.size.y, 0.005, 1.0 - clampf(rect_value.position.y, 0.0, 1.0))
			]
		},
		"tags": [],
		"fact": "",
		"fact_more": "",
		"wrong_hint": "",
		"target": true
	}
	_items.append(item)
	_selected_item = _items.size() - 1
	_canvas.set_items(_items)
	_canvas.set_selected(_selected_item)
	_refresh_items_list()
	_update_target_count()
	_select_item(_selected_item)
	_item_label_edit.grab_focus()
	_item_label_edit.select_all()


func _on_canvas_item_changed(index: int) -> void:
	# Der Canvas arbeitet mit einer Kopie; Änderungen (Verschieben, Skalieren,
	# Löschen per Tastatur) müssen zurück in die Editor-Daten.
	_items = _canvas.items.duplicate(true)
	if index < 0 or index >= _items.size():
		_selected_item = -1
		_selected_panel.visible = false
	else:
		_selected_item = index
		_selected_panel.visible = true
		_fill_item_fields(_items[_selected_item])
	_canvas.set_selected(_selected_item)
	_refresh_items_list()
	_update_target_count()


func _delete_selected_item() -> void:
	if _selected_item < 0 or _selected_item >= _items.size():
		return
	_items.remove_at(_selected_item)
	_selected_item = -1
	_selected_panel.visible = false
	_canvas.set_items(_items)
	_canvas.set_selected(-1)
	_refresh_items_list()
	_update_target_count()
	_show_status("Objekt entfernt.", false)


func _update_target_count() -> void:
	var targets := 0
	for item in _items:
		if bool(item.get("target", true)):
			targets += 1
	_target_count_label.text = "%d Ziel%s" % [targets, "" if targets == 1 else "e"]
	if _selected_panel.visible:
		var item := _items[_selected_item]
		var is_target := bool(item.get("target", true))
		_item_wrong_edit.visible = not is_target
		_item_wrong_label.visible = not is_target


func _target_count(task: Dictionary) -> int:
	var missions := WimmelSchema.get_missions(task)
	if missions.is_empty():
		return 0
	var targets: Variant = (missions[0] as Dictionary).get("targets", [])
	return (targets as Array).size() if targets is Array else 0


func _next_item_id() -> String:
	var counter := _items.size() + 1
	var candidate := "item_%d" % counter
	while true:
		var exists := false
		for item in _items:
			if str(item.get("id", "")) == candidate:
				exists = true
				break
		if not exists:
			return candidate
		counter += 1
		candidate = "item_%d" % counter
	return candidate


func _build_draft_task() -> Dictionary:
	var targets: Array = []
	for item in _items:
		if bool(item.get("target", true)):
			targets.append(str(item.get("id", "")))
	var prompt := _prompt_edit.text.strip_edges()
	var title := _title_edit.text.strip_edges()
	var hint := _hint_edit.text.strip_edges()
	var subject_id := str(SUBJECTS[_subject_option.selected]["id"]) if _subject_option.selected >= 0 and _subject_option.selected < SUBJECTS.size() else "fill_sachunterricht"
	var language := "en" if subject_id == "fill_english" else "de"
	var created_at := ""
	var old_meta: Variant = _existing_task.get("meta", {})
	if old_meta is Dictionary:
		created_at = str((old_meta as Dictionary).get("created_at", ""))
	if created_at.is_empty():
		created_at = Time.get_datetime_string_from_system(true)
	var task := {
		"id": _existing_task_id if not _existing_task_id.is_empty() else "wimmel_%s" % str(Time.get_unix_time_from_system()),
		"type": "wimmel",
		"wimmel_version": 1,
		"title": title,
		"grade": _grade_option.selected,
		"subject": subject_id,
		"language": language,
		"prompt": prompt,
		"spoken": prompt,
		"hint": hint,
		"answer": "wimmel",
		"scene_image": _scene_image_path,
		"image_size": [float(_image_size.x), float(_image_size.y)],
		"items": _items.duplicate(true),
		"missions": [{
			"id": "mission_1",
			"label": "Auftrag",
			"prompt": prompt,
			"spoken": prompt,
			"targets": targets,
			"hint": hint
		}],
		"quiz": [],
		"rewards": {"coins": 2},
		"meta": {
			"source": "parent",
			"created_at": created_at,
			"license": "Eltern-Upload – lokal",
			"reviewed_at": ""
		}
	}
	return task


func _validate_current() -> Array[String]:
	var errors: Array[String] = []
	if _title_edit.text.strip_edges().is_empty():
		errors.append("Bitte einen Titel eintragen.")
	if _prompt_edit.text.strip_edges().is_empty():
		errors.append("Bitte einen Auftrag eintragen.")
	if _scene_image_path.is_empty() or _texture == null:
		errors.append("Bitte ein Bild auswählen.")
	var selected_subject := str(SUBJECTS[_subject_option.selected]["id"]) if _subject_option.selected >= 0 and _subject_option.selected < SUBJECTS.size() else "fill_sachunterricht"
	if selected_subject == "fill_english" and _grade_option.selected < 1:
		errors.append("Englisch beginnt in Klasse 1.")
	var targets := 0
	for item in _items:
		if not bool(item.get("target", true)):
			continue
		targets += 1
		if str(item.get("label", "")).strip_edges().is_empty():
			errors.append("Jedes Zielobjekt braucht einen Namen.")
		if str(item.get("fact", "")).strip_edges().is_empty():
			errors.append("Jedes Zielobjekt braucht einen Fakt.")
	if targets < 2:
		errors.append("Bitte mindestens 2 Zielobjekte markieren.")
	if targets > WimmelSchema.MAX_TARGETS:
		errors.append("Bitte höchstens %d Zielobjekte markieren." % WimmelSchema.MAX_TARGETS)
	if errors.is_empty():
		var validation := WimmelSchema.validate(_build_draft_task(), true)
		if not bool(validation.get("ok", false)):
			for raw_error in (validation.get("errors", []) as Array):
				errors.append(str(raw_error))
	return errors


func _save_current() -> void:
	var errors := _validate_current()
	if not errors.is_empty():
		var message := "Bitte prüfen:\n"
		for index in mini(errors.size(), 4):
			message += "• %s\n" % errors[index]
		_show_status(message.strip_edges(), true)
		return
	var task := _build_draft_task()
	var grade := _grade_option.selected
	var subject_id := str(SUBJECTS[_subject_option.selected]["id"]) if _subject_option.selected >= 0 and _subject_option.selected < SUBJECTS.size() else "fill_sachunterricht"
	var section_id := _existing_section_id
	var collection_path := _existing_collection_path
	var old_path := _existing_collection_path
	var old_subject := _existing_subject_for_path()
	var old_grade := _existing_grade_for_path()
	var tasks: Array = []
	var section: Dictionary = {}
	if not collection_path.is_empty():
		var payload := TaskLibrary.get_collection(collection_path)
		var sections_value: Variant = payload.get("sections", [])
		if sections_value is Array and not (sections_value as Array).is_empty():
			section = ((sections_value as Array)[0] as Dictionary).duplicate(true)
			var existing_tasks: Variant = section.get("tasks", [])
			if existing_tasks is Array:
				tasks = (existing_tasks as Array).duplicate(true)
	if section_id.is_empty():
		section_id = TaskLibrary.make_section_id(subject_id, grade)
	if _existing_task_id.is_empty():
		task["id"] = TaskLibrary.make_task_id(section_id, tasks)
	var replaced := false
	for index in tasks.size():
		if tasks[index] is Dictionary and str((tasks[index] as Dictionary).get("id", "")) == str(task.get("id", "")):
			tasks[index] = task
			replaced = true
			break
	if not replaced:
		tasks.append(task)
	section["id"] = section_id
	section["title"] = str(task.get("title", "Mein Wimmelbild"))
	section["instruction"] = str(task.get("prompt", ""))
	section["type"] = "wimmel"
	section["tasks"] = tasks
	var moving_subject := not old_path.is_empty() and (old_subject != subject_id or old_grade != grade)
	if moving_subject and tasks.size() > 1:
		_show_status("Fach oder Stufe können hier nicht geändert werden, weil die Sammlung weitere Aufgaben enthält. Bitte ein neues Wimmelbild anlegen.", true)
		return
	var save_path := "" if moving_subject else collection_path
	var result := TaskLibrary.save_collection(subject_id, grade, section, save_path)
	if not bool(result.get("ok", false)):
		_show_status(str(result.get("message", "Speichern fehlgeschlagen.")), true)
		return
	_existing_collection_path = str(result.get("path", ""))
	_existing_section_id = section_id
	_existing_task_id = str(task.get("id", ""))
	_existing_task = task.duplicate(true)
	_editing_subject = subject_id
	_editing_grade = grade
	if moving_subject and not old_path.is_empty() and old_path != _existing_collection_path:
		TaskLibrary.delete_collection(old_path)
	if not _pending_old_image.is_empty() and _pending_old_image != _scene_image_path:
		WimmelStore.delete_asset_if_unused(_pending_old_image)
		_pending_old_image = ""
	_show_status("Gespeichert. Du findest das Wimmelbild unter „Meine Lektionen“.", false)
	saved.emit()
	_refresh_list()
	_show_editor()


func _existing_subject_for_path() -> String:
	if _existing_collection_path.is_empty():
		return ""
	var payload := TaskLibrary.get_collection(_existing_collection_path)
	return str(payload.get("subject", ""))


func _existing_grade_for_path() -> int:
	if _existing_collection_path.is_empty():
		return -1
	var payload := TaskLibrary.get_collection(_existing_collection_path)
	return int(payload.get("grade", -1))


func _test_current() -> void:
	if _texture == null or _scene_image_path.is_empty():
		_show_status("Bitte zuerst ein Bild auswählen.", true)
		return
	var task := _build_draft_task()
	var errors := _validate_current()
	if not errors.is_empty():
		_show_status("Test mit unvollständigen Angaben: %s" % errors[0], true)
	_open_test_game(task)


func _test_entry(entry: Dictionary) -> void:
	var task: Dictionary = WimmelSchema.normalize(entry.get("task", {}))
	_open_test_game(task)


func _open_test_game(task: Dictionary) -> void:
	if is_instance_valid(_test_game):
		_test_game.queue_free()
		_test_game = null
	_test_game = GAME_SCENE.instantiate() as WimmelGame
	if _test_game == null:
		return
	add_child(_test_game)
	_test_game.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_test_game.z_index = 300
	_test_game.closed.connect(_on_test_closed)
	_test_game.back_requested.connect(_on_test_closed)
	_test_game.setup(task, true, 0, false, true)


func _on_test_closed() -> void:
	if is_instance_valid(_test_game):
		_test_game.queue_free()
	_test_game = null
	TTSManager.stop()


func _speak_selected_fact() -> void:
	if _selected_item < 0 or _selected_item >= _items.size():
		return
	var fact := str(_items[_selected_item].get("fact", "")).strip_edges()
	if fact.is_empty():
		_show_status("Bitte zuerst einen Fakt eintragen.", true)
		return
	if TTSManager.is_speaking():
		TTSManager.stop()
		return
	var subject_id := str(SUBJECTS[_subject_option.selected]["id"]) if _subject_option.selected >= 0 and _subject_option.selected < SUBJECTS.size() else "fill_sachunterricht"
	TTSManager.speak(fact, "en" if subject_id == "fill_english" else "de")


func _request_delete(entry: Dictionary) -> void:
	_pending_delete = entry
	_delete_dialog.dialog_text = "„%s“ wirklich löschen? Das Bild wird aus dem lokalen Speicher entfernt, wenn es nicht mehr verwendet wird." % str((entry.get("task", {}) as Dictionary).get("title", "Wimmelbild"))
	_delete_dialog.popup_centered()
	_delete_dialog.get_ok_button().add_theme_color_override("font_color", FillTheme.WHITE)


func _on_delete_confirmed() -> void:
	if _pending_delete.is_empty():
		return
	var path := str(_pending_delete.get("path", ""))
	var task_id := str(_pending_delete.get("task_id", ""))
	var image_path := str((_pending_delete.get("task", {}) as Dictionary).get("scene_image", ""))
	var result := TaskLibrary.delete_task(path, task_id)
	if bool(result.get("ok", false)):
		if not image_path.is_empty():
			WimmelStore.delete_asset_if_unused(image_path)
		_show_status("Wimmelbild gelöscht.", false)
		_refresh_list()
	else:
		_show_status(str(result.get("message", "Löschen fehlgeschlagen.")), true)
	_pending_delete = {}


func _on_back_pressed() -> void:
	if _editor_view.visible:
		_show_list()
		return
	closed.emit()


func _set_tool(tool_id: String) -> void:
	if _canvas != null:
		_canvas.set_tool(tool_id)
	for key in _tool_buttons.keys():
		var button := _tool_buttons[key] as Button
		if button == null:
			continue
		var selected := str(key) == tool_id
		button.set_pressed_no_signal(selected)
		FillTheme.apply_button_skin(
			button,
			FillTheme.YELLOW if selected else FillTheme.WHITE,
			FillTheme.TEAL_DEEP,
			12
		)
		FillTheme.style_button_text(button, 13, FillTheme.TEAL_DEEP)


func _set_subject_option(subject_id: String) -> void:
	for index in SUBJECTS.size():
		if str(SUBJECTS[index]["id"]) == subject_id:
			_subject_option.select(index)
			return
	_subject_option.select(0)


func _show_status(message: String, is_error: bool) -> void:
	var color := FillTheme.ERROR if is_error else FillTheme.TEAL_DEEP
	if _status_label != null:
		_status_label.text = message
		_status_label.add_theme_color_override("font_color", color)
	if _list_status_label != null:
		_list_status_label.text = message
		_list_status_label.add_theme_color_override("font_color", color)


func _format_bytes(bytes: int) -> String:
	if bytes <= 0:
		return "0 MB"
	if bytes < 1024 * 1024:
		return "%d KB" % maxi(1, int(bytes / 1024.0))
	return "%.1f MB" % (float(bytes) / (1024.0 * 1024.0))


func _add_section(parent: Container, text: String) -> void:
	var label := Label.new()
	label.text = text
	FillTheme.style_label(label, 12, FillTheme.MUTED, true)
	parent.add_child(label)


func _make_line_edit(placeholder: String) -> LineEdit:
	var edit := LineEdit.new()
	edit.placeholder_text = placeholder
	edit.custom_minimum_size = Vector2(0, 36)
	edit.add_theme_font_size_override("font_size", 14)
	edit.add_theme_color_override("font_color", FillTheme.INK)
	edit.add_theme_stylebox_override("normal", FillTheme.rounded_style(Color.WHITE, 10, 9, 5))
	edit.add_theme_stylebox_override("focus", FillTheme.focus_style(10))
	return edit


func _make_text_edit(min_height: int) -> TextEdit:
	var edit := TextEdit.new()
	edit.custom_minimum_size = Vector2(0, min_height)
	edit.wrap_mode = TextEdit.LINE_WRAPPING_BOUNDARY
	edit.add_theme_font_size_override("font_size", 14)
	edit.add_theme_color_override("font_color", FillTheme.INK)
	edit.add_theme_color_override("caret_color", FillTheme.TEAL_DEEP)
	edit.add_theme_stylebox_override("normal", FillTheme.rounded_style(Color.WHITE, 10, 9, 5))
	edit.add_theme_stylebox_override("focus", FillTheme.focus_style(10))
	return edit


func _make_button(text: String, color: Color, text_color: Color, min_height: int) -> Button:
	var button := Button.new()
	button.text = text
	button.custom_minimum_size = Vector2(0, min_height)
	button.focus_mode = Control.FOCUS_ALL
	button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	FillTheme.apply_button_skin(button, color, text_color, int(min_height / 2))
	FillTheme.style_button_text(button, 14, text_color)
	return button


func _exit_tree() -> void:
	if TTSManager.is_speaking():
		TTSManager.stop()
