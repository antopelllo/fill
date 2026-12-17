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
var _filter_hint: Label
var _collection_list: VBoxContainer
var _empty_state: VBoxContainer
var _editor_root: VBoxContainer
var _collection_title_edit: LineEdit
var _collection_instruction_edit: LineEdit
var _task_list: VBoxContainer
var _task_list_title: Label
var _task_editor: PanelContainer
var _task_editor_title: Label
var _task_type_option: OptionButton
var _task_prompt_edit: TextEdit
var _task_spoken_edit: LineEdit
var _task_hint_edit: LineEdit
var _task_passage_edit: TextEdit
var _prompt_image_edit: LineEdit
var _prompt_image_preview: TextureRect
var _task_answer_edit: LineEdit
var _task_scratchpad_check: CheckBox
var _task_case_check: CheckBox
var _task_shuffle_check: CheckBox
var _type_fields_host: VBoxContainer
var _optional_toggle: CheckButton
var _optional_box: VBoxContainer
var _advanced_edit: TextEdit
var _advanced_toggle: CheckButton
var _advanced_box: VBoxContainer
var _status_label: Label
var _save_collection_button: Button
var _export_pack_button: Button
var _delete_collection_button: Button
var _play_collection_button: Button
var _export_dialog: FileDialog
var _pending_export: Dictionary = {}
var _task_save_button: Button
var _task_cancel_button: Button
var _test_task_button: Button
var _task_preview: TaskPreviewOverlay
var _asset_picker: AssetPicker
var _wimmel_editor_overlay: Control
var _asset_target: Dictionary = {}

var _collection: Dictionary = {}
var _collection_path := ""
var _collection_subject := ""
var _collection_grade := 0
var _collection_created_at := ""
var _collection_dirty := false
var _editing_task_index := -1
var _draft: Dictionary = {}
var _type_ids: Array[String] = []
var _suppress_type_signal := false
var _suppress_filter_signal := false
var _collection_buttons: Dictionary = {}
var _field_controls: Dictionary = {}
var _asset_controls: Dictionary = {}
var _choice_rows: Array[Dictionary] = []
var _color_choice_rows: Array[Dictionary] = []
var _pair_rows: Array[Dictionary] = []
var _sort_bin_rows: Array[Dictionary] = []
var _sort_tile_rows: Array[Dictionary] = []
var _scene_item_rows: Array[Dictionary] = []
var _story_card_rows: Array[Dictionary] = []
var _story_question_rows: Array[Dictionary] = []
var _scenario_step_rows: Array[Dictionary] = []
var _criteria_rows: Array[Dictionary] = []
var _point_rows: Array[Dictionary] = []
var _spot_sentence_edit: LineEdit
var _spot_wrong_option: OptionButton
var _spot_correction_edit: LineEdit
var _spot_extra_fixes_edit: LineEdit
var _form_error := ""
var _preview_panel: PanelContainer
var _preview_host: VBoxContainer
var _preview_solution: Label
var _preview_toggle: CheckButton
var _preview_timer: Timer
var _preview_signature := ""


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
	var card := PanelContainer.new()
	card.custom_minimum_size = Vector2(330, 0)
	card.add_theme_stylebox_override("panel", FillTheme.card_style())
	main.add_child(card)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 8)
	card.add_child(box)
	var title := Label.new()
	title.text = "Eigene Aufgabensammlungen"
	FillTheme.style_title(title, 21, FillTheme.TEAL_DEEP)
	box.add_child(title)
	_filter_hint = Label.new()
	_filter_hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	FillTheme.style_label(_filter_hint, 13, FillTheme.MUTED, false)
	box.add_child(_filter_hint)
	var scroll := TouchScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	box.add_child(scroll)
	_collection_list = VBoxContainer.new()
	_collection_list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_collection_list.add_theme_constant_override("separation", 6)
	scroll.add_child(_collection_list)
	var new_button := Button.new()
	new_button.text = "+ Neue Sammlung"
	new_button.custom_minimum_size = Vector2(0, 48)
	new_button.focus_mode = Control.FOCUS_ALL
	new_button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	new_button.tooltip_text = "Neue Aufgabensammlung für das gewählte Fach anlegen"
	FillTheme.apply_button_skin(new_button, FillTheme.TEAL_STRONG, FillTheme.WHITE, 18)
	FillTheme.style_button_text(new_button, 17, FillTheme.WHITE)
	new_button.pressed.connect(_on_new_collection_pressed)
	box.add_child(new_button)
	var hint := Label.new()
	hint.text = "Jede Sammlung wird gespeichert und dem Fach hinzugefügt."
	hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	FillTheme.style_label(hint, 12, FillTheme.MUTED, false)
	box.add_child(hint)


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
	_preview_panel = PanelContainer.new()
	_preview_panel.custom_minimum_size = Vector2(0, 320)
	_preview_panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_preview_panel.add_theme_stylebox_override("panel", FillTheme.rounded_style(Color("#EAF6F7"), 18, 10, 10))
	parent.add_child(_preview_panel)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 6)
	_preview_panel.add_child(box)
	var head := HBoxContainer.new()
	head.add_theme_constant_override("separation", 6)
	box.add_child(head)
	var title := Label.new()
	title.text = "Vorschau"
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	FillTheme.style_title(title, 18, FillTheme.TEAL_DEEP)
	head.add_child(title)
	var hide := _make_small_button("Ausblenden", Color("#DDF4F7"), FillTheme.TEAL_DEEP)
	hide.pressed.connect(_on_preview_hide_pressed)
	head.add_child(hide)
	var scroll := TouchScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	box.add_child(scroll)
	_preview_host = VBoxContainer.new()
	_preview_host.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_preview_host.add_theme_constant_override("separation", 6)
	scroll.add_child(_preview_host)
	_preview_solution = Label.new()
	_preview_solution.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	FillTheme.style_label(_preview_solution, 13, FillTheme.TEAL_DEEP, true)
	box.add_child(_preview_solution)
	_preview_timer = Timer.new()
	_preview_timer.wait_time = 0.35
	_preview_timer.autostart = true
	_preview_timer.timeout.connect(_on_preview_timer)
	add_child(_preview_timer)
	_show_preview_placeholder()


func _build_task_editor(panel: PanelContainer) -> void:
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 6)
	panel.add_child(box)
	_task_editor_title = Label.new()
	_task_editor_title.text = "Neue Aufgabe"
	FillTheme.style_title(_task_editor_title, 19, FillTheme.TEAL_DEEP)
	box.add_child(_task_editor_title)
	var type_row := HBoxContainer.new()
	type_row.add_theme_constant_override("separation", 8)
	box.add_child(type_row)
	var type_label := Label.new()
	type_label.text = "Art der Aufgabe"
	type_label.custom_minimum_size = Vector2(120, 0)
	type_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	FillTheme.style_label(type_label, 14, FillTheme.MUTED, true)
	type_row.add_child(type_label)
	_task_type_option = OptionButton.new()
	_task_type_option.custom_minimum_size = Vector2(0, 42)
	_task_type_option.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_task_type_option.focus_mode = Control.FOCUS_ALL
	_task_type_option.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	FillTheme.apply_button_skin(_task_type_option, FillTheme.WHITE, FillTheme.TEAL_DEEP, 14)
	FillTheme.style_button_text(_task_type_option, 15, FillTheme.TEAL_DEEP)
	_task_type_option.item_selected.connect(_on_task_type_selected)
	type_row.add_child(_task_type_option)
	_add_section_label(box, "Aufgabe / Frage")
	_task_prompt_edit = _make_text_edit(64)
	box.add_child(_task_prompt_edit)
	_type_fields_host = VBoxContainer.new()
	_type_fields_host.add_theme_constant_override("separation", 6)
	box.add_child(_type_fields_host)
	var answer_row := HBoxContainer.new()
	answer_row.add_theme_constant_override("separation", 6)
	box.add_child(answer_row)
	var answer_box := VBoxContainer.new()
	answer_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	answer_box.add_theme_constant_override("separation", 2)
	answer_row.add_child(answer_box)
	_add_section_label(answer_box, "Lösung / richtige Antwort")
	_task_answer_edit = _make_line_edit("Lösung")
	answer_box.add_child(_task_answer_edit)
	var auto_button := Button.new()
	auto_button.text = "Automatisch"
	auto_button.custom_minimum_size = Vector2(120, 40)
	auto_button.size_flags_vertical = Control.SIZE_SHRINK_END
	auto_button.tooltip_text = "Antwort aus den Feldern berechnen"
	auto_button.focus_mode = Control.FOCUS_ALL
	auto_button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	FillTheme.apply_button_skin(auto_button, Color("#DDF4F7"), FillTheme.TEAL_DEEP, 14)
	FillTheme.style_button_text(auto_button, 14, FillTheme.TEAL_DEEP)
	auto_button.pressed.connect(_on_auto_answer_pressed)
	answer_row.add_child(auto_button)
	_task_scratchpad_check = CheckBox.new()
	_task_scratchpad_check.name = "ScratchpadCheck"
	_task_scratchpad_check.text = "Notizblatt anbieten (Kästchenpapier zum Rechnen)"
	_task_scratchpad_check.tooltip_text = "Öffnet im Kinderbereich ein Vollbild-Notizblatt mit Karo-Raster, Stift, Radierer und Löschen – zum Beispiel für schriftliches Rechnen oder Sachaufgaben."
	_task_scratchpad_check.add_theme_font_size_override("font_size", 14)
	_task_scratchpad_check.toggled.connect(_on_scratchpad_toggled)
	box.add_child(_task_scratchpad_check)
	_optional_toggle = CheckButton.new()
	_optional_toggle.text = "Weitere Optionen (Vorlesen, Bild, Tipp)"
	_optional_toggle.add_theme_font_size_override("font_size", 14)
	_optional_toggle.toggled.connect(_on_optional_toggled)
	box.add_child(_optional_toggle)
	_optional_box = VBoxContainer.new()
	_optional_box.visible = false
	_optional_box.add_theme_constant_override("separation", 6)
	box.add_child(_optional_box)
	var optional_hint := Label.new()
	optional_hint.text = "Diese Felder sind optional. Für die meisten Aufgaben reichen Frage, Lösung und die Felder oben."
	optional_hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	FillTheme.style_label(optional_hint, 12, FillTheme.MUTED, false)
	_optional_box.add_child(optional_hint)
	var row1 := HBoxContainer.new()
	row1.add_theme_constant_override("separation", 8)
	_optional_box.add_child(row1)
	var spoken_box := VBoxContainer.new()
	spoken_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	spoken_box.add_theme_constant_override("separation", 2)
	row1.add_child(spoken_box)
	_add_section_label(spoken_box, "Text zum Vorlesen (optional)")
	_task_spoken_edit = _make_line_edit("Wird statt des Aufgabentexts vorgelesen")
	spoken_box.add_child(_task_spoken_edit)
	var hint_box := VBoxContainer.new()
	hint_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hint_box.add_theme_constant_override("separation", 2)
	row1.add_child(hint_box)
	_add_section_label(hint_box, "Hilfestellung (optional)")
	_task_hint_edit = _make_line_edit("Kurzer Denkanstoß")
	hint_box.add_child(_task_hint_edit)
	_add_section_label(_optional_box, "Text zum Lesen (optional)")
	_task_passage_edit = _make_text_edit(48)
	_optional_box.add_child(_task_passage_edit)
	_add_section_label(_optional_box, "Bild zur Aufgabe (optional)")
	var image_row := HBoxContainer.new()
	image_row.add_theme_constant_override("separation", 6)
	_optional_box.add_child(image_row)
	_prompt_image_edit = _make_line_edit("res://assets/...")
	_prompt_image_edit.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	image_row.add_child(_prompt_image_edit)
	var image_button := Button.new()
	image_button.text = "Asset wählen"
	image_button.custom_minimum_size = Vector2(140, 40)
	image_button.focus_mode = Control.FOCUS_ALL
	image_button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	FillTheme.apply_button_skin(image_button, FillTheme.WHITE, FillTheme.TEAL_DEEP, 14)
	FillTheme.style_button_text(image_button, 14, FillTheme.TEAL_DEEP)
	image_button.pressed.connect(_open_asset_picker.bind("image", {"kind": "prompt_image"}))
	image_row.add_child(image_button)
	var image_clear := Button.new()
	image_clear.text = "Entfernen"
	image_clear.custom_minimum_size = Vector2(110, 40)
	image_clear.focus_mode = Control.FOCUS_ALL
	image_clear.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	FillTheme.apply_button_skin(image_clear, Color("#E4E9EC"), FillTheme.INK, 14)
	FillTheme.style_button_text(image_clear, 14, FillTheme.INK)
	image_clear.pressed.connect(_on_clear_prompt_image_pressed)
	image_row.add_child(image_clear)
	_prompt_image_preview = TextureRect.new()
	_prompt_image_preview.custom_minimum_size = Vector2(54, 54)
	_prompt_image_preview.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_prompt_image_preview.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_prompt_image_preview.mouse_filter = Control.MOUSE_FILTER_IGNORE
	image_row.add_child(_prompt_image_preview)
	_prompt_image_edit.text_changed.connect(_on_prompt_image_text_changed)
	var flags := HBoxContainer.new()
	flags.add_theme_constant_override("separation", 18)
	_optional_box.add_child(flags)
	_task_case_check = CheckBox.new()
	_task_case_check.text = "Groß/klein beachten"
	_task_case_check.add_theme_font_size_override("font_size", 14)
	flags.add_child(_task_case_check)
	_task_shuffle_check = CheckBox.new()
	_task_shuffle_check.text = "Antworten mischen"
	_task_shuffle_check.add_theme_font_size_override("font_size", 14)
	_task_shuffle_check.button_pressed = true
	flags.add_child(_task_shuffle_check)
	_advanced_toggle = CheckButton.new()
	_advanced_toggle.text = "Erweiterte Einstellungen (für Profis)"
	_advanced_toggle.add_theme_font_size_override("font_size", 14)
	_advanced_toggle.tooltip_text = "Nur nötig, wenn du zusätzliche Spezialfelder brauchst."
	_advanced_toggle.toggled.connect(_on_advanced_toggled)
	box.add_child(_advanced_toggle)
	_advanced_box = VBoxContainer.new()
	_advanced_box.visible = false
	_advanced_box.add_theme_constant_override("separation", 4)
	box.add_child(_advanced_box)
	var advanced_hint := Label.new()
	advanced_hint.text = "Diese Felder sind nur für besondere Aufgaben nötig. Normale Aufgaben funktionieren ohne."
	advanced_hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	FillTheme.style_label(advanced_hint, 12, FillTheme.MUTED, false)
	_advanced_box.add_child(advanced_hint)
	_advanced_edit = _make_text_edit(84)
	_advanced_edit.add_theme_font_override("font", FillTheme.regular_font())
	_advanced_edit.add_theme_font_size_override("font_size", 13)
	_advanced_edit.text = "{}"
	_advanced_box.add_child(_advanced_edit)
	var buttons := HBoxContainer.new()
	buttons.alignment = BoxContainer.ALIGNMENT_END
	buttons.add_theme_constant_override("separation", 8)
	box.add_child(buttons)
	_task_cancel_button = Button.new()
	_task_cancel_button.text = "Abbrechen"
	_task_cancel_button.custom_minimum_size = Vector2(130, 42)
	_task_cancel_button.focus_mode = Control.FOCUS_ALL
	_task_cancel_button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	FillTheme.apply_button_skin(_task_cancel_button, Color("#E4E9EC"), FillTheme.INK, 14)
	FillTheme.style_button_text(_task_cancel_button, 15, FillTheme.INK)
	_task_cancel_button.pressed.connect(_close_task_editor)
	buttons.add_child(_task_cancel_button)
	_test_task_button = Button.new()
	_test_task_button.text = "Testen"
	_test_task_button.tooltip_text = "Diese Aufgabe einmal im Kinderbereich testen; danach geht es zurück ins Bearbeiten-Fenster"
	_test_task_button.custom_minimum_size = Vector2(120, 42)
	_test_task_button.focus_mode = Control.FOCUS_ALL
	_test_task_button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	FillTheme.apply_button_skin(_test_task_button, FillTheme.TEAL_STRONG, FillTheme.WHITE, 14)
	FillTheme.style_button_text(_test_task_button, 15, FillTheme.WHITE)
	_test_task_button.pressed.connect(_on_test_task_pressed)
	buttons.add_child(_test_task_button)
	_task_save_button = Button.new()
	_task_save_button.text = "Aufgabe übernehmen"
	_task_save_button.custom_minimum_size = Vector2(210, 42)
	_task_save_button.focus_mode = Control.FOCUS_ALL
	_task_save_button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	FillTheme.apply_button_skin(_task_save_button, FillTheme.TEAL_STRONG, FillTheme.WHITE, 14)
	FillTheme.style_button_text(_task_save_button, 15, FillTheme.WHITE)
	_task_save_button.pressed.connect(_on_save_task_pressed)
	buttons.add_child(_task_save_button)


