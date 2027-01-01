class_name MyLessonsView
extends Control

signal back_requested
signal lesson_selected(entry: Dictionary)

## „Meine Lektionen“ im Heft-Look wie Spiele-Auswahl und Stickerbuch:
## Karopapier mit Heftrand (`HubDecor`), Titel auf Klebeband, Papierknöpfe
## (`GameCard.paper_button`) und jede Lektion als Papierzettel mit einem
## Klebestreifen in der Fachfarbe. Die neueste Eltern-Lektion glänzt golden.

const Decor := preload("res://src/core_ui/stickerbook/StickerbookDecor.gd")
const SHINE_SHADER := preload("res://assets/shaders/card_shine.gdshader")
const FILL_IMAGE := preload("res://assets/mascot/hd/fill_wave.png")
const ICON_HOME := preload("res://assets/ui/icon_home.png")
const ICON_SPEAKER := preload("res://assets/ui/icon_speaker.png")
const ICON_PLAY := preload("res://assets/ui/icon_play_white.png")

const CARD_SIZE := Vector2(360, 214)
const CARD_GAP := 22
const TAPE_TITLE := Color("#F6C945")
const TAPE_PARENT := Color("#7CC8B8")
const TAPE_CREATOR := Color("#B9A2EA")
const BADGE_NEW := Color("#FFD94A")
const BADGE_PARENT := Color("#D9F0EA")
const BADGE_CREATOR := Color("#ECE3FB")

var _include_disabled_parent := false
var _initial_filter := "all"
var _active_filter := "all"
var _subject_filter := ""
var _parent_mode := false

var _stage: Control
var _sections_box: VBoxContainer
var _scroll: ScrollContainer
var _empty_state: Control
var _count_label: Label
var _filter_buttons: Dictionary = {}
var _subject_option: OptionButton
var _shine_materials: Array[ShaderMaterial] = []
var _shine_tween: Tween
var _speak_button: Button


func setup(options: Dictionary = {}) -> void:
	_include_disabled_parent = bool(options.get("include_disabled_parent", _include_disabled_parent))
	_initial_filter = str(options.get("initial_filter", _initial_filter))
	_active_filter = _initial_filter
	_parent_mode = bool(options.get("parent_mode", _parent_mode))
	if is_node_ready():
		_refresh()


func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_GO_BACK_REQUEST:
		back_requested.emit()


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		back_requested.emit()


func _ready() -> void:
	theme = FillTheme.get_theme()
	_build_background()
	_build_layout()
	LessonLaunchManager.catalog_changed.connect(_refresh)
	_refresh()


func _build_background() -> void:
	# Karopapier füllt immer den ganzen Bildschirm, auch bei 4:3 oder 20:9.
	var paper := HubDecor.new()
	paper.name = "PaperDesk"
	paper.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(paper)
	_stage = Control.new()
	_stage.name = "Stage"
	_stage.custom_minimum_size = Vector2(1280, 720)
	_stage.size = Vector2(1280, 720)
	_stage.clip_contents = false
	add_child(_stage)


func _build_layout() -> void:
	var margin := MarginContainer.new()
	margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	margin.add_theme_constant_override("margin_left", 48)
	margin.add_theme_constant_override("margin_top", 18)
	margin.add_theme_constant_override("margin_right", 40)
	margin.add_theme_constant_override("margin_bottom", 14)
	_stage.add_child(margin)
	var root := VBoxContainer.new()
	root.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	root.size_flags_vertical = Control.SIZE_EXPAND_FILL
	root.add_theme_constant_override("separation", 12)
	margin.add_child(root)
	_build_header(root)
	_build_filter_row(root)
	_build_content(root)
	_layout()
	resized.connect(_layout)


