class_name TaskGenerator
extends Control

signal back_requested

const ASSET_PICKER_SCENE := preload("res://src/parent_zone/AssetPicker.tscn")
const TASK_PREVIEW_SCENE := preload("res://src/core_ui/TaskPreviewOverlay.tscn")
const WIMMEL_EDITOR_SCENE := preload("res://src/parent_zone/WimmelEditorView.tscn")
const GRADE_LABELS := ["Vorschule", "Klasse 1", "Klasse 2", "Klasse 3", "Klasse 4"]

const COMMON_KEYS := TaskTypeConfig.COMMON_KEYS
const PUZZLE_NUMBER_HOUSE_FIELDS := TaskTypeConfig.PUZZLE_NUMBER_HOUSE_FIELDS

const TYPE_ORDER := TaskTypeConfig.TYPE_ORDER

const COLOR_PALETTE := TaskTypeConfig.COLOR_PALETTE

const TASK_TYPES := TaskTypeConfig.TASK_TYPES

var _subject_id := "fill_deutsch"
var _grade := 1
var _subject_option: OptionButton
var _grade_option: OptionButton


var _empty_state: VBoxContainer
var _editor_root: VBoxContainer
var _collection_title_edit: LineEdit
var _collection_instruction_edit: LineEdit
var _task_list: VBoxContainer
var _task_list_title: Label
var _task_editor: PanelContainer
var _status_label: Label
var _save_collection_button: Button
var _export_pack_button: Button
var _delete_collection_button: Button
var _play_collection_button: Button
var _export_dialog: FileDialog
var _pending_export: Dictionary = {}
var _task_preview: TaskPreviewOverlay
var _asset_picker: AssetPicker
var _wimmel_editor_overlay: Control
var _asset_target: Dictionary = {}

var _form_editor: TaskFormEditor
var _task_editor_title: Label:
	get:
		return _form_editor._task_editor_title if _form_editor != null else null
	set(value):
		if _form_editor != null: _form_editor._task_editor_title = value
var _task_type_option: OptionButton:
	get:
		return _form_editor._task_type_option if _form_editor != null else null
	set(value):
		if _form_editor != null: _form_editor._task_type_option = value
var _task_prompt_edit: TextEdit:
	get:
		return _form_editor._task_prompt_edit if _form_editor != null else null
	set(value):
		if _form_editor != null: _form_editor._task_prompt_edit = value
var _task_spoken_edit: LineEdit:
	get:
		return _form_editor._task_spoken_edit if _form_editor != null else null
	set(value):
		if _form_editor != null: _form_editor._task_spoken_edit = value
var _task_hint_edit: LineEdit:
	get:
		return _form_editor._task_hint_edit if _form_editor != null else null
	set(value):
		if _form_editor != null: _form_editor._task_hint_edit = value
var _task_passage_edit: TextEdit:
	get:
		return _form_editor._task_passage_edit if _form_editor != null else null
	set(value):
		if _form_editor != null: _form_editor._task_passage_edit = value
var _prompt_image_edit: LineEdit:
	get:
		return _form_editor._prompt_image_edit if _form_editor != null else null
	set(value):
		if _form_editor != null: _form_editor._prompt_image_edit = value
var _prompt_image_preview: TextureRect:
	get:
		return _form_editor._prompt_image_preview if _form_editor != null else null
	set(value):
		if _form_editor != null: _form_editor._prompt_image_preview = value
var _task_answer_edit: LineEdit:
	get:
		return _form_editor._task_answer_edit if _form_editor != null else null
	set(value):
		if _form_editor != null: _form_editor._task_answer_edit = value
var _task_scratchpad_check: CheckBox:
	get:
		return _form_editor._task_scratchpad_check if _form_editor != null else null
	set(value):
		if _form_editor != null: _form_editor._task_scratchpad_check = value
var _task_case_check: CheckBox:
	get:
		return _form_editor._task_case_check if _form_editor != null else null
	set(value):
		if _form_editor != null: _form_editor._task_case_check = value
var _task_shuffle_check: CheckBox:
	get:
		return _form_editor._task_shuffle_check if _form_editor != null else null
	set(value):
		if _form_editor != null: _form_editor._task_shuffle_check = value
var _type_fields_host: VBoxContainer:
	get:
		return _form_editor._type_fields_host if _form_editor != null else null
	set(value):
		if _form_editor != null: _form_editor._type_fields_host = value
var _optional_toggle: CheckButton:
	get:
		return _form_editor._optional_toggle if _form_editor != null else null
	set(value):
		if _form_editor != null: _form_editor._optional_toggle = value
var _optional_box: VBoxContainer:
	get:
		return _form_editor._optional_box if _form_editor != null else null
	set(value):
		if _form_editor != null: _form_editor._optional_box = value
var _advanced_edit: TextEdit:
	get:
		return _form_editor._advanced_edit if _form_editor != null else null
	set(value):
		if _form_editor != null: _form_editor._advanced_edit = value
var _advanced_toggle: CheckButton:
	get:
		return _form_editor._advanced_toggle if _form_editor != null else null
	set(value):
		if _form_editor != null: _form_editor._advanced_toggle = value
var _advanced_box: VBoxContainer:
	get:
		return _form_editor._advanced_box if _form_editor != null else null
	set(value):
		if _form_editor != null: _form_editor._advanced_box = value
var _task_save_button: Button:
	get:
		return _form_editor._task_save_button if _form_editor != null else null
	set(value):
		if _form_editor != null: _form_editor._task_save_button = value
var _task_cancel_button: Button:
	get:
		return _form_editor._task_cancel_button if _form_editor != null else null
	set(value):
		if _form_editor != null: _form_editor._task_cancel_button = value
var _test_task_button: Button:
	get:
		return _form_editor._test_task_button if _form_editor != null else null
	set(value):
		if _form_editor != null: _form_editor._test_task_button = value
var _editing_task_index: int:
	get:
		return _form_editor._editing_task_index if _form_editor != null else -1
	set(value):
		if _form_editor != null: _form_editor._editing_task_index = value
var _draft: Dictionary:
	get:
		return _form_editor._draft if _form_editor != null else {}
	set(value):
		if _form_editor != null: _form_editor._draft = value
var _type_ids: Array[String]:
	get:
		return _form_editor._type_ids if _form_editor != null else []
	set(value):
		if _form_editor != null: _form_editor._type_ids = value
var _suppress_type_signal: bool:
	get:
		return _form_editor._suppress_type_signal if _form_editor != null else false
	set(value):
		if _form_editor != null: _form_editor._suppress_type_signal = value
var _field_controls: Dictionary:
	get:
		return _form_editor._field_controls if _form_editor != null else {}
	set(value):
		if _form_editor != null: _form_editor._field_controls = value
var _asset_controls: Dictionary:
	get:
		return _form_editor._asset_controls if _form_editor != null else {}
	set(value):
		if _form_editor != null: _form_editor._asset_controls = value
var _choice_rows: Array[Dictionary]:
	get:
		return _form_editor._choice_rows if _form_editor != null else []
	set(value):
		if _form_editor != null: _form_editor._choice_rows = value
var _color_choice_rows: Array[Dictionary]:
	get:
		return _form_editor._color_choice_rows if _form_editor != null else []
	set(value):
		if _form_editor != null: _form_editor._color_choice_rows = value
var _pair_rows: Array[Dictionary]:
	get:
		return _form_editor._pair_rows if _form_editor != null else []
	set(value):
		if _form_editor != null: _form_editor._pair_rows = value
var _sort_bin_rows: Array[Dictionary]:
	get:
		return _form_editor._sort_bin_rows if _form_editor != null else []
	set(value):
		if _form_editor != null: _form_editor._sort_bin_rows = value