func _input_focus_style(radius: int) -> StyleBoxFlat:
	var style := FillTheme.rounded_style(FillTheme.WHITE, radius, 14, 8)
	style.border_color = FillTheme.TEAL_STRONG
	style.border_width_left = 2
	style.border_width_right = 2
	style.border_width_top = 2
	style.border_width_bottom = 2
	return style


func _add_section_label(parent: VBoxContainer, text: String) -> void:
	var label := Label.new()
	label.text = text
	FillTheme.style_label(label, 14, FillTheme.MUTED, true)
	parent.add_child(label)


func _make_text_edit(min_height: int) -> TextEdit:
	var edit := TextEdit.new()
	edit.custom_minimum_size = Vector2(0, min_height)
	edit.wrap_mode = TextEdit.LINE_WRAPPING_BOUNDARY
	edit.add_theme_font_size_override("font_size", 15)
	edit.add_theme_color_override("font_color", FillTheme.INK)
	edit.add_theme_color_override("caret_color", FillTheme.TEAL_DEEP)
	edit.add_theme_color_override("selection_color", Color("#BDEAF2"))
	edit.add_theme_stylebox_override("normal", FillTheme.rounded_style(Color("#FFFFFF"), 12, 10, 6))
	edit.add_theme_stylebox_override("focus", _input_focus_style(12))
	return edit


func _make_line_edit(placeholder: String) -> LineEdit:
	var edit := LineEdit.new()
	edit.placeholder_text = placeholder
	edit.custom_minimum_size = Vector2(0, 38)
	edit.add_theme_font_size_override("font_size", 15)
	edit.add_theme_color_override("font_color", FillTheme.INK)
	edit.add_theme_stylebox_override("normal", FillTheme.rounded_style(Color("#FFFFFF"), 12, 10, 6))
	edit.add_theme_stylebox_override("focus", _input_focus_style(12))
	return edit


func _make_small_button(text: String, color: Color, text_color: Color) -> Button:
	var button := Button.new()
	button.text = text
	button.custom_minimum_size = Vector2(86, 34)
	button.focus_mode = Control.FOCUS_ALL
	button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	FillTheme.apply_button_skin(button, color, text_color, 12)
	FillTheme.style_button_text(button, 13, text_color)
	return button


func _make_spinbox(minimum: float, maximum: float, step: float, value: float) -> SpinBox:
	var spin := SpinBox.new()
	spin.custom_minimum_size = Vector2(110, 36)
	spin.min_value = minimum
	spin.max_value = maximum
	spin.step = step
	spin.value = value
	spin.add_theme_font_size_override("font_size", 15)
	return spin


func _make_remove_button(callback: Callable) -> Button:
	var remove := _make_small_button("×", FillTheme.ERROR, FillTheme.WHITE)
	remove.custom_minimum_size = Vector2(38, 34)
	remove.pressed.connect(callback)
	return remove


func _make_asset_controls(path: String, mode: String, target: Dictionary) -> Dictionary:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 6)
	var path_edit := _make_line_edit("Bild wählen…")
	path_edit.text = path
	path_edit.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(path_edit)
	var choose := _make_small_button("Bild wählen", FillTheme.WHITE, FillTheme.TEAL_DEEP)
	choose.custom_minimum_size = Vector2(96, 36)
	choose.pressed.connect(_open_asset_picker.bind(mode, target))
	row.add_child(choose)
	var preview := TextureRect.new()
	preview.custom_minimum_size = Vector2(42, 42)
	preview.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	preview.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	preview.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_child(preview)
	_update_texture_preview(preview, path)
	path_edit.text_changed.connect(func(text: String) -> void: _update_texture_preview(preview, text))
	return {"row": row, "path": path_edit, "preview": preview, "button": choose}


func _next_stable_id(prefix: String, rows: Array[Dictionary], key: String = "id") -> String:
	var highest := 0
	for row in rows:
		var value := str(row.get(key, ""))
		if value.begins_with(prefix):
			var number := value.substr(prefix.length())
			if number.is_valid_int():
				highest = maxi(highest, int(number))
	return "%s%d" % [prefix, highest + 1]


func _build_sort_bins_editor(value: Variant) -> void:
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 6)
	_type_fields_host.add_child(box)
	var bins_title := Label.new()
	bins_title.text = "Körbe"
	FillTheme.style_label(bins_title, 13, FillTheme.INK, true)
	box.add_child(bins_title)
	var bins_box := VBoxContainer.new()
	bins_box.add_theme_constant_override("separation", 4)
	box.add_child(bins_box)
	var bins: Array = value as Array if value is Array else []
	if bins.is_empty():
		bins = [{"id": "b1", "label": "Korb 1"}, {"id": "b2", "label": "Korb 2"}]
	for raw_bin in bins:
		if raw_bin is Dictionary:
			_add_sort_bin_row(bins_box, str((raw_bin as Dictionary).get("label", "")), str((raw_bin as Dictionary).get("id", "")))
		else:
			_add_sort_bin_row(bins_box, str(raw_bin), "")
	var add_bin := _make_small_button("+ Korb", Color("#DDF4F7"), FillTheme.TEAL_DEEP)
	add_bin.pressed.connect(_on_add_sort_bin_pressed.bind(bins_box))
	box.add_child(add_bin)
	var tiles_title := Label.new()
	tiles_title.text = "Karten"
	FillTheme.style_label(tiles_title, 13, FillTheme.INK, true)
	box.add_child(tiles_title)
	var tiles_box := VBoxContainer.new()
	tiles_box.add_theme_constant_override("separation", 4)
	box.add_child(tiles_box)
	var tiles: Variant = _draft.get("tiles", [])
	if not (tiles is Array) or (tiles as Array).is_empty():
		tiles = [{"value": "", "label": "", "bin": ""}]
	for raw_tile in (tiles as Array):
		if raw_tile is Dictionary:
			var tile := raw_tile as Dictionary
			_add_sort_tile_row(tiles_box, str(tile.get("label", tile.get("value", ""))), str(tile.get("image", "")), str(tile.get("bin", "")))
		else:
			_add_sort_tile_row(tiles_box, str(raw_tile), "", "")
	var add_tile := _make_small_button("+ Karte", Color("#DDF4F7"), FillTheme.TEAL_DEEP)
	add_tile.pressed.connect(_on_add_sort_tile_pressed.bind(tiles_box))
	box.add_child(add_tile)
	_refresh_sort_bin_options()


func _add_sort_bin_row(box: VBoxContainer, label_text: String, id_text: String) -> void:
	var id := id_text
	if id.is_empty():
		id = _next_stable_id("b", _sort_bin_rows)
	var panel := PanelContainer.new()
	panel.add_theme_stylebox_override("panel", FillTheme.rounded_style(FillTheme.WHITE, 12, 8, 5))
	box.add_child(panel)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 6)
	panel.add_child(row)
	var label_edit := _make_line_edit("Korbname")
	label_edit.text = label_text
	label_edit.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	label_edit.text_changed.connect(func(_text: String) -> void: _refresh_sort_bin_options())
	row.add_child(label_edit)
	var remove := _make_remove_button(_on_remove_sort_bin_pressed.bind(_sort_bin_rows.size()))
	row.add_child(remove)
	_sort_bin_rows.append({
		"panel": panel,
		"label": label_edit,
		"id": id,
		"removed": false
	})


func _on_add_sort_bin_pressed(box: VBoxContainer) -> void:
	SFXManager.play_click()
	_add_sort_bin_row(box, "", "")
	_refresh_sort_bin_options()


func _on_remove_sort_bin_pressed(index: int) -> void:
	if index < 0 or index >= _sort_bin_rows.size():
		return
	SFXManager.play_click()
	_sort_bin_rows[index]["removed"] = true
	var panel := _sort_bin_rows[index].get("panel") as Control
	if panel != null:
		panel.visible = false
	_refresh_sort_bin_options()


func _add_sort_tile_row(box: VBoxContainer, label_text: String, image: String, bin_id: String) -> void:
	var index := _sort_tile_rows.size()
	var panel := PanelContainer.new()
	panel.add_theme_stylebox_override("panel", FillTheme.rounded_style(FillTheme.WHITE, 12, 8, 5))
	box.add_child(panel)
	var content := VBoxContainer.new()
	content.add_theme_constant_override("separation", 4)
	panel.add_child(content)
	var top := HBoxContainer.new()
	top.add_theme_constant_override("separation", 6)
	content.add_child(top)
	var label_edit := _make_line_edit("Karte / Wort")
	label_edit.text = label_text
	label_edit.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top.add_child(label_edit)
	var bin_option := OptionButton.new()
	bin_option.custom_minimum_size = Vector2(150, 36)
	bin_option.focus_mode = Control.FOCUS_ALL
	bin_option.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	FillTheme.apply_button_skin(bin_option, FillTheme.WHITE, FillTheme.TEAL_DEEP, 12)
	FillTheme.style_button_text(bin_option, 14, FillTheme.TEAL_DEEP)
	top.add_child(bin_option)
	var remove := _make_remove_button(_on_remove_sort_tile_pressed.bind(index))
	top.add_child(remove)
	var asset := _make_asset_controls(image, "image", {"kind": "sort_tile", "index": index})
	content.add_child(asset.get("row") as Control)
	_sort_tile_rows.append({
		"panel": panel,
		"label": label_edit,
		"bin": bin_option,
		"image": asset.get("path"),
		"preview": asset.get("preview"),
		"removed": false,
		"bin_id": bin_id
	})
	_refresh_sort_bin_options()


func _on_add_sort_tile_pressed(box: VBoxContainer) -> void:
	SFXManager.play_click()
	_add_sort_tile_row(box, "", "", "")


func _on_remove_sort_tile_pressed(index: int) -> void:
	if index < 0 or index >= _sort_tile_rows.size():
		return
	SFXManager.play_click()
	_sort_tile_rows[index]["removed"] = true
	var panel := _sort_tile_rows[index].get("panel") as Control
	if panel != null:
		panel.visible = false


func _current_sort_bins() -> Array:
	var bins: Array = []
	for row in _sort_bin_rows:
		if bool(row.get("removed", false)):
			continue
		var label_edit := row.get("label") as LineEdit
		var label := label_edit.text.strip_edges() if label_edit != null else ""
		if label.is_empty():
			label = "Korb %d" % (bins.size() + 1)
		bins.append({"id": str(row.get("id", "")), "label": label})
	return bins


func _refresh_sort_bin_options() -> void:
	var bins := _current_sort_bins()
	for row in _sort_tile_rows:
		if bool(row.get("removed", false)):
			continue
		var option := row.get("bin") as OptionButton
		if option == null:
			continue
		var previous := str(row.get("bin_id", ""))
		if option.selected >= 0 and option.selected < option.item_count:
			previous = str(option.get_item_metadata(option.selected))
		option.clear()
		var selected := 0
		for bin_index in bins.size():
			var bin: Dictionary = bins[bin_index]
			option.add_item(str(bin.get("label", "")))
			option.set_item_metadata(bin_index, str(bin.get("id", "")))
			if str(bin.get("id", "")) == previous:
				selected = bin_index
		if option.item_count > 0:
			option.select(selected)
		else:
			option.add_item("Erst Korb anlegen")
			option.set_item_metadata(0, "")
			option.select(0)


func _collect_sort_bins() -> Dictionary:
	var bins := _current_sort_bins()
	var tiles: Array = []
	for row in _sort_tile_rows:
		if bool(row.get("removed", false)):
			continue
		var label_edit := row.get("label") as LineEdit
		var image_edit := row.get("image") as LineEdit
		var option := row.get("bin") as OptionButton
		var label := label_edit.text.strip_edges() if label_edit != null else ""
		var image := image_edit.text.strip_edges() if image_edit != null else ""
		if label.is_empty() and image.is_empty():
			continue
		var bin_id := str(option.get_item_metadata(option.selected)) if option != null and option.selected >= 0 and option.item_count > 0 else ""
		var valid_bin := false
		for bin in bins:
			if str(bin.get("id", "")) == bin_id:
				valid_bin = true
				break
		if not valid_bin and not bins.is_empty():
			bin_id = str(bins[0].get("id", ""))
		var value := label
		if value.is_empty():
			value = image.get_file().get_basename()
		var tile := {"value": value, "label": label if not label.is_empty() else value, "bin": bin_id}
		if not image.is_empty():
			tile["image"] = image
		tiles.append(tile)
	return {"bins": bins, "tiles": tiles}


func _build_scene_items_editor(value: Variant) -> void:
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 6)
	_type_fields_host.add_child(box)
	var hint := Label.new()
	hint.text = "Füge Bilder hinzu und markiere das richtige Bild mit „richtig“."
	hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	FillTheme.style_label(hint, 12, FillTheme.MUTED, false)
	box.add_child(hint)
	var items: Array = value as Array if value is Array else []
	if items.is_empty():
		items = [{"id": "", "label": "", "image": "", "correct": false}, {"id": "", "label": "", "image": "", "correct": false}]
	for raw_item in items:
		var item := raw_item as Dictionary if raw_item is Dictionary else {}
		_add_scene_item_row(box, str(item.get("id", "")), str(item.get("label", "")), str(item.get("image", "")), bool(item.get("correct", false)))
	var add := _make_small_button("+ Bild", Color("#DDF4F7"), FillTheme.TEAL_DEEP)
	add.pressed.connect(_on_add_scene_item_pressed.bind(box))
	box.add_child(add)


func _add_scene_item_row(box: VBoxContainer, id_text: String, label_text: String, image: String, correct: bool) -> void:
	var id := id_text
	if id.is_empty():
		id = _next_stable_id("item_", _scene_item_rows)
	var index := _scene_item_rows.size()
	var panel := PanelContainer.new()
	panel.add_theme_stylebox_override("panel", FillTheme.rounded_style(FillTheme.WHITE, 12, 8, 5))
	box.add_child(panel)
	var content := VBoxContainer.new()
	content.add_theme_constant_override("separation", 4)
	panel.add_child(content)
	var top := HBoxContainer.new()
	top.add_theme_constant_override("separation", 6)
	content.add_child(top)
	var label_edit := _make_line_edit("Bildname / Begriff")
	label_edit.text = label_text
	label_edit.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top.add_child(label_edit)
	var correct_check := CheckBox.new()
	correct_check.text = "richtig"
	correct_check.add_theme_font_size_override("font_size", 13)
	correct_check.button_pressed = correct
	top.add_child(correct_check)
	var remove := _make_remove_button(_on_remove_scene_item_pressed.bind(index))
	top.add_child(remove)
	var asset := _make_asset_controls(image, "image", {"kind": "scene_item", "index": index})
	content.add_child(asset.get("row") as Control)
	_scene_item_rows.append({
		"panel": panel,
		"id": id,
		"label": label_edit,
		"image": asset.get("path"),
		"preview": asset.get("preview"),
		"correct": correct_check,
		"removed": false
	})
	correct_check.toggled.connect(_on_scene_item_correct_toggled.bind(index))


func _on_add_scene_item_pressed(box: VBoxContainer) -> void:
	SFXManager.play_click()
	_add_scene_item_row(box, "", "", "", false)


func _on_remove_scene_item_pressed(index: int) -> void:
	if index < 0 or index >= _scene_item_rows.size():
		return
	SFXManager.play_click()
	_scene_item_rows[index]["removed"] = true
	var panel := _scene_item_rows[index].get("panel") as Control
	if panel != null:
		panel.visible = false


func _on_scene_item_correct_toggled(pressed: bool, index: int) -> void:
	if not pressed or index < 0 or index >= _scene_item_rows.size():
		return
	for other_index in _scene_item_rows.size():
		if other_index == index:
			continue
		var other := _scene_item_rows[other_index].get("correct") as CheckBox
		if other != null:
			other.set_pressed_no_signal(false)
	_task_answer_edit.text = str(_scene_item_rows[index].get("id", ""))