func _build_header(parent: VBoxContainer) -> void:
	var header := HBoxContainer.new()
	header.add_theme_constant_override("separation", 14)
	parent.add_child(header)
	var back := Button.new()
	back.custom_minimum_size = Vector2(72, 72)
	back.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	back.focus_mode = Control.FOCUS_ALL
	back.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	back.tooltip_text = "Zurück"
	back.accessibility_name = "Zurück"
	GameCard.paper_button(back, GameCard.BUTTON_PAPER, 20)
	back.pressed.connect(func() -> void: back_requested.emit())
	_add_button_icon(back, ICON_HOME, 12.0)
	header.add_child(back)
	var title_box := VBoxContainer.new()
	title_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title_box.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	title_box.add_theme_constant_override("separation", 2)
	header.add_child(title_box)
	var tape := Decor.TapeTitle.new()
	tape.name = "TitleTape"
	tape.color = TAPE_TITLE
	tape.seed_value = 17
	tape.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	tape.mouse_filter = Control.MOUSE_FILTER_IGNORE
	tape.add_theme_constant_override("margin_left", 26)
	tape.add_theme_constant_override("margin_right", 26)
	title_box.add_child(tape)
	var title := Label.new()
	title.text = "Meine Lektionen"
	FillTheme.style_title(title, 34, GameCard.INK)
	tape.add_child(title)
	var subtitle := Label.new()
	subtitle.text = "Aufgaben von deinen Eltern und aus dem Creator."
	FillTheme.style_label(subtitle, 17, GameCard.PRINT, false)
	subtitle.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	title_box.add_child(subtitle)
	var fill := TextureRect.new()
	fill.name = "FillWave"
	fill.custom_minimum_size = Vector2(92, 92)
	fill.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	fill.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	fill.texture = FILL_IMAGE
	fill.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	fill.mouse_filter = Control.MOUSE_FILTER_IGNORE
	header.add_child(fill)
	var count_note := PanelContainer.new()
	count_note.name = "CountNote"
	count_note.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	count_note.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var note := GameCard.note_style()
	note.content_margin_left = 16
	note.content_margin_right = 16
	note.content_margin_top = 8
	note.content_margin_bottom = 8
	count_note.add_theme_stylebox_override("panel", note)
	header.add_child(count_note)
	_count_label = Label.new()
	_count_label.custom_minimum_size = Vector2(120, 0)
	_count_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	FillTheme.style_title(_count_label, 18, GameCard.INK)
	count_note.add_child(_count_label)
	_speak_button = Button.new()
	_speak_button.custom_minimum_size = Vector2(72, 72)
	_speak_button.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_speak_button.focus_mode = Control.FOCUS_ALL
	_speak_button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	_speak_button.tooltip_text = "Seite vorlesen"
	_speak_button.accessibility_name = "Seite vorlesen"
	GameCard.paper_button(_speak_button, GameCard.BUTTON_PAPER, 20)
	_speak_button.pressed.connect(_speak)
	_add_button_icon(_speak_button, ICON_SPEAKER, 14.0)
	header.add_child(_speak_button)


func _build_filter_row(parent: VBoxContainer) -> void:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 12)
	parent.add_child(row)
	for item in [
		{"id": "all", "label": "Alle"},
		{"id": "parent", "label": "Eltern"},
		{"id": "creator", "label": "Creator"},
	]:
		var button := Button.new()
		button.custom_minimum_size = Vector2(150, 64)
		button.focus_mode = Control.FOCUS_ALL
		button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		button.tooltip_text = "Nach Quelle filtern"
		button.pressed.connect(_on_filter_pressed.bind(str(item.get("id", "all"))))
		row.add_child(button)
		_filter_buttons[str(item.get("id", "all"))] = button
	var spacer := Control.new()
	spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(spacer)
	_subject_option = OptionButton.new()
	_subject_option.custom_minimum_size = Vector2(230, 64)
	_subject_option.focus_mode = Control.FOCUS_ALL
	_subject_option.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	_subject_option.tooltip_text = "Nach Fach filtern"
	GameCard.paper_button(_subject_option, GameCard.BUTTON_PAPER, 18)
	_subject_option.item_selected.connect(_on_subject_selected)
	row.add_child(_subject_option)