var _sort_tile_rows: Array[Dictionary]:
	get:
		return _form_editor._sort_tile_rows if _form_editor != null else []
	set(value):
		if _form_editor != null: _form_editor._sort_tile_rows = value
var _scene_item_rows: Array[Dictionary]:
	get:
		return _form_editor._scene_item_rows if _form_editor != null else []
	set(value):
		if _form_editor != null: _form_editor._scene_item_rows = value
var _story_card_rows: Array[Dictionary]:
	get:
		return _form_editor._story_card_rows if _form_editor != null else []
	set(value):
		if _form_editor != null: _form_editor._story_card_rows = value
var _story_question_rows: Array[Dictionary]:
	get:
		return _form_editor._story_question_rows if _form_editor != null else []
	set(value):
		if _form_editor != null: _form_editor._story_question_rows = value
var _scenario_step_rows: Array[Dictionary]:
	get:
		return _form_editor._scenario_step_rows if _form_editor != null else []
	set(value):
		if _form_editor != null: _form_editor._scenario_step_rows = value
var _criteria_rows: Array[Dictionary]:
	get:
		return _form_editor._criteria_rows if _form_editor != null else []
	set(value):
		if _form_editor != null: _form_editor._criteria_rows = value
var _point_rows: Array[Dictionary]:
	get:
		return _form_editor._point_rows if _form_editor != null else []
	set(value):
		if _form_editor != null: _form_editor._point_rows = value
var _spot_sentence_edit: LineEdit:
	get:
		return _form_editor._spot_sentence_edit if _form_editor != null else null
	set(value):
		if _form_editor != null: _form_editor._spot_sentence_edit = value
var _spot_wrong_option: OptionButton:
	get:
		return _form_editor._spot_wrong_option if _form_editor != null else null
	set(value):
		if _form_editor != null: _form_editor._spot_wrong_option = value
var _spot_correction_edit: LineEdit:
	get:
		return _form_editor._spot_correction_edit if _form_editor != null else null
	set(value):
		if _form_editor != null: _form_editor._spot_correction_edit = value
var _spot_extra_fixes_edit: LineEdit:
	get:
		return _form_editor._spot_extra_fixes_edit if _form_editor != null else null
	set(value):
		if _form_editor != null: _form_editor._spot_extra_fixes_edit = value
var _form_error: String:
	get:
		return _form_editor._form_error if _form_editor != null else ""
	set(value):
		if _form_editor != null: _form_editor._form_error = value

var _collection: Dictionary = {}
var _collection_path := ""
var _collection_subject := ""
var _collection_grade := 0
var _collection_created_at := ""
var _collection_dirty := false
var _suppress_filter_signal := false
var _collection_browser: CollectionBrowser
var _preview_panel: TaskPreviewPanel
var _preview_host: VBoxContainer:
	get:
		return _preview_panel.host if _preview_panel != null else null
var _preview_solution: Label:
	get:
		return _preview_panel.solution if _preview_panel != null else null
var _preview_toggle: CheckButton
var _preview_timer: Timer



func _ready() -> void:
	theme = FillTheme.get_theme()
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	var last_subject := AnalyticsManager.get_last_subject_id()
	if not last_subject.is_empty() and TaskLibrary.is_supported_subject(last_subject) and SubjectRegistry.has_subject(last_subject):
		_subject_id = last_subject
	_grade = SaveManager.get_selected_grade()
	_build_ui()
	_build_export_dialog()
	_rebuild_subject_option()
	_rebuild_grade_option()
	_refresh_collection_list()
	_show_empty_state()
	resized.connect(_on_resized)
	_on_resized()


func _on_resized() -> void:
	if _subject_option == null or _grade_option == null:
		return
	var compact := size.x < 1180.0
	_subject_option.custom_minimum_size = Vector2(160 if compact else 200, 48)
	_grade_option.custom_minimum_size = Vector2(132 if compact else 160, 48)
	if _preview_panel != null:
		_preview_panel.custom_minimum_size = Vector2(0, 240 if size.y < 760.0 else 320)


func _build_ui() -> void:
	var background := ColorRect.new()
	background.color = FillTheme.OFF_WHITE
	background.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	background.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(background)
	var margin := MarginContainer.new()
	margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	margin.add_theme_constant_override("margin_left", 24)
	margin.add_theme_constant_override("margin_top", 14)
	margin.add_theme_constant_override("margin_right", 24)
	margin.add_theme_constant_override("margin_bottom", 14)
	add_child(margin)
	var root := VBoxContainer.new()
	root.add_theme_constant_override("separation", 10)
	margin.add_child(root)
	_build_header(root)
	var main := HBoxContainer.new()
	main.size_flags_vertical = Control.SIZE_EXPAND_FILL
	main.add_theme_constant_override("separation", 12)
	root.add_child(main)
	_build_sidebar(main)
	_build_editor(main)


func _build_header(root: VBoxContainer) -> void:
	var header := HBoxContainer.new()
	header.custom_minimum_size = Vector2(0, 52)
	header.add_theme_constant_override("separation", 10)
	root.add_child(header)
	var back := Button.new()
	back.text = "←"
	back.custom_minimum_size = Vector2(52, 52)
	back.focus_mode = Control.FOCUS_ALL
	back.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	FillTheme.apply_button_skin(back, FillTheme.WHITE, FillTheme.TEAL_DEEP, 18)
	FillTheme.style_button_text(back, 24, FillTheme.TEAL_DEEP)
	back.pressed.connect(_on_back_pressed)
	header.add_child(back)
	var fill := TextureRect.new()
	fill.custom_minimum_size = Vector2(46, 46)
	fill.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	fill.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	fill.texture = load("res://assets/mascot/fill_wave.png") as Texture2D
	fill.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	fill.mouse_filter = Control.MOUSE_FILTER_IGNORE
	header.add_child(fill)
	var title_box := VBoxContainer.new()
	title_box.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	title_box.add_theme_constant_override("separation", 0)
	header.add_child(title_box)
	var title := Label.new()
	title.text = "Aufgaben-Generator"
	FillTheme.style_title(title, 25, FillTheme.TEAL_DEEP)
	title_box.add_child(title)
	var subtitle := Label.new()
	subtitle.text = "Eigene Aufgaben für ein Schulfach erstellen"
	FillTheme.style_label(subtitle, 14, FillTheme.MUTED, false)
	title_box.add_child(subtitle)
	var spacer := Control.new()
	spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	header.add_child(spacer)
	var subject_label := Label.new()
	subject_label.text = "Fach"
	FillTheme.style_label(subject_label, 14, FillTheme.MUTED, true)
	header.add_child(subject_label)
	_subject_option = OptionButton.new()
	_subject_option.custom_minimum_size = Vector2(200, 48)
	_subject_option.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_subject_option.focus_mode = Control.FOCUS_ALL
	_subject_option.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	FillTheme.apply_button_skin(_subject_option, FillTheme.WHITE, FillTheme.TEAL_DEEP, 16)
	FillTheme.style_button_text(_subject_option, 16, FillTheme.TEAL_DEEP)
	_subject_option.item_selected.connect(_on_subject_selected)
	header.add_child(_subject_option)
	var grade_label := Label.new()
	grade_label.text = "Klasse"
	FillTheme.style_label(grade_label, 14, FillTheme.MUTED, true)
	header.add_child(grade_label)
	_grade_option = OptionButton.new()
	_grade_option.custom_minimum_size = Vector2(160, 48)
	_grade_option.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_grade_option.focus_mode = Control.FOCUS_ALL
	_grade_option.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	FillTheme.apply_button_skin(_grade_option, FillTheme.WHITE, FillTheme.TEAL_DEEP, 16)
	FillTheme.style_button_text(_grade_option, 16, FillTheme.TEAL_DEEP)
	_grade_option.item_selected.connect(_on_grade_selected)
	header.add_child(_grade_option)