func _collect_scene_items() -> Dictionary:
	var items: Array = []
	var correct_id := ""
	for row in _scene_item_rows:
		if bool(row.get("removed", false)):
			continue
		var label_edit := row.get("label") as LineEdit
		var image_edit := row.get("image") as LineEdit
		var correct := row.get("correct") as CheckBox
		var label := label_edit.text.strip_edges() if label_edit != null else ""
		var image := image_edit.text.strip_edges() if image_edit != null else ""
		if label.is_empty() and not image.is_empty():
			label = image.get_file().get_basename().replace("_", " ").capitalize()
		if label.is_empty() and image.is_empty():
			continue
		var id := str(row.get("id", ""))
		var item := {"id": id, "label": label, "image": image}
		items.append(item)
		if correct != null and correct.button_pressed:
			correct_id = id
	return {"items": items, "answer": correct_id}


func _build_story_cards_editor(value: Variant) -> void:
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 6)
	_type_fields_host.add_child(box)
	var hint := Label.new()
	hint.text = "Die Karten werden in der Reihenfolge angelegt, in der sie richtig sind."
	hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	FillTheme.style_label(hint, 12, FillTheme.MUTED, false)
	box.add_child(hint)
	var cards: Array = value as Array if value is Array else []
	if cards.is_empty():
		cards = [{"value": "", "label": "", "image": ""}]
	for raw_card in cards:
		var card := raw_card as Dictionary if raw_card is Dictionary else {}
		_add_story_card_row(box, str(card.get("label", card.get("value", ""))), str(card.get("image", "")))
	var add := _make_small_button("+ Karte", Color("#DDF4F7"), FillTheme.TEAL_DEEP)
	add.pressed.connect(_on_add_story_card_pressed.bind(box))
	box.add_child(add)


func _add_story_card_row(box: VBoxContainer, label_text: String, image: String) -> void:
	var index := _story_card_rows.size()
	var panel := PanelContainer.new()
	panel.add_theme_stylebox_override("panel", FillTheme.rounded_style(FillTheme.WHITE, 12, 8, 5))
	box.add_child(panel)
	var content := VBoxContainer.new()
	content.add_theme_constant_override("separation", 4)
	panel.add_child(content)
	var top := HBoxContainer.new()
	top.add_theme_constant_override("separation", 6)
	content.add_child(top)
	var label_edit := _make_line_edit("Text der Karte")
	label_edit.text = label_text
	label_edit.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top.add_child(label_edit)
	var remove := _make_remove_button(_on_remove_story_card_pressed.bind(index))
	top.add_child(remove)
	var asset := _make_asset_controls(image, "image", {"kind": "story_card", "index": index})
	content.add_child(asset.get("row") as Control)
	_story_card_rows.append({
		"panel": panel,
		"label": label_edit,
		"image": asset.get("path"),
		"preview": asset.get("preview"),
		"removed": false
	})


func _on_add_story_card_pressed(box: VBoxContainer) -> void:
	SFXManager.play_click()
	_add_story_card_row(box, "", "")


func _on_remove_story_card_pressed(index: int) -> void:
	if index < 0 or index >= _story_card_rows.size():
		return
	SFXManager.play_click()
	_story_card_rows[index]["removed"] = true
	var panel := _story_card_rows[index].get("panel") as Control
	if panel != null:
		panel.visible = false


func _collect_story_cards() -> Array:
	var cards: Array = []
	for row in _story_card_rows:
		if bool(row.get("removed", false)):
			continue
		var label_edit := row.get("label") as LineEdit
		var image_edit := row.get("image") as LineEdit
		var label := label_edit.text.strip_edges() if label_edit != null else ""
		var image := image_edit.text.strip_edges() if image_edit != null else ""
		if label.is_empty() and image.is_empty():
			continue
		if label.is_empty():
			label = image.get_file().get_basename().replace("_", " ").capitalize()
		var card := {"value": label, "label": label}
		if not image.is_empty():
			card["image"] = image
		cards.append(card)
	return cards


func _build_story_questions_editor(value: Variant) -> void:
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 6)
	_type_fields_host.add_child(box)
	var hint := Label.new()
	hint.text = "Optional: Fragen zur Geschichte. Antworten mit Komma trennen."
	hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	FillTheme.style_label(hint, 12, FillTheme.MUTED, false)
	box.add_child(hint)
	var questions: Array = value as Array if value is Array else []
	for raw_question in questions:
		var question := raw_question as Dictionary if raw_question is Dictionary else {}
		var choices: Array = question.get("choices", []) as Array if question.get("choices", []) is Array else []
		_add_story_question_row(box, str(question.get("prompt", "")), _items_to_csv(choices), str(question.get("answer", "")))
	var add := _make_small_button("+ Frage", Color("#DDF4F7"), FillTheme.TEAL_DEEP)
	add.pressed.connect(_on_add_story_question_pressed.bind(box))
	box.add_child(add)


func _add_story_question_row(box: VBoxContainer, prompt: String, choices: String, answer: String) -> void:
	var index := _story_question_rows.size()
	var panel := PanelContainer.new()
	panel.add_theme_stylebox_override("panel", FillTheme.rounded_style(FillTheme.WHITE, 12, 8, 5))
	box.add_child(panel)
	var content := VBoxContainer.new()
	content.add_theme_constant_override("separation", 4)
	panel.add_child(content)
	var top := HBoxContainer.new()
	top.add_theme_constant_override("separation", 6)
	content.add_child(top)
	var prompt_edit := _make_line_edit("Frage")
	prompt_edit.text = prompt
	prompt_edit.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top.add_child(prompt_edit)
	var remove := _make_remove_button(_on_remove_story_question_pressed.bind(index))
	top.add_child(remove)
	var choices_edit := _make_line_edit("Antworten, mit Komma getrennt")
	choices_edit.text = choices
	content.add_child(choices_edit)
	var answer_edit := _make_line_edit("Richtige Antwort")
	answer_edit.text = answer
	content.add_child(answer_edit)
	_story_question_rows.append({
		"panel": panel,
		"prompt": prompt_edit,
		"choices": choices_edit,
		"answer": answer_edit,
		"removed": false
	})


func _on_add_story_question_pressed(box: VBoxContainer) -> void:
	SFXManager.play_click()
	_add_story_question_row(box, "", "", "")


func _on_remove_story_question_pressed(index: int) -> void:
	if index < 0 or index >= _story_question_rows.size():
		return
	SFXManager.play_click()
	_story_question_rows[index]["removed"] = true
	var panel := _story_question_rows[index].get("panel") as Control
	if panel != null:
		panel.visible = false


func _collect_story_questions() -> Array:
	var questions: Array = []
	for row in _story_question_rows:
		if bool(row.get("removed", false)):
			continue
		var prompt_edit := row.get("prompt") as LineEdit
		var choices_edit := row.get("choices") as LineEdit
		var answer_edit := row.get("answer") as LineEdit
		var prompt := prompt_edit.text.strip_edges() if prompt_edit != null else ""
		if prompt.is_empty():
			continue
		var choices: Array = []
		if choices_edit != null:
			for part in choices_edit.text.split(","):
				var cleaned := part.strip_edges()
				if not cleaned.is_empty():
					choices.append(cleaned)
		questions.append({
			"prompt": prompt,
			"choices": choices,
			"answer": answer_edit.text.strip_edges() if answer_edit != null else ""
		})
	return questions


func _build_scenario_steps_editor(value: Variant) -> void:
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 6)
	_type_fields_host.add_child(box)
	var hint := Label.new()
	hint.text = "Lege die Schritte nacheinander an. Antworten mit Komma trennen."
	hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	FillTheme.style_label(hint, 12, FillTheme.MUTED, false)
	box.add_child(hint)
	var steps: Array = value as Array if value is Array else []
	if steps.is_empty():
		steps = [{"prompt": "", "choices": [], "answer": ""}]
	for raw_step in steps:
		var step := raw_step as Dictionary if raw_step is Dictionary else {}
		var choices: Array = step.get("choices", []) as Array if step.get("choices", []) is Array else []
		_add_scenario_step_row(box, str(step.get("prompt", "")), _items_to_csv(choices), str(step.get("answer", "")))
	var add := _make_small_button("+ Schritt", Color("#DDF4F7"), FillTheme.TEAL_DEEP)
	add.pressed.connect(_on_add_scenario_step_pressed.bind(box))
	box.add_child(add)


func _add_scenario_step_row(box: VBoxContainer, prompt: String, choices: String, answer: String) -> void:
	var index := _scenario_step_rows.size()
	var panel := PanelContainer.new()
	panel.add_theme_stylebox_override("panel", FillTheme.rounded_style(FillTheme.WHITE, 12, 8, 5))
	box.add_child(panel)
	var content := VBoxContainer.new()
	content.add_theme_constant_override("separation", 4)
	panel.add_child(content)
	var top := HBoxContainer.new()
	top.add_theme_constant_override("separation", 6)
	content.add_child(top)
	var prompt_edit := _make_line_edit("Was passiert? / Frage")
	prompt_edit.text = prompt
	prompt_edit.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top.add_child(prompt_edit)
	var remove := _make_remove_button(_on_remove_scenario_step_pressed.bind(index))
	top.add_child(remove)
	var choices_edit := _make_line_edit("Antworten, mit Komma getrennt")
	choices_edit.text = choices
	content.add_child(choices_edit)
	var answer_edit := _make_line_edit("Richtige Antwort")
	answer_edit.text = answer
	content.add_child(answer_edit)
	_scenario_step_rows.append({
		"panel": panel,
		"prompt": prompt_edit,
		"choices": choices_edit,
		"answer": answer_edit,
		"removed": false
	})


func _on_add_scenario_step_pressed(box: VBoxContainer) -> void:
	SFXManager.play_click()
	_add_scenario_step_row(box, "", "", "")


func _on_remove_scenario_step_pressed(index: int) -> void:
	if index < 0 or index >= _scenario_step_rows.size():
		return
	SFXManager.play_click()
	_scenario_step_rows[index]["removed"] = true
	var panel := _scenario_step_rows[index].get("panel") as Control
	if panel != null:
		panel.visible = false


func _collect_scenario_steps() -> Array:
	var steps: Array = []
	for row in _scenario_step_rows:
		if bool(row.get("removed", false)):
			continue
		var prompt_edit := row.get("prompt") as LineEdit
		var choices_edit := row.get("choices") as LineEdit
		var answer_edit := row.get("answer") as LineEdit
		var prompt := prompt_edit.text.strip_edges() if prompt_edit != null else ""
		if prompt.is_empty():
			continue
		var choices: Array = []
		if choices_edit != null:
			for part in choices_edit.text.split(","):
				var cleaned := part.strip_edges()
				if not cleaned.is_empty():
					choices.append(cleaned)
		steps.append({
			"prompt": prompt,
			"choices": choices,
			"answer": answer_edit.text.strip_edges() if answer_edit != null else ""
		})
	return steps


func _build_criteria_editor(value: Variant) -> void:
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 6)
	_type_fields_host.add_child(box)
	var hint := Label.new()
	hint.text = "Wähle aus, welche Punkte man bei dieser Quelle prüfen muss."
	hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	FillTheme.style_label(hint, 12, FillTheme.MUTED, false)
	box.add_child(hint)
	var criteria: Array = value as Array if value is Array else []
	if criteria.is_empty():
		criteria = [{"label": "", "correct": false}, {"label": "", "correct": false}]
	for raw_criterion in criteria:
		var criterion := raw_criterion as Dictionary if raw_criterion is Dictionary else {}
		_add_criterion_row(box, str(criterion.get("id", "")), str(criterion.get("label", "")), bool(criterion.get("correct", false)))
	var add := _make_small_button("+ Prüfpunkt", Color("#DDF4F7"), FillTheme.TEAL_DEEP)
	add.pressed.connect(_on_add_criterion_pressed.bind(box))
	box.add_child(add)


func _add_criterion_row(box: VBoxContainer, id_text: String, label_text: String, correct: bool) -> void:
	var id := id_text
	if id.is_empty():
		id = _next_stable_id("crit_", _criteria_rows)
	var index := _criteria_rows.size()
	var panel := PanelContainer.new()
	panel.add_theme_stylebox_override("panel", FillTheme.rounded_style(FillTheme.WHITE, 12, 8, 5))
	box.add_child(panel)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 6)
	panel.add_child(row)
	var label_edit := _make_line_edit("Prüfpunkt")
	label_edit.text = label_text
	label_edit.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(label_edit)
	var correct_check := CheckBox.new()
	correct_check.text = "muss geprüft werden"
	correct_check.add_theme_font_size_override("font_size", 13)
	correct_check.button_pressed = correct
	row.add_child(correct_check)
	var remove := _make_remove_button(_on_remove_criterion_pressed.bind(index))
	row.add_child(remove)
	_criteria_rows.append({
		"panel": panel,
		"id": id,
		"label": label_edit,
		"correct": correct_check,
		"removed": false
	})


func _on_add_criterion_pressed(box: VBoxContainer) -> void:
	SFXManager.play_click()
	_add_criterion_row(box, "", "", false)


func _on_remove_criterion_pressed(index: int) -> void:
	if index < 0 or index >= _criteria_rows.size():
		return
	SFXManager.play_click()
	_criteria_rows[index]["removed"] = true
	var panel := _criteria_rows[index].get("panel") as Control
	if panel != null:
		panel.visible = false


func _collect_criteria() -> Array:
	var criteria: Array = []
	for row in _criteria_rows:
		if bool(row.get("removed", false)):
			continue
		var label_edit := row.get("label") as LineEdit
		var label := label_edit.text.strip_edges() if label_edit != null else ""
		if label.is_empty():
			continue
		var correct := row.get("correct") as CheckBox
		criteria.append({
			"id": str(row.get("id", "")),
			"label": label,
			"correct": correct != null and correct.button_pressed
		})
	return criteria


func _build_points_editor(value: Variant) -> void:
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 6)
	_type_fields_host.add_child(box)
	var hint := Label.new()
	hint.text = "Wegpunkte von 0 bis 1: 0 ist links/oben, 1 ist rechts/unten. Die Reihenfolge ist der Weg."
	hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	FillTheme.style_label(hint, 12, FillTheme.MUTED, false)
	box.add_child(hint)
	var points: Array = value as Array if value is Array else []
	if points.is_empty():
		points = [[0.3, 0.8], [0.5, 0.2]]
	for raw_point in points:
		var point := raw_point as Array if raw_point is Array else [0.5, 0.5]
		_add_point_row(box, float(point[0]) if point.size() > 0 else 0.5, float(point[1]) if point.size() > 1 else 0.5)
	var add := _make_small_button("+ Punkt", Color("#DDF4F7"), FillTheme.TEAL_DEEP)
	add.pressed.connect(_on_add_point_pressed.bind(box))
	box.add_child(add)


func _add_point_row(box: VBoxContainer, x: float, y: float) -> void:
	var index := _point_rows.size()
	var panel := PanelContainer.new()
	panel.add_theme_stylebox_override("panel", FillTheme.rounded_style(FillTheme.WHITE, 12, 8, 5))
	box.add_child(panel)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 6)
	panel.add_child(row)
	var number := Label.new()
	number.text = "Punkt %d" % (index + 1)
	number.custom_minimum_size = Vector2(90, 0)
	number.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	FillTheme.style_label(number, 13, FillTheme.MUTED, true)
	row.add_child(number)
	var x_label := Label.new()
	x_label.text = "X"
	FillTheme.style_label(x_label, 13, FillTheme.MUTED, true)
	row.add_child(x_label)
	var x_spin := _make_spinbox(0.0, 1.0, 0.01, x)
	row.add_child(x_spin)
	var y_label := Label.new()
	y_label.text = "Y"
	FillTheme.style_label(y_label, 13, FillTheme.MUTED, true)
	row.add_child(y_label)
	var y_spin := _make_spinbox(0.0, 1.0, 0.01, y)
	row.add_child(y_spin)
	var remove := _make_remove_button(_on_remove_point_pressed.bind(index))
	row.add_child(remove)
	_point_rows.append({
		"panel": panel,
		"x": x_spin,
		"y": y_spin,
		"removed": false
	})


func _on_add_point_pressed(box: VBoxContainer) -> void:
	SFXManager.play_click()
	_add_point_row(box, 0.5, 0.5)


func _on_remove_point_pressed(index: int) -> void:
	if index < 0 or index >= _point_rows.size():
		return
	SFXManager.play_click()
	_point_rows[index]["removed"] = true
	var panel := _point_rows[index].get("panel") as Control
	if panel != null:
		panel.visible = false