func _build_content(parent: VBoxContainer) -> void:
	_scroll = ScrollContainer.new()
	_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	parent.add_child(_scroll)
	# Innenabstand, damit Schatten, Klebestreifen und Hover-Zoom nicht abgeschnitten werden.
	var inner := MarginContainer.new()
	inner.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	inner.add_theme_constant_override("margin_left", 6)
	inner.add_theme_constant_override("margin_top", 6)
	inner.add_theme_constant_override("margin_right", 14)
	inner.add_theme_constant_override("margin_bottom", 12)
	_scroll.add_child(inner)
	_sections_box = VBoxContainer.new()
	_sections_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_sections_box.add_theme_constant_override("separation", 16)
	inner.add_child(_sections_box)
	_empty_state = _build_empty_state()
	_empty_state.visible = false
	_sections_box.add_child(_empty_state)


func _build_empty_state() -> Control:
	var center := CenterContainer.new()
	center.custom_minimum_size = Vector2(0, 440)
	var card := PanelContainer.new()
	card.name = "EmptyNote"
	card.mouse_filter = Control.MOUSE_FILTER_IGNORE
	center.add_child(card)
	GameCard.dress_card(card, TAPE_TITLE, 9, true, Vector4(56, 30, 44, 28))
	var box := VBoxContainer.new()
	box.alignment = BoxContainer.ALIGNMENT_CENTER
	box.add_theme_constant_override("separation", 8)
	card.add_child(box)
	var fill := TextureRect.new()
	fill.custom_minimum_size = Vector2(170, 170)
	fill.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	fill.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	fill.texture = FILL_IMAGE
	fill.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	fill.mouse_filter = Control.MOUSE_FILTER_IGNORE
	box.add_child(fill)
	var title := Label.new()
	title.text = "Hier ist noch Platz!"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	FillTheme.style_title(title, 28, GameCard.INK)
	box.add_child(title)
	var hint := Label.new()
	hint.text = "Im Elternbereich können deine Eltern Aufgaben für dich bauen. Creator-Pakete tauchen hier nach dem Import auf."
	hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	hint.custom_minimum_size = Vector2(520, 0)
	FillTheme.style_label(hint, 17, GameCard.PRINT, false)
	box.add_child(hint)
	return center


func _layout() -> void:
	if _stage == null:
		return
	var safe := LayoutManager.safe_insets(size)
	var available := Vector2(
		maxf(1.0, size.x - safe.x - safe.z),
		maxf(1.0, size.y - safe.y - safe.w)
	)
	var scale_factor := minf(available.x / 1280.0, available.y / 720.0)
	_stage.scale = Vector2(scale_factor, scale_factor)
	_stage.position = Vector2(safe.x, safe.y) + (available - Vector2(1280, 720) * scale_factor) * 0.5


func _refresh() -> void:
	if _sections_box == null:
		return
	var entries := LessonLaunchManager.get_catalog(_include_disabled_parent)
	_update_subject_options(entries)
	_update_filter_buttons(entries)
	_clear_sections()
	_stop_shine()
	var filtered := _filtered_entries(entries)
	var parent_entries: Array[Dictionary] = []
	var creator_entries: Array[Dictionary] = []
	for entry in filtered:
		if str(entry.get("source", "")) == "parent":
			parent_entries.append(entry)
		else:
			creator_entries.append(entry)
	parent_entries.sort_custom(_sort_entries)
	creator_entries.sort_custom(_sort_entries)
	if _active_filter != "creator" and not parent_entries.is_empty():
		_add_section("Von Eltern gebaut", "Die neueste liegt vorne und glänzt.", parent_entries, TAPE_PARENT)
	if _active_filter != "parent" and not creator_entries.is_empty():
		_add_section("Aus dem Creator", "Fertige Aufgabenpakete: antippen und los!", creator_entries, TAPE_CREATOR)
	_empty_state.visible = filtered.is_empty()
	_count_label.text = "%d Lektion%s" % [filtered.size(), "en" if filtered.size() != 1 else ""]
	_play_shine_loop()