func _build_sidebar(main: HBoxContainer) -> void:
	_collection_browser = CollectionBrowser.new()
	_collection_browser.collection_selected.connect(_on_collection_selected)
	_collection_browser.new_collection_requested.connect(_on_new_collection_pressed)
	main.add_child(_collection_browser)


func _build_editor(main: HBoxContainer) -> void:
	var card := PanelContainer.new()
	card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	card.add_theme_stylebox_override("panel", FillTheme.card_style())
	main.add_child(card)
	var stack := VBoxContainer.new()
	stack.add_theme_constant_override("separation", 8)
	card.add_child(stack)
	_empty_state = VBoxContainer.new()
	_empty_state.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_empty_state.alignment = BoxContainer.ALIGNMENT_CENTER
	_empty_state.add_theme_constant_override("separation", 10)
	stack.add_child(_empty_state)
	var empty_title := Label.new()
	empty_title.text = "Wähle eine Sammlung oder lege eine neue an."
	empty_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	FillTheme.style_title(empty_title, 23, FillTheme.TEAL_DEEP)
	_empty_state.add_child(empty_title)
	var empty_hint := Label.new()
	empty_hint.text = "Baue Aufgaben mit denselben Mechaniken wie im Spiel: Auswahl, Diktat, Memory, Sortieren, Uhr, Geld, Code und mehr."
	empty_hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	empty_hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	empty_hint.custom_minimum_size = Vector2(520, 0)
	FillTheme.style_label(empty_hint, 16, FillTheme.MUTED, false)
	_empty_state.add_child(empty_hint)
	var empty_new := Button.new()
	empty_new.text = "Neue Sammlung"
	empty_new.custom_minimum_size = Vector2(260, 52)
	empty_new.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	empty_new.focus_mode = Control.FOCUS_ALL
	empty_new.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	FillTheme.apply_button_skin(empty_new, FillTheme.TEAL_STRONG, FillTheme.WHITE, 18)
	FillTheme.style_button_text(empty_new, 18, FillTheme.WHITE)
	empty_new.pressed.connect(_on_new_collection_pressed)
	_empty_state.add_child(empty_new)
	_editor_root = VBoxContainer.new()
	_editor_root.visible = false
	_editor_root.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_editor_root.add_theme_constant_override("separation", 8)
	stack.add_child(_editor_root)
	_build_editor_header()
	_build_editor_body()


func _build_editor_header() -> void:
	var header := HBoxContainer.new()
	header.add_theme_constant_override("separation", 8)
	_editor_root.add_child(header)
	var title_box := VBoxContainer.new()
	title_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title_box.add_theme_constant_override("separation", 2)
	header.add_child(title_box)
	_collection_title_edit = LineEdit.new()
	_collection_title_edit.placeholder_text = "Name der Sammlung"
	_collection_title_edit.custom_minimum_size = Vector2(0, 42)
	_collection_title_edit.add_theme_font_override("font", FillTheme.bold_font())
	_collection_title_edit.add_theme_font_size_override("font_size", 20)
	_collection_title_edit.add_theme_color_override("font_color", FillTheme.TEAL_DEEP)
	_collection_title_edit.add_theme_stylebox_override("normal", FillTheme.rounded_style(Color("#F4F8F9"), 14, 14, 8))
	_collection_title_edit.add_theme_stylebox_override("focus", _input_focus_style(14))
	title_box.add_child(_collection_title_edit)
	_collection_instruction_edit = LineEdit.new()
	_collection_instruction_edit.placeholder_text = "Kurze Anweisung für die Sammlung (optional)"
	_collection_instruction_edit.custom_minimum_size = Vector2(0, 34)
	_collection_instruction_edit.add_theme_font_size_override("font_size", 14)
	_collection_instruction_edit.add_theme_color_override("font_color", FillTheme.MUTED)
	_collection_instruction_edit.add_theme_stylebox_override("normal", FillTheme.rounded_style(Color("#F7FAFB"), 12, 12, 6))
	_collection_instruction_edit.add_theme_stylebox_override("focus", _input_focus_style(12))
	title_box.add_child(_collection_instruction_edit)
	_collection_title_edit.text_changed.connect(_on_collection_meta_changed)
	_collection_instruction_edit.text_changed.connect(_on_collection_meta_changed)
	_preview_toggle = CheckButton.new()
	_preview_toggle.text = "Vorschau"
	_preview_toggle.tooltip_text = "Live-Vorschau der Aufgabe ein- oder ausblenden"
	_preview_toggle.button_pressed = true
	_preview_toggle.add_theme_font_size_override("font_size", 14)
	_preview_toggle.toggled.connect(_on_preview_toggled)
	header.add_child(_preview_toggle)
	_save_collection_button = Button.new()
	_save_collection_button.text = "Speichern"
	_save_collection_button.custom_minimum_size = Vector2(120, 44)
	_save_collection_button.focus_mode = Control.FOCUS_ALL
	_save_collection_button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	FillTheme.apply_button_skin(_save_collection_button, FillTheme.SUCCESS, FillTheme.WHITE, 16)
	FillTheme.style_button_text(_save_collection_button, 15, FillTheme.WHITE)
	_save_collection_button.pressed.connect(_on_save_collection_pressed)
	header.add_child(_save_collection_button)
	_play_collection_button = Button.new()
	_play_collection_button.text = "Starten"
	_play_collection_button.tooltip_text = "Gespeicherte Sammlung sofort im Kinderbereich starten"
	_play_collection_button.custom_minimum_size = Vector2(110, 44)
	_play_collection_button.focus_mode = Control.FOCUS_ALL
	_play_collection_button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	FillTheme.apply_button_skin(_play_collection_button, FillTheme.LEMON, FillTheme.TEAL_DEEP, 16)
	FillTheme.style_button_text(_play_collection_button, 15, FillTheme.TEAL_DEEP)
	_play_collection_button.pressed.connect(_on_play_collection_pressed)
	header.add_child(_play_collection_button)
	_export_pack_button = Button.new()
	_export_pack_button.text = "Exportieren"
	_export_pack_button.tooltip_text = "Sammlung als .fillpack.json für Repo oder GitHub-Release exportieren"
	_export_pack_button.custom_minimum_size = Vector2(140, 44)
	_export_pack_button.focus_mode = Control.FOCUS_ALL
	_export_pack_button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	FillTheme.apply_button_skin(_export_pack_button, FillTheme.TEAL_STRONG, FillTheme.WHITE, 16)
	FillTheme.style_button_text(_export_pack_button, 15, FillTheme.WHITE)
	_export_pack_button.pressed.connect(_on_export_pack_pressed)
	header.add_child(_export_pack_button)
	_delete_collection_button = Button.new()
	_delete_collection_button.text = "Löschen"
	_delete_collection_button.custom_minimum_size = Vector2(100, 44)
	_delete_collection_button.focus_mode = Control.FOCUS_ALL
	_delete_collection_button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	FillTheme.apply_button_skin(_delete_collection_button, FillTheme.ERROR, FillTheme.WHITE, 16)
	FillTheme.style_button_text(_delete_collection_button, 15, FillTheme.WHITE)
	_delete_collection_button.pressed.connect(_on_delete_collection_pressed)
	header.add_child(_delete_collection_button)


func _build_export_dialog() -> void:
	_export_dialog = FileDialog.new()
	_export_dialog.file_mode = FileDialog.FILE_MODE_SAVE_FILE
	_export_dialog.access = FileDialog.ACCESS_FILESYSTEM
	_export_dialog.use_native_dialog = true
	_export_dialog.filters = PackedStringArray(["*.json ; Content-Paket"])
	_export_dialog.title = "Content-Paket speichern"
	_export_dialog.file_selected.connect(_on_export_path_selected)
	add_child(_export_dialog)