func _collect_points() -> Array:
	var points: Array = []
	for row in _point_rows:
		if bool(row.get("removed", false)):
			continue
		var x_spin := row.get("x") as SpinBox
		var y_spin := row.get("y") as SpinBox
		points.append([x_spin.value if x_spin != null else 0.5, y_spin.value if y_spin != null else 0.5])
	return points


func _build_coins_editor(key: String, value: Variant) -> void:
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 4)
	_type_fields_host.add_child(box)
	var hint := Label.new()
	hint.text = "Wähle die Münzen aus, die das Kind zum Bezahlen benutzen darf."
	hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	FillTheme.style_label(hint, 12, FillTheme.MUTED, false)
	box.add_child(hint)
	var flow := HFlowContainer.new()
	flow.add_theme_constant_override("h_separation", 12)
	flow.add_theme_constant_override("v_separation", 4)
	box.add_child(flow)
	var selected: Array = value as Array if value is Array else []
	var controls: Array = []
	var coin_values := [5, 10, 20, 50, 100, 200]
	for coin in coin_values:
		var check := CheckButton.new()
		check.text = _format_coin_label(int(coin))
		check.button_pressed = selected.has(coin) or selected.has(float(coin)) or selected.has(str(coin))
		check.add_theme_font_size_override("font_size", 14)
		flow.add_child(check)
		controls.append({"value": int(coin), "check": check})
	_field_controls[key] = controls


func _format_coin_label(cents: int) -> String:
	if cents >= 100:
		return "%d Euro" % int(cents / 100)
	return "%d Cent" % cents


func _collect_coins(key: String) -> Array:
	var values: Array = []
	var controls: Variant = _field_controls.get(key, [])
	if controls is Array:
		for entry in (controls as Array):
			if not (entry is Dictionary):
				continue
			var check := (entry as Dictionary).get("check") as BaseButton
			if check != null and check.button_pressed:
				values.append(int((entry as Dictionary).get("value", 0)))
	return values


func _build_spot_error_editor(value: Variant) -> void:
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 6)
	_type_fields_host.add_child(box)
	var hint := Label.new()
	hint.text = "Schreibe den ganzen Satz. Wähle dann das falsche Wort und trage die richtige Korrektur ein."
	hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	FillTheme.style_label(hint, 12, FillTheme.MUTED, false)
	box.add_child(hint)
	var tokens: Array = value as Array if value is Array else ["Das", "ist", "ein", "Fehler", "."]
	_spot_sentence_edit = _make_line_edit("Ganzer Satz")
	_spot_sentence_edit.text = _tokens_to_sentence(tokens)
	box.add_child(_spot_sentence_edit)
	var wrong_row := HBoxContainer.new()
	wrong_row.add_theme_constant_override("separation", 8)
	box.add_child(wrong_row)
	var wrong_label := Label.new()
	wrong_label.text = "Falsches Wort"
	wrong_label.custom_minimum_size = Vector2(110, 0)
	wrong_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	FillTheme.style_label(wrong_label, 13, FillTheme.MUTED, true)
	wrong_row.add_child(wrong_label)
	_spot_wrong_option = OptionButton.new()
	_spot_wrong_option.custom_minimum_size = Vector2(0, 38)
	_spot_wrong_option.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_spot_wrong_option.focus_mode = Control.FOCUS_ALL
	_spot_wrong_option.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	FillTheme.apply_button_skin(_spot_wrong_option, FillTheme.WHITE, FillTheme.TEAL_DEEP, 12)
	FillTheme.style_button_text(_spot_wrong_option, 14, FillTheme.TEAL_DEEP)
	wrong_row.add_child(_spot_wrong_option)
	var correction_label := Label.new()
	correction_label.text = "Richtige Korrektur"
	FillTheme.style_label(correction_label, 13, FillTheme.MUTED, true)
	box.add_child(correction_label)
	_spot_correction_edit = _make_line_edit("z. B. richtig")
	_spot_correction_edit.text = _spot_fix_answer(_draft)
	box.add_child(_spot_correction_edit)
	var extras_label := Label.new()
	extras_label.text = "Weitere falsche Vorschläge (optional, mit Komma)"
	FillTheme.style_label(extras_label, 13, FillTheme.MUTED, true)
	box.add_child(extras_label)
	_spot_extra_fixes_edit = _make_line_edit("z. B. fliegt, schläft")
	var fix_choices: Variant = _draft.get("fix_choices", [])
	if fix_choices is Array:
		var extras: Array[String] = []
		var correct_fix := _spot_correction_edit.text.strip_edges()
		for raw_fix in (fix_choices as Array):
			var fix := str(raw_fix)
			if fix != correct_fix and not extras.has(fix):
				extras.append(fix)
		_spot_extra_fixes_edit.text = ", ".join(extras)
	box.add_child(_spot_extra_fixes_edit)
	_refresh_spot_wrong_options()
	var wrong_index := int(_draft.get("wrong_index", 0))
	if _spot_wrong_option.item_count > 0:
		_spot_wrong_option.select(clampi(wrong_index, 0, _spot_wrong_option.item_count - 1))
	_spot_sentence_edit.text_changed.connect(_on_spot_sentence_changed)


func _refresh_spot_wrong_options() -> void:
	if _spot_wrong_option == null or _spot_sentence_edit == null:
		return
	var tokens := _sentence_to_tokens(_spot_sentence_edit.text)
	var previous := int(_spot_wrong_option.get_item_metadata(_spot_wrong_option.selected)) if _spot_wrong_option.selected >= 0 and _spot_wrong_option.item_count > 0 else 0
	_spot_wrong_option.clear()
	for index in tokens.size():
		_spot_wrong_option.add_item("%d: %s" % [index + 1, tokens[index]])
		_spot_wrong_option.set_item_metadata(index, index)
	if _spot_wrong_option.item_count > 0:
		_spot_wrong_option.select(clampi(previous, 0, _spot_wrong_option.item_count - 1))


func _on_spot_sentence_changed(_text: String) -> void:
	_refresh_spot_wrong_options()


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


func _collect_spot_error() -> Dictionary:
	var tokens := _sentence_to_tokens(_spot_sentence_edit.text if _spot_sentence_edit != null else "")
	var wrong_index := 0
	if _spot_wrong_option != null and _spot_wrong_option.selected >= 0 and _spot_wrong_option.item_count > 0:
		wrong_index = int(_spot_wrong_option.get_item_metadata(_spot_wrong_option.selected))
	var correction := _spot_correction_edit.text.strip_edges() if _spot_correction_edit != null else ""
	var fixes: Array = []
	if not correction.is_empty():
		fixes.append(correction)
	if _spot_extra_fixes_edit != null:
		for part in _spot_extra_fixes_edit.text.split(","):
			var cleaned := part.strip_edges()
			if not cleaned.is_empty() and not fixes.has(cleaned):
				fixes.append(cleaned)
	return {"tokens": tokens, "wrong_index": wrong_index, "fix_choices": fixes, "fix_answer": correction}


func _build_cell_editor(key: String, value: Variant) -> Control:
	var data: Dictionary = value as Dictionary if value is Dictionary else {}
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 8)
	var x_label := Label.new()
	x_label.text = "Spalte (0 = links, 4 = rechts)"
	x_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	FillTheme.style_label(x_label, 13, FillTheme.MUTED, true)
	row.add_child(x_label)
	var x_spin := _make_spinbox(0.0, 4.0, 1.0, float(data.get("x", 0)))
	row.add_child(x_spin)
	var y_label := Label.new()
	y_label.text = "Zeile (0 = oben, 4 = unten)"
	y_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	FillTheme.style_label(y_label, 13, FillTheme.MUTED, true)
	row.add_child(y_label)
	var y_spin := _make_spinbox(0.0, 4.0, 1.0, float(data.get("y", 0)))
	row.add_child(y_spin)
	_field_controls[key] = {"x": x_spin, "y": y_spin}
	return row


func _format_euro_cents(cents: int) -> String:
	return "%d,%02d" % [int(cents / 100), posmod(cents, 100)]


func _parse_euro_cents(text: String) -> int:
	var cleaned := text.strip_edges().replace("€", "").replace(" ", "")
	cleaned = cleaned.replace(",", ".")
	if cleaned.is_valid_float():
		return maxi(0, int(round(cleaned.to_float() * 100.0)))
	if cleaned.is_valid_int():
		return maxi(0, int(cleaned) * 100)
	return 0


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
	for child in _collection_list.get_children():
		_collection_list.remove_child(child)
		child.queue_free()
	_collection_buttons.clear()
	_filter_hint.text = "%s · %s" % [_subject_display(), GRADE_LABELS[clampi(_grade, 0, 4)]]
	var collections := TaskLibrary.get_collections(_subject_id, _grade)
	if collections.is_empty():
		var empty := Label.new()
		empty.text = "Noch keine eigene Sammlung für dieses Fach."
		empty.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		FillTheme.style_label(empty, 14, FillTheme.MUTED, false)
		_collection_list.add_child(empty)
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
		button.pressed.connect(_on_collection_selected.bind(path))
		_collection_list.add_child(button)
		_collection_buttons[path] = button
	_update_collection_button_styles()


func _update_collection_button_styles() -> void:
	for path in _collection_buttons.keys():
		var button := _collection_buttons[path] as Button
		if button == null:
			continue
		var selected := str(path) == _collection_path
		FillTheme.apply_button_skin(button, FillTheme.TEAL_STRONG if selected else FillTheme.WHITE, FillTheme.WHITE if selected else FillTheme.INK, 14)
		FillTheme.style_button_text(button, 14, FillTheme.WHITE if selected else FillTheme.INK)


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
	var payload := TaskLibrary.get_collection(path)
	if payload.is_empty():
		_set_status("Sammlung konnte nicht gelesen werden.", true)
		return
	var sections: Variant = payload.get("sections", [])
	if not (sections is Array) or (sections as Array).is_empty():
		_set_status("Sammlung enthält keinen Abschnitt.", true)
		return
	_collection = ((sections as Array)[0] as Dictionary).duplicate(true)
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
	_collection = {
		"id": TaskLibrary.make_section_id(_collection_subject, _collection_grade),
		"title": "Neue Sammlung",
		"instruction": "",
		"type": "choice",
		"tasks": []
	}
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
	var tasks: Variant = _collection.get("tasks", [])
	if not (tasks is Array) or (tasks as Array).is_empty():
		_set_status("Bitte zuerst mindestens eine Aufgabe anlegen.", true)
		return false
	_collection["title"] = _collection_title_edit.text.strip_edges()
	if str(_collection["title"]).is_empty():
		_collection["title"] = "Eigene Aufgaben"
	_collection["instruction"] = _collection_instruction_edit.text.strip_edges()
	_collection["type"] = str(_collection.get("type", "choice"))
	_collection["_created_at"] = _collection_created_at
	var result := TaskLibrary.save_collection(_collection_subject, _collection_grade, _collection, _collection_path)
	if not bool(result.get("ok", false)):
		_set_status(str(result.get("message", "Speichern fehlgeschlagen.")), true)
		return false
	var old_path := _collection_path
	_collection_path = str(result.get("path", _collection_path))
	_collection_dirty = false
	_refresh_collection_list()
	_update_collection_button_styles()
	_set_status(str(result.get("message", "Sammlung gespeichert.")), false)
	if not silent:
		SFXManager.play_success()
	if not old_path.is_empty() and old_path != _collection_path:
		pass
	return true


func _on_play_collection_pressed() -> void:
	SFXManager.play_click()
	if _collection.is_empty():
		_set_status("Bitte zuerst eine Sammlung anlegen.", true)
		return
	if _collection_path.is_empty() or _collection_dirty:
		if not _persist_collection(true):
			return
	var payload := TaskLibrary.get_collection(_collection_path)
	if payload.is_empty():
		_set_status("Die Sammlung konnte nicht geladen werden.", true)
		return
	var sections_value: Variant = payload.get("sections", [])
	if not (sections_value is Array) or (sections_value as Array).is_empty():
		_set_status("Die Sammlung enthält keinen Abschnitt.", true)
		return
	var section: Dictionary = (sections_value as Array)[0] as Dictionary
	var entry := {
		"source": "parent",
		"subject_id": str(payload.get("subject", _collection_subject)),
		"grade": int(payload.get("grade", _collection_grade)),
		"section_id": str(section.get("id", "")),
		"title": str(section.get("title", "Eigene Aufgaben")),
		"task_count": (section.get("tasks", []) as Array).size(),
		"created_at": str(payload.get("created_at", "")),
		"updated_at": str(payload.get("updated_at", "")),
		"path": _collection_path,
		"language": str(payload.get("language", "de")),
		"source_label": "Eltern",
		"pack_id": "",
		"pack_title": "",
		"pack_author": ""
	}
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
	if TaskLibrary.delete_collection(_collection_path):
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
	var tasks: Variant = _collection.get("tasks", [])
	if not (tasks is Array) or index < 0 or index >= (tasks as Array).size():
		return
	var copy := ((tasks as Array)[index] as Dictionary).duplicate(true)
	copy["id"] = TaskLibrary.make_task_id(str(_collection.get("id", "")), tasks as Array)
	(tasks as Array).append(copy)
	_collection["tasks"] = tasks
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
	_preview_signature = ""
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
		_preview_signature = ""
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
	if _preview_host == null:
		return
	for child in _preview_host.get_children():
		_preview_host.remove_child(child)
		child.queue_free()


func _show_preview_placeholder() -> void:
	if _preview_host == null:
		return
	_clear_preview()
	var label := Label.new()
	label.text = "Wähle eine Aufgabe zum Bearbeiten – hier erscheint die Vorschau."
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	FillTheme.style_label(label, 14, FillTheme.MUTED, false)
	_preview_host.add_child(label)
	if _preview_solution != null:
		_preview_solution.text = ""
	_preview_signature = ""


func _refresh_preview() -> void:
	if _preview_host == null:
		return
	if _task_editor == null or not _task_editor.visible:
		_show_preview_placeholder()
		return
	var task := _collect_current_task()
	if task.is_empty():
		_clear_preview()
		var problem := Label.new()
		problem.text = "Vorschau: " + (_form_error if not _form_error.is_empty() else "Bitte Felder ausfüllen.")
		problem.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		FillTheme.style_label(problem, 14, FillTheme.ORANGE, false)
		_preview_host.add_child(problem)
		if _preview_solution != null:
			_preview_solution.text = ""
		_preview_signature = ""
		return
	var signature := JSON.stringify(task)
	if signature == _preview_signature:
		return
	_preview_signature = signature
	_clear_preview()
	_preview_add_prompt(task)
	var type_id := str(task.get("type", "choice"))
	match type_id:
		"color_choice":
			_preview_color_choices(task)
		"choice", "audio", "drag", "teach_fill", "visual_choice":
			_preview_add_choices(task)
		"learn_quiz":
			_preview_learn_quiz(task)
		"puzzle":
			_preview_puzzle(task)
		"size_tap":
			_preview_size_tap(task)
		"clock_set":
			_preview_clock_set(task)
		"trace":
			_preview_trace(task)
		"place_parts":
			_preview_place_parts(task)
		"order":
			var tiles: Variant = task.get("tiles", [])
			_preview_add_text("Reihenfolge: " + _preview_join_array(tiles))
		"drag_count":
			_preview_add_text("Mengen ziehen: %d Teile" % int(task.get("available", 0)))
		"match_pairs", "memory":
			var pairs: Variant = task.get("pairs", [])
			_preview_add_text("Paare: %d" % ((pairs as Array).size() if pairs is Array else 0))
		"sort_bins":
			var bins: Variant = task.get("bins", [])
			_preview_add_text("Körbe: " + _preview_join_array(bins, "label"))
		"story":
			var cards: Variant = task.get("cards", [])
			_preview_add_text("Geschichte: %d Karten" % ((cards as Array).size() if cards is Array else 0))
		"spot_error":
			_preview_add_text("Fehler finden: " + _preview_join_array(task.get("tokens", []), "", " "))
		"scenario":
			var steps: Variant = task.get("steps", [])
			_preview_add_text("Alltagssituation: %d Schritte" % ((steps as Array).size() if steps is Array else 0))
		"source_check":
			_preview_add_text("Quelle prüfen: " + str(task.get("claim", "")))
		"experiment":
			_preview_add_text("Vermutung: " + str(task.get("predict_answer", "")))
		"number_line":
			_preview_add_text("Zahlenstrahl: %d bis %d" % [int(task.get("min", 0)), int(task.get("max", 0))])
		"balance":
			_preview_add_text("Waage: links %d" % int(task.get("left", 0)))
		"bar_model":
			_preview_add_text("Streifenmodell: " + _preview_join_array(task.get("parts", []), "", " + "))
		"money_pay":
			_preview_add_text("Bezahlen: %d,%02d €" % [int(task.get("price_cents", 0)) / 100, int(task.get("price_cents", 0)) % 100])
		"dictation":
			_preview_add_text("Diktat: Wort hören und schreiben")
		"keyboard":
			_preview_add_text("Freie Eingabe mit der Kinder-Tastatur")
		"numpad", "visual_numpad":
			_preview_add_text("Antwort mit dem Zahlenblock")
		"code":
			_preview_add_text("FillCode: 5×5-Feld")
		_:
			_preview_add_text(_type_label(type_id))
	if bool(task.get("scratchpad", false)):
		_preview_add_text("Mit Notizblatt: Kästchenpapier, Stift, Radieren, Löschen", FillTheme.TEAL_DEEP, 13)
	var answer := str(task.get("answer", "")).strip_edges()
	if answer.is_empty():
		answer = _compute_answer(task)
	if _preview_solution != null:
		_preview_solution.text = "Lösung: " + _preview_solution_text(task, answer)