func _update_filter_buttons(entries: Array[Dictionary]) -> void:
	var counts := {"all": entries.size(), "parent": 0, "creator": 0}
	for entry in entries:
		var source := str(entry.get("source", ""))
		if counts.has(source):
			counts[source] = int(counts[source]) + 1
	for filter_id in ["all", "parent", "creator"]:
		var button := _filter_buttons.get(str(filter_id)) as Button
		if button == null:
			continue
		var label := "Alle" if str(filter_id) == "all" else ("Eltern" if str(filter_id) == "parent" else "Creator")
		button.text = "%s (%d)" % [label, int(counts.get(str(filter_id), 0))]
		var selected: bool = str(filter_id) == _active_filter
		GameCard.paper_button(button, GameCard.BUTTON_YELLOW if selected else GameCard.BUTTON_PAPER, 18)
		button.add_theme_font_override("font", FillTheme.bold_font() if selected else FillTheme.regular_font())


func _update_subject_options(entries: Array[Dictionary]) -> void:
	if _subject_option == null:
		return
	var subjects: Array[String] = []
	for entry in entries:
		var subject_id := str(entry.get("subject_id", ""))
		if not subject_id.is_empty() and not subjects.has(subject_id):
			subjects.append(subject_id)
	subjects.sort_custom(func(a: String, b: String) -> bool:
		return FillTheme.subject_display_name(a).to_lower() < FillTheme.subject_display_name(b).to_lower()
	)
	var previous := _subject_filter
	_subject_option.clear()
	_subject_option.add_item("Alle Fächer")
	_subject_option.set_item_metadata(0, "")
	var selected := 0
	for index in subjects.size():
		_subject_option.add_item(FillTheme.subject_display_name(str(subjects[index])))
		_subject_option.set_item_metadata(index + 1, str(subjects[index]))
		if str(subjects[index]) == previous:
			selected = index + 1
	_subject_option.select(selected)
	_subject_filter = str(_subject_option.get_item_metadata(selected))


func _filtered_entries(entries: Array[Dictionary]) -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	for entry in entries:
		if _active_filter != "all" and str(entry.get("source", "")) != _active_filter:
			continue
		if not _subject_filter.is_empty() and str(entry.get("subject_id", "")) != _subject_filter:
			continue
		result.append(entry)
	return result


func _clear_sections() -> void:
	for child in _sections_box.get_children():
		if child == _empty_state:
			continue
		_sections_box.remove_child(child)
		child.queue_free()


func _add_section(title_text: String, hint_text: String, entries: Array[Dictionary], tape_color: Color) -> void:
	var header := HBoxContainer.new()
	header.add_theme_constant_override("separation", 14)
	_sections_box.add_child(header)
	var tape := Decor.TapeTitle.new()
	tape.color = tape_color
	tape.seed_value = 23 + _sections_box.get_child_count()
	tape.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	tape.mouse_filter = Control.MOUSE_FILTER_IGNORE
	header.add_child(tape)
	var title := Label.new()
	title.text = title_text
	FillTheme.style_title(title, 22, GameCard.INK)
	tape.add_child(title)
	var hint := Label.new()
	hint.text = hint_text
	hint.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	FillTheme.style_label(hint, 16, GameCard.PRINT, false)
	header.add_child(hint)
	var grid := GridContainer.new()
	grid.columns = 3
	grid.add_theme_constant_override("h_separation", CARD_GAP)
	grid.add_theme_constant_override("v_separation", CARD_GAP)
	grid.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	_sections_box.add_child(grid)
	for entry in entries:
		grid.add_child(_make_card(entry, grid.get_child_count()))