func _on_export_pack_pressed() -> void:
	SFXManager.play_click()
	if _collection.is_empty():
		_set_status("Bitte zuerst eine Sammlung anlegen.", true)
		return
	if not _persist_collection(true):
		return
	var payload := ContentPacks.build_pack_from_section(
		_collection_subject,
		_collection_grade,
		_collection,
		_collection_title_edit.text,
		SaveManager.get_profile_name()
	)
	if payload.is_empty():
		_set_status("Das Paket konnte nicht erstellt werden. Bitte Aufgaben prüfen.", true)
		return
	_pending_export = payload
	var file_name := "%s-%s.fillpack.json" % [str(payload.get("pack_id", "fill")), str(payload.get("version", "1"))]
	if OS.has_feature("web"):
		_export_pack_web(payload, file_name)
		return
	if OS.get_name() == "Android":
		var downloads := OS.get_system_dir(OS.SYSTEM_DIR_DOWNLOADS)
		if not downloads.is_empty():
			var result := ContentPacks.save_pack_to(payload, downloads.path_join(file_name))
			if bool(result.get("ok", false)):
				_set_status("Gespeichert in Downloads: %s" % file_name, false)
				SFXManager.play_success()
				return
	_export_dialog.current_file = file_name
	_export_dialog.popup_centered_ratio(0.7)


func _on_export_path_selected(path: String) -> void:
	if _pending_export.is_empty():
		return
	var result := ContentPacks.save_pack_to(_pending_export, path)
	_set_status(str(result.get("message", "Export fehlgeschlagen.")), not bool(result.get("ok", false)))
	if bool(result.get("ok", false)):
		SFXManager.play_success()
	_pending_export = {}


func _export_pack_web(payload: Dictionary, file_name: String) -> void:
	var text := JSON.stringify(payload, "\t", false)
	var target := "user://exports/" + file_name
	ContentPacks.save_pack_to(payload, target)
	var encoded := Marshalls.raw_to_base64(text.to_utf8_buffer())
	var js := "const b=atob('%s');const a=new Uint8Array(b.length);for(let i=0;i<b.length;i++)a[i]=b.charCodeAt(i);const blob=new Blob([a],{type:'application/json'});const u=URL.createObjectURL(blob);const l=document.createElement('a');l.href=u;l.download='%s';document.body.appendChild(l);l.click();l.remove();setTimeout(()=>URL.revokeObjectURL(u),2000);" % [encoded, file_name]
	JavaScriptBridge.eval(js)
	_set_status("Download gestartet: %s" % file_name, false)
	SFXManager.play_success()


func _build_editor_body() -> void:
	_build_preview_panel(_editor_root)
	var scroll := TouchScrollContainer.new()
	scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_editor_root.add_child(scroll)
	var content := VBoxContainer.new()
	content.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	content.add_theme_constant_override("separation", 8)
	scroll.add_child(content)
	var task_header := HBoxContainer.new()
	task_header.add_theme_constant_override("separation", 8)
	content.add_child(task_header)
	_task_list_title = Label.new()
	_task_list_title.text = "Aufgaben"
	_task_list_title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	FillTheme.style_title(_task_list_title, 18, FillTheme.TEAL_DEEP)
	task_header.add_child(_task_list_title)
	var add_task := Button.new()
	add_task.text = "+ Neue Aufgabe"
	add_task.custom_minimum_size = Vector2(170, 42)
	add_task.focus_mode = Control.FOCUS_ALL
	add_task.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	FillTheme.apply_button_skin(add_task, FillTheme.YELLOW, FillTheme.TEAL_DEEP, 16)
	FillTheme.style_button_text(add_task, 15, FillTheme.TEAL_DEEP)
	add_task.pressed.connect(_on_new_task_pressed)
	task_header.add_child(add_task)
	_task_list = VBoxContainer.new()
	_task_list.add_theme_constant_override("separation", 6)
	content.add_child(_task_list)
	_task_editor = PanelContainer.new()
	_task_editor.visible = false
	_task_editor.add_theme_stylebox_override("panel", FillTheme.rounded_style(Color("#F4F8F9"), 18, 14, 10))
	content.add_child(_task_editor)
	_build_task_editor(_task_editor)
	_status_label = Label.new()
	_status_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	FillTheme.style_label(_status_label, 13, FillTheme.MUTED, false)
	_editor_root.add_child(_status_label)


func _build_preview_panel(parent: Container) -> void:
	_preview_panel = TaskPreviewPanel.new()
	_preview_panel.hide_requested.connect(_on_preview_hide_pressed)
	parent.add_child(_preview_panel)
	_preview_timer = Timer.new()
	_preview_timer.wait_time = 0.35
	_preview_timer.autostart = true
	_preview_timer.timeout.connect(_on_preview_timer)
	add_child(_preview_timer)
	_preview_panel.show_placeholder()


func _invalidate_preview() -> void:
	if _preview_panel != null:
		_preview_panel.invalidate()


func _build_task_editor(panel: PanelContainer) -> void:
	_form_editor = TaskFormEditor.new()
	_form_editor.build(self)
	panel.add_child(_form_editor)


func _input_focus_style(radius: int) -> StyleBoxFlat:
	var style := FillTheme.rounded_style(FillTheme.WHITE, radius, 14, 8)
	style.border_color = FillTheme.TEAL_STRONG
	style.border_width_left = 2
	style.border_width_right = 2
	style.border_width_top = 2
	style.border_width_bottom = 2
	return style








func _make_small_button(text: String, color: Color, text_color: Color) -> Button:
	var button := Button.new()
	button.text = text
	button.custom_minimum_size = Vector2(86, 34)
	button.focus_mode = Control.FOCUS_ALL
	button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	FillTheme.apply_button_skin(button, color, text_color, 12)
	FillTheme.style_button_text(button, 13, text_color)
	return button








































































































func _tokens_to_sentence(tokens: Array) -> String:
	return TaskAnswerCalculator.tokens_to_sentence(tokens)


func _sentence_to_tokens(sentence: String) -> Array:
	return TaskAnswerCalculator.sentence_to_tokens(sentence)


## Liest die Korrektur aus fix_answer oder rückwärtskompatibel aus answer
## ("<index>:<korrektur>"). So funktionieren auch ältere Aufgaben ohne
## separates fix_answer-Feld.
func _spot_fix_answer(task: Dictionary) -> String:
	return TaskAnswerCalculator.spot_fix_answer(task)


## Interne spot_error-Antworten sind 0-basiert ("3:Fehler"). Für die
## Anzeige im Generator und im Dropdown zählen Wörter ab 1 ("4:Fehler").
func _spot_answer_display(answer: String) -> String:
	return TaskAnswerCalculator.spot_answer_display(answer)










func _rebuild_subject_option() -> void:
	_suppress_filter_signal = true
	var current_subject := _subject_id
	_subject_option.clear()
	var selected_index := 0
	var index := 0
	for subject in SubjectRegistry.get_subjects():
		var subject_id := str(subject.get("id", ""))
		if not TaskLibrary.is_supported_subject(subject_id):
			continue
		var display := FillTheme.subject_display_name(subject_id, str(subject.get("display_name", subject_id)))
		_subject_option.add_item("%s (%s)" % [display, subject_id])
		_subject_option.set_item_metadata(index, subject_id)
		if subject_id == current_subject:
			selected_index = index
		index += 1
	if _subject_option.item_count == 0:
		_subject_option.add_item("Deutsch")
		_subject_option.set_item_metadata(0, "fill_deutsch")
		selected_index = 0
	_subject_option.select(selected_index)
	_subject_id = str(_subject_option.get_item_metadata(selected_index))
	_suppress_filter_signal = false


