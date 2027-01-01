class_name ContentPacksView
extends Control

signal closed

const PACK_EDITOR_SCENE := preload("res://src/parent_zone/PackEditorView.tscn")

var _list: VBoxContainer
var _status: Label
var _file_dialog: FileDialog
var _web_input: JavaScriptObject
var _web_onchange: JavaScriptObject
var _web_onload: JavaScriptObject
var _web_reader: JavaScriptObject
var _editor_overlay: Control


func _ready() -> void:
	theme = FillTheme.get_theme()
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	_build()
	_refresh_list()
	if get_window() != null:
		get_window().files_dropped.connect(_on_files_dropped)


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		_close()


func _build() -> void:
	var dim := ColorRect.new()
	dim.color = Color(0.04, 0.10, 0.12, 0.62)
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	dim.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(dim)

	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	center.offset_left = 24
	center.offset_top = 16
	center.offset_right = -24
	center.offset_bottom = -16
	add_child(center)

	var card := PanelContainer.new()
	card.custom_minimum_size = Vector2(1000, 600)
	card.add_theme_stylebox_override("panel", FillTheme.card_style())
	center.add_child(card)

	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 10)
	card.add_child(box)

	var header := HBoxContainer.new()
	header.add_theme_constant_override("separation", 14)
	box.add_child(header)

	var title_box := VBoxContainer.new()
	title_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title_box.add_theme_constant_override("separation", 2)
	header.add_child(title_box)

	var title := Label.new()
	title.text = "Zusatzinhalte"
	FillTheme.style_title(title, 26, FillTheme.TEAL_DEEP)
	title_box.add_child(title)

	var subtitle := Label.new()
	subtitle.text = "Neue Aufgaben ohne App-Update. Nur JSON, kein Code."
	FillTheme.style_label(subtitle, 14, FillTheme.MUTED, false)
	subtitle.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	title_box.add_child(subtitle)

	var close_button := Button.new()
	close_button.text = "Zurück"
	close_button.custom_minimum_size = Vector2(130, 48)
	close_button.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	close_button.focus_mode = Control.FOCUS_ALL
	close_button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	FillTheme.apply_button_skin(close_button, FillTheme.TEAL_STRONG, FillTheme.WHITE, 22)
	FillTheme.style_button_text(close_button, 17, FillTheme.WHITE)
	close_button.pressed.connect(_close)
	header.add_child(close_button)

	var divider := ColorRect.new()
	divider.custom_minimum_size = Vector2(0, 1)
	divider.mouse_filter = Control.MOUSE_FILTER_IGNORE
	divider.color = Color("#DCE5E8")
	box.add_child(divider)

	var import_row := HBoxContainer.new()
	import_row.add_theme_constant_override("separation", 12)
	import_row.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	box.add_child(import_row)

	var import_button := Button.new()
	import_button.text = "Paket importieren …"
	import_button.custom_minimum_size = Vector2(220, 48)
	import_button.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	import_button.focus_mode = Control.FOCUS_ALL
	import_button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	FillTheme.apply_button_skin(import_button, FillTheme.SUCCESS, FillTheme.WHITE, 20)
	FillTheme.style_button_text(import_button, 16, FillTheme.WHITE)
	import_button.pressed.connect(_open_picker)
	import_row.add_child(import_button)

	var hint := Label.new()
	hint.text = "Paket auswählen oder als .json-Datei ins Fenster ziehen."
	hint.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hint.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	FillTheme.style_label(hint, 13, FillTheme.MUTED, false)
	import_row.add_child(hint)

	_status = Label.new()
	_status.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	FillTheme.style_label(_status, 14, FillTheme.MUTED, false)
	box.add_child(_status)

	var scroll := TouchScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	box.add_child(scroll)

	_list = VBoxContainer.new()
	_list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_list.add_theme_constant_override("separation", 8)
	scroll.add_child(_list)

	var footer := Label.new()
	footer.text = "Pakete liegen lokal unter user://content_packs/. Es wird nichts hochgeladen. Nur Pakete aus vertrauenswürdiger Quelle importieren."
	footer.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	FillTheme.style_label(footer, 12, FillTheme.MUTED, false)
	box.add_child(footer)

	_file_dialog = FileDialog.new()
	_file_dialog.file_mode = FileDialog.FILE_MODE_OPEN_FILE
	_file_dialog.access = FileDialog.ACCESS_FILESYSTEM
	_file_dialog.use_native_dialog = true
	_file_dialog.filters = PackedStringArray(["*.json ; Content-Paket"])
	_file_dialog.title = "Content-Paket auswählen"
	_file_dialog.file_selected.connect(_on_file_selected)
	add_child(_file_dialog)


func _open_picker() -> void:
	SFXManager.play_click()
	if OS.has_feature("web"):
		_open_web_picker()
		return
	_file_dialog.popup_centered_ratio(0.7)


func _on_file_selected(path: String) -> void:
	_import_path(path)


func _on_files_dropped(files: PackedStringArray) -> void:
	for raw_path in files:
		var path := str(raw_path)
		if path.to_lower().ends_with(".json"):
			_import_path(path)
			return


func _import_path(path: String) -> void:
	var result := ContentPacks.install_from_path(path)
	_show_result(result)
	_refresh_list()


func _import_text(text: String) -> void:
	var result := ContentPacks.install_from_text(text)
	_show_result(result)
	_refresh_list()