func _make_card(entry: Dictionary, index: int = 0) -> Button:
	var card := Button.new()
	card.custom_minimum_size = CARD_SIZE
	card.focus_mode = Control.FOCUS_ALL
	card.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	card.add_theme_stylebox_override("normal", StyleBoxEmpty.new())
	card.add_theme_stylebox_override("hover", StyleBoxEmpty.new())
	card.add_theme_stylebox_override("pressed", StyleBoxEmpty.new())
	card.add_theme_stylebox_override("focus", FillTheme.focus_style(18))
	card.pressed.connect(func() -> void:
		SFXManager.play_pop()
		lesson_selected.emit(entry)
	)
	var subject_id := str(entry.get("subject_id", ""))
	var accent := FillTheme.subject_color({"id": subject_id})
	var is_latest := bool(entry.get("is_latest_parent", false))
	var seed_value := absi(str(entry.get("key", entry.get("title", ""))).hash()) % 997 + index
	var paper := LessonPaper.new()
	paper.name = "Paper"
	paper.accent = accent
	paper.seed_value = seed_value
	# Leicht schief eingeklebt, abwechselnd nach links und rechts.
	paper.tilt = deg_to_rad((0.9 if index % 2 == 0 else -0.8) + float(seed_value % 5) * 0.12 - 0.24)
	paper.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	card.add_child(paper)
	if is_latest:
		var shine := ColorRect.new()
		shine.name = "Shine"
		shine.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		shine.offset_left = 8.0
		shine.offset_top = 10.0
		shine.offset_right = -8.0
		shine.offset_bottom = -8.0
		shine.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var material := _make_card_shine_material()
		shine.material = material
		_shine_materials.append(material)
		card.add_child(shine)
	var content := MarginContainer.new()
	content.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	content.add_theme_constant_override("margin_left", 40)
	content.add_theme_constant_override("margin_top", 28)
	content.add_theme_constant_override("margin_right", 20)
	content.add_theme_constant_override("margin_bottom", 16)
	content.mouse_filter = Control.MOUSE_FILTER_IGNORE
	card.add_child(content)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 4)
	box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	content.add_child(box)
	var top := HBoxContainer.new()
	top.add_theme_constant_override("separation", 10)
	top.mouse_filter = Control.MOUSE_FILTER_IGNORE
	box.add_child(top)
	var medallion := InkDot.new()
	medallion.custom_minimum_size = Vector2(44, 44)
	medallion.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	medallion.color = accent
	medallion.seed_value = seed_value
	medallion.mouse_filter = Control.MOUSE_FILTER_IGNORE
	top.add_child(medallion)
	var icon := TextureRect.new()
	icon.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	icon.offset_left = 8.0
	icon.offset_top = 8.0
	icon.offset_right = -8.0
	icon.offset_bottom = -8.0
	icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	icon.texture = FillTheme.subject_icon(subject_id)
	FillTheme.apply_icon_filter(icon, icon.texture)
	icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	medallion.add_child(icon)
	var title := Label.new()
	title.text = str(entry.get("title", "Eigene Lektion"))
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	title.max_lines_visible = 2
	title.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	FillTheme.style_title(title, 20, GameCard.INK)
	title.mouse_filter = Control.MOUSE_FILTER_IGNORE
	top.add_child(title)
	var is_parent := str(entry.get("source", "")) == "parent"
	var badge := PanelContainer.new()
	badge.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	badge.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var badge_style := FillTheme.rounded_style(BADGE_NEW if is_latest else (BADGE_PARENT if is_parent else BADGE_CREATOR), 8, 8, 2)
	badge_style.border_color = Color(GameCard.STAMP_RED, 0.75) if is_latest else Color(GameCard.PRINT, 0.45)
	badge_style.set_border_width_all(2)
	badge.add_theme_stylebox_override("panel", badge_style)
	top.add_child(badge)
	var badge_label := Label.new()
	badge_label.text = "Neu!" if is_latest else str(entry.get("source_label", "Eltern"))
	FillTheme.style_label(badge_label, 16, GameCard.STAMP_RED if is_latest else GameCard.INK, true)
	badge_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	badge.add_child(badge_label)
	var meta := Label.new()
	var grade_label := FuehrerscheinManager.get_grade_label(int(entry.get("grade", 0)))
	meta.text = "%s · %d Aufgabe%s" % [grade_label, int(entry.get("task_count", 0)), "n" if int(entry.get("task_count", 0)) != 1 else ""]
	FillTheme.style_label(meta, 17, GameCard.INK, false)
	meta.mouse_filter = Control.MOUSE_FILTER_IGNORE
	box.add_child(meta)
	var subject_style := FillTheme.subject_style(subject_id)
	var subject_hint := Label.new()
	subject_hint.text = str(subject_style.get("subtitle", "Üben mit Fill"))
	subject_hint.clip_text = true
	subject_hint.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	FillTheme.style_label(subject_hint, 16, GameCard.PRINT, false)
	subject_hint.mouse_filter = Control.MOUSE_FILTER_IGNORE
	box.add_child(subject_hint)
	var spacer := Control.new()
	spacer.size_flags_vertical = Control.SIZE_EXPAND_FILL
	spacer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	box.add_child(spacer)
	var bottom := HBoxContainer.new()
	bottom.add_theme_constant_override("separation", 8)
	bottom.mouse_filter = Control.MOUSE_FILTER_IGNORE
	box.add_child(bottom)
	var detail := Label.new()
	var pack_title := str(entry.get("pack_title", ""))
	var date_text := _format_date(str(entry.get("created_at", "")))
	detail.text = pack_title if not pack_title.is_empty() else "Eigene Sammlung"
	if not date_text.is_empty():
		detail.text += " · " + date_text
	detail.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	detail.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	detail.clip_text = true
	detail.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	FillTheme.style_label(detail, 16, GameCard.PRINT, false)
	detail.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bottom.add_child(detail)
	# Kleiner gelber Papierknopf mit Play-Pfeil: zeigt „antippen und los“.
	var play_chip := PanelContainer.new()
	play_chip.custom_minimum_size = Vector2(44, 44)
	play_chip.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var chip_style := FillTheme.rounded_style(GameCard.BUTTON_YELLOW, 22, 0, 0)
	chip_style.border_color = Color(GameCard.PRINT, 0.75)
	chip_style.set_border_width_all(2)
	chip_style.shadow_color = Color(0.2, 0.13, 0.05, 0.25)
	chip_style.shadow_size = 2
	chip_style.shadow_offset = Vector2(1, 3)
	play_chip.add_theme_stylebox_override("panel", chip_style)
	bottom.add_child(play_chip)
	var play := TextureRect.new()
	play.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	play.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	play.texture = ICON_PLAY
	play.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	play.modulate = GameCard.INK
	play.custom_minimum_size = Vector2(20, 20)
	play.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	play.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	play.mouse_filter = Control.MOUSE_FILTER_IGNORE
	play_chip.add_child(play)
	card.tooltip_text = "%s · %s · %d Aufgaben" % [str(entry.get("title", "")), grade_label, int(entry.get("task_count", 0))]
	card.accessibility_name = "%s, %s, %s, %d Aufgaben, %s" % [
		str(entry.get("title", "")),
		FillTheme.subject_display_name(subject_id),
		grade_label,
		int(entry.get("task_count", 0)),
		str(entry.get("source_label", "Eltern"))
	]
	card.mouse_entered.connect(_on_card_hover.bind(card, true))
	card.mouse_exited.connect(_on_card_hover.bind(card, false))
	card.focus_entered.connect(_on_card_hover.bind(card, true))
	card.focus_exited.connect(_on_card_hover.bind(card, false))
	return card