func _rebuild_grade_option() -> void:
	_suppress_filter_signal = true
	var supported: Array = []
	if SubjectRegistry.has_subject(_subject_id):
		supported = SubjectRegistry.get_subject(_subject_id).get("grades", [])
	if not (supported is Array) or (supported as Array).is_empty():
		supported = [0, 1, 2, 3, 4]
	var current_grade := _grade
	_grade_option.clear()
	var selected_index := 0
	var index := 0
	for raw_grade in supported:
		var grade := int(raw_grade)
		_grade_option.add_item(GRADE_LABELS[clampi(grade, 0, 4)])
		_grade_option.set_item_metadata(index, grade)
		if grade == current_grade:
			selected_index = index
		index += 1
	_grade_option.select(selected_index)
	_grade = int(_grade_option.get_item_metadata(selected_index))
	_suppress_filter_signal = false


func _on_subject_selected(_index: int) -> void:
	if _suppress_filter_signal:
		return
	_persist_before_filter_change()
	_subject_id = str(_subject_option.get_item_metadata(_subject_option.selected))
	_rebuild_grade_option()
	_refresh_collection_list()
	_show_empty_state()


func _on_grade_selected(_index: int) -> void:
	if _suppress_filter_signal:
		return
	_persist_before_filter_change()
	_grade = int(_grade_option.get_item_metadata(_grade_option.selected))
	_refresh_collection_list()
	_show_empty_state()


func _persist_before_filter_change() -> void:
	if _collection.is_empty():
		return
	if _collection_dirty or not _collection_path.is_empty():
		if not _collection.get("tasks", []).is_empty():
			_persist_collection(true)


func _refresh_collection_list() -> void:
	if _collection_browser == null:
		return
	_collection_browser.refresh(
		_subject_id,
		_grade,
		_subject_display(),
		GRADE_LABELS[clampi(_grade, 0, 4)],
		_collection_path
	)


func _update_collection_button_styles() -> void:
	if _collection_browser != null:
		_collection_browser.update_styles(_collection_path)


func _show_empty_state() -> void:
	_collection = {}
	_collection_path = ""
	_collection_dirty = false
	_editor_root.visible = false
	_empty_state.visible = true
	_close_task_editor()
	_update_collection_button_styles()


func _show_editor() -> void:
	_empty_state.visible = false
	_editor_root.visible = true


func _on_collection_selected(path: String) -> void:
	SFXManager.play_click()
	if _collection_path == path:
		return
	if not _collection.is_empty() and _collection_dirty and not _collection.get("tasks", []).is_empty():
		_persist_collection(true)
	var payload := CollectionStore.load_collection(path)
	if payload.is_empty():
		_set_status("Sammlung konnte nicht gelesen werden.", true)
		return
	var section := CollectionStore.first_section(payload)
	if section.is_empty():
		_set_status("Sammlung enthält keinen Abschnitt.", true)
		return
	_collection = section
	_collection_path = path
	_collection_subject = str(payload.get("subject", _subject_id))
	_collection_grade = int(payload.get("grade", _grade))
	_collection_created_at = str(payload.get("created_at", ""))
	_collection_dirty = false
	_collection_title_edit.text = str(_collection.get("title", ""))
	_collection_instruction_edit.text = str(_collection.get("instruction", ""))
	_show_editor()
	_refresh_task_list()
	_close_task_editor()
	_set_status("Sammlung geladen.", false)
	_update_collection_button_styles()


func _on_new_collection_pressed() -> void:
	SFXManager.play_click()
	if not _collection.is_empty() and _collection_dirty and not _collection.get("tasks", []).is_empty():
		_persist_collection(true)
	_collection_subject = _subject_id
	_collection_grade = _grade
	_collection_path = ""
	_collection_created_at = Time.get_datetime_string_from_system(true)
	_collection = CollectionStore.create_collection(_collection_subject, _collection_grade)
	_collection_dirty = true
	_collection_title_edit.text = str(_collection.get("title", ""))
	_collection_instruction_edit.text = ""
	_show_editor()
	_refresh_task_list()
	_close_task_editor()
	_set_status("Neue Sammlung angelegt. Aufgabe hinzufügen und danach speichern.", false)
	_update_collection_button_styles()
	_collection_title_edit.grab_focus()
	_collection_title_edit.select_all()


func _on_save_collection_pressed() -> void:
	SFXManager.play_click()
	_persist_collection(false)


func _on_collection_meta_changed(_text: String) -> void:
	if not _collection.is_empty():
		_collection_dirty = true


func _persist_collection(silent: bool) -> bool:
	if _collection.is_empty():
		return false
	var result := CollectionStore.save_collection(
		_collection,
		_collection_subject,
		_collection_grade,
		_collection_path,
		_collection_title_edit.text,
		_collection_instruction_edit.text,
		_collection_created_at
	)
	if not bool(result.get("ok", false)):
		_set_status(str(result.get("message", "Speichern fehlgeschlagen.")), true)
		return false
	_collection_path = str(result.get("path", _collection_path))
	_collection_dirty = false
	_refresh_collection_list()
	_update_collection_button_styles()
	_set_status(str(result.get("message", "Sammlung gespeichert.")), false)
	if not silent:
		SFXManager.play_success()
	return true


func _on_play_collection_pressed() -> void:
	SFXManager.play_click()
	if _collection.is_empty():
		_set_status("Bitte zuerst eine Sammlung anlegen.", true)
		return
	if _collection_path.is_empty() or _collection_dirty:
		if not _persist_collection(true):
			return
	var payload := CollectionStore.load_collection(_collection_path)
	if payload.is_empty():
		_set_status("Die Sammlung konnte nicht geladen werden.", true)
		return
	var entry := CollectionStore.build_launch_entry(payload, _collection_path, _collection_subject, _collection_grade)
	if entry.is_empty():
		_set_status("Die Sammlung enthält keinen Abschnitt.", true)
		return
	if not LessonLaunchManager.start_lesson(entry):
		_set_status("Die Lektion konnte nicht gestartet werden.", true)


func _on_delete_collection_pressed() -> void:
	SFXManager.play_click()
	if _collection_path.is_empty():
		_show_empty_state()
		return
	_show_confirm(
		"Sammlung löschen?",
		"Die Sammlung mit allen Aufgaben wird endgültig gelöscht.",
		"Sammlung löschen",
		FillTheme.ERROR,
		_delete_current_collection
	)


func _delete_current_collection() -> void:
	if _collection_path.is_empty():
		_show_empty_state()
		return
	if CollectionStore.delete_collection(_collection_path):
		SFXManager.play_success()
		_show_empty_state()
		_refresh_collection_list()
	else:
		_set_status("Sammlung konnte nicht gelöscht werden.", true)


func _refresh_task_list() -> void:
	for child in _task_list.get_children():
		_task_list.remove_child(child)
		child.queue_free()
	var tasks: Variant = _collection.get("tasks", [])
	var count := 0
	if tasks is Array:
		count = (tasks as Array).size()
	_task_list_title.text = "Aufgaben (%d)" % count
	if tasks is Array:
		for index in (tasks as Array).size():
			var task: Dictionary = (tasks as Array)[index] as Dictionary
			_task_list.add_child(_make_task_row(task, index))
	if count == 0:
		var empty := Label.new()
		empty.text = "Noch keine Aufgabe. Tippe auf „+ Neue Aufgabe“."
		FillTheme.style_label(empty, 14, FillTheme.MUTED, false)
		_task_list.add_child(empty)