## Liefert die Merksätze eines Lernkarten-Quiz aus info_items oder ersatzweise
## aus dem mehrzeiligen info-Feld (auch für ältere Aufgaben).
func _learn_quiz_facts(task: Dictionary) -> Array[String]:
	return TaskDefaults.learn_quiz_facts(task)


func _preview_learn_quiz(task: Dictionary) -> void:
	var facts := _learn_quiz_facts(task)
	var title_text := str(task.get("info_title", "")).strip_edges()
	if title_text.is_empty():
		title_text = "Wissen"
	var panel := PanelContainer.new()
	panel.add_theme_stylebox_override("panel", FillTheme.rounded_style(Color("#FFF8DE"), 14, 10, 8))
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 4)
	panel.add_child(box)
	var title := Label.new()
	title.text = title_text
	FillTheme.style_title(title, 14, FillTheme.TEAL_DEEP)
	box.add_child(title)
	if facts.is_empty():
		var empty := Label.new()
		empty.text = "Noch keine Merksätze eingetragen."
		empty.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		FillTheme.style_label(empty, 13, FillTheme.ORANGE, false)
		box.add_child(empty)
	else:
		for fact in facts:
			var fact_label := Label.new()
			fact_label.text = "• " + fact
			fact_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			FillTheme.style_label(fact_label, 13, FillTheme.INK, false)
			box.add_child(fact_label)
		var listen := Button.new()
		listen.text = "🔊 Merksätze anhören"
		listen.custom_minimum_size = Vector2(0, 38)
		listen.focus_mode = Control.FOCUS_ALL
		listen.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		listen.tooltip_text = "Merksätze vorlesen"
		FillTheme.apply_button_skin(listen, Color("#DDF4F7"), FillTheme.TEAL_DEEP, 12)
		FillTheme.style_button_text(listen, 14, FillTheme.TEAL_DEEP)
		listen.pressed.connect(func() -> void:
			TTSManager.speak(" ".join(facts), "en" if _subject_id == "fill_english" else "de")
		)
		box.add_child(listen)
	_preview_host.add_child(panel)
	_preview_add_choices(task)


func _preview_solution_text(task: Dictionary, answer: String) -> String:
	if answer.is_empty():
		return "noch offen"
	var type_id := str(task.get("type", ""))
	if type_id == "spot_error":
		var parts := answer.split(":", true, 1)
		if parts.size() == 2 and str(parts[0]).is_valid_int():
			return "Wort %d → %s" % [int(parts[0]) + 1, str(parts[1])]
	if type_id == "place_parts" or type_id == "sort_bins":
		return answer.replace("|", " · ").replace(":", ": ")
	return answer


func _preview_add_prompt(task: Dictionary) -> void:
	var prompt := str(task.get("prompt", "")).strip_edges()
	var label := Label.new()
	label.text = prompt if not prompt.is_empty() else "(Aufgabentext fehlt)"
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	FillTheme.style_title(label, 17, FillTheme.INK)
	_preview_host.add_child(label)
	var image_path := str(task.get("prompt_image", "")).strip_edges()
	if image_path.is_empty() or not ResourceLoader.exists(image_path):
		return
	var texture := load(image_path)
	if texture is Texture2D:
		var image := TextureRect.new()
		image.texture = texture as Texture2D
		image.custom_minimum_size = Vector2(120, 120)
		image.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		image.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		image.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		image.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_preview_host.add_child(image)


func _preview_add_text(text: String, color: Color = FillTheme.MUTED, font_size: int = 14) -> void:
	var label := Label.new()
	label.text = text
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	FillTheme.style_label(label, font_size, color, false)
	_preview_host.add_child(label)


func _preview_join_array(values: Variant, key: String = "", separator: String = ", ") -> String:
	if not (values is Array):
		return ""
	var parts: Array[String] = []
	for raw in (values as Array):
		if raw is Dictionary and not key.is_empty():
			parts.append(str((raw as Dictionary).get(key, "")))
		elif raw is Dictionary:
			parts.append(str((raw as Dictionary).get("value", (raw as Dictionary).get("label", ""))))
		else:
			parts.append(str(raw))
	return separator.join(parts)


func _preview_color_choices(task: Dictionary) -> void:
	var choices_value: Variant = task.get("choices", [])
	if not (choices_value is Array) or (choices_value as Array).is_empty():
		_preview_add_text("Noch keine Farben")
		return
	var flow := HFlowContainer.new()
	flow.alignment = FlowContainer.ALIGNMENT_CENTER
	flow.add_theme_constant_override("h_separation", 8)
	flow.add_theme_constant_override("v_separation", 8)
	for raw_choice in (choices_value as Array):
		if not (raw_choice is Dictionary):
			continue
		var choice := raw_choice as Dictionary
		var label := str(choice.get("label", choice.get("value", "")))
		var color_text := str(choice.get("color", "")).strip_edges()
		var color: Color = Color.from_string(color_text, Color("#DDE8EB")) if Color.html_is_valid(color_text) else Color("#DDE8EB")
		var swatch := PanelContainer.new()
		swatch.custom_minimum_size = Vector2(76, 52)
		swatch.tooltip_text = label
		swatch.add_theme_stylebox_override("panel", FillTheme.rounded_style(color, 14, 10, 8))
		if not bool(choice.get("hide_label", true)):
			var label_node := Label.new()
			label_node.text = label
			label_node.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			label_node.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
			var luminance := color.r * 0.299 + color.g * 0.587 + color.b * 0.114
			FillTheme.style_label(label_node, 15, FillTheme.INK if luminance > 0.6 else FillTheme.WHITE, true)
			swatch.add_child(label_node)
		flow.add_child(swatch)
	_preview_host.add_child(flow)


func _preview_add_choices(task: Dictionary) -> void:
	var choices_value: Variant = task.get("choices", [])
	if not (choices_value is Array) or (choices_value as Array).is_empty():
		_preview_add_text("Noch keine Antworten")
		return
	var shown := 0
	for raw in (choices_value as Array):
		if shown >= 4:
			break
		var label_text := ""
		var image_path := ""
		if raw is Dictionary:
			var choice := raw as Dictionary
			label_text = str(choice.get("label", choice.get("value", "")))
			image_path = str(choice.get("image", ""))
		else:
			label_text = str(raw)
		if label_text.is_empty() and image_path.is_empty():
			continue
		var panel := PanelContainer.new()
		panel.add_theme_stylebox_override("panel", FillTheme.rounded_style(Color.WHITE, 12, 8, 6))
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 6)
		panel.add_child(row)
		if not image_path.is_empty() and ResourceLoader.exists(image_path):
			var texture := load(image_path)
			if texture is Texture2D:
				var image := TextureRect.new()
				image.texture = texture as Texture2D
				image.custom_minimum_size = Vector2(38, 38)
				image.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
				image.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
				image.mouse_filter = Control.MOUSE_FILTER_IGNORE
				row.add_child(image)
		var label := Label.new()
		label.text = label_text
		label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		FillTheme.style_label(label, 14, FillTheme.INK, false)
		row.add_child(label)
		_preview_host.add_child(panel)
		shown += 1


func _preview_puzzle(task: Dictionary) -> void:
	var kind := str(task.get("puzzle_kind", ""))
	match kind:
		"number_house":
			var house := NumberHouse.new()
			house.custom_minimum_size = Vector2(220, 130)
			house.setup(
				int(task.get("roof", 10)),
				int(task.get("left", 0)),
				int(task.get("right", 0)),
				str(task.get("missing", "right"))
			)
			house.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
			_preview_host.add_child(house)
		"missing_number":
			var row := HBoxContainer.new()
			row.alignment = BoxContainer.ALIGNMENT_CENTER
			row.add_theme_constant_override("separation", 4)
			for token in _puzzle_equation_tokens(task):
				if token == "?":
					var blank := PanelContainer.new()
					blank.add_theme_stylebox_override("panel", FillTheme.rounded_style(Color("#FFF8D6"), 10, 6, 2))
					var blank_label := Label.new()
					blank_label.text = "?"
					blank_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
					FillTheme.style_title(blank_label, 22, FillTheme.MUTED)
					blank.add_child(blank_label)
					row.add_child(blank)
				else:
					var label := Label.new()
					label.text = token
					FillTheme.style_title(label, 22, FillTheme.TEAL_DEEP)
					row.add_child(label)
			_preview_host.add_child(row)
		"clock_read":
			var face := ClockFace.new()
			face.custom_minimum_size = Vector2(150, 150)
			face.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
			face.set_time(int(task.get("clock_hour", 12)), int(task.get("clock_minute", 0)))
			_preview_host.add_child(face)
			_preview_add_choices(task)
		"number_trace":
			var glyph := str(task.get("glyph", "3"))
			var label := Label.new()
			label.text = glyph
			label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			FillTheme.style_title(label, 64, Color("#DDE8EB"))
			_preview_host.add_child(label)
			_preview_add_text("Mit dem Finger nachspuren")
		"sound_picture":
			var animal := str(task.get("animal", ""))
			var image_path := AnimalSounds.image_path(animal)
			if not image_path.is_empty() and ResourceLoader.exists(image_path):
				var texture := load(image_path)
				if texture is Texture2D:
					var image := TextureRect.new()
					image.texture = texture as Texture2D
					image.custom_minimum_size = Vector2(90, 90)
					image.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
					image.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
					image.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
					image.mouse_filter = Control.MOUSE_FILTER_IGNORE
					_preview_host.add_child(image)
			_preview_add_text("🔊 %s" % AnimalSounds.audio_label(animal))
			_preview_add_choices(task)
		_:
			_preview_add_text("Bitte eine Puzzle-Art wählen")


func _preview_clock_set(task: Dictionary) -> void:
	var hour := int(task.get("hour", 12))
	var minute := int(task.get("minute", 0))
	var face := ClockFace.new()
	face.custom_minimum_size = Vector2(150, 150)
	face.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	face.set_show_24h(true)
	face.set_time(hour, minute)
	_preview_host.add_child(face)
	_preview_add_text("Uhr stellen: %02d:%02d Uhr" % [hour, minute])


func _preview_trace(task: Dictionary) -> void:
	var glyph := str(task.get("glyph", ""))
	var label := Label.new()
	label.text = glyph if not glyph.is_empty() else "?"
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	FillTheme.style_title(label, 64, Color("#DDE8EB"))
	_preview_host.add_child(label)
	_preview_add_text("Nachspuren")


func _preview_size_tap(task: Dictionary) -> void:
	var board := SizeTapBoard.new()
	board.custom_minimum_size = Vector2(320, 186)
	board.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	board.shape = str(task.get("shape", "dot")).to_lower()
	board.color_name = str(task.get("color", "teal")).to_lower()
	board.image_path = str(task.get("image", "")).strip_edges()
	var items_value: Variant = task.get("items", [])
	if items_value is Array:
		for raw_item in (items_value as Array):
			if not (raw_item is Dictionary):
				continue
			var item := (raw_item as Dictionary).duplicate(true)
			item["x"] = float(item.get("x", 0.0)) * 0.5
			item["y"] = float(item.get("y", 0.0)) * 0.5
			if item.has("size"):
				item["size"] = float(item.get("size", 0.0)) * 0.5
			if item.has("w"):
				item["w"] = float(item.get("w", 0.0)) * 0.5
			if item.has("h"):
				item["h"] = maxf(2.0, float(item.get("h", 0.0)) * 0.5)
			if item.has("r"):
				item["r"] = float(item.get("r", 0.0)) * 0.5
			if item.has("t"):
				item["t"] = maxf(1.0, float(item.get("t", 0.0)) * 0.5)
			board.items.append(item)
	_preview_host.add_child(board)
	_preview_add_text("Größen tippen · Ziel: %s" % str(task.get("target", "largest")))


func _preview_place_parts(task: Dictionary) -> void:
	var board_image := str(task.get("board_image", "")).strip_edges()
	if not board_image.is_empty() and ResourceLoader.exists(board_image):
		var texture := load(board_image)
		if texture is Texture2D:
			var image := TextureRect.new()
			image.texture = texture as Texture2D
			image.custom_minimum_size = Vector2(200, 120)
			image.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			image.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			image.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
			image.mouse_filter = Control.MOUSE_FILTER_IGNORE
			_preview_host.add_child(image)
	var pieces: Variant = task.get("pieces", [])
	_preview_add_text("Teile: " + _preview_join_array(pieces, "label"))
	var slots: Variant = task.get("slots", [])
	_preview_add_text("Felder: %d" % ((slots as Array).size() if slots is Array else 0))


func _puzzle_equation_tokens(task: Dictionary) -> Array[String]:
	return TaskAnswerCalculator.puzzle_equation_tokens(task)


func _split_equation_text(text: String) -> Array[String]:
	return TaskAnswerCalculator.split_equation_text(text)


func _fill_task_form() -> void:
	var task_type := str(_draft.get("type", _first_available_type())).to_lower()
	if _advanced_toggle != null:
		_advanced_toggle.set_pressed_no_signal(false)
	if _advanced_box != null:
		_advanced_box.visible = false
	_type_ids = _available_types(task_type)
	var selected := _type_ids.find(task_type)
	if selected < 0:
		task_type = _first_available_type()
		selected = _type_ids.find(task_type)
	_suppress_type_signal = true
	_task_type_option.clear()
	for type_id in _type_ids:
		_task_type_option.add_item(_type_label(type_id))
	_task_type_option.select(maxi(0, selected))
	_suppress_type_signal = false
	_task_prompt_edit.text = str(_draft.get("prompt", ""))
	_task_spoken_edit.text = str(_draft.get("spoken", ""))
	_task_hint_edit.text = str(_draft.get("hint", ""))
	_task_passage_edit.text = str(_draft.get("passage", ""))
	_prompt_image_edit.text = str(_draft.get("prompt_image", ""))
	_update_texture_preview(_prompt_image_preview, _prompt_image_edit.text)
	var answer_text := str(_draft.get("answer", ""))
	if task_type == "spot_error":
		answer_text = _spot_answer_display(answer_text)
	_task_answer_edit.text = answer_text
	if _task_scratchpad_check != null:
		_task_scratchpad_check.set_pressed_no_signal(bool(_draft.get("scratchpad", false)))
	_task_case_check.button_pressed = bool(_draft.get("case_sensitive", false))
	_task_shuffle_check.button_pressed = bool(_draft.get("shuffle", true))
	var has_optional := not str(_draft.get("spoken", "")).strip_edges().is_empty() \
		or not str(_draft.get("hint", "")).strip_edges().is_empty() \
		or not str(_draft.get("passage", "")).strip_edges().is_empty() \
		or not str(_draft.get("prompt_image", "")).strip_edges().is_empty()
	if _optional_toggle != null:
		_optional_toggle.set_pressed_no_signal(has_optional)
	if _optional_box != null:
		_optional_box.visible = has_optional
	_rebuild_type_fields()
	_update_advanced_text()
	_set_status("", false)
	_preview_signature = ""
	_refresh_preview()