func _show_result(result: Dictionary) -> void:
	var ok := bool(result.get("ok", false))
	_status.text = str(result.get("message", "Unbekannter Fehler."))
	_status.add_theme_color_override("font_color", FillTheme.SUCCESS if ok else FillTheme.ERROR)
	if ok:
		SFXManager.play_success()
	else:
		SFXManager.play_error()


func _refresh_list() -> void:
	if not is_instance_valid(_list):
		return
	for child in _list.get_children():
		_list.remove_child(child)
		child.queue_free()
	var packs := ContentPacks.get_installed_packs()
	if packs.is_empty():
		var empty := Label.new()
		empty.text = "Noch keine Zusatzinhalte installiert."
		FillTheme.style_label(empty, 15, FillTheme.MUTED, false)
		_list.add_child(empty)
		return
	for pack in packs:
		_list.add_child(_make_pack_row(pack))


func _make_pack_row(pack: Dictionary) -> Control:
	var panel := PanelContainer.new()
	panel.add_theme_stylebox_override("panel", FillTheme.rounded_style(Color("#F3F7F8"), 14, 14, 10))
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 12)
	panel.add_child(row)

	var text_box := VBoxContainer.new()
	text_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	text_box.add_theme_constant_override("separation", 0)
	row.add_child(text_box)

	var title := Label.new()
	title.text = str(pack.get("title", pack.get("id", "Paket")))
	FillTheme.style_title(title, 16, FillTheme.INK)
	text_box.add_child(title)

	var details := Label.new()
	details.text = "Version %s · %d Abschnitte · %s" % [
		str(pack.get("version", "?")),
		int(pack.get("section_count", 0)),
		str(pack.get("id", ""))
	]
	FillTheme.style_label(details, 13, FillTheme.MUTED, false)
	details.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	text_box.add_child(details)

	var edit := Button.new()
	edit.text = "Bearbeiten"
	edit.custom_minimum_size = Vector2(120, 44)
	edit.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	edit.focus_mode = Control.FOCUS_ALL
	edit.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	FillTheme.apply_button_skin(edit, FillTheme.TEAL_STRONG, FillTheme.WHITE, 18)
	FillTheme.style_button_text(edit, 14, FillTheme.WHITE)
	edit.pressed.connect(func() -> void: _edit_pack(str(pack.get("id", ""))))
	row.add_child(edit)

	var remove := Button.new()
	remove.text = "Entfernen"
	remove.custom_minimum_size = Vector2(130, 44)
	remove.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	remove.focus_mode = Control.FOCUS_ALL
	remove.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	FillTheme.apply_button_skin(remove, Color("#E4E9EC"), FillTheme.ERROR, 18)
	FillTheme.style_button_text(remove, 15, FillTheme.ERROR)
	remove.pressed.connect(func() -> void: _remove_pack(str(pack.get("id", ""))))
	row.add_child(remove)
	return panel


func _edit_pack(pack_id: String) -> void:
	if is_instance_valid(_editor_overlay):
		return
	var payload := ContentPacks.get_pack(pack_id)
	if payload.is_empty():
		_status.text = "Das Paket konnte nicht geladen werden."
		_status.add_theme_color_override("font_color", FillTheme.ERROR)
		return
	var editor := PACK_EDITOR_SCENE.instantiate() as PackEditorView
	if editor == null:
		return
	add_child(editor)
	editor.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	editor.z_index = 160
	editor.closed.connect(_close_editor)
	editor.saved.connect(_on_editor_saved)
	_editor_overlay = editor
	editor.setup(payload)


func _close_editor() -> void:
	if is_instance_valid(_editor_overlay):
		_editor_overlay.queue_free()
	_editor_overlay = null


func _on_editor_saved() -> void:
	_refresh_list()
	_status.text = "Paket gespeichert. Änderungen gelten auf diesem Gerät."
	_status.add_theme_color_override("font_color", FillTheme.SUCCESS)


func _remove_pack(pack_id: String) -> void:
	SFXManager.play_click()
	if ContentPacks.remove_pack(pack_id):
		_status.text = "Paket entfernt."
		_status.add_theme_color_override("font_color", FillTheme.SUCCESS)
	else:
		_status.text = "Das Paket konnte nicht entfernt werden."
		_status.add_theme_color_override("font_color", FillTheme.ERROR)
	_refresh_list()


func _open_web_picker() -> void:
	var document := JavaScriptBridge.get_interface("document")
	if document == null:
		_status.text = "Dateiauswahl ist in diesem Browser nicht verfügbar."
		_status.add_theme_color_override("font_color", FillTheme.ERROR)
		return
	_web_input = document.createElement("input")
	_web_input.type = "file"
	_web_input.accept = ".json,application/json"
	_web_onchange = JavaScriptBridge.create_callback(_on_web_file_chosen)
	_web_input.onchange = _web_onchange
	_web_input.click()


func _on_web_file_chosen(args: Array) -> void:
	if args.is_empty():
		return
	var event: JavaScriptObject = args[0]
	var files = event.target.files
	if files == null or int(files.length) == 0:
		return
	_web_reader = JavaScriptBridge.create_object("FileReader")
	_web_onload = JavaScriptBridge.create_callback(_on_web_file_loaded)
	_web_reader.onload = _web_onload
	_web_reader.readAsText(files[0])


func _on_web_file_loaded(args: Array) -> void:
	if args.is_empty():
		return
	var event: JavaScriptObject = args[0]
	var text := str(event.target.result)
	_import_text(text)


func _close() -> void:
	closed.emit()
	queue_free()