func _make_card_shine_material() -> ShaderMaterial:
	var material := ShaderMaterial.new()
	material.shader = SHINE_SHADER
	material.set_shader_parameter("shine_strength", 0.32)
	material.set_shader_parameter("shine_position", 0.5 if SaveManager.is_reduced_motion() else 0.45)
	return material


func _play_shine_loop() -> void:
	if _shine_materials.is_empty() or SaveManager.is_reduced_motion():
		return
	if _shine_tween != null and _shine_tween.is_valid():
		_shine_tween.kill()
	# Der erste Glanz ist sofort sichtbar; danach läuft ein ruhiger Loop.
	_shine_tween = create_tween()
	_shine_tween.tween_interval(1.2)
	_shine_tween.tween_method(_set_shine_position, 0.45, 1.4, 1.15).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	_shine_tween.tween_interval(1.6)
	_shine_tween.tween_callback(_start_shine_cycle)


func _start_shine_cycle() -> void:
	if _shine_materials.is_empty():
		return
	_set_shine_position(-0.4)
	_shine_tween = create_tween().set_loops()
	_shine_tween.tween_interval(1.0)
	_shine_tween.tween_method(_set_shine_position, -0.4, 1.4, 1.15).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	_shine_tween.tween_interval(2.1)


func _set_shine_position(value: float) -> void:
	for material in _shine_materials:
		if is_instance_valid(material):
			material.set_shader_parameter("shine_position", value)