func _on_task_type_selected(_index: int) -> void:
	if _suppress_type_signal:
		return
	var type_id := _type_ids[_task_type_option.selected] if _task_type_option.selected >= 0 and _task_type_option.selected < _type_ids.size() else _first_available_type()
	var common := _collect_common_fields()
	# Beim Wechsel der Aufgabenart den passenden Standardtext setzen, solange
	# der Elternbereich noch keinen eigenen Aufgabentext eingegeben hat.
	var previous_type := str(_draft.get("type", ""))
	var previous_default := str(TASK_TYPES.get(previous_type, {}).get("default_prompt", "")).strip_edges()
	var current_prompt := str(common.get("prompt", "")).strip_edges()
	if current_prompt.is_empty() or current_prompt == previous_default:
		common["prompt"] = str(TASK_TYPES.get(type_id, {}).get("default_prompt", ""))
		if _task_prompt_edit != null:
			_task_prompt_edit.text = str(common["prompt"])
	_draft = _default_task(type_id, common)
	_rebuild_type_fields()
	_update_advanced_text()
	_set_status(str(TASK_TYPES.get(type_id, {}).get("description", "")), false)
	_preview_signature = ""
	_refresh_preview()


func _collect_common_fields() -> Dictionary:
	var optional_active := _optional_fields_active()
	return {
		"type": _selected_type(),
		"prompt": _task_prompt_edit.text if _task_prompt_edit != null else "",
		"spoken": _task_spoken_edit.text if _task_spoken_edit != null and optional_active else "",
		"hint": _task_hint_edit.text if _task_hint_edit != null and optional_active else "",
		"passage": _task_passage_edit.text if _task_passage_edit != null and optional_active else "",
		"prompt_image": _prompt_image_edit.text if _prompt_image_edit != null and optional_active else "",
		"answer": _task_answer_edit.text if _task_answer_edit != null else "",
		"scratchpad": _task_scratchpad_check.button_pressed if _task_scratchpad_check != null else false,
		"case_sensitive": _task_case_check.button_pressed if _task_case_check != null else false,
		"shuffle": _task_shuffle_check.button_pressed if _task_shuffle_check != null else true
	}


func _selected_type() -> String:
	if _task_type_option == null or _task_type_option.selected < 0:
		return _first_available_type()
	var index := _task_type_option.selected
	if index >= 0 and index < _type_ids.size():
		return _type_ids[index]
	return _first_available_type()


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


func _on_advanced_toggled(pressed: bool) -> void:
	if _advanced_box != null:
		_advanced_box.visible = pressed


func _on_optional_toggled(pressed: bool) -> void:
	if _optional_box != null:
		_optional_box.visible = pressed
	_preview_signature = ""
	_refresh_preview()


func _on_scratchpad_toggled(pressed: bool) -> void:
	_draft["scratchpad"] = pressed
	_preview_signature = ""
	_refresh_preview()


func _optional_fields_active() -> bool:
	return _optional_toggle == null or _optional_toggle.button_pressed


func _puzzle_uses_number_house_ui() -> bool:
	return str(_draft.get("puzzle_kind", "number_house")).to_lower() == "number_house"


func _rebuild_type_fields() -> void:
	for child in _type_fields_host.get_children():
		_type_fields_host.remove_child(child)
		child.queue_free()
	_field_controls.clear()
	_asset_controls.clear()
	_choice_rows.clear()
	_color_choice_rows.clear()
	_pair_rows.clear()
	_sort_bin_rows.clear()
	_sort_tile_rows.clear()
	_scene_item_rows.clear()
	_story_card_rows.clear()
	_story_question_rows.clear()
	_scenario_step_rows.clear()
	_criteria_rows.clear()
	_point_rows.clear()
	_spot_sentence_edit = null
	_spot_wrong_option = null
	_spot_correction_edit = null
	_spot_extra_fixes_edit = null
	var type_id := _selected_type()
	var description := str(TASK_TYPES.get(type_id, {}).get("description", ""))
	if not description.is_empty():
		var info := Label.new()
		info.text = description
		info.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		FillTheme.style_label(info, 13, FillTheme.MUTED, false)
		_type_fields_host.add_child(info)
	var puzzle_number_house := type_id == "puzzle" and _puzzle_uses_number_house_ui()
	for raw_field in _type_fields(type_id):
		if not (raw_field is Dictionary):
			continue
		var field := raw_field as Dictionary
		var key := str(field.get("key", ""))
		if puzzle_number_house and not PUZZLE_NUMBER_HOUSE_FIELDS.has(key):
			continue
		var label := str(field.get("label", key))
		var kind := str(field.get("kind", "text"))
		var value: Variant = _draft.get(key, field.get("default", _empty_for_kind(kind)))
		var label_node := Label.new()
		label_node.text = label
		FillTheme.style_label(label_node, 13, FillTheme.MUTED, true)
		_type_fields_host.add_child(label_node)
		match kind:
			"text":
				var edit := _make_line_edit(str(field.get("hint", "")))
				edit.text = str(value)
				_type_fields_host.add_child(edit)
				_field_controls[key] = edit
			"multiline":
				var edit := _make_text_edit(64)
				edit.text = str(value)
				_type_fields_host.add_child(edit)
				_field_controls[key] = edit
			"int", "float":
				var spin := SpinBox.new()
				spin.custom_minimum_size = Vector2(0, 38)
				spin.min_value = float(field.get("min", -9999))
				spin.max_value = float(field.get("max", 9999))
				spin.step = 1.0 if kind == "int" else 0.05
				spin.value = float(value)
				spin.add_theme_font_size_override("font_size", 15)
				_type_fields_host.add_child(spin)
				_field_controls[key] = spin
			"index1":
				var spin := SpinBox.new()
				spin.custom_minimum_size = Vector2(0, 38)
				spin.min_value = 1
				spin.max_value = float(field.get("max", 20))
				spin.step = 1.0
				spin.value = float(int(value) + 1)
				spin.add_theme_font_size_override("font_size", 15)
				_type_fields_host.add_child(spin)
				_field_controls[key] = spin
			"euro":
				var edit := _make_line_edit("z. B. 3,50")
				edit.text = _format_euro_cents(int(value))
				_type_fields_host.add_child(edit)
				_field_controls[key] = edit
			"dropdown":
				var option := OptionButton.new()
				option.custom_minimum_size = Vector2(0, 40)
				option.focus_mode = Control.FOCUS_ALL
				option.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
				FillTheme.apply_button_skin(option, FillTheme.WHITE, FillTheme.TEAL_DEEP, 14)
				FillTheme.style_button_text(option, 15, FillTheme.TEAL_DEEP)
				var options: Variant = field.get("options", [])
				var selected := 0
				var option_index := 0
				if options is Array:
					for raw_option in (options as Array):
						if raw_option is Dictionary:
							var option_data := raw_option as Dictionary
							var option_value := str(option_data.get("value", ""))
							option.add_item(str(option_data.get("label", option_value)))
							option.set_item_metadata(option_index, option_value)
							if option_value == str(value):
								selected = option_index
						else:
							option.add_item(str(raw_option))
							option.set_item_metadata(option_index, str(raw_option))
							if str(raw_option) == str(value):
								selected = option_index
						option_index += 1
				option.select(selected)
				option.item_selected.connect(func(index: int) -> void:
					_draft[key] = str(option.get_item_metadata(index))
				)
				_type_fields_host.add_child(option)
				_field_controls[key] = option
			"cell":
				_type_fields_host.add_child(_build_cell_editor(key, value))
			"sort_bins":
				_build_sort_bins_editor(value)
			"scene_items":
				_build_scene_items_editor(value)
			"story_cards":
				_build_story_cards_editor(value)
			"story_questions":
				_build_story_questions_editor(value)
			"scenario_steps":
				_build_scenario_steps_editor(value)
			"criteria":
				_build_criteria_editor(value)
			"points":
				_build_points_editor(value)
			"spot_error":
				_build_spot_error_editor(value)
			"coins":
				_build_coins_editor(key, value)
			"bool":
				var check := CheckBox.new()
				check.button_pressed = bool(value)
				check.add_theme_font_size_override("font_size", 14)
				_type_fields_host.add_child(check)
				_field_controls[key] = check
			"lines":
				var edit := _make_text_edit(74)
				edit.text = _items_to_lines(value)
				_type_fields_host.add_child(edit)
				_field_controls[key] = edit
			"csv":
				var edit := _make_line_edit("Mit Komma trennen")
				edit.text = _items_to_csv(value)
				_type_fields_host.add_child(edit)
				_field_controls[key] = edit
			"asset":
				_type_fields_host.add_child(_make_asset_field(key, value, str(field.get("asset_mode", "image"))))
			"animal":
				_type_fields_host.add_child(_make_animal_field(key, str(value)))
			"json":
				var edit := _make_text_edit(90)
				edit.add_theme_font_override("font", FillTheme.regular_font())
				edit.add_theme_font_size_override("font_size", 13)
				edit.text = JSON.stringify(value, "\t", false) if not (value == null) else "{}"
				_type_fields_host.add_child(edit)
				_field_controls[key] = edit
			"choices":
				_build_choices_editor(value)
			"color_choices":
				_build_color_choices_editor(value)
			"pairs":
				_build_pairs_editor(value)
			_:
				var edit := _make_line_edit("")
				edit.text = str(value)
				_type_fields_host.add_child(edit)
				_field_controls[key] = edit


func _make_asset_field(key: String, value: Variant, mode: String) -> Control:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 6)
	var path_edit := _make_line_edit("res://assets/...")
	path_edit.text = str(value)
	path_edit.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(path_edit)
	var choose := Button.new()
	choose.text = "Asset wählen"
	choose.custom_minimum_size = Vector2(130, 38)
	choose.focus_mode = Control.FOCUS_ALL
	choose.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	FillTheme.apply_button_skin(choose, FillTheme.WHITE, FillTheme.TEAL_DEEP, 12)
	FillTheme.style_button_text(choose, 13, FillTheme.TEAL_DEEP)
	choose.pressed.connect(_open_asset_picker.bind(mode, {"kind": "dynamic", "key": key}))
	row.add_child(choose)
	var preview := TextureRect.new()
	preview.custom_minimum_size = Vector2(46, 46)
	preview.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	preview.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	preview.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_child(preview)
	if mode == "image":
		_update_texture_preview(preview, path_edit.text)
	else:
		var audio_badge := Label.new()
		audio_badge.text = "♪"
		audio_badge.custom_minimum_size = Vector2(46, 46)
		audio_badge.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		audio_badge.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		FillTheme.style_title(audio_badge, 24, FillTheme.TEAL_DEEP)
		row.add_child(audio_badge)
		preview = null
	var clear := Button.new()
	clear.text = "Entfernen"
	clear.custom_minimum_size = Vector2(110, 38)
	clear.focus_mode = Control.FOCUS_ALL
	clear.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	FillTheme.apply_button_skin(clear, Color("#E4E9EC"), FillTheme.INK, 12)
	FillTheme.style_button_text(clear, 13, FillTheme.INK)
	clear.pressed.connect(func() -> void:
		path_edit.text = ""
		if preview != null:
			_update_texture_preview(preview, "")
		_preview_signature = ""
		_refresh_preview()
	)
	row.add_child(clear)
	if mode == "image" and preview != null:
		path_edit.text_changed.connect(func(text: String) -> void: _update_texture_preview(preview, text))
	_asset_controls[key] = {"path": path_edit, "preview": preview, "mode": mode}
	return row


func _make_animal_field(key: String, value: String) -> Control:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 6)
	var option := OptionButton.new()
	option.custom_minimum_size = Vector2(0, 40)
	option.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	option.focus_mode = Control.FOCUS_ALL
	option.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	FillTheme.apply_button_skin(option, FillTheme.WHITE, FillTheme.TEAL_DEEP, 14)
	FillTheme.style_button_text(option, 15, FillTheme.TEAL_DEEP)
	option.add_item("— kein Geräusch —")
	option.set_item_metadata(0, "")
	var selected := 0
	for animal in AnimalSounds.all():
		var animal_id := str(animal.get("id", ""))
		var index := option.item_count
		option.add_item(AnimalSounds.menu_label(animal_id, "en" if _subject_id == "fill_english" else "de"))
		option.set_item_metadata(index, animal_id)
		if animal_id == value:
			selected = index
	if option.item_count > 0:
		option.select(selected)
	row.add_child(option)
	var play := Button.new()
	play.text = "🔊 Anhören"
	play.custom_minimum_size = Vector2(130, 40)
	play.focus_mode = Control.FOCUS_ALL
	play.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	FillTheme.apply_button_skin(play, Color("#DDF4F7"), FillTheme.TEAL_DEEP, 14)
	FillTheme.style_button_text(play, 14, FillTheme.TEAL_DEEP)
	play.disabled = _animal_id_at(option, option.selected).is_empty()
	row.add_child(play)
	var fill := Button.new()
	fill.text = "4 Bilder einsetzen"
	fill.custom_minimum_size = Vector2(190, 40)
	fill.focus_mode = Control.FOCUS_ALL
	fill.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	FillTheme.apply_button_skin(fill, FillTheme.WHITE, FillTheme.TEAL_DEEP, 14)
	FillTheme.style_button_text(fill, 14, FillTheme.TEAL_DEEP)
	fill.disabled = play.disabled
	row.add_child(fill)
	option.item_selected.connect(func(index: int) -> void:
		var animal_id := _animal_id_at(option, index)
		play.disabled = animal_id.is_empty()
		fill.disabled = animal_id.is_empty()
	)
	play.pressed.connect(func() -> void:
		var animal_id := _animal_id_at(option, option.selected)
		if not animal_id.is_empty():
			AnimalSounds.play(animal_id)
	)
	fill.pressed.connect(func() -> void:
		var animal_id := _animal_id_at(option, option.selected)
		if not animal_id.is_empty():
			_fill_animal_choices(animal_id)
	)
	_field_controls[key] = option
	return row


func _animal_id_at(option: OptionButton, index: int) -> String:
	if option == null or index < 0 or index >= option.item_count:
		return ""
	return str(option.get_item_metadata(index))


func _fill_animal_choices(animal_id: String) -> void:
	if not AnimalSounds.has_sound(animal_id):
		return
	var language := "en" if _subject_id == "fill_english" else "de"
	var others: Array[Dictionary] = []
	for animal in AnimalSounds.all():
		if str(animal.get("id", "")) != animal_id:
			others.append(animal)
	others.shuffle()
	var wanted := AnimalSounds.label(animal_id, language)
	var choices: Array = [{"value": wanted, "label": wanted, "image": AnimalSounds.image_path(animal_id)}]
	for index in mini(3, others.size()):
		var other := others[index]
		var text := str(other.get(language, other.get("de", other.get("id", ""))))
		var choice := {"value": text, "label": text}
		var image := str(other.get("image", ""))
		if not image.is_empty():
			choice["image"] = image
		choices.append(choice)
	choices.shuffle()
	_draft["animal"] = animal_id
	_draft["choices"] = choices
	_task_answer_edit.text = wanted
	_draft["answer"] = wanted
	_rebuild_type_fields()
	_set_status("Geräusch %s eingesetzt. Antworten kannst du oben anpassen." % wanted, false)


func _fill_clock_choices(hour: int, minute: int) -> void:
	var base := "%02d:%02d" % [_wrap_clock_hour(hour), posmod(minute, 60)]
	var options: Array[String] = [base]
	var candidates: Array[String] = [
		"%02d:%02d" % [_wrap_clock_hour(hour + 1), posmod(minute, 60)],
		"%02d:%02d" % [_wrap_clock_hour(hour - 1), posmod(minute, 60)],
		"%02d:%02d" % [_wrap_clock_hour(hour), posmod(minute + 15, 60)],
		"%02d:%02d" % [_wrap_clock_hour(hour), posmod(minute - 15, 60)],
		"%02d:%02d" % [_wrap_clock_hour(hour + 2), posmod(minute, 60)],
		"%02d:%02d" % [_wrap_clock_hour(hour - 2), posmod(minute, 60)]
	]
	for candidate in candidates:
		if not options.has(candidate):
			options.append(candidate)
		if options.size() >= 4:
			break
	var choices: Array = []
	for option in options:
		choices.append({"value": option, "label": option})
	choices.shuffle()
	_draft["puzzle_kind"] = "clock_read"
	_draft["choices"] = choices
	_draft["clock_hour"] = hour
	_draft["clock_minute"] = minute
	_task_answer_edit.text = base
	_draft["answer"] = base
	_rebuild_type_fields()
	_set_status("Zeitangaben eingesetzt. Du kannst sie oben anpassen.", false)


func _wrap_clock_hour(hour: int) -> int:
	return posmod(hour - 1, 12) + 1