func _make_task_row(task: Dictionary, index: int) -> Control:
	var panel := PanelContainer.new()
	panel.add_theme_stylebox_override("panel", FillTheme.rounded_style(FillTheme.WHITE, 14, 10, 6))
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 6)
	panel.add_child(row)
	var text_box := VBoxContainer.new()
	text_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	text_box.add_theme_constant_override("separation", 0)
	row.add_child(text_box)
	var type_label := Label.new()
	type_label.text = "%d · %s" % [index + 1, _type_label(str(task.get("type", "choice")))]
	FillTheme.style_label(type_label, 12, FillTheme.MUTED, true)
	text_box.add_child(type_label)
	var prompt_label := Label.new()
	var prompt := str(task.get("prompt", "")).strip_edges()
	prompt_label.text = prompt if not prompt.is_empty() else "(ohne Aufgabentext)"
	prompt_label.clip_text = true
	prompt_label.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	FillTheme.style_label(prompt_label, 14, FillTheme.INK, false)
	text_box.add_child(prompt_label)
	var edit := _make_small_button("Bearbeiten", FillTheme.TEAL_STRONG, FillTheme.WHITE)
	edit.pressed.connect(_on_edit_task_pressed.bind(index))
	row.add_child(edit)
	var duplicate := _make_small_button("Kopie", Color("#E4E9EC"), FillTheme.INK)
	duplicate.pressed.connect(_on_duplicate_task_pressed.bind(index))
	row.add_child(duplicate)
	var delete := _make_small_button("Löschen", FillTheme.ERROR, FillTheme.WHITE)
	delete.pressed.connect(_on_delete_task_pressed.bind(index))
	row.add_child(delete)
	return panel


func _on_new_task_pressed() -> void:
	SFXManager.play_click()
	if _collection.is_empty():
		return
	_editing_task_index = -1
	_draft = _default_task(_first_available_type())
	_show_task_editor("Neue Aufgabe")
	_fill_task_form()


func _on_edit_task_pressed(index: int) -> void:
	SFXManager.play_click()
	var tasks: Variant = _collection.get("tasks", [])
	if not (tasks is Array) or index < 0 or index >= (tasks as Array).size():
		return
	var task := (tasks as Array)[index] as Dictionary
	if str(task.get("type", "")).to_lower() == "wimmel":
		_open_wimmel_editor_for_task(task)
		return
	_editing_task_index = index
	_draft = task.duplicate(true)
	_show_task_editor("Aufgabe bearbeiten")
	_fill_task_form()


func _open_wimmel_editor_for_task(task: Dictionary) -> void:
	if is_instance_valid(_wimmel_editor_overlay):
		return
	var overlay := WIMMEL_EDITOR_SCENE.instantiate() as WimmelEditorView
	if overlay == null:
		_set_status("Die Wimmel-Werkstatt konnte nicht geöffnet werden.", true)
		return
	add_child(overlay)
	overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	overlay.z_index = 320
	overlay.closed.connect(_on_wimmel_editor_closed)
	overlay.setup_existing(
		task,
		_subject_id,
		_grade,
		_collection_path,
		str(_collection.get("id", "")),
		str(_collection.get("title", ""))
	)
	_wimmel_editor_overlay = overlay


func _on_wimmel_editor_closed() -> void:
	if is_instance_valid(_wimmel_editor_overlay):
		_wimmel_editor_overlay.queue_free()
	_wimmel_editor_overlay = null
	if _collection_path.is_empty():
		return
	var payload := TaskLibrary.get_collection(_collection_path)
	var sections_value: Variant = payload.get("sections", [])
	if sections_value is Array and not (sections_value as Array).is_empty():
		_collection = ((sections_value as Array)[0] as Dictionary).duplicate(true)
		_refresh_task_list()


func _on_duplicate_task_pressed(index: int) -> void:
	SFXManager.play_click()
	if not CollectionStore.duplicate_task(_collection, index):
		return
	_collection_dirty = true
	if not _collection_path.is_empty():
		_persist_collection(true)
	_refresh_task_list()
	_refresh_collection_list()
	_set_status("Aufgabe dupliziert.", false)


func _on_delete_task_pressed(index: int) -> void:
	SFXManager.play_click()
	_show_confirm(
		"Aufgabe löschen?",
		"Die Aufgabe wird aus der Sammlung entfernt. Wenn es die letzte Aufgabe ist, wird auch die Sammlung gelöscht.",
		"Aufgabe löschen",
		FillTheme.ERROR,
		_delete_task_at.bind(index)
	)


func _delete_task_at(index: int) -> void:
	var tasks: Variant = _collection.get("tasks", [])
	if not (tasks is Array) or index < 0 or index >= (tasks as Array).size():
		return
	var task: Dictionary = (tasks as Array)[index] as Dictionary
	var wimmel_image := str(task.get("scene_image", "")) if str(task.get("type", "")).to_lower() == "wimmel" else ""
	if not _collection_path.is_empty():
		var task_id := str(task.get("id", ""))
		var result := TaskLibrary.delete_task(_collection_path, task_id)
		if not bool(result.get("ok", false)):
			_set_status(str(result.get("message", "Löschen fehlgeschlagen.")), true)
			return
		if not wimmel_image.is_empty():
			WimmelStore.delete_asset_if_unused(wimmel_image)
		if bool(result.get("deleted_collection", false)):
			SFXManager.play_success()
			_show_empty_state()
			_refresh_collection_list()
			_set_status(str(result.get("message", "Sammlung gelöscht.")), false)
			return
	(tasks as Array).remove_at(index)
	_collection["tasks"] = tasks
	_collection_dirty = true
	if not _collection_path.is_empty():
		_persist_collection(true)
	else:
		_refresh_task_list()
		_refresh_collection_list()
	if _editing_task_index == index:
		_close_task_editor()
	elif _editing_task_index > index:
		_editing_task_index -= 1
	SFXManager.play_success()
	_set_status("Aufgabe gelöscht.", false)


func _show_task_editor(title: String) -> void:
	_task_editor_title.text = title
	_task_editor.visible = true
	_task_editor.modulate.a = 0.0
	_invalidate_preview()
	_refresh_preview()
	var tween := create_tween()
	tween.tween_property(_task_editor, "modulate:a", 1.0, 0.12)


func _close_task_editor() -> void:
	if is_instance_valid(_task_preview):
		_task_preview.queue_free()
	_task_preview = null
	_task_editor.visible = false
	_editing_task_index = -1
	if _prompt_image_edit != null:
		_prompt_image_edit.set_block_signals(true)
		_prompt_image_edit.text = ""
		_prompt_image_edit.set_block_signals(false)
	if _prompt_image_preview != null:
		_update_texture_preview(_prompt_image_preview, "")
	_draft = {}
	_show_preview_placeholder()


func _on_preview_toggled(pressed: bool) -> void:
	if _preview_panel != null:
		_preview_panel.visible = pressed
	if pressed:
		_invalidate_preview()
		_refresh_preview()


func _on_preview_hide_pressed() -> void:
	if _preview_toggle != null:
		_preview_toggle.button_pressed = false
	else:
		_on_preview_toggled(false)


func _on_preview_timer() -> void:
	if _preview_panel == null or not _preview_panel.visible:
		return
	if _task_editor == null or not _task_editor.visible:
		return
	_refresh_preview()


func _clear_preview() -> void:
	if _preview_panel != null:
		_preview_panel.clear()


func _show_preview_placeholder() -> void:
	if _preview_panel != null:
		_preview_panel.show_placeholder()


func _refresh_preview() -> void:
	if _preview_panel == null or _preview_host == null:
		return
	if _task_editor == null or not _task_editor.visible:
		_preview_panel.show_placeholder()
		return
	var task := _collect_current_task()
	_preview_panel.refresh(task, _form_error, _subject_id)


## Liefert die Merksätze eines Lernkarten-Quiz aus info_items oder ersatzweise
## aus dem mehrzeiligen info-Feld (auch für ältere Aufgaben).
func _learn_quiz_facts(task: Dictionary) -> Array[String]:
	return TaskDefaults.learn_quiz_facts(task)


