func _stop_shine() -> void:
	if _shine_tween != null and _shine_tween.is_valid():
		_shine_tween.kill()
	_shine_tween = null
	_shine_materials.clear()


func _on_card_hover(card: Button, hovered: bool) -> void:
	if SaveManager.is_reduced_motion():
		return
	card.pivot_offset = card.size * 0.5
	var tween := create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	tween.tween_property(card, "scale", Vector2(1.018, 1.018) if hovered else Vector2.ONE, 0.16)


func _on_filter_pressed(filter_id: String) -> void:
	SFXManager.play_click()
	_active_filter = filter_id
	_refresh()


func _on_subject_selected(_index: int) -> void:
	_subject_filter = str(_subject_option.get_item_metadata(_subject_option.selected))
	_refresh()


func _sort_entries(a: Dictionary, b: Dictionary) -> bool:
	var created_a := str(a.get("created_at", ""))
	var created_b := str(b.get("created_at", ""))
	if created_a != created_b:
		return created_a > created_b
	var updated_a := str(a.get("updated_at", ""))
	var updated_b := str(b.get("updated_at", ""))
	if updated_a != updated_b:
		return updated_a > updated_b
	return str(a.get("title", "")).to_lower() < str(b.get("title", "")).to_lower()


func _format_date(datetime: String) -> String:
	var cleaned := datetime.strip_edges()
	if cleaned.length() < 10:
		return ""
	var date := Time.get_datetime_dict_from_datetime_string(cleaned, false)
	if date.is_empty():
		var parts := cleaned.substr(0, 10).split("-")
		if parts.size() == 3:
			return "%s.%s.%s" % [parts[2], parts[1], parts[0]]
		return ""
	return "%02d.%02d.%04d" % [int(date.get("day", 0)), int(date.get("month", 0)), int(date.get("year", 0))]


func _speak() -> void:
	SFXManager.play_click()
	var count := 0
	for child in _sections_box.get_children():
		if child is GridContainer:
			count += (child as GridContainer).get_child_count()
	var text := "Meine Lektionen. %d Karten. Wähle eine Karte zum Üben." % count
	TTSManager.speak(text, "de")


func _add_button_icon(button: Button, texture: Texture2D, inset: float) -> void:
	var icon := TextureRect.new()
	icon.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	icon.offset_left = inset
	icon.offset_top = inset
	icon.offset_right = -inset
	icon.offset_bottom = -inset
	icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	icon.texture = texture
	FillTheme.apply_icon_filter(icon, texture)
	icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	button.add_child(icon)