func _build_choices_editor(value: Variant) -> void:
	if _selected_type() == "visual_choice":
		_build_visual_choice_number_editor(value)
		return
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 6)
	_type_fields_host.add_child(box)
	var header := HBoxContainer.new()
	header.add_theme_constant_override("separation", 6)
	box.add_child(header)
	var hint := Label.new()
	hint.text = "Richtige Antwort markieren, Bilder wählen, Farbfelder optional."
	hint.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	FillTheme.style_label(hint, 12, FillTheme.MUTED, false)
	header.add_child(hint)
	var add := _make_small_button("+ Auswahl", Color("#DDF4F7"), FillTheme.TEAL_DEEP)
	add.pressed.connect(_add_choice_row.bind(box, "", "", "", false))
	header.add_child(add)
	var choices: Array = []
	if value is Array:
		choices = value as Array
	if choices.is_empty():
		choices = [{"value": "", "label": ""}, {"value": "", "label": ""}]
	for raw_choice in choices:
		var choice: Dictionary = {}
		if raw_choice is Dictionary:
			choice = raw_choice as Dictionary
		else:
			choice = {"value": str(raw_choice), "label": str(raw_choice)}
		_add_choice_row(
			box,
			str(choice.get("label", choice.get("value", ""))),
			str(choice.get("value", choice.get("label", ""))),
			str(choice.get("image", "")),
			bool(choice.get("hide_label", false)),
			str(choice.get("color", ""))
		)


func _color_palette_index_for(choice: Dictionary) -> int:
	var color_hex := str(choice.get("color", "")).strip_edges().to_upper()
	if not color_hex.is_empty():
		for index in COLOR_PALETTE.size():
			var entry := COLOR_PALETTE[index] as Dictionary
			if str(entry.get("color", "")).to_upper() == color_hex:
				return index
	var label_key := str(choice.get("label", choice.get("value", ""))).strip_edges().to_lower()
	if not label_key.is_empty():
		for index in COLOR_PALETTE.size():
			var entry := COLOR_PALETTE[index] as Dictionary
			if str(entry.get("value", "")).to_lower() == label_key or str(entry.get("label", "")).to_lower() == label_key:
				return index
	return 0


func _next_color_palette_index() -> int:
	var used: Dictionary = {}
	for row in _color_choice_rows:
		if bool(row.get("removed", false)):
			continue
		var option := row.get("color_option") as OptionButton
		if option != null and option.selected >= 0:
			used[option.selected] = true
	for index in COLOR_PALETTE.size():
		if not used.has(index):
			return index
	return maxi(0, COLOR_PALETTE.size() - 1)


func _build_color_choices_editor(value: Variant) -> void:
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 6)
	_type_fields_host.add_child(box)
	var header := HBoxContainer.new()
	header.add_theme_constant_override("separation", 6)
	box.add_child(header)
	var hint := Label.new()
	hint.text = "Farbfelder für die Antworten. Eine Farbe als richtig markieren; Namen können optional angezeigt werden."
	hint.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	FillTheme.style_label(hint, 12, FillTheme.MUTED, false)
	header.add_child(hint)
	var add := _make_small_button("+ Farbe", Color("#DDF4F7"), FillTheme.TEAL_DEEP)
	add.pressed.connect(_add_color_choice_row.bind(box, -1, "", false))
	header.add_child(add)
	var choices: Array = []
	if value is Array:
		choices = value as Array
	if choices.is_empty():
		for index in 3:
			choices.append(COLOR_PALETTE[index])
	for raw_choice in choices:
		var choice: Dictionary = raw_choice as Dictionary if raw_choice is Dictionary else {}
		var palette_index := _color_palette_index_for(choice)
		var palette := COLOR_PALETTE[palette_index] as Dictionary
		var label_text := str(choice.get("label", palette.get("label", ""))).strip_edges()
		var show_name := not bool(choice.get("hide_label", true))
		_add_color_choice_row(box, palette_index, label_text, show_name)


func _add_color_choice_row(box: VBoxContainer, palette_index: int, label_text: String, show_name: bool) -> void:
	var safe_index := palette_index
	if safe_index < 0:
		safe_index = _next_color_palette_index()
	safe_index = clampi(safe_index, 0, COLOR_PALETTE.size() - 1)
	var palette := COLOR_PALETTE[safe_index] as Dictionary
	if label_text.strip_edges().is_empty():
		label_text = str(palette.get("label", ""))
	var panel := PanelContainer.new()
	panel.add_theme_stylebox_override("panel", FillTheme.rounded_style(FillTheme.WHITE, 12, 8, 5))
	box.add_child(panel)
	var content := VBoxContainer.new()
	content.add_theme_constant_override("separation", 4)
	panel.add_child(content)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 6)
	content.add_child(row)
	var swatch := ColorRect.new()
	swatch.custom_minimum_size = Vector2(34, 34)
	swatch.color = Color.from_string(str(palette.get("color", "#E53935")), Color("#E53935"))
	swatch.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_child(swatch)
	var color_option := OptionButton.new()
	color_option.custom_minimum_size = Vector2(118, 36)
	color_option.focus_mode = Control.FOCUS_ALL
	color_option.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	FillTheme.apply_button_skin(color_option, FillTheme.WHITE, FillTheme.TEAL_DEEP, 12)
	FillTheme.style_button_text(color_option, 14, FillTheme.TEAL_DEEP)
	for index in COLOR_PALETTE.size():
		var entry := COLOR_PALETTE[index] as Dictionary
		color_option.add_item(str(entry.get("label", "")))
		color_option.set_item_metadata(index, index)
	color_option.select(safe_index)
	row.add_child(color_option)
	var label_edit := _make_line_edit("Name (z. B. Rot)")
	label_edit.text = label_text
	label_edit.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(label_edit)
	var correct := CheckBox.new()
	correct.text = "richtig"
	correct.add_theme_font_size_override("font_size", 13)
	row.add_child(correct)
	var remove := _make_small_button("×", FillTheme.ERROR, FillTheme.WHITE)
	remove.custom_minimum_size = Vector2(40, 34)
	row.add_child(remove)
	var show_check := CheckBox.new()
	show_check.text = "Name auf dem Farbfeld anzeigen"
	show_check.button_pressed = show_name
	show_check.add_theme_font_size_override("font_size", 12)
	content.add_child(show_check)
	_color_choice_rows.append({
		"panel": panel,
		"swatch": swatch,
		"color_option": color_option,
		"label": label_edit,
		"show_name": show_check,
		"correct": correct,
		"remove": remove,
		"removed": false,
		"box": box
	})
	var row_index := _color_choice_rows.size() - 1
	color_option.item_selected.connect(_on_color_choice_palette_selected.bind(row_index))
	label_edit.text_changed.connect(_on_color_choice_label_changed.bind(row_index))
	correct.toggled.connect(_on_color_choice_correct_toggled.bind(row_index))
	remove.pressed.connect(_on_remove_color_choice_pressed.bind(row_index))
	var answer := _task_answer_edit.text.strip_edges().to_lower() if _task_answer_edit != null else ""
	correct.set_pressed_no_signal(not answer.is_empty() and label_text.strip_edges().to_lower() == answer)


func _on_color_choice_palette_selected(index: int, row_index: int) -> void:
	if row_index < 0 or row_index >= _color_choice_rows.size():
		return
	var row := _color_choice_rows[row_index] as Dictionary
	if bool(row.get("removed", false)):
		return
	var safe_index := clampi(index, 0, COLOR_PALETTE.size() - 1)
	var palette := COLOR_PALETTE[safe_index] as Dictionary
	var label := str(palette.get("label", ""))
	var label_edit := row.get("label") as LineEdit
	if label_edit != null:
		label_edit.text = label
	var swatch := row.get("swatch") as ColorRect
	if swatch != null:
		swatch.color = Color.from_string(str(palette.get("color", "#E53935")), Color("#E53935"))
	var correct := row.get("correct") as CheckBox
	if correct != null and correct.button_pressed and _task_answer_edit != null:
		_task_answer_edit.text = label.to_lower()


func _on_color_choice_label_changed(text: String, row_index: int) -> void:
	if row_index < 0 or row_index >= _color_choice_rows.size():
		return
	var row := _color_choice_rows[row_index] as Dictionary
	var correct := row.get("correct") as CheckBox
	if correct == null or not correct.button_pressed:
		return
	if _task_answer_edit != null:
		_task_answer_edit.text = text.strip_edges().to_lower()


func _on_color_choice_correct_toggled(pressed: bool, row_index: int) -> void:
	if not pressed or row_index < 0 or row_index >= _color_choice_rows.size():
		return
	for index in _color_choice_rows.size():
		if index == row_index:
			continue
		var other := _color_choice_rows[index].get("correct") as CheckBox
		if other != null:
			other.set_pressed_no_signal(false)
	var row := _color_choice_rows[row_index] as Dictionary
	var label_edit := row.get("label") as LineEdit
	if label_edit != null and _task_answer_edit != null:
		var label_text := label_edit.text.strip_edges()
		_task_answer_edit.text = label_text.to_lower()
		var default_prompt := str(TASK_TYPES.get("color_choice", {}).get("default_prompt", ""))
		if _task_prompt_edit != null:
			var current_prompt := _task_prompt_edit.text.strip_edges()
			if current_prompt.is_empty() or current_prompt == default_prompt:
				_task_prompt_edit.text = "Drücke auf %s." % label_text


func _on_remove_color_choice_pressed(row_index: int) -> void:
	if row_index < 0 or row_index >= _color_choice_rows.size():
		return
	SFXManager.play_click()
	var row := _color_choice_rows[row_index] as Dictionary
	row["removed"] = true
	var panel := row.get("panel") as Control
	if panel != null:
		panel.visible = false


func _serialize_color_choices() -> Array:
	var choices: Array = []
	for row in _color_choice_rows:
		if bool(row.get("removed", false)):
			continue
		var option := row.get("color_option") as OptionButton
		var palette_index := 0
		if option != null and option.selected >= 0:
			palette_index = clampi(option.selected, 0, COLOR_PALETTE.size() - 1)
		var palette := COLOR_PALETTE[palette_index] as Dictionary
		var label_edit := row.get("label") as LineEdit
		var label := label_edit.text.strip_edges() if label_edit != null else ""
		if label.is_empty():
			label = str(palette.get("label", ""))
		var show_check := row.get("show_name") as BaseButton
		choices.append({
			"value": label.to_lower(),
			"label": label,
			"color": str(palette.get("color", "#E53935")),
			"hide_label": not (show_check.button_pressed if show_check != null else false)
		})
	return choices


func _build_visual_choice_number_editor(value: Variant) -> void:
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 6)
	_type_fields_host.add_child(box)
	var header := HBoxContainer.new()
	header.add_theme_constant_override("separation", 6)
	box.add_child(header)
	var hint := Label.new()
	hint.text = "Zahlen zur Auswahl – eine Zahl pro Möglichkeit, keine Bilder. Die richtige Zahl markieren."
	hint.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	FillTheme.style_label(hint, 12, FillTheme.MUTED, false)
	header.add_child(hint)
	var add := _make_small_button("+ Zahl", Color("#DDF4F7"), FillTheme.TEAL_DEEP)
	add.pressed.connect(_add_visual_choice_number_row.bind(box, ""))
	header.add_child(add)
	var choices: Array = []
	if value is Array:
		choices = value as Array
	if choices.is_empty():
		choices = ["4", "5", "6"]
	for raw_choice in choices:
		var text := ""
		if raw_choice is Dictionary:
			var choice := raw_choice as Dictionary
			text = str(choice.get("label", choice.get("value", "")))
		else:
			text = str(raw_choice)
		_add_visual_choice_number_row(box, text)


func _add_visual_choice_number_row(box: VBoxContainer, text: String) -> void:
	var panel := PanelContainer.new()
	panel.add_theme_stylebox_override("panel", FillTheme.rounded_style(FillTheme.WHITE, 12, 8, 5))
	box.add_child(panel)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 6)
	panel.add_child(row)
	var number_edit := _make_line_edit("Zahl")
	number_edit.text = text
	number_edit.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(number_edit)
	var correct := CheckBox.new()
	correct.text = "richtig"
	correct.add_theme_font_size_override("font_size", 13)
	row.add_child(correct)
	var remove := _make_small_button("×", FillTheme.ERROR, FillTheme.WHITE)
	remove.custom_minimum_size = Vector2(40, 34)
	row.add_child(remove)
	_choice_rows.append({
		"panel": panel,
		"label": number_edit,
		"value": number_edit,
		"image": null,
		"preview": null,
		"color": null,
		"hide": null,
		"correct": correct,
		"asset_button": null,
		"remove_button": remove,
		"removed": false,
		"box": box
	})
	var row_index := _choice_rows.size() - 1
	number_edit.text_changed.connect(_on_choice_text_changed.bind(row_index))
	correct.toggled.connect(_on_choice_correct_toggled.bind(row_index))
	remove.pressed.connect(_on_remove_choice_pressed.bind(row_index))
	var answer := _task_answer_edit.text.strip_edges()
	correct.set_pressed_no_signal(not answer.is_empty() and text.strip_edges() == answer)


func _add_choice_row(box: VBoxContainer, label: String, value: String, image: String, hide_label: bool, color: String = "") -> void:
	var panel := PanelContainer.new()
	panel.add_theme_stylebox_override("panel", FillTheme.rounded_style(FillTheme.WHITE, 12, 8, 5))
	box.add_child(panel)
	var content := VBoxContainer.new()
	content.add_theme_constant_override("separation", 4)
	panel.add_child(content)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 6)
	content.add_child(row)
	var label_edit := _make_line_edit("Text")
	label_edit.text = label
	label_edit.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(label_edit)
	var value_edit := _make_line_edit("Wert (optional)")
	value_edit.text = value
	value_edit.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(value_edit)
	var correct := CheckBox.new()
	correct.text = "richtig"
	correct.add_theme_font_size_override("font_size", 13)
	row.add_child(correct)
	var remove := _make_small_button("×", FillTheme.ERROR, FillTheme.WHITE)
	remove.custom_minimum_size = Vector2(40, 34)
	row.add_child(remove)
	var details := HBoxContainer.new()
	details.add_theme_constant_override("separation", 6)
	content.add_child(details)
	var image_edit := _make_line_edit("Bildpfad (optional)")
	image_edit.text = image
	image_edit.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	details.add_child(image_edit)
	var asset := _make_small_button("Bild", FillTheme.WHITE, FillTheme.TEAL_DEEP)
	details.add_child(asset)
	var preview := TextureRect.new()
	preview.custom_minimum_size = Vector2(38, 38)
	preview.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	preview.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	preview.mouse_filter = Control.MOUSE_FILTER_IGNORE
	details.add_child(preview)
	_update_texture_preview(preview, image)
	var color_edit := _make_line_edit("#FF0000 (optional)")
	color_edit.text = color
	color_edit.custom_minimum_size = Vector2(140, 34)
	details.add_child(color_edit)
	var hide := CheckBox.new()
	hide.text = "Label aus"
	hide.button_pressed = hide_label
	hide.add_theme_font_size_override("font_size", 12)
	details.add_child(hide)
	var row_data := {
		"panel": panel,
		"label": label_edit,
		"value": value_edit,
		"image": image_edit,
		"preview": preview,
		"color": color_edit,
		"hide": hide,
		"correct": correct,
		"asset_button": asset,
		"remove_button": remove,
		"removed": false,
		"box": box
	}
	_choice_rows.append(row_data)
	var row_index := _choice_rows.size() - 1
	image_edit.text_changed.connect(_on_choice_image_changed.bind(row_index))
	label_edit.text_changed.connect(_on_choice_text_changed.bind(row_index))
	value_edit.text_changed.connect(_on_choice_text_changed.bind(row_index))
	correct.toggled.connect(_on_choice_correct_toggled.bind(row_index))
	asset.pressed.connect(_open_asset_picker.bind("image", {"kind": "choice", "index": row_index}))
	remove.pressed.connect(_on_remove_choice_pressed.bind(row_index))
	var answer := _task_answer_edit.text.strip_edges()
	if not answer.is_empty() and (value == answer or label == answer):
		correct.button_pressed = true
	else:
		correct.button_pressed = false


func _on_choice_image_changed(path: String, row_index: int) -> void:
	if row_index < 0 or row_index >= _choice_rows.size():
		return
	var preview := _choice_rows[row_index].get("preview") as TextureRect
	_update_texture_preview(preview, path)