func _puzzle_equation_tokens(task: Dictionary) -> Array[String]:
	return TaskAnswerCalculator.puzzle_equation_tokens(task)


func _split_equation_text(text: String) -> Array[String]:
	return TaskAnswerCalculator.split_equation_text(text)










func _available_types(include_type: String = "") -> Array[String]:
	return TaskDefaults.available_types(_subject_id, include_type)


func _first_available_type() -> String:
	return TaskDefaults.first_available_type(_subject_id)


func _type_label(type_id: String) -> String:
	return TaskDefaults.type_label(type_id)


func _type_fields(type_id: String) -> Array:
	return TaskDefaults.type_fields(type_id)


func _default_task(type_id: String, common: Dictionary = {}) -> Dictionary:
	return TaskDefaults.default_task(type_id, common)


func _make_size_tap_items(shape: String, target: String, count: int, image_path: String = "") -> Array:
	return TaskAnswerCalculator.make_size_tap_items(shape, target, count, image_path)


func _size_tap_extreme_index(items: Array, shape: String, target: String) -> int:
	return TaskAnswerCalculator.size_tap_extreme_index(items, shape, target)


func _size_tap_answer(task: Dictionary) -> String:
	return TaskAnswerCalculator.size_tap_answer(task)


func _size_tap_hit_rect(item: Dictionary, shape: String) -> Rect2:
	return TaskAnswerCalculator.size_tap_hit_rect(item, shape)


func _validate_size_tap_task(task: Dictionary) -> String:
	return TaskValidator.validate_size_tap(task)


func _empty_for_kind(kind: String) -> Variant:
	return TaskDefaults.empty_for_kind(kind)


func _deep_copy(value: Variant) -> Variant:
	return TaskDefaults.deep_copy(value)


















































































func _on_auto_answer_pressed() -> void:
	var current := _collect_current_task()
	if current.is_empty():
		_set_status(_form_error, true)
		return
	if str(current.get("type", "")) == "puzzle":
		var kind := str(current.get("puzzle_kind", ""))
		var choices_value: Variant = current.get("choices", [])
		var no_choices := not (choices_value is Array) or (choices_value as Array).is_empty()
		if kind == "clock_read" and no_choices:
			_fill_clock_choices(int(current.get("clock_hour", 3)), int(current.get("clock_minute", 0)))
			_refresh_preview()
			return
		if kind == "sound_picture" and no_choices:
			var animal_id := str(current.get("animal", "")).strip_edges()
			if not animal_id.is_empty():
				_draft["puzzle_kind"] = "sound_picture"
				_fill_animal_choices(animal_id)
				_refresh_preview()
				return
	var answer := _compute_answer(current)
	if answer.is_empty():
		_set_status("Für diesen Typ kann die Antwort nicht automatisch berechnet werden. Bitte oben eintragen.", true)
		return
	var display_answer := _spot_answer_display(answer) if str(current.get("type", "")) == "spot_error" else answer
	_task_answer_edit.text = display_answer
	_draft["answer"] = answer
	SFXManager.play_success()
	_set_status("Antwort berechnet: %s" % display_answer, false)


func _compute_puzzle_answer(task: Dictionary) -> String:
	return TaskAnswerCalculator.compute_puzzle_answer(task, _subject_id)


func _parse_puzzle_equation(tokens: Array[String]) -> Variant:
	return TaskAnswerCalculator.parse_puzzle_equation(tokens)


func _compute_answer(task: Dictionary) -> String:
	return TaskAnswerCalculator.compute_answer(task, _subject_id)




func _on_test_task_pressed() -> void:
	SFXManager.play_click()
	if is_instance_valid(_task_preview):
		return
	var task := _collect_current_task()
	if task.is_empty():
		_set_status(_form_error if not _form_error.is_empty() else "Die Aufgabe konnte nicht gelesen werden.", true)
		return
	var type_id := str(task.get("type", "choice"))
	if type_id == "code":
		_set_status("Programmieraufgaben bitte nach dem Speichern über „Starten“ testen.", true)
		return
	var answer := str(task.get("answer", "")).strip_edges()
	if answer.is_empty():
		answer = _compute_answer(task)
		if not answer.is_empty():
			task["answer"] = answer
			_task_answer_edit.text = _spot_answer_display(answer) if type_id == "spot_error" else answer
	if answer.is_empty():
		_set_status("Bitte zuerst eine Lösung eintragen oder berechnen lassen.", true)
		return
	var validation_error := _validate_task(task)
	if not validation_error.is_empty():
		_set_status(validation_error, true)
		return
	var subject := SubjectRegistry.get_subject(_subject_id)
	if subject.is_empty():
		_set_status("Das Fach konnte nicht geladen werden.", true)
		return
	_task_preview = TASK_PREVIEW_SCENE.instantiate() as TaskPreviewOverlay
	if _task_preview == null:
		_set_status("Der Testmodus konnte nicht geöffnet werden.", true)
		return
	add_child(_task_preview)
	_task_preview.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_task_preview.z_index = 250
	_task_preview.closed.connect(_on_test_preview_closed)
	_task_preview.setup(subject, task)
	_set_status("Testmodus geöffnet. Zurück mit ←.", false)


func _on_test_preview_closed() -> void:
	_task_preview = null
	_set_status("Test beendet. Du bist wieder im Bearbeiten-Fenster.", false)


func _on_save_task_pressed() -> void:
	SFXManager.play_click()
	_form_error = ""
	var task := _collect_current_task()
	if task.is_empty():
		_set_status(_form_error if not _form_error.is_empty() else "Die Aufgabe konnte nicht gelesen werden.", true)
		return
	if str(task.get("prompt", "")).strip_edges().is_empty():
		_set_status("Bitte einen Aufgabentext eintragen.", true)
		return
	var type_id := str(task.get("type", "choice"))
	var answer := str(task.get("answer", "")).strip_edges()
	if answer.is_empty():
		answer = _compute_answer(task)
		if not answer.is_empty():
			_task_answer_edit.text = _spot_answer_display(answer) if type_id == "spot_error" else answer
			task["answer"] = answer
	if answer.is_empty() and type_id != "code":
		_set_status("Bitte eine richtige Antwort eintragen oder berechnen lassen.", true)
		return
	if type_id == "code":
		var start: Variant = task.get("start", null)
		var goal: Variant = task.get("goal", null)
		if not (start is Dictionary) or not (goal is Dictionary):
			_set_status("Bitte Start- und Zielfeld auswählen.", true)
			return
	var validation_error := _validate_task(task)
	if not validation_error.is_empty():
		_set_status(validation_error, true)
		return
	var tasks: Array = []
	var raw_tasks: Variant = _collection.get("tasks", [])
	if raw_tasks is Array:
		tasks = raw_tasks as Array
	if _editing_task_index >= 0 and _editing_task_index < tasks.size():
		var old_task: Dictionary = tasks[_editing_task_index] as Dictionary
		task["id"] = str(old_task.get("id", ""))
		if task["id"].is_empty():
			task["id"] = TaskLibrary.make_task_id(str(_collection.get("id", "")), tasks)
		tasks[_editing_task_index] = task
	else:
		task["id"] = TaskLibrary.make_task_id(str(_collection.get("id", "")), tasks)
		tasks.append(task)
	_collection["tasks"] = tasks
	_collection_dirty = true
	_close_task_editor()
	_refresh_task_list()
	if not _collection_path.is_empty():
		_persist_collection(true)
	else:
		_refresh_collection_list()
	_set_status("Aufgabe übernommen. %s" % ("Sammlung aktualisiert." if not _collection_path.is_empty() else "Jetzt die Sammlung speichern."), false)
	SFXManager.play_success()


func _validate_task(task: Dictionary) -> String:
	return TaskValidator.validate(task)