## Papierzettel einer Lektion: Karopapier mit Heftrand, Filzstift-Kontur,
## leicht schief eingeklebt und mit einem Klebestreifen in der Fachfarbe.
class LessonPaper:
	extends Control

	const GRID := 22.0
	const GRID_COLOR := Color(0.47, 0.62, 0.80, 0.2)
	const MARGIN_LINE := Color(0.86, 0.36, 0.36, 0.4)

	var accent := Color("#F6C945")
	var seed_value := 1
	var tilt := 0.0

	func _ready() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		resized.connect(queue_redraw)

	func _draw() -> void:
		if size.x < 40.0 or size.y < 40.0:
			return
		var center := size * 0.5
		var rect := Rect2(Vector2(6, 10) - center, size - Vector2(12, 16))
		draw_set_transform(center, tilt, Vector2.ONE)
		var outline := PaperDraw.torn_rect(rect, seed_value, 1.3)
		var shadow := PackedVector2Array()
		for point in outline:
			shadow.append(point + Vector2(3, 6))
		draw_colored_polygon(shadow, Color(0.12, 0.08, 0.03, 0.22))
		draw_colored_polygon(outline, GameCard.PAPER)
		var x := rect.position.x + GRID * 0.5
		while x < rect.end.x - 4.0:
			draw_line(Vector2(x, rect.position.y + 4.0), Vector2(x, rect.end.y - 4.0), GRID_COLOR, 1.0)
			x += GRID
		var y := rect.position.y + GRID * 0.5
		while y < rect.end.y - 4.0:
			draw_line(Vector2(rect.position.x + 4.0, y), Vector2(rect.end.x - 4.0, y), GRID_COLOR, 1.0)
			y += GRID
		var margin_x := rect.position.x + 22.0
		draw_line(Vector2(margin_x, rect.position.y + 3.0), Vector2(margin_x, rect.end.y - 3.0), MARGIN_LINE, 2.0)
		PaperDraw.marker(self, PaperDraw.wobble_rect(rect, seed_value + 5, 1.1, 10.0), Color(GameCard.PRINT, 0.6), 2.0)
		# Klebestreifen oben in der Mitte, in der Farbe des Fachs.
		var tape_size := Vector2(104, 24)
		var tape_angle := -0.06 if seed_value % 2 == 0 else 0.07
		draw_set_transform(center + Vector2(0, rect.position.y + 1.0).rotated(tilt), tilt + tape_angle, Vector2.ONE)
		var tape := PackedVector2Array()
		for point in PaperDraw.tape_polygon(tape_size, seed_value * 3):
			tape.append(point - tape_size * 0.5)
		draw_colored_polygon(tape, Color(accent.lightened(0.2), 0.62))
		var sx := -tape_size.x * 0.5 + 6.0
		while sx < tape_size.x * 0.5 - 10.0:
			draw_line(Vector2(sx, tape_size.y * 0.5 - 2.0), Vector2(sx + 10.0, -tape_size.y * 0.5 + 2.0), Color(1, 1, 1, 0.25), 3.0, true)
			sx += 15.0
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


## Mit Filzstift ausgemalter Kreis hinter dem Fach-Icon.
class InkDot:
	extends Control

	var color := Color("#F6C945")
	var seed_value := 1

	func _ready() -> void:
		resized.connect(queue_redraw)

	func _draw() -> void:
		var center := size * 0.5
		var radius := minf(size.x, size.y) * 0.5 - 2.0
		draw_circle(center, radius - 0.5, Color(color.lightened(0.45), 0.95))
		PaperDraw.marker(self, PaperDraw.circle_points(center, radius, seed_value + 2, 1.0), Color(color.darkened(0.25), 0.85), 2.2)