func _on_choice_correct_toggled(pressed: bool, row_index: int) -> void:
	if not pressed or row_index < 0 or row_index >= _choice_rows.size():
		return
	for index in _choice_rows.size():
		if index == row_index:
			continue
		var other := _choice_rows[index].get("correct") as CheckBox
		if other != null:
			other.set_pressed_no_signal(false)
	var label_edit := _choice_rows[row_index].get("label") as LineEdit
	var value_edit := _choice_rows[row_index].get("value") as LineEdit
	var value := value_edit.text.strip_edges() if value_edit != null else ""
	if value.is_empty() and label_edit != null:
		value = label_edit.text.strip_edges()
	_task_answer_edit.text = value


func _on_choice_text_changed(_text: String, row_index: int) -> void:
	if row_index < 0 or row_index >= _choice_rows.size():
		return
	var correct := _choice_rows[row_index].get("correct") as CheckBox
	if correct == null or not correct.button_pressed:
		return
	var label_edit := _choice_rows[row_index].get("label") as LineEdit
	var value_edit := _choice_rows[row_index].get("value") as LineEdit
	var value := value_edit.text.strip_edges() if value_edit != null else ""
	if value.is_empty() and label_edit != null:
		value = label_edit.text.strip_edges()
	_task_answer_edit.text = value


func _on_remove_choice_pressed(row_index: int) -> void:
	if row_index < 0 or row_index >= _choice_rows.size():
		return
	SFXManager.play_click()
	var row := _choice_rows[row_index]
	row["removed"] = true
	var panel := row.get("panel") as Control
	if panel != null:
		panel.visible = false


func _build_pairs_editor(value: Variant) -> void:
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 6)
	_type_fields_host.add_child(box)
	var header := HBoxContainer.new()
	header.add_theme_constant_override("separation", 6)
	box.add_child(header)
	var hint := Label.new()
	hint.text = "Jedes Paar: links und rechts. Optional ein Bild rechts."
	hint.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	FillTheme.style_label(hint, 12, FillTheme.MUTED, false)
	header.add_child(hint)
	var add := _make_small_button("+ Paar", Color("#DDF4F7"), FillTheme.TEAL_DEEP)
	add.pressed.connect(_add_pair_row.bind(box, "", "", ""))
	header.add_child(add)
	var pairs: Array = []
	if value is Array:
		pairs = value as Array
	if pairs.is_empty():
		pairs = [{"left": {"value": "", "label": ""}, "right": {"value": "", "label": "", "image": ""}}]
	for raw_pair in pairs:
		var pair: Dictionary = raw_pair as Dictionary if raw_pair is Dictionary else {}
		var left: Dictionary = pair.get("left", {}) as Dictionary if pair.get("left", {}) is Dictionary else {}
		var right: Dictionary = pair.get("right", {}) as Dictionary if pair.get("right", {}) is Dictionary else {}
		_add_pair_row(
			box,
			str(left.get("label", left.get("value", ""))),
			str(right.get("label", right.get("value", ""))),
			str(right.get("image", ""))
		)


func _add_pair_row(box: VBoxContainer, left_text: String, right_text: String, right_image: String) -> void:
	var panel := PanelContainer.new()
	panel.add_theme_stylebox_override("panel", FillTheme.rounded_style(FillTheme.WHITE, 12, 8, 5))
	box.add_child(panel)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 6)
	panel.add_child(row)
	var left_edit := _make_line_edit("Links")
	left_edit.text = left_text
	left_edit.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(left_edit)
	var right_edit := _make_line_edit("Rechts")
	right_edit.text = right_text
	right_edit.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(right_edit)
	var image_edit := _make_line_edit("Bild rechts (optional)")
	image_edit.text = right_image
	image_edit.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(image_edit)
	var asset := _make_small_button("Bild", FillTheme.WHITE, FillTheme.TEAL_DEEP)
	row.add_child(asset)
	var preview := TextureRect.new()
	preview.custom_minimum_size = Vector2(38, 38)
	preview.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	preview.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	preview.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_child(preview)
	_update_texture_preview(preview, right_image)
	var remove := _make_small_button("×", FillTheme.ERROR, FillTheme.WHITE)
	remove.custom_minimum_size = Vector2(40, 34)
	row.add_child(remove)
	var data := {
		"panel": panel,
		"left": left_edit,
		"right": right_edit,
		"image": image_edit,
		"preview": preview,
		"asset_button": asset,
		"remove_button": remove,
		"removed": false,
		"box": box
	}
	_pair_rows.append(data)
	var row_index := _pair_rows.size() - 1
	image_edit.text_changed.connect(_on_pair_image_changed.bind(row_index))
	asset.pressed.connect(_open_asset_picker.bind("image", {"kind": "pair", "index": row_index}))
	remove.pressed.connect(_on_remove_pair_pressed.bind(row_index))


func _on_pair_image_changed(path: String, row_index: int) -> void:
	if row_index < 0 or row_index >= _pair_rows.size():
		return
	_update_texture_preview(_pair_rows[row_index].get("preview") as TextureRect, path)


func _on_remove_pair_pressed(row_index: int) -> void:
	if row_index < 0 or row_index >= _pair_rows.size():
		return
	SFXManager.play_click()
	var row := _pair_rows[row_index]
	row["removed"] = true
	var panel := row.get("panel") as Control
	if panel != null:
		panel.visible = false


func _serialize_choices() -> Array:
	var choices: Array = []
	for row in _choice_rows:
		if bool(row.get("removed", false)):
			continue
		var label_edit := row.get("label") as LineEdit
		var value_edit := row.get("value") as LineEdit
		var image_edit := row.get("image") as LineEdit
		var color_edit := row.get("color") as LineEdit
		var hide_check := row.get("hide") as CheckBox
		var label := label_edit.text.strip_edges() if label_edit != null else ""
		var value := value_edit.text.strip_edges() if value_edit != null else ""
		if value.is_empty():
			value = label
		if label.is_empty() and not value.is_empty():
			label = value
		if label.is_empty() and value.is_empty():
			continue
		var choice := {"value": value, "label": label}
		var image := image_edit.text.strip_edges() if image_edit != null else ""
		if not image.is_empty():
			choice["image"] = image
		var color := color_edit.text.strip_edges() if color_edit != null else ""
		if not color.is_empty():
			choice["color"] = color
		if hide_check != null and hide_check.button_pressed:
			choice["hide_label"] = true
		choices.append(choice)
	return choices


func _serialize_pairs() -> Array:
	var pairs: Array = []
	for row in _pair_rows:
		if bool(row.get("removed", false)):
			continue
		var left_edit := row.get("left") as LineEdit
		var right_edit := row.get("right") as LineEdit
		var image_edit := row.get("image") as LineEdit
		var left := left_edit.text.strip_edges() if left_edit != null else ""
		var right := right_edit.text.strip_edges() if right_edit != null else ""
		if left.is_empty() or right.is_empty():
			continue
		var pair := {
			"left": {"value": left, "label": left},
			"right": {"value": right, "label": right}
		}
		var image := image_edit.text.strip_edges() if image_edit != null else ""
		if not image.is_empty():
			pair["right"]["image"] = image
		pairs.append(pair)
	return pairs


func _collect_dynamic_fields() -> Dictionary:
	_form_error = ""
	var result: Dictionary = {}
	var type_id := _selected_type()
	for raw_field in _type_fields(type_id):
		if not (raw_field is Dictionary):
			continue
		var field := raw_field as Dictionary
		var key := str(field.get("key", ""))
		var kind := str(field.get("kind", "text"))
		if key.is_empty():
			continue
		match kind:
			"choices":
				result[key] = _serialize_choices()
			"color_choices":
				result[key] = _serialize_color_choices()
			"pairs":
				result[key] = _serialize_pairs()
			"json":
				var edit := _field_controls.get(key) as TextEdit
				var text := edit.text.strip_edges() if edit != null else ""
				if text.is_empty():
					result[key] = _deep_copy(field.get("default", []))
				else:
					var parsed: Variant = JSON.parse_string(text)
					if parsed == null and text != "null":
						_form_error = "Feld „%s“ enthält ungültiges JSON." % str(field.get("label", key))
						return {}
					result[key] = parsed
			"lines":
				var edit := _field_controls.get(key) as TextEdit
				var lines: Array[String] = []
				if edit != null:
					for line in edit.text.split("\n"):
						var cleaned := str(line).strip_edges()
						if not cleaned.is_empty():
							lines.append(cleaned)
				result[key] = lines
			"csv":
				var edit := _field_controls.get(key) as LineEdit
				var values: Array = []
				if edit != null:
					var value_type := str(field.get("value_type", "string"))
					for part in edit.text.split(","):
						var cleaned := part.strip_edges()
						if cleaned.is_empty():
							continue
						if value_type == "int":
							if not cleaned.is_valid_int():
								_form_error = "Feld „%s“ braucht Zahlen." % str(field.get("label", key))
								return {}
							values.append(int(cleaned))
						elif value_type == "float":
							if not cleaned.is_valid_float():
								_form_error = "Feld „%s“ braucht Zahlen." % str(field.get("label", key))
								return {}
							values.append(float(cleaned))
						else:
							values.append(cleaned)
				result[key] = values
			"index1":
				var spin := _field_controls.get(key) as SpinBox
				result[key] = maxi(0, int(spin.value) - 1) if spin != null else int(field.get("default", 0))
			"euro":
				var edit := _field_controls.get(key) as LineEdit
				result[key] = _parse_euro_cents(edit.text if edit != null else "")
			"dropdown":
				var option := _field_controls.get(key) as OptionButton
				if option != null and option.selected >= 0 and option.item_count > 0:
					result[key] = str(option.get_item_metadata(option.selected))
				else:
					result[key] = str(field.get("default", ""))
			"animal":
				var animal_option := _field_controls.get(key) as OptionButton
				var animal_id := _animal_id_at(animal_option, animal_option.selected if animal_option != null else -1)
				if not animal_id.is_empty():
					result[key] = animal_id
			"cell":
				var controls: Variant = _field_controls.get(key, null)
				if controls is Dictionary:
					var x_spin := (controls as Dictionary).get("x") as SpinBox
					var y_spin := (controls as Dictionary).get("y") as SpinBox
					result[key] = {
						"x": int(x_spin.value) if x_spin != null else 0,
						"y": int(y_spin.value) if y_spin != null else 0
					}
				else:
					result[key] = _deep_copy(field.get("default", {"x": 0, "y": 0}))
			"sort_bins":
				var sort_data := _collect_sort_bins()
				result["bins"] = sort_data.get("bins", [])
				result["tiles"] = sort_data.get("tiles", [])
			"scene_items":
				var scene_data := _collect_scene_items()
				result["items"] = scene_data.get("items", [])
				var correct_id := str(scene_data.get("answer", ""))
				if not correct_id.is_empty():
					result["answer"] = correct_id
			"story_cards":
				result[key] = _collect_story_cards()
			"story_questions":
				result[key] = _collect_story_questions()
			"scenario_steps":
				result[key] = _collect_scenario_steps()
			"criteria":
				result[key] = _collect_criteria()
			"points":
				result[key] = _collect_points()
			"coins":
				result[key] = _collect_coins(key)
			"spot_error":
				var spot_data := _collect_spot_error()
				for spot_key in spot_data.keys():
					result[spot_key] = spot_data[spot_key]
			"int":
				var spin := _field_controls.get(key) as SpinBox
				result[key] = int(spin.value) if spin != null else int(field.get("default", 0))
			"float":
				var spin := _field_controls.get(key) as SpinBox
				result[key] = float(spin.value) if spin != null else float(field.get("default", 0.0))
			"bool":
				var check := _field_controls.get(key) as CheckBox
				result[key] = check.button_pressed if check != null else false
			"asset":
				var asset_controls: Dictionary = _asset_controls.get(key, {})
				var path_edit := asset_controls.get("path") as LineEdit
				result[key] = path_edit.text.strip_edges() if path_edit != null else str(field.get("default", ""))
			"multiline":
				var edit := _field_controls.get(key) as TextEdit
				result[key] = edit.text if edit != null else str(field.get("default", ""))
			_:
				var edit := _field_controls.get(key) as LineEdit
				result[key] = edit.text if edit != null else str(field.get("default", ""))
	return result


func _collect_current_task() -> Dictionary:
	var result := _collect_common_fields()
	var dynamic := _collect_dynamic_fields()
	if not _form_error.is_empty():
		return {}
	for key in dynamic.keys():
		result[key] = dynamic[key]
	result["type"] = _selected_type()
	if str(result.get("type", "")) == "learn_quiz":
		var facts := _learn_quiz_facts(result)
		if not facts.is_empty():
			if str(result.get("info", "")).strip_edges().is_empty():
				result["info"] = " ".join(facts)
			if not (result.get("info_items", []) is Array) or (result.get("info_items", []) as Array).is_empty():
				result["info_items"] = facts
	if str(result.get("type", "")) == "size_tap":
		result["items"] = _make_size_tap_items(
			str(result.get("shape", "dot")),
			str(result.get("target", "largest")),
			int(result.get("count", 6)),
			str(result.get("image", ""))
		)
		result["answer"] = _size_tap_answer(result)
	result["prompt"] = str(result.get("prompt", "")).strip_edges()
	result["spoken"] = str(result.get("spoken", "")).strip_edges()
	result["hint"] = str(result.get("hint", "")).strip_edges()
	result["prompt_image"] = str(result.get("prompt_image", "")).strip_edges()
	result["answer"] = str(result.get("answer", "")).strip_edges()
	if str(result.get("type", "")) == "spot_error":
		var spot_answer := _compute_answer(result)
		if not spot_answer.is_empty():
			result["answer"] = spot_answer
			if _task_answer_edit != null:
				_task_answer_edit.text = _spot_answer_display(spot_answer)
	if str(result.get("type", "")) == "puzzle" and str(result.get("puzzle_kind", "")) == "missing_number":
		var raw_equation: Variant = result.get("equation", [])
		if raw_equation is String:
			result["equation"] = _split_equation_text(str(raw_equation))
	# Zusatz-JSON übernehmen
	var extra_text := _advanced_edit.text.strip_edges()
	if not extra_text.is_empty() and extra_text != "{}":
		var parsed: Variant = JSON.parse_string(extra_text)
		if not (parsed is Dictionary):
			_form_error = "Die Zusatzfelder enthalten kein gültiges JSON-Objekt."
			return {}
		for key in (parsed as Dictionary).keys():
			if _is_allowed_extra_key(_selected_type(), str(key)):
				result[key] = (parsed as Dictionary)[key]
	result.erase("id")
	return result


func _update_advanced_text() -> void:
	var extras: Dictionary = {}
	var type_id := _selected_type()
	var allowed := _extra_keys_for_type(type_id)
	for key in _draft.keys():
		if allowed.has(key):
			extras[key] = _deep_copy(_draft[key])
	_advanced_edit.text = JSON.stringify(extras, "\t", false) if not extras.is_empty() else "{}"


func _extra_keys_for_type(type_id: String) -> Array:
	var allowed: Array = []
	for key in _draft.keys():
		var key_text := str(key)
		if _is_allowed_extra_key(type_id, key_text):
			allowed.append(key_text)
	return allowed


func _is_allowed_extra_key(type_id: String, key: String) -> bool:
	if key.begins_with("_"):
		return false
	if COMMON_KEYS.has(key):
		return false
	for raw_field in _type_fields(type_id):
		if raw_field is Dictionary and str((raw_field as Dictionary).get("key", "")) == key:
			return false
	var type_data: Dictionary = TASK_TYPES.get(type_id, {})
	var structured: Variant = type_data.get("structured_keys", [])
	if structured is Array and (structured as Array).has(key):
		return false
	return true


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


func _update_texture_preview(preview: TextureRect, path: String) -> void:
	if preview == null:
		return
	preview.texture = null
	var cleaned := path.strip_edges()
	if not cleaned.is_empty() and ResourceLoader.exists(cleaned):
		var texture := load(cleaned)
		if texture is Texture2D:
			preview.texture = texture as Texture2D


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


func _on_prompt_image_text_changed(text: String) -> void:
	_update_texture_preview(_prompt_image_preview, text)
	if _draft is Dictionary:
		_draft["prompt_image"] = text.strip_edges()
	_preview_signature = ""
	_refresh_preview()


func _on_clear_prompt_image_pressed() -> void:
	SFXManager.play_click()
	if _prompt_image_edit == null:
		return
	_prompt_image_edit.text = ""
	_update_texture_preview(_prompt_image_preview, "")
	if _draft is Dictionary:
		_draft["prompt_image"] = ""
	_preview_signature = ""
	_refresh_preview()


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
			_preview_signature = ""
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