func _open_asset_picker(mode: String, target: Dictionary) -> void:
	SFXManager.play_click()
	if is_instance_valid(_asset_picker):
		_asset_picker.queue_free()
	_asset_target = target
	var picker := ASSET_PICKER_SCENE.instantiate() as AssetPicker
	if picker == null:
		return
	add_child(picker)
	picker.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	picker.z_index = 240
	picker.asset_selected.connect(_on_asset_selected)
	picker.cancelled.connect(_on_asset_picker_cancelled)
	picker.open(mode)
	_asset_picker = picker






func _on_asset_selected(path: String) -> void:
	var target := _asset_target.duplicate()
	_asset_target = {}
	_asset_picker = null
	match str(target.get("kind", "")):
		"prompt_image":
			_prompt_image_edit.text = path
			_update_texture_preview(_prompt_image_preview, path)
			if _draft is Dictionary:
				_draft["prompt_image"] = path.strip_edges()
			_invalidate_preview()
			_refresh_preview()
		"dynamic":
			var key := str(target.get("key", ""))
			var controls: Dictionary = _asset_controls.get(key, {})
			var path_edit := controls.get("path") as LineEdit
			if path_edit != null:
				path_edit.text = path
			_update_texture_preview(controls.get("preview") as TextureRect, path)
		"choice":
			var index := int(target.get("index", -1))
			if index >= 0 and index < _choice_rows.size():
				var image_edit := _choice_rows[index].get("image") as LineEdit
				if image_edit != null:
					image_edit.text = path
				_update_texture_preview(_choice_rows[index].get("preview") as TextureRect, path)
		"pair":
			var index := int(target.get("index", -1))
			if index >= 0 and index < _pair_rows.size():
				var image_edit := _pair_rows[index].get("image") as LineEdit
				if image_edit != null:
					image_edit.text = path
				_update_texture_preview(_pair_rows[index].get("preview") as TextureRect, path)
		"sort_tile":
			var index := int(target.get("index", -1))
			if index >= 0 and index < _sort_tile_rows.size():
				var image_edit := _sort_tile_rows[index].get("image") as LineEdit
				if image_edit != null:
					image_edit.text = path
				_update_texture_preview(_sort_tile_rows[index].get("preview") as TextureRect, path)
		"scene_item":
			var index := int(target.get("index", -1))
			if index >= 0 and index < _scene_item_rows.size():
				var image_edit := _scene_item_rows[index].get("image") as LineEdit
				if image_edit != null:
					image_edit.text = path
				_update_texture_preview(_scene_item_rows[index].get("preview") as TextureRect, path)
		"story_card":
			var index := int(target.get("index", -1))
			if index >= 0 and index < _story_card_rows.size():
				var image_edit := _story_card_rows[index].get("image") as LineEdit
				if image_edit != null:
					image_edit.text = path
				_update_texture_preview(_story_card_rows[index].get("preview") as TextureRect, path)


func _on_asset_picker_cancelled() -> void:
	_asset_picker = null
	_asset_target = {}


func _show_confirm(title: String, message: String, confirm_text: String, accent: Color, action: Callable) -> void:
	var overlay := Control.new()
	overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	overlay.mouse_filter = Control.MOUSE_FILTER_STOP
	overlay.z_index = 230
	add_child(overlay)
	var dim := ColorRect.new()
	dim.color = Color(0.03, 0.10, 0.12, 0.66)
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	dim.mouse_filter = Control.MOUSE_FILTER_STOP
	overlay.add_child(dim)
	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	overlay.add_child(center)
	var panel := PanelContainer.new()
	panel.custom_minimum_size = Vector2(560, 0)
	panel.add_theme_stylebox_override("panel", FillTheme.card_style())
	center.add_child(panel)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 12)
	panel.add_child(box)
	var title_label := Label.new()
	title_label.text = title
	title_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	FillTheme.style_title(title_label, 24, FillTheme.TEAL_DEEP)
	box.add_child(title_label)
	var message_label := Label.new()
	message_label.text = message
	message_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	message_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	FillTheme.style_label(message_label, 16, FillTheme.MUTED, false)
	box.add_child(message_label)
	var buttons := HBoxContainer.new()
	buttons.alignment = BoxContainer.ALIGNMENT_END
	buttons.add_theme_constant_override("separation", 8)
	box.add_child(buttons)
	var cancel := Button.new()
	cancel.text = "Abbrechen"
	cancel.custom_minimum_size = Vector2(140, 46)
	cancel.focus_mode = Control.FOCUS_ALL
	cancel.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	FillTheme.apply_button_skin(cancel, Color("#E4E9EC"), FillTheme.INK, 16)
	FillTheme.style_button_text(cancel, 16, FillTheme.INK)
	cancel.pressed.connect(func() -> void: overlay.queue_free())
	buttons.add_child(cancel)
	var confirm := Button.new()
	confirm.text = confirm_text
	confirm.custom_minimum_size = Vector2(210, 46)
	confirm.focus_mode = Control.FOCUS_ALL
	confirm.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	FillTheme.apply_button_skin(confirm, accent, FillTheme.WHITE, 16)
	FillTheme.style_button_text(confirm, 16, FillTheme.WHITE)
	confirm.pressed.connect(func() -> void:
		overlay.queue_free()
		SFXManager.play_click()
		action.call()
	)
	buttons.add_child(confirm)


func _set_status(message: String, is_error: bool) -> void:
	if _status_label == null:
		return
	_status_label.text = message
	_status_label.add_theme_color_override("font_color", FillTheme.ERROR if is_error else FillTheme.MUTED)


func _subject_display() -> String:
	return FillTheme.subject_display_name(_subject_id, _subject_id)


func _items_to_lines(value: Variant) -> String:
	if value is Array:
		var lines: Array[String] = []
		for item in value:
			lines.append(str(item))
		return "\n".join(lines)
	return str(value)


func _items_to_csv(value: Variant) -> String:
	if value is Array:
		var parts: Array[String] = []
		for item in value:
			parts.append(str(item))
		return ", ".join(parts)
	return str(value)


func _on_back_pressed() -> void:
	SFXManager.play_click()
	if not _collection.is_empty() and _collection_dirty and not _collection.get("tasks", []).is_empty():
		_persist_collection(true)
	back_requested.emit()


func _fill_task_form() -> void:
	_form_editor._fill_task_form()


func _on_task_type_selected(_index: int) -> void:
	_form_editor._on_task_type_selected(_index)


func _collect_current_task() -> Dictionary:
	return _form_editor._collect_current_task()


func _collect_coins(key: String) -> Array:
	return _form_editor._collect_coins(key)


func _collect_spot_error() -> Dictionary:
	return _form_editor._collect_spot_error()


func _format_coin_label(cents: int) -> String:
	return _form_editor._format_coin_label(cents)


func _format_euro_cents(cents: int) -> String:
	return _form_editor._format_euro_cents(cents)


func _parse_euro_cents(text: String) -> int:
	return _form_editor._parse_euro_cents(text)


func _on_color_choice_correct_toggled(pressed: bool, row_index: int) -> void:
	_form_editor._on_color_choice_correct_toggled(pressed, row_index)


func _on_clear_prompt_image_pressed() -> void:
	_form_editor._on_clear_prompt_image_pressed()


func _refresh_spot_wrong_options() -> void:
	_form_editor._refresh_spot_wrong_options()


func _selected_type() -> String:
	return _form_editor._selected_type()


func _fill_clock_choices(hour: int, minute: int) -> void:
	_form_editor._fill_clock_choices(hour, minute)


func _fill_animal_choices(animal_id: String) -> void:
	_form_editor._fill_animal_choices(animal_id)


func _rebuild_type_fields() -> void:
	_form_editor._rebuild_type_fields()


func _update_texture_preview(preview: TextureRect, path: String) -> void:
	_form_editor._update_texture_preview(preview, path)
